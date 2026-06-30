import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../domain/wbs_row.dart';
import '../../domain/wbs_tree.dart';
import '../wbs/wbs_providers.dart';

enum GanttZoom { day, week, month }

class GanttView extends ConsumerStatefulWidget {
  const GanttView({super.key});

  @override
  ConsumerState<GanttView> createState() => _GanttViewState();
}

class _GanttViewState extends ConsumerState<GanttView> {
  GanttZoom _zoom = GanttZoom.day;
  double _pxPerDay = 32;
  final ScrollController _hCtrl = ScrollController();
  final ScrollController _vCtrl = ScrollController();
  // Drag state for the bars themselves.
  String? _dragKey;
  _DragMode? _dragMode;
  DateTime? _dragOriginStart;
  DateTime? _dragOriginDue;
  double? _dragStartX;
  // Drag state for the header (= horizontal scroll).
  bool _headerScrollMode = false;
  // Throttle for mouse-wheel zoom changes (one step per ~250 ms).
  DateTime? _lastWheelZoom;

  static const double rowHeight = 28;
  static const double headerHeight = 36;

  @override
  void dispose() {
    _hCtrl.dispose();
    _vCtrl.dispose();
    super.dispose();
  }

  void _setZoom(GanttZoom z) {
    setState(() {
      _zoom = z;
      switch (z) {
        case GanttZoom.day:
          _pxPerDay = 32;
          break;
        case GanttZoom.week:
          _pxPerDay = 12;
          break;
        case GanttZoom.month:
          _pxPerDay = 4;
          break;
      }
    });
  }

  /// Mouse-wheel zoom. Throttled so a single roll doesn't blow through
  /// every step at once. Up = zoom in (more detail), down = zoom out.
  void _wheelZoom(double dy) {
    final now = DateTime.now();
    if (_lastWheelZoom != null &&
        now.difference(_lastWheelZoom!).inMilliseconds < 250) {
      return;
    }
    _lastWheelZoom = now;
    if (dy > 0) {
      // zoom out: day → week → month
      if (_zoom == GanttZoom.day) {
        _setZoom(GanttZoom.week);
      } else if (_zoom == GanttZoom.week) {
        _setZoom(GanttZoom.month);
      }
    } else if (dy < 0) {
      // zoom in: month → week → day
      if (_zoom == GanttZoom.month) {
        _setZoom(GanttZoom.week);
      } else if (_zoom == GanttZoom.week) {
        _setZoom(GanttZoom.day);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final wbs = ref.watch(wbsProvider);
    final visible = wbs.tree.flattenVisible();
    if (visible.isEmpty) {
      return const Center(child: Text('No issues to chart'));
    }
    final dates = _projectRange(visible.map((e) => e.node.row).toList());
    final start = dates.$1;
    final end = dates.$2;
    final totalDays = end.difference(start).inDays + 1;
    final canvasWidth = totalDays * _pxPerDay + 80;
    final canvasHeight = headerHeight + visible.length * rowHeight + 16;

    return Column(children: [
      _buildToolbar(),
      const Divider(height: 1),
      Expanded(
        child: Scrollbar(
          controller: _vCtrl,
          child: SingleChildScrollView(
            controller: _vCtrl,
            child: Scrollbar(
              controller: _hCtrl,
              thumbVisibility: true,
              child: Listener(
                // - Plain wheel               → vertical scroll (parent handles)
                // - Ctrl/Cmd + wheel          → zoom day↔week↔month
                // - Trackpad horizontal swipe → horizontal scroll
                // Header-band drag also scrolls horizontally (see GestureDetector).
                onPointerSignal: (event) {
                  if (event is! PointerScrollEvent) return;
                  final dx = event.scrollDelta.dx;
                  final dy = event.scrollDelta.dy;
                  final kb = HardwareKeyboard.instance;
                  final modifier = kb.isControlPressed || kb.isMetaPressed;
                  if (modifier && dy != 0) {
                    _wheelZoom(dy);
                    return;
                  }
                  if (dx.abs() > dy.abs() && dx != 0) {
                    final next = (_hCtrl.offset + dx).clamp(
                      _hCtrl.position.minScrollExtent,
                      _hCtrl.position.maxScrollExtent,
                    );
                    _hCtrl.jumpTo(next);
                  }
                  // Vertical scrolls fall through to the parent
                  // SingleChildScrollView naturally — Listener doesn't
                  // consume signal events.
                },
                child: SingleChildScrollView(
                  controller: _hCtrl,
                  scrollDirection: Axis.horizontal,
                  // Disable pan-to-scroll so horizontal-drag events on
                  // bars are received by the GestureDetector below instead
                  // of being eaten by the scroll view.
                  physics: const NeverScrollableScrollPhysics(),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragStart: (d) {
                      // Header band → horizontal scroll mode.
                      // Bar band  → bar move/resize via _onPanStart.
                      if (d.localPosition.dy < headerHeight) {
                        _headerScrollMode = true;
                      } else {
                        _headerScrollMode = false;
                        _onPanStart(d.localPosition, visible, start);
                      }
                    },
                    onHorizontalDragUpdate: (d) {
                      if (_headerScrollMode) {
                        // d.delta is scroll-invariant; safe to use even
                        // while we mutate _hCtrl.offset on each frame.
                        final next = (_hCtrl.offset - d.delta.dx).clamp(
                          _hCtrl.position.minScrollExtent,
                          _hCtrl.position.maxScrollExtent,
                        );
                        _hCtrl.jumpTo(next);
                      } else {
                        _onPanUpdate(d.localPosition, start);
                      }
                    },
                    onHorizontalDragEnd: (_) {
                      if (_headerScrollMode) {
                        _headerScrollMode = false;
                      } else {
                        _onPanEnd();
                      }
                    },
                    onTapUp: (d) => _onTap(d.localPosition, visible),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: CustomPaint(
                        size: Size(canvasWidth, canvasHeight),
                        painter: _GanttPainter(
                          visible: visible,
                          rangeStart: start,
                          rangeEnd: end,
                          pxPerDay: _pxPerDay,
                          zoom: _zoom,
                          rowHeight: rowHeight,
                          headerHeight: headerHeight,
                          selectedKey: ref.watch(selectedIssueProvider),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(children: [
        const Text('Zoom:'),
        const SizedBox(width: 8),
        SegmentedButton<GanttZoom>(
          segments: const [
            ButtonSegment(value: GanttZoom.day, label: Text('Day')),
            ButtonSegment(value: GanttZoom.week, label: Text('Week')),
            ButtonSegment(value: GanttZoom.month, label: Text('Month')),
          ],
          selected: {_zoom},
          onSelectionChanged: (s) => _setZoom(s.first),
        ),
        const Spacer(),
        Text(
            'Tip: 막대=이동 / 가장자리=리사이즈 / 헤더 드래그=가로 스크롤 / 휠=세로 / Ctrl(⌘)+휠=줌',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ]),
    );
  }

  (DateTime, DateTime) _projectRange(List<WbsRow> rows) {
    DateTime? min, max;
    for (final r in rows) {
      final s = r.start ?? r.due;
      final e = r.due ?? r.start;
      if (s != null) {
        if (min == null || s.isBefore(min)) min = s;
      }
      if (e != null) {
        if (max == null || e.isAfter(max)) max = e;
      }
    }
    final today = DateTime.now();
    min ??= today.subtract(const Duration(days: 7));
    max ??= today.add(const Duration(days: 14));
    // Pad both sides.
    return (
      min.subtract(const Duration(days: 3)),
      max.add(const Duration(days: 7)),
    );
  }

  void _onTap(Offset pos, List<({WbsNode node, int depth})> visible) {
    final rowIdx = ((pos.dy - headerHeight) ~/ rowHeight);
    if (rowIdx < 0 || rowIdx >= visible.length) return;
    final key = visible[rowIdx].node.row.key;
    ref.read(selectedIssueProvider.notifier).state = key;
  }

  void _onPanStart(Offset pos, List<({WbsNode node, int depth})> visible,
      DateTime rangeStart) {
    final rowIdx = ((pos.dy - headerHeight) ~/ rowHeight);
    if (rowIdx < 0 || rowIdx >= visible.length) return;
    final row = visible[rowIdx].node.row;
    if (row.start == null || row.due == null) return;
    final barX0 = row.start!.difference(rangeStart).inDays * _pxPerDay;
    final barX1 = (row.due!.difference(rangeStart).inDays + 1) * _pxPerDay;
    final dx = pos.dx;
    if (dx < barX0 || dx > barX1) return;
    _dragKey = row.key;
    _dragOriginStart = row.start;
    _dragOriginDue = row.due;
    _dragStartX = dx;
    if (dx - barX0 < 8) {
      _dragMode = _DragMode.resizeStart;
    } else if (barX1 - dx < 8) {
      _dragMode = _DragMode.resizeEnd;
    } else {
      _dragMode = _DragMode.move;
    }
  }

  void _onPanUpdate(Offset pos, DateTime rangeStart) {
    if (_dragKey == null || _dragMode == null || _dragStartX == null) return;
    final deltaPx = pos.dx - _dragStartX!;
    final deltaDays = (deltaPx / _pxPerDay).round();
    if (deltaDays == 0) return;
    DateTime? newStart = _dragOriginStart;
    DateTime? newDue = _dragOriginDue;
    switch (_dragMode!) {
      case _DragMode.move:
        newStart = _dragOriginStart!.add(Duration(days: deltaDays));
        newDue = _dragOriginDue!.add(Duration(days: deltaDays));
        break;
      case _DragMode.resizeStart:
        newStart = _dragOriginStart!.add(Duration(days: deltaDays));
        if (newStart.isAfter(_dragOriginDue!)) newStart = _dragOriginDue;
        break;
      case _DragMode.resizeEnd:
        newDue = _dragOriginDue!.add(Duration(days: deltaDays));
        if (newDue.isBefore(_dragOriginStart!)) newDue = _dragOriginStart;
        break;
    }
    // Optimistic local update for smoothness.
    final rows = ref.read(wbsProvider).rows;
    final updated = [
      for (final r in rows)
        if (r.key == _dragKey)
          r.copyWith(start: newStart, due: newDue, isDirty: true)
        else
          r,
    ];
    ref.read(wbsProvider.notifier).setRows(updated);
  }

  void _onPanEnd() {
    if (_dragKey == null) return;
    final key = _dragKey!;
    final rows = ref.read(wbsProvider).rows;
    final r = rows.firstWhere((e) => e.key == key, orElse: () => rows.first);
    ref.read(wbsProvider.notifier).updateDates(key, r.start, r.due);
    _dragKey = null;
    _dragMode = null;
    _dragStartX = null;
    _dragOriginStart = null;
    _dragOriginDue = null;
  }
}

enum _DragMode { move, resizeStart, resizeEnd }

class _GanttPainter extends CustomPainter {
  final List<({WbsNode node, int depth})> visible;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final double pxPerDay;
  final GanttZoom zoom;
  final double rowHeight;
  final double headerHeight;
  final String? selectedKey;
  final DateFormat _df = DateFormat('MM/dd');
  final DateFormat _dfMonth = DateFormat('yyyy-MM');

  _GanttPainter({
    required this.visible,
    required this.rangeStart,
    required this.rangeEnd,
    required this.pxPerDay,
    required this.zoom,
    required this.rowHeight,
    required this.headerHeight,
    required this.selectedKey,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, bg);

    final gridLine = Paint()
      ..color = const Color(0xFFEDEDED)
      ..strokeWidth = 1;
    final majorLine = Paint()
      ..color = const Color(0xFFBBBBBB)
      ..strokeWidth = 1;
    final headerBg = Paint()..color = const Color(0xFFF5F5F5);

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, headerHeight), headerBg);

    final totalDays = rangeEnd.difference(rangeStart).inDays + 1;

    // vertical grid lines
    for (var i = 0; i <= totalDays; i++) {
      final x = i * pxPerDay;
      final isMajor = _isMajorTick(i);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height),
          isMajor ? majorLine : gridLine);
      if (isMajor) {
        final dt = rangeStart.add(Duration(days: i));
        final label = zoom == GanttZoom.month ? _dfMonth.format(dt) : _df.format(dt);
        final tp = TextPainter(
          text: TextSpan(
              text: label,
              style: const TextStyle(fontSize: 10, color: Colors.black87)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + 2, 4));
      }
    }

    // horizontal row lines
    for (var i = 0; i <= visible.length; i++) {
      final y = headerHeight + i * rowHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridLine);
    }

    // bars
    for (var i = 0; i < visible.length; i++) {
      final node = visible[i].node;
      final r = node.row;
      if (r.start == null || r.due == null) continue;
      final x0 = r.start!.difference(rangeStart).inDays * pxPerDay;
      final x1 = (r.due!.difference(rangeStart).inDays + 1) * pxPerDay;
      final y = headerHeight + i * rowHeight + 4;
      final barRect = Rect.fromLTWH(x0, y, (x1 - x0).clamp(2.0, double.infinity),
          rowHeight - 8);

      final isSelected = r.key == selectedKey;
      final base = Paint()
        ..color = _barColor(r).withOpacity(isSelected ? 1.0 : 0.85);
      final fill = Paint()..color = _barColor(r).withOpacity(0.55);

      // background of bar
      canvas.drawRRect(
          RRect.fromRectAndRadius(barRect, const Radius.circular(3)), fill);
      // progress fill (or full if done)
      final pct = r.isDone ? 100 : r.progressPercent;
      if (pct > 0) {
        final fillRect =
            Rect.fromLTWH(x0, y, (x1 - x0) * (pct / 100.0), rowHeight - 8);
        canvas.drawRRect(
            RRect.fromRectAndRadius(fillRect, const Radius.circular(3)), base);
      }
      // border
      canvas.drawRRect(
          RRect.fromRectAndRadius(barRect, const Radius.circular(3)),
          Paint()
            ..color = isSelected ? Colors.blueAccent : Colors.black54
            ..style = PaintingStyle.stroke
            ..strokeWidth = isSelected ? 2 : 1);

      // label inside bar
      final label = '${r.key}  ${r.summary}';
      final tp = TextPainter(
        text: TextSpan(
            text: label,
            style: const TextStyle(fontSize: 11, color: Colors.black)),
        textDirection: TextDirection.ltr,
        ellipsis: '…',
        maxLines: 1,
      )..layout(maxWidth: barRect.width - 4);
      tp.paint(canvas, Offset(x0 + 4, y + 2));
    }

    // today line
    final today = DateTime.now();
    if (!today.isBefore(rangeStart) && !today.isAfter(rangeEnd)) {
      final tx =
          today.difference(rangeStart).inDays * pxPerDay + pxPerDay / 2;
      final pen = Paint()
        ..color = Colors.redAccent
        ..strokeWidth = 1.5;
      canvas.drawLine(Offset(tx, 0), Offset(tx, size.height), pen);
    }
  }

  Color _barColor(WbsRow r) {
    if (r.isDone) return Colors.green.shade400;
    switch (r.issueType) {
      case 'Epic':
        return Colors.purple.shade400;
      case 'Story':
        return Colors.blue.shade400;
      case 'Sub-task':
        return Colors.orange.shade400;
      default:
        return Colors.teal.shade400;
    }
  }

  bool _isMajorTick(int dayOffset) {
    final dt = rangeStart.add(Duration(days: dayOffset));
    switch (zoom) {
      case GanttZoom.day:
        return true;
      case GanttZoom.week:
        return dt.weekday == DateTime.monday;
      case GanttZoom.month:
        return dt.day == 1;
    }
  }

  @override
  bool shouldRepaint(covariant _GanttPainter old) {
    return old.visible != visible ||
        old.rangeStart != rangeStart ||
        old.rangeEnd != rangeEnd ||
        old.pxPerDay != pxPerDay ||
        old.zoom != zoom ||
        old.selectedKey != selectedKey;
  }
}
