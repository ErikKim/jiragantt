/// Single WBS row representing a Jira issue in cache.
class WbsRow {
  final String key; // "PROJ-123"
  String projectKey;
  String summary;
  String issueType; // Epic | Story | Task | Sub-task
  String status;
  String statusCategory; // new | indeterminate | done
  String? priority;
  DateTime? start;
  DateTime? due;
  int? originalEstimateSec;
  int progressPercent; // 0..100
  String? assigneeName;
  String? assigneeDisplay;
  String? parentKey; // Sub-task.parent or Story.epicLink
  String? issueTypeIconUrl; // Jira issuetype.iconUrl (avatar URL)
  int localOrder; // sibling display order; tie-broken by key
  List<String> labels;
  DateTime updatedRemote;
  DateTime? updatedLocal;
  Map<String, dynamic> customFields;
  bool isDirty;
  bool deletedLocal;

  WbsRow({
    required this.key,
    required this.projectKey,
    required this.summary,
    required this.issueType,
    required this.status,
    required this.statusCategory,
    this.priority,
    this.start,
    this.due,
    this.originalEstimateSec,
    this.progressPercent = 0,
    this.assigneeName,
    this.assigneeDisplay,
    this.parentKey,
    this.issueTypeIconUrl,
    this.localOrder = 0,
    this.labels = const [],
    required this.updatedRemote,
    this.updatedLocal,
    this.customFields = const {},
    this.isDirty = false,
    this.deletedLocal = false,
  });

  bool get isDone => statusCategory == 'done';

  WbsRow copyWith({
    String? summary,
    String? issueType,
    String? status,
    String? statusCategory,
    String? priority,
    DateTime? start,
    DateTime? due,
    int? originalEstimateSec,
    int? progressPercent,
    String? assigneeName,
    String? assigneeDisplay,
    String? parentKey,
    String? issueTypeIconUrl,
    int? localOrder,
    List<String>? labels,
    DateTime? updatedRemote,
    DateTime? updatedLocal,
    Map<String, dynamic>? customFields,
    bool? isDirty,
    bool? deletedLocal,
  }) {
    return WbsRow(
      key: key,
      projectKey: projectKey,
      summary: summary ?? this.summary,
      issueType: issueType ?? this.issueType,
      status: status ?? this.status,
      statusCategory: statusCategory ?? this.statusCategory,
      priority: priority ?? this.priority,
      start: start ?? this.start,
      due: due ?? this.due,
      originalEstimateSec: originalEstimateSec ?? this.originalEstimateSec,
      progressPercent: progressPercent ?? this.progressPercent,
      assigneeName: assigneeName ?? this.assigneeName,
      assigneeDisplay: assigneeDisplay ?? this.assigneeDisplay,
      parentKey: parentKey ?? this.parentKey,
      issueTypeIconUrl: issueTypeIconUrl ?? this.issueTypeIconUrl,
      localOrder: localOrder ?? this.localOrder,
      labels: labels ?? this.labels,
      updatedRemote: updatedRemote ?? this.updatedRemote,
      updatedLocal: updatedLocal ?? this.updatedLocal,
      customFields: customFields ?? this.customFields,
      isDirty: isDirty ?? this.isDirty,
      deletedLocal: deletedLocal ?? this.deletedLocal,
    );
  }
}
