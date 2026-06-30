/// User-definable column type.
enum ColumnType { text, date, number, enumeration, user, labels }

ColumnType columnTypeFromString(String s) {
  switch (s) {
    case 'date':
      return ColumnType.date;
    case 'number':
      return ColumnType.number;
    case 'enum':
      return ColumnType.enumeration;
    case 'user':
      return ColumnType.user;
    case 'labels':
      return ColumnType.labels;
    case 'text':
    default:
      return ColumnType.text;
  }
}

String columnTypeToString(ColumnType t) {
  switch (t) {
    case ColumnType.date:
      return 'date';
    case ColumnType.number:
      return 'number';
    case ColumnType.enumeration:
      return 'enum';
    case ColumnType.user:
      return 'user';
    case ColumnType.labels:
      return 'labels';
    case ColumnType.text:
      return 'text';
  }
}

/// Schema for a user-visible column in the WBS table.
class ColumnSchema {
  final int id;
  String displayName;
  String jiraFieldId; // e.g. "summary", "customfield_10015"
  int order;
  double width;
  bool visible;
  ColumnType type;

  ColumnSchema({
    required this.id,
    required this.displayName,
    required this.jiraFieldId,
    required this.order,
    this.width = 140,
    this.visible = true,
    this.type = ColumnType.text,
  });

  ColumnSchema copyWith({
    String? displayName,
    String? jiraFieldId,
    int? order,
    double? width,
    bool? visible,
    ColumnType? type,
  }) {
    return ColumnSchema(
      id: id,
      displayName: displayName ?? this.displayName,
      jiraFieldId: jiraFieldId ?? this.jiraFieldId,
      order: order ?? this.order,
      width: width ?? this.width,
      visible: visible ?? this.visible,
      type: type ?? this.type,
    );
  }
}
