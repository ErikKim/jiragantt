import 'wbs_row.dart';

/// Tree node wrapping a WbsRow with children/expansion/check state.
class WbsNode {
  final WbsRow row;
  final List<WbsNode> children;
  bool expanded;
  bool checked;

  WbsNode({
    required this.row,
    List<WbsNode>? children,
    this.expanded = true,
    bool? checked,
  })  : children = children ?? <WbsNode>[],
        checked = checked ?? row.isDone;
}

/// Full WBS tree with roots. Roots are rows whose parentKey is null or points
/// outside the current set.
class WbsTree {
  final List<WbsNode> roots;

  /// Hierarchical position code for each row, computed from the sorted tree.
  /// Roots get "1", "2", ...; their children "1-1", "1-2", ...; nested deeper
  /// "1-1-1", "1-1-2", etc. Mirrors the `wbscode` column shown by installed
  /// Jira DC instances. Recomputed every [build] so drag-reorder + sort
  /// changes propagate immediately.
  final Map<String, String> wbsCodeByKey;

  WbsTree({required this.roots, this.wbsCodeByKey = const {}});

  /// Build a tree from a flat list of rows using [WbsRow.parentKey].
  ///
  /// [sortKey] picks the sibling sort field; when null we fall back to a
  /// stable type-then-key ordering (the original default). Sorting only
  /// reorders siblings; the tree topology stays intact.
  static WbsTree build(
    List<WbsRow> rows, {
    String? sortKey,
    bool ascending = true,
  }) {
    final byKey = <String, WbsNode>{
      for (final r in rows) r.key: WbsNode(row: r),
    };
    final roots = <WbsNode>[];
    for (final node in byKey.values) {
      final parentKey = node.row.parentKey;
      if (parentKey != null && byKey.containsKey(parentKey)) {
        byKey[parentKey]!.children.add(node);
      } else {
        roots.add(node);
      }
    }
    int typeRank(String t) {
      switch (t) {
        case 'Epic':
        case '에픽':
          return 0;
        case 'Story':
        case '스토리':
          return 1;
        case 'Task':
        case '작업':
          return 2;
        case 'Sub-task':
        case '하위 작업':
          return 3;
        default:
          return 4;
      }
    }

    int Function(WbsNode, WbsNode) cmp;
    if (sortKey == null) {
      cmp = (a, b) {
        final t =
            typeRank(a.row.issueType).compareTo(typeRank(b.row.issueType));
        if (t != 0) return t;
        return a.row.key.compareTo(b.row.key);
      };
    } else {
      // Priority ranking — Jira's standard 5-level scheme. Unknown
      // values fall back to the lowest weight so they sort to the end.
      int priorityRank(String? p) {
        switch (p) {
          case 'Highest':
            return 0;
          case 'High':
            return 1;
          case 'Medium':
            return 2;
          case 'Low':
            return 3;
          case 'Lowest':
            return 4;
          default:
            return 5;
        }
      }

      Comparable<dynamic> Function(WbsRow) extract;
      switch (sortKey) {
        case 'key':
        case 'wbscode':
          // wbscode is an alias for the default manual ordering: the
          // hierarchical position (1, 1-1, 1-1-2, ...) is computed from
          // exactly this sort. We honor the user's drag-reordered
          // [localOrder] first, then natural numeric suffix so CIEL-2 <
          // CIEL-10 instead of CIEL-10 < CIEL-2.
          extract = (r) {
            final m = RegExp(r'^(.*?)-(\d+)$').firstMatch(r.key);
            final keyOrd = m == null ? 0 : int.parse(m.group(2)!);
            // localOrder is the primary axis; add a tiny key fraction.
            return r.localOrder * 1000000 + keyOrd;
          };
          break;
        case 'summary':
          extract = (r) => r.summary.toLowerCase();
          break;
        case 'issuetype':
          extract = (r) => typeRank(r.issueType);
          break;
        case 'status':
          extract = (r) => r.status.toLowerCase();
          break;
        case 'priority':
          extract = (r) => priorityRank(r.priority);
          break;
        case 'assignee':
          extract = (r) =>
              (r.assigneeDisplay ?? r.assigneeName ?? '').toLowerCase();
          break;
        case 'reporter':
          extract = (r) =>
              (r.customFields['reporter']?.toString() ?? '').toLowerCase();
          break;
        case 'start':
          extract = (r) => r.start ?? DateTime(9999);
          break;
        case 'duedate':
          extract = (r) => r.due ?? DateTime(9999);
          break;
        case 'progress':
          extract = (r) => r.progressPercent;
          break;
        case 'labels':
          extract = (r) => r.labels.join(',').toLowerCase();
          break;
        case 'updated':
          extract = (r) => r.updatedRemote;
          break;
        case 'timeoriginalestimate':
          extract = (r) => r.originalEstimateSec ?? 0;
          break;
        default:
          // unknown column → fall back to customFields lookup (best-effort
          // string sort) so freshly added custom fields sort sensibly too.
          extract = (r) {
            final v = r.customFields[sortKey];
            if (v == null) return '';
            return v.toString().toLowerCase();
          };
      }
      cmp = (a, b) {
        final av = extract(a.row);
        final bv = extract(b.row);
        final c = Comparable.compare(av, bv);
        return ascending ? c : -c;
      };
    }

    void sort(List<WbsNode> list) {
      list.sort(cmp);
      for (final n in list) {
        sort(n.children);
      }
    }

    sort(roots);

    // Stamp wbscode (1, 1-1, 1-1-2, ...) from the sorted topology so the UI
    // and exports get the same hierarchical numbering as installed Jira DC.
    final codes = <String, String>{};
    void numberPass(List<WbsNode> nodes, List<int> path) {
      for (var i = 0; i < nodes.length; i++) {
        final next = [...path, i + 1];
        codes[nodes[i].row.key] = next.join('-');
        numberPass(nodes[i].children, next);
      }
    }
    numberPass(roots, const []);

    return WbsTree(roots: roots, wbsCodeByKey: codes);
  }

  /// Flatten visible nodes (respecting [WbsNode.expanded]) with depth info.
  List<({WbsNode node, int depth})> flattenVisible() {
    final out = <({WbsNode node, int depth})>[];
    void walk(WbsNode n, int d) {
      out.add((node: n, depth: d));
      if (n.expanded) {
        for (final c in n.children) {
          walk(c, d + 1);
        }
      }
    }

    for (final r in roots) {
      walk(r, 0);
    }
    return out;
  }
}
