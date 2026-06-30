// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $IssuesTable extends Issues with TableInfo<$IssuesTable, Issue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IssuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectKeyMeta = const VerificationMeta(
    'projectKey',
  );
  @override
  late final GeneratedColumn<String> projectKey = GeneratedColumn<String>(
    'project_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _issueTypeMeta = const VerificationMeta(
    'issueType',
  );
  @override
  late final GeneratedColumn<String> issueType = GeneratedColumn<String>(
    'issue_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusCategoryMeta = const VerificationMeta(
    'statusCategory',
  );
  @override
  late final GeneratedColumn<String> statusCategory = GeneratedColumn<String>(
    'status_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalEstimateSMeta = const VerificationMeta(
    'originalEstimateS',
  );
  @override
  late final GeneratedColumn<int> originalEstimateS = GeneratedColumn<int>(
    'original_estimate_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressPercentMeta = const VerificationMeta(
    'progressPercent',
  );
  @override
  late final GeneratedColumn<int> progressPercent = GeneratedColumn<int>(
    'progress_percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _localOrderMeta = const VerificationMeta(
    'localOrder',
  );
  @override
  late final GeneratedColumn<int> localOrder = GeneratedColumn<int>(
    'local_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _assigneeNameMeta = const VerificationMeta(
    'assigneeName',
  );
  @override
  late final GeneratedColumn<String> assigneeName = GeneratedColumn<String>(
    'assignee_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assigneeDisplayMeta = const VerificationMeta(
    'assigneeDisplay',
  );
  @override
  late final GeneratedColumn<String> assigneeDisplay = GeneratedColumn<String>(
    'assignee_display',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentKeyMeta = const VerificationMeta(
    'parentKey',
  );
  @override
  late final GeneratedColumn<String> parentKey = GeneratedColumn<String>(
    'parent_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelsJsonMeta = const VerificationMeta(
    'labelsJson',
  );
  @override
  late final GeneratedColumn<String> labelsJson = GeneratedColumn<String>(
    'labels_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _updatedRemoteMeta = const VerificationMeta(
    'updatedRemote',
  );
  @override
  late final GeneratedColumn<String> updatedRemote = GeneratedColumn<String>(
    'updated_remote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedLocalMeta = const VerificationMeta(
    'updatedLocal',
  );
  @override
  late final GeneratedColumn<String> updatedLocal = GeneratedColumn<String>(
    'updated_local',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customFieldsJsonMeta = const VerificationMeta(
    'customFieldsJson',
  );
  @override
  late final GeneratedColumn<String> customFieldsJson = GeneratedColumn<String>(
    'custom_fields_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _isDirtyMeta = const VerificationMeta(
    'isDirty',
  );
  @override
  late final GeneratedColumn<int> isDirty = GeneratedColumn<int>(
    'is_dirty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedLocalMeta = const VerificationMeta(
    'deletedLocal',
  );
  @override
  late final GeneratedColumn<int> deletedLocal = GeneratedColumn<int>(
    'deleted_local',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    projectKey,
    summary,
    issueType,
    status,
    statusCategory,
    priority,
    startDate,
    dueDate,
    originalEstimateS,
    progressPercent,
    localOrder,
    assigneeName,
    assigneeDisplay,
    parentKey,
    labelsJson,
    updatedRemote,
    updatedLocal,
    customFieldsJson,
    isDirty,
    deletedLocal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'issues';
  @override
  VerificationContext validateIntegrity(
    Insertable<Issue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('project_key')) {
      context.handle(
        _projectKeyMeta,
        projectKey.isAcceptableOrUnknown(data['project_key']!, _projectKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_projectKeyMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('issue_type')) {
      context.handle(
        _issueTypeMeta,
        issueType.isAcceptableOrUnknown(data['issue_type']!, _issueTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_issueTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('status_category')) {
      context.handle(
        _statusCategoryMeta,
        statusCategory.isAcceptableOrUnknown(
          data['status_category']!,
          _statusCategoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statusCategoryMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('original_estimate_s')) {
      context.handle(
        _originalEstimateSMeta,
        originalEstimateS.isAcceptableOrUnknown(
          data['original_estimate_s']!,
          _originalEstimateSMeta,
        ),
      );
    }
    if (data.containsKey('progress_percent')) {
      context.handle(
        _progressPercentMeta,
        progressPercent.isAcceptableOrUnknown(
          data['progress_percent']!,
          _progressPercentMeta,
        ),
      );
    }
    if (data.containsKey('local_order')) {
      context.handle(
        _localOrderMeta,
        localOrder.isAcceptableOrUnknown(data['local_order']!, _localOrderMeta),
      );
    }
    if (data.containsKey('assignee_name')) {
      context.handle(
        _assigneeNameMeta,
        assigneeName.isAcceptableOrUnknown(
          data['assignee_name']!,
          _assigneeNameMeta,
        ),
      );
    }
    if (data.containsKey('assignee_display')) {
      context.handle(
        _assigneeDisplayMeta,
        assigneeDisplay.isAcceptableOrUnknown(
          data['assignee_display']!,
          _assigneeDisplayMeta,
        ),
      );
    }
    if (data.containsKey('parent_key')) {
      context.handle(
        _parentKeyMeta,
        parentKey.isAcceptableOrUnknown(data['parent_key']!, _parentKeyMeta),
      );
    }
    if (data.containsKey('labels_json')) {
      context.handle(
        _labelsJsonMeta,
        labelsJson.isAcceptableOrUnknown(data['labels_json']!, _labelsJsonMeta),
      );
    }
    if (data.containsKey('updated_remote')) {
      context.handle(
        _updatedRemoteMeta,
        updatedRemote.isAcceptableOrUnknown(
          data['updated_remote']!,
          _updatedRemoteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedRemoteMeta);
    }
    if (data.containsKey('updated_local')) {
      context.handle(
        _updatedLocalMeta,
        updatedLocal.isAcceptableOrUnknown(
          data['updated_local']!,
          _updatedLocalMeta,
        ),
      );
    }
    if (data.containsKey('custom_fields_json')) {
      context.handle(
        _customFieldsJsonMeta,
        customFieldsJson.isAcceptableOrUnknown(
          data['custom_fields_json']!,
          _customFieldsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_dirty')) {
      context.handle(
        _isDirtyMeta,
        isDirty.isAcceptableOrUnknown(data['is_dirty']!, _isDirtyMeta),
      );
    }
    if (data.containsKey('deleted_local')) {
      context.handle(
        _deletedLocalMeta,
        deletedLocal.isAcceptableOrUnknown(
          data['deleted_local']!,
          _deletedLocalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Issue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Issue(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      projectKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_key'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      issueType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issue_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      statusCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_category'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
      originalEstimateS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_estimate_s'],
      ),
      progressPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress_percent'],
      )!,
      localOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_order'],
      )!,
      assigneeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_name'],
      ),
      assigneeDisplay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_display'],
      ),
      parentKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_key'],
      ),
      labelsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}labels_json'],
      )!,
      updatedRemote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_remote'],
      )!,
      updatedLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_local'],
      ),
      customFieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_fields_json'],
      )!,
      isDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_dirty'],
      )!,
      deletedLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_local'],
      )!,
    );
  }

  @override
  $IssuesTable createAlias(String alias) {
    return $IssuesTable(attachedDatabase, alias);
  }
}

class Issue extends DataClass implements Insertable<Issue> {
  final String key;
  final String projectKey;
  final String summary;
  final String issueType;
  final String status;
  final String statusCategory;
  final String? priority;
  final String? startDate;
  final String? dueDate;
  final int? originalEstimateS;
  final int progressPercent;

  /// Sibling display order (0..n-1 within each parent_key bucket). Drag-
  /// reorder writes here; saveAll consumes orderDirtyParents to push the
  /// matching Agile rank updates. Default 0 so legacy DBs migrate cleanly
  /// (rows pulled from server still get re-stamped by fetchWbs).
  final int localOrder;
  final String? assigneeName;
  final String? assigneeDisplay;
  final String? parentKey;
  final String labelsJson;
  final String updatedRemote;
  final String? updatedLocal;
  final String customFieldsJson;
  final int isDirty;
  final int deletedLocal;
  const Issue({
    required this.key,
    required this.projectKey,
    required this.summary,
    required this.issueType,
    required this.status,
    required this.statusCategory,
    this.priority,
    this.startDate,
    this.dueDate,
    this.originalEstimateS,
    required this.progressPercent,
    required this.localOrder,
    this.assigneeName,
    this.assigneeDisplay,
    this.parentKey,
    required this.labelsJson,
    required this.updatedRemote,
    this.updatedLocal,
    required this.customFieldsJson,
    required this.isDirty,
    required this.deletedLocal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['project_key'] = Variable<String>(projectKey);
    map['summary'] = Variable<String>(summary);
    map['issue_type'] = Variable<String>(issueType);
    map['status'] = Variable<String>(status);
    map['status_category'] = Variable<String>(statusCategory);
    if (!nullToAbsent || priority != null) {
      map['priority'] = Variable<String>(priority);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || originalEstimateS != null) {
      map['original_estimate_s'] = Variable<int>(originalEstimateS);
    }
    map['progress_percent'] = Variable<int>(progressPercent);
    map['local_order'] = Variable<int>(localOrder);
    if (!nullToAbsent || assigneeName != null) {
      map['assignee_name'] = Variable<String>(assigneeName);
    }
    if (!nullToAbsent || assigneeDisplay != null) {
      map['assignee_display'] = Variable<String>(assigneeDisplay);
    }
    if (!nullToAbsent || parentKey != null) {
      map['parent_key'] = Variable<String>(parentKey);
    }
    map['labels_json'] = Variable<String>(labelsJson);
    map['updated_remote'] = Variable<String>(updatedRemote);
    if (!nullToAbsent || updatedLocal != null) {
      map['updated_local'] = Variable<String>(updatedLocal);
    }
    map['custom_fields_json'] = Variable<String>(customFieldsJson);
    map['is_dirty'] = Variable<int>(isDirty);
    map['deleted_local'] = Variable<int>(deletedLocal);
    return map;
  }

  IssuesCompanion toCompanion(bool nullToAbsent) {
    return IssuesCompanion(
      key: Value(key),
      projectKey: Value(projectKey),
      summary: Value(summary),
      issueType: Value(issueType),
      status: Value(status),
      statusCategory: Value(statusCategory),
      priority: priority == null && nullToAbsent
          ? const Value.absent()
          : Value(priority),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      originalEstimateS: originalEstimateS == null && nullToAbsent
          ? const Value.absent()
          : Value(originalEstimateS),
      progressPercent: Value(progressPercent),
      localOrder: Value(localOrder),
      assigneeName: assigneeName == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeName),
      assigneeDisplay: assigneeDisplay == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeDisplay),
      parentKey: parentKey == null && nullToAbsent
          ? const Value.absent()
          : Value(parentKey),
      labelsJson: Value(labelsJson),
      updatedRemote: Value(updatedRemote),
      updatedLocal: updatedLocal == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedLocal),
      customFieldsJson: Value(customFieldsJson),
      isDirty: Value(isDirty),
      deletedLocal: Value(deletedLocal),
    );
  }

  factory Issue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Issue(
      key: serializer.fromJson<String>(json['key']),
      projectKey: serializer.fromJson<String>(json['projectKey']),
      summary: serializer.fromJson<String>(json['summary']),
      issueType: serializer.fromJson<String>(json['issueType']),
      status: serializer.fromJson<String>(json['status']),
      statusCategory: serializer.fromJson<String>(json['statusCategory']),
      priority: serializer.fromJson<String?>(json['priority']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      originalEstimateS: serializer.fromJson<int?>(json['originalEstimateS']),
      progressPercent: serializer.fromJson<int>(json['progressPercent']),
      localOrder: serializer.fromJson<int>(json['localOrder']),
      assigneeName: serializer.fromJson<String?>(json['assigneeName']),
      assigneeDisplay: serializer.fromJson<String?>(json['assigneeDisplay']),
      parentKey: serializer.fromJson<String?>(json['parentKey']),
      labelsJson: serializer.fromJson<String>(json['labelsJson']),
      updatedRemote: serializer.fromJson<String>(json['updatedRemote']),
      updatedLocal: serializer.fromJson<String?>(json['updatedLocal']),
      customFieldsJson: serializer.fromJson<String>(json['customFieldsJson']),
      isDirty: serializer.fromJson<int>(json['isDirty']),
      deletedLocal: serializer.fromJson<int>(json['deletedLocal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'projectKey': serializer.toJson<String>(projectKey),
      'summary': serializer.toJson<String>(summary),
      'issueType': serializer.toJson<String>(issueType),
      'status': serializer.toJson<String>(status),
      'statusCategory': serializer.toJson<String>(statusCategory),
      'priority': serializer.toJson<String?>(priority),
      'startDate': serializer.toJson<String?>(startDate),
      'dueDate': serializer.toJson<String?>(dueDate),
      'originalEstimateS': serializer.toJson<int?>(originalEstimateS),
      'progressPercent': serializer.toJson<int>(progressPercent),
      'localOrder': serializer.toJson<int>(localOrder),
      'assigneeName': serializer.toJson<String?>(assigneeName),
      'assigneeDisplay': serializer.toJson<String?>(assigneeDisplay),
      'parentKey': serializer.toJson<String?>(parentKey),
      'labelsJson': serializer.toJson<String>(labelsJson),
      'updatedRemote': serializer.toJson<String>(updatedRemote),
      'updatedLocal': serializer.toJson<String?>(updatedLocal),
      'customFieldsJson': serializer.toJson<String>(customFieldsJson),
      'isDirty': serializer.toJson<int>(isDirty),
      'deletedLocal': serializer.toJson<int>(deletedLocal),
    };
  }

  Issue copyWith({
    String? key,
    String? projectKey,
    String? summary,
    String? issueType,
    String? status,
    String? statusCategory,
    Value<String?> priority = const Value.absent(),
    Value<String?> startDate = const Value.absent(),
    Value<String?> dueDate = const Value.absent(),
    Value<int?> originalEstimateS = const Value.absent(),
    int? progressPercent,
    int? localOrder,
    Value<String?> assigneeName = const Value.absent(),
    Value<String?> assigneeDisplay = const Value.absent(),
    Value<String?> parentKey = const Value.absent(),
    String? labelsJson,
    String? updatedRemote,
    Value<String?> updatedLocal = const Value.absent(),
    String? customFieldsJson,
    int? isDirty,
    int? deletedLocal,
  }) => Issue(
    key: key ?? this.key,
    projectKey: projectKey ?? this.projectKey,
    summary: summary ?? this.summary,
    issueType: issueType ?? this.issueType,
    status: status ?? this.status,
    statusCategory: statusCategory ?? this.statusCategory,
    priority: priority.present ? priority.value : this.priority,
    startDate: startDate.present ? startDate.value : this.startDate,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    originalEstimateS: originalEstimateS.present
        ? originalEstimateS.value
        : this.originalEstimateS,
    progressPercent: progressPercent ?? this.progressPercent,
    localOrder: localOrder ?? this.localOrder,
    assigneeName: assigneeName.present ? assigneeName.value : this.assigneeName,
    assigneeDisplay: assigneeDisplay.present
        ? assigneeDisplay.value
        : this.assigneeDisplay,
    parentKey: parentKey.present ? parentKey.value : this.parentKey,
    labelsJson: labelsJson ?? this.labelsJson,
    updatedRemote: updatedRemote ?? this.updatedRemote,
    updatedLocal: updatedLocal.present ? updatedLocal.value : this.updatedLocal,
    customFieldsJson: customFieldsJson ?? this.customFieldsJson,
    isDirty: isDirty ?? this.isDirty,
    deletedLocal: deletedLocal ?? this.deletedLocal,
  );
  Issue copyWithCompanion(IssuesCompanion data) {
    return Issue(
      key: data.key.present ? data.key.value : this.key,
      projectKey: data.projectKey.present
          ? data.projectKey.value
          : this.projectKey,
      summary: data.summary.present ? data.summary.value : this.summary,
      issueType: data.issueType.present ? data.issueType.value : this.issueType,
      status: data.status.present ? data.status.value : this.status,
      statusCategory: data.statusCategory.present
          ? data.statusCategory.value
          : this.statusCategory,
      priority: data.priority.present ? data.priority.value : this.priority,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      originalEstimateS: data.originalEstimateS.present
          ? data.originalEstimateS.value
          : this.originalEstimateS,
      progressPercent: data.progressPercent.present
          ? data.progressPercent.value
          : this.progressPercent,
      localOrder: data.localOrder.present
          ? data.localOrder.value
          : this.localOrder,
      assigneeName: data.assigneeName.present
          ? data.assigneeName.value
          : this.assigneeName,
      assigneeDisplay: data.assigneeDisplay.present
          ? data.assigneeDisplay.value
          : this.assigneeDisplay,
      parentKey: data.parentKey.present ? data.parentKey.value : this.parentKey,
      labelsJson: data.labelsJson.present
          ? data.labelsJson.value
          : this.labelsJson,
      updatedRemote: data.updatedRemote.present
          ? data.updatedRemote.value
          : this.updatedRemote,
      updatedLocal: data.updatedLocal.present
          ? data.updatedLocal.value
          : this.updatedLocal,
      customFieldsJson: data.customFieldsJson.present
          ? data.customFieldsJson.value
          : this.customFieldsJson,
      isDirty: data.isDirty.present ? data.isDirty.value : this.isDirty,
      deletedLocal: data.deletedLocal.present
          ? data.deletedLocal.value
          : this.deletedLocal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Issue(')
          ..write('key: $key, ')
          ..write('projectKey: $projectKey, ')
          ..write('summary: $summary, ')
          ..write('issueType: $issueType, ')
          ..write('status: $status, ')
          ..write('statusCategory: $statusCategory, ')
          ..write('priority: $priority, ')
          ..write('startDate: $startDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('originalEstimateS: $originalEstimateS, ')
          ..write('progressPercent: $progressPercent, ')
          ..write('localOrder: $localOrder, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('assigneeDisplay: $assigneeDisplay, ')
          ..write('parentKey: $parentKey, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('updatedRemote: $updatedRemote, ')
          ..write('updatedLocal: $updatedLocal, ')
          ..write('customFieldsJson: $customFieldsJson, ')
          ..write('isDirty: $isDirty, ')
          ..write('deletedLocal: $deletedLocal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    key,
    projectKey,
    summary,
    issueType,
    status,
    statusCategory,
    priority,
    startDate,
    dueDate,
    originalEstimateS,
    progressPercent,
    localOrder,
    assigneeName,
    assigneeDisplay,
    parentKey,
    labelsJson,
    updatedRemote,
    updatedLocal,
    customFieldsJson,
    isDirty,
    deletedLocal,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Issue &&
          other.key == this.key &&
          other.projectKey == this.projectKey &&
          other.summary == this.summary &&
          other.issueType == this.issueType &&
          other.status == this.status &&
          other.statusCategory == this.statusCategory &&
          other.priority == this.priority &&
          other.startDate == this.startDate &&
          other.dueDate == this.dueDate &&
          other.originalEstimateS == this.originalEstimateS &&
          other.progressPercent == this.progressPercent &&
          other.localOrder == this.localOrder &&
          other.assigneeName == this.assigneeName &&
          other.assigneeDisplay == this.assigneeDisplay &&
          other.parentKey == this.parentKey &&
          other.labelsJson == this.labelsJson &&
          other.updatedRemote == this.updatedRemote &&
          other.updatedLocal == this.updatedLocal &&
          other.customFieldsJson == this.customFieldsJson &&
          other.isDirty == this.isDirty &&
          other.deletedLocal == this.deletedLocal);
}

class IssuesCompanion extends UpdateCompanion<Issue> {
  final Value<String> key;
  final Value<String> projectKey;
  final Value<String> summary;
  final Value<String> issueType;
  final Value<String> status;
  final Value<String> statusCategory;
  final Value<String?> priority;
  final Value<String?> startDate;
  final Value<String?> dueDate;
  final Value<int?> originalEstimateS;
  final Value<int> progressPercent;
  final Value<int> localOrder;
  final Value<String?> assigneeName;
  final Value<String?> assigneeDisplay;
  final Value<String?> parentKey;
  final Value<String> labelsJson;
  final Value<String> updatedRemote;
  final Value<String?> updatedLocal;
  final Value<String> customFieldsJson;
  final Value<int> isDirty;
  final Value<int> deletedLocal;
  final Value<int> rowid;
  const IssuesCompanion({
    this.key = const Value.absent(),
    this.projectKey = const Value.absent(),
    this.summary = const Value.absent(),
    this.issueType = const Value.absent(),
    this.status = const Value.absent(),
    this.statusCategory = const Value.absent(),
    this.priority = const Value.absent(),
    this.startDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.originalEstimateS = const Value.absent(),
    this.progressPercent = const Value.absent(),
    this.localOrder = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.assigneeDisplay = const Value.absent(),
    this.parentKey = const Value.absent(),
    this.labelsJson = const Value.absent(),
    this.updatedRemote = const Value.absent(),
    this.updatedLocal = const Value.absent(),
    this.customFieldsJson = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.deletedLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IssuesCompanion.insert({
    required String key,
    required String projectKey,
    required String summary,
    required String issueType,
    required String status,
    required String statusCategory,
    this.priority = const Value.absent(),
    this.startDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.originalEstimateS = const Value.absent(),
    this.progressPercent = const Value.absent(),
    this.localOrder = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.assigneeDisplay = const Value.absent(),
    this.parentKey = const Value.absent(),
    this.labelsJson = const Value.absent(),
    required String updatedRemote,
    this.updatedLocal = const Value.absent(),
    this.customFieldsJson = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.deletedLocal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       projectKey = Value(projectKey),
       summary = Value(summary),
       issueType = Value(issueType),
       status = Value(status),
       statusCategory = Value(statusCategory),
       updatedRemote = Value(updatedRemote);
  static Insertable<Issue> custom({
    Expression<String>? key,
    Expression<String>? projectKey,
    Expression<String>? summary,
    Expression<String>? issueType,
    Expression<String>? status,
    Expression<String>? statusCategory,
    Expression<String>? priority,
    Expression<String>? startDate,
    Expression<String>? dueDate,
    Expression<int>? originalEstimateS,
    Expression<int>? progressPercent,
    Expression<int>? localOrder,
    Expression<String>? assigneeName,
    Expression<String>? assigneeDisplay,
    Expression<String>? parentKey,
    Expression<String>? labelsJson,
    Expression<String>? updatedRemote,
    Expression<String>? updatedLocal,
    Expression<String>? customFieldsJson,
    Expression<int>? isDirty,
    Expression<int>? deletedLocal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (projectKey != null) 'project_key': projectKey,
      if (summary != null) 'summary': summary,
      if (issueType != null) 'issue_type': issueType,
      if (status != null) 'status': status,
      if (statusCategory != null) 'status_category': statusCategory,
      if (priority != null) 'priority': priority,
      if (startDate != null) 'start_date': startDate,
      if (dueDate != null) 'due_date': dueDate,
      if (originalEstimateS != null) 'original_estimate_s': originalEstimateS,
      if (progressPercent != null) 'progress_percent': progressPercent,
      if (localOrder != null) 'local_order': localOrder,
      if (assigneeName != null) 'assignee_name': assigneeName,
      if (assigneeDisplay != null) 'assignee_display': assigneeDisplay,
      if (parentKey != null) 'parent_key': parentKey,
      if (labelsJson != null) 'labels_json': labelsJson,
      if (updatedRemote != null) 'updated_remote': updatedRemote,
      if (updatedLocal != null) 'updated_local': updatedLocal,
      if (customFieldsJson != null) 'custom_fields_json': customFieldsJson,
      if (isDirty != null) 'is_dirty': isDirty,
      if (deletedLocal != null) 'deleted_local': deletedLocal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IssuesCompanion copyWith({
    Value<String>? key,
    Value<String>? projectKey,
    Value<String>? summary,
    Value<String>? issueType,
    Value<String>? status,
    Value<String>? statusCategory,
    Value<String?>? priority,
    Value<String?>? startDate,
    Value<String?>? dueDate,
    Value<int?>? originalEstimateS,
    Value<int>? progressPercent,
    Value<int>? localOrder,
    Value<String?>? assigneeName,
    Value<String?>? assigneeDisplay,
    Value<String?>? parentKey,
    Value<String>? labelsJson,
    Value<String>? updatedRemote,
    Value<String?>? updatedLocal,
    Value<String>? customFieldsJson,
    Value<int>? isDirty,
    Value<int>? deletedLocal,
    Value<int>? rowid,
  }) {
    return IssuesCompanion(
      key: key ?? this.key,
      projectKey: projectKey ?? this.projectKey,
      summary: summary ?? this.summary,
      issueType: issueType ?? this.issueType,
      status: status ?? this.status,
      statusCategory: statusCategory ?? this.statusCategory,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      originalEstimateS: originalEstimateS ?? this.originalEstimateS,
      progressPercent: progressPercent ?? this.progressPercent,
      localOrder: localOrder ?? this.localOrder,
      assigneeName: assigneeName ?? this.assigneeName,
      assigneeDisplay: assigneeDisplay ?? this.assigneeDisplay,
      parentKey: parentKey ?? this.parentKey,
      labelsJson: labelsJson ?? this.labelsJson,
      updatedRemote: updatedRemote ?? this.updatedRemote,
      updatedLocal: updatedLocal ?? this.updatedLocal,
      customFieldsJson: customFieldsJson ?? this.customFieldsJson,
      isDirty: isDirty ?? this.isDirty,
      deletedLocal: deletedLocal ?? this.deletedLocal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (projectKey.present) {
      map['project_key'] = Variable<String>(projectKey.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (issueType.present) {
      map['issue_type'] = Variable<String>(issueType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (statusCategory.present) {
      map['status_category'] = Variable<String>(statusCategory.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (originalEstimateS.present) {
      map['original_estimate_s'] = Variable<int>(originalEstimateS.value);
    }
    if (progressPercent.present) {
      map['progress_percent'] = Variable<int>(progressPercent.value);
    }
    if (localOrder.present) {
      map['local_order'] = Variable<int>(localOrder.value);
    }
    if (assigneeName.present) {
      map['assignee_name'] = Variable<String>(assigneeName.value);
    }
    if (assigneeDisplay.present) {
      map['assignee_display'] = Variable<String>(assigneeDisplay.value);
    }
    if (parentKey.present) {
      map['parent_key'] = Variable<String>(parentKey.value);
    }
    if (labelsJson.present) {
      map['labels_json'] = Variable<String>(labelsJson.value);
    }
    if (updatedRemote.present) {
      map['updated_remote'] = Variable<String>(updatedRemote.value);
    }
    if (updatedLocal.present) {
      map['updated_local'] = Variable<String>(updatedLocal.value);
    }
    if (customFieldsJson.present) {
      map['custom_fields_json'] = Variable<String>(customFieldsJson.value);
    }
    if (isDirty.present) {
      map['is_dirty'] = Variable<int>(isDirty.value);
    }
    if (deletedLocal.present) {
      map['deleted_local'] = Variable<int>(deletedLocal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IssuesCompanion(')
          ..write('key: $key, ')
          ..write('projectKey: $projectKey, ')
          ..write('summary: $summary, ')
          ..write('issueType: $issueType, ')
          ..write('status: $status, ')
          ..write('statusCategory: $statusCategory, ')
          ..write('priority: $priority, ')
          ..write('startDate: $startDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('originalEstimateS: $originalEstimateS, ')
          ..write('progressPercent: $progressPercent, ')
          ..write('localOrder: $localOrder, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('assigneeDisplay: $assigneeDisplay, ')
          ..write('parentKey: $parentKey, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('updatedRemote: $updatedRemote, ')
          ..write('updatedLocal: $updatedLocal, ')
          ..write('customFieldsJson: $customFieldsJson, ')
          ..write('isDirty: $isDirty, ')
          ..write('deletedLocal: $deletedLocal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ColumnsSchemaTable extends ColumnsSchema
    with TableInfo<$ColumnsSchemaTable, ColumnsSchemaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColumnsSchemaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jiraFieldIdMeta = const VerificationMeta(
    'jiraFieldId',
  );
  @override
  late final GeneratedColumn<String> jiraFieldId = GeneratedColumn<String>(
    'jira_field_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _columnTypeMeta = const VerificationMeta(
    'columnType',
  );
  @override
  late final GeneratedColumn<String> columnType = GeneratedColumn<String>(
    'column_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<double> width = GeneratedColumn<double>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(120.0),
  );
  static const VerificationMeta _visibleMeta = const VerificationMeta(
    'visible',
  );
  @override
  late final GeneratedColumn<int> visible = GeneratedColumn<int>(
    'visible',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    jiraFieldId,
    columnType,
    orderIndex,
    width,
    visible,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'columns_schema';
  @override
  VerificationContext validateIntegrity(
    Insertable<ColumnsSchemaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('jira_field_id')) {
      context.handle(
        _jiraFieldIdMeta,
        jiraFieldId.isAcceptableOrUnknown(
          data['jira_field_id']!,
          _jiraFieldIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jiraFieldIdMeta);
    }
    if (data.containsKey('column_type')) {
      context.handle(
        _columnTypeMeta,
        columnType.isAcceptableOrUnknown(data['column_type']!, _columnTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_columnTypeMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('visible')) {
      context.handle(
        _visibleMeta,
        visible.isAcceptableOrUnknown(data['visible']!, _visibleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ColumnsSchemaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ColumnsSchemaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      jiraFieldId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jira_field_id'],
      )!,
      columnType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}column_type'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}width'],
      )!,
      visible: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}visible'],
      )!,
    );
  }

  @override
  $ColumnsSchemaTable createAlias(String alias) {
    return $ColumnsSchemaTable(attachedDatabase, alias);
  }
}

class ColumnsSchemaData extends DataClass
    implements Insertable<ColumnsSchemaData> {
  final int id;
  final String displayName;
  final String jiraFieldId;
  final String columnType;
  final int orderIndex;
  final double width;
  final int visible;
  const ColumnsSchemaData({
    required this.id,
    required this.displayName,
    required this.jiraFieldId,
    required this.columnType,
    required this.orderIndex,
    required this.width,
    required this.visible,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['display_name'] = Variable<String>(displayName);
    map['jira_field_id'] = Variable<String>(jiraFieldId);
    map['column_type'] = Variable<String>(columnType);
    map['order_index'] = Variable<int>(orderIndex);
    map['width'] = Variable<double>(width);
    map['visible'] = Variable<int>(visible);
    return map;
  }

  ColumnsSchemaCompanion toCompanion(bool nullToAbsent) {
    return ColumnsSchemaCompanion(
      id: Value(id),
      displayName: Value(displayName),
      jiraFieldId: Value(jiraFieldId),
      columnType: Value(columnType),
      orderIndex: Value(orderIndex),
      width: Value(width),
      visible: Value(visible),
    );
  }

  factory ColumnsSchemaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ColumnsSchemaData(
      id: serializer.fromJson<int>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      jiraFieldId: serializer.fromJson<String>(json['jiraFieldId']),
      columnType: serializer.fromJson<String>(json['columnType']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      width: serializer.fromJson<double>(json['width']),
      visible: serializer.fromJson<int>(json['visible']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayName': serializer.toJson<String>(displayName),
      'jiraFieldId': serializer.toJson<String>(jiraFieldId),
      'columnType': serializer.toJson<String>(columnType),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'width': serializer.toJson<double>(width),
      'visible': serializer.toJson<int>(visible),
    };
  }

  ColumnsSchemaData copyWith({
    int? id,
    String? displayName,
    String? jiraFieldId,
    String? columnType,
    int? orderIndex,
    double? width,
    int? visible,
  }) => ColumnsSchemaData(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    jiraFieldId: jiraFieldId ?? this.jiraFieldId,
    columnType: columnType ?? this.columnType,
    orderIndex: orderIndex ?? this.orderIndex,
    width: width ?? this.width,
    visible: visible ?? this.visible,
  );
  ColumnsSchemaData copyWithCompanion(ColumnsSchemaCompanion data) {
    return ColumnsSchemaData(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      jiraFieldId: data.jiraFieldId.present
          ? data.jiraFieldId.value
          : this.jiraFieldId,
      columnType: data.columnType.present
          ? data.columnType.value
          : this.columnType,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      width: data.width.present ? data.width.value : this.width,
      visible: data.visible.present ? data.visible.value : this.visible,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ColumnsSchemaData(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('jiraFieldId: $jiraFieldId, ')
          ..write('columnType: $columnType, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('width: $width, ')
          ..write('visible: $visible')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    jiraFieldId,
    columnType,
    orderIndex,
    width,
    visible,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ColumnsSchemaData &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.jiraFieldId == this.jiraFieldId &&
          other.columnType == this.columnType &&
          other.orderIndex == this.orderIndex &&
          other.width == this.width &&
          other.visible == this.visible);
}

class ColumnsSchemaCompanion extends UpdateCompanion<ColumnsSchemaData> {
  final Value<int> id;
  final Value<String> displayName;
  final Value<String> jiraFieldId;
  final Value<String> columnType;
  final Value<int> orderIndex;
  final Value<double> width;
  final Value<int> visible;
  const ColumnsSchemaCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.jiraFieldId = const Value.absent(),
    this.columnType = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.width = const Value.absent(),
    this.visible = const Value.absent(),
  });
  ColumnsSchemaCompanion.insert({
    this.id = const Value.absent(),
    required String displayName,
    required String jiraFieldId,
    required String columnType,
    required int orderIndex,
    this.width = const Value.absent(),
    this.visible = const Value.absent(),
  }) : displayName = Value(displayName),
       jiraFieldId = Value(jiraFieldId),
       columnType = Value(columnType),
       orderIndex = Value(orderIndex);
  static Insertable<ColumnsSchemaData> custom({
    Expression<int>? id,
    Expression<String>? displayName,
    Expression<String>? jiraFieldId,
    Expression<String>? columnType,
    Expression<int>? orderIndex,
    Expression<double>? width,
    Expression<int>? visible,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (jiraFieldId != null) 'jira_field_id': jiraFieldId,
      if (columnType != null) 'column_type': columnType,
      if (orderIndex != null) 'order_index': orderIndex,
      if (width != null) 'width': width,
      if (visible != null) 'visible': visible,
    });
  }

  ColumnsSchemaCompanion copyWith({
    Value<int>? id,
    Value<String>? displayName,
    Value<String>? jiraFieldId,
    Value<String>? columnType,
    Value<int>? orderIndex,
    Value<double>? width,
    Value<int>? visible,
  }) {
    return ColumnsSchemaCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      jiraFieldId: jiraFieldId ?? this.jiraFieldId,
      columnType: columnType ?? this.columnType,
      orderIndex: orderIndex ?? this.orderIndex,
      width: width ?? this.width,
      visible: visible ?? this.visible,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (jiraFieldId.present) {
      map['jira_field_id'] = Variable<String>(jiraFieldId.value);
    }
    if (columnType.present) {
      map['column_type'] = Variable<String>(columnType.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (width.present) {
      map['width'] = Variable<double>(width.value);
    }
    if (visible.present) {
      map['visible'] = Variable<int>(visible.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColumnsSchemaCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('jiraFieldId: $jiraFieldId, ')
          ..write('columnType: $columnType, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('width: $width, ')
          ..write('visible: $visible')
          ..write(')'))
        .toString();
  }
}

class $SyncLogTable extends SyncLog with TableInfo<$SyncLogTable, SyncLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tsMeta = const VerificationMeta('ts');
  @override
  late final GeneratedColumn<String> ts = GeneratedColumn<String>(
    'ts',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ts,
    direction,
    target,
    status,
    detail,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ts')) {
      context.handle(_tsMeta, ts.isAcceptableOrUnknown(data['ts']!, _tsMeta));
    } else if (isInserting) {
      context.missing(_tsMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ts'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
    );
  }

  @override
  $SyncLogTable createAlias(String alias) {
    return $SyncLogTable(attachedDatabase, alias);
  }
}

class SyncLogData extends DataClass implements Insertable<SyncLogData> {
  final int id;
  final String ts;
  final String direction;
  final String target;
  final String status;
  final String? detail;
  const SyncLogData({
    required this.id,
    required this.ts,
    required this.direction,
    required this.target,
    required this.status,
    this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ts'] = Variable<String>(ts);
    map['direction'] = Variable<String>(direction);
    map['target'] = Variable<String>(target);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    return map;
  }

  SyncLogCompanion toCompanion(bool nullToAbsent) {
    return SyncLogCompanion(
      id: Value(id),
      ts: Value(ts),
      direction: Value(direction),
      target: Value(target),
      status: Value(status),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
    );
  }

  factory SyncLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLogData(
      id: serializer.fromJson<int>(json['id']),
      ts: serializer.fromJson<String>(json['ts']),
      direction: serializer.fromJson<String>(json['direction']),
      target: serializer.fromJson<String>(json['target']),
      status: serializer.fromJson<String>(json['status']),
      detail: serializer.fromJson<String?>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ts': serializer.toJson<String>(ts),
      'direction': serializer.toJson<String>(direction),
      'target': serializer.toJson<String>(target),
      'status': serializer.toJson<String>(status),
      'detail': serializer.toJson<String?>(detail),
    };
  }

  SyncLogData copyWith({
    int? id,
    String? ts,
    String? direction,
    String? target,
    String? status,
    Value<String?> detail = const Value.absent(),
  }) => SyncLogData(
    id: id ?? this.id,
    ts: ts ?? this.ts,
    direction: direction ?? this.direction,
    target: target ?? this.target,
    status: status ?? this.status,
    detail: detail.present ? detail.value : this.detail,
  );
  SyncLogData copyWithCompanion(SyncLogCompanion data) {
    return SyncLogData(
      id: data.id.present ? data.id.value : this.id,
      ts: data.ts.present ? data.ts.value : this.ts,
      direction: data.direction.present ? data.direction.value : this.direction,
      target: data.target.present ? data.target.value : this.target,
      status: data.status.present ? data.status.value : this.status,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogData(')
          ..write('id: $id, ')
          ..write('ts: $ts, ')
          ..write('direction: $direction, ')
          ..write('target: $target, ')
          ..write('status: $status, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ts, direction, target, status, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLogData &&
          other.id == this.id &&
          other.ts == this.ts &&
          other.direction == this.direction &&
          other.target == this.target &&
          other.status == this.status &&
          other.detail == this.detail);
}

class SyncLogCompanion extends UpdateCompanion<SyncLogData> {
  final Value<int> id;
  final Value<String> ts;
  final Value<String> direction;
  final Value<String> target;
  final Value<String> status;
  final Value<String?> detail;
  const SyncLogCompanion({
    this.id = const Value.absent(),
    this.ts = const Value.absent(),
    this.direction = const Value.absent(),
    this.target = const Value.absent(),
    this.status = const Value.absent(),
    this.detail = const Value.absent(),
  });
  SyncLogCompanion.insert({
    this.id = const Value.absent(),
    required String ts,
    required String direction,
    required String target,
    required String status,
    this.detail = const Value.absent(),
  }) : ts = Value(ts),
       direction = Value(direction),
       target = Value(target),
       status = Value(status);
  static Insertable<SyncLogData> custom({
    Expression<int>? id,
    Expression<String>? ts,
    Expression<String>? direction,
    Expression<String>? target,
    Expression<String>? status,
    Expression<String>? detail,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ts != null) 'ts': ts,
      if (direction != null) 'direction': direction,
      if (target != null) 'target': target,
      if (status != null) 'status': status,
      if (detail != null) 'detail': detail,
    });
  }

  SyncLogCompanion copyWith({
    Value<int>? id,
    Value<String>? ts,
    Value<String>? direction,
    Value<String>? target,
    Value<String>? status,
    Value<String?>? detail,
  }) {
    return SyncLogCompanion(
      id: id ?? this.id,
      ts: ts ?? this.ts,
      direction: direction ?? this.direction,
      target: target ?? this.target,
      status: status ?? this.status,
      detail: detail ?? this.detail,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ts.present) {
      map['ts'] = Variable<String>(ts.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogCompanion(')
          ..write('id: $id, ')
          ..write('ts: $ts, ')
          ..write('direction: $direction, ')
          ..write('target: $target, ')
          ..write('status: $status, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }
}

class $IssueBaseSnapshotTable extends IssueBaseSnapshot
    with TableInfo<$IssueBaseSnapshotTable, IssueBaseSnapshotData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IssueBaseSnapshotTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotJsonMeta = const VerificationMeta(
    'snapshotJson',
  );
  @override
  late final GeneratedColumn<String> snapshotJson = GeneratedColumn<String>(
    'snapshot_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pulledAtMeta = const VerificationMeta(
    'pulledAt',
  );
  @override
  late final GeneratedColumn<String> pulledAt = GeneratedColumn<String>(
    'pulled_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, snapshotJson, pulledAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'issue_base_snapshot';
  @override
  VerificationContext validateIntegrity(
    Insertable<IssueBaseSnapshotData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('snapshot_json')) {
      context.handle(
        _snapshotJsonMeta,
        snapshotJson.isAcceptableOrUnknown(
          data['snapshot_json']!,
          _snapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotJsonMeta);
    }
    if (data.containsKey('pulled_at')) {
      context.handle(
        _pulledAtMeta,
        pulledAt.isAcceptableOrUnknown(data['pulled_at']!, _pulledAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pulledAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  IssueBaseSnapshotData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IssueBaseSnapshotData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      snapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_json'],
      )!,
      pulledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pulled_at'],
      )!,
    );
  }

  @override
  $IssueBaseSnapshotTable createAlias(String alias) {
    return $IssueBaseSnapshotTable(attachedDatabase, alias);
  }
}

class IssueBaseSnapshotData extends DataClass
    implements Insertable<IssueBaseSnapshotData> {
  final String key;
  final String snapshotJson;
  final String pulledAt;
  const IssueBaseSnapshotData({
    required this.key,
    required this.snapshotJson,
    required this.pulledAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['snapshot_json'] = Variable<String>(snapshotJson);
    map['pulled_at'] = Variable<String>(pulledAt);
    return map;
  }

  IssueBaseSnapshotCompanion toCompanion(bool nullToAbsent) {
    return IssueBaseSnapshotCompanion(
      key: Value(key),
      snapshotJson: Value(snapshotJson),
      pulledAt: Value(pulledAt),
    );
  }

  factory IssueBaseSnapshotData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IssueBaseSnapshotData(
      key: serializer.fromJson<String>(json['key']),
      snapshotJson: serializer.fromJson<String>(json['snapshotJson']),
      pulledAt: serializer.fromJson<String>(json['pulledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'snapshotJson': serializer.toJson<String>(snapshotJson),
      'pulledAt': serializer.toJson<String>(pulledAt),
    };
  }

  IssueBaseSnapshotData copyWith({
    String? key,
    String? snapshotJson,
    String? pulledAt,
  }) => IssueBaseSnapshotData(
    key: key ?? this.key,
    snapshotJson: snapshotJson ?? this.snapshotJson,
    pulledAt: pulledAt ?? this.pulledAt,
  );
  IssueBaseSnapshotData copyWithCompanion(IssueBaseSnapshotCompanion data) {
    return IssueBaseSnapshotData(
      key: data.key.present ? data.key.value : this.key,
      snapshotJson: data.snapshotJson.present
          ? data.snapshotJson.value
          : this.snapshotJson,
      pulledAt: data.pulledAt.present ? data.pulledAt.value : this.pulledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IssueBaseSnapshotData(')
          ..write('key: $key, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('pulledAt: $pulledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, snapshotJson, pulledAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IssueBaseSnapshotData &&
          other.key == this.key &&
          other.snapshotJson == this.snapshotJson &&
          other.pulledAt == this.pulledAt);
}

class IssueBaseSnapshotCompanion
    extends UpdateCompanion<IssueBaseSnapshotData> {
  final Value<String> key;
  final Value<String> snapshotJson;
  final Value<String> pulledAt;
  final Value<int> rowid;
  const IssueBaseSnapshotCompanion({
    this.key = const Value.absent(),
    this.snapshotJson = const Value.absent(),
    this.pulledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IssueBaseSnapshotCompanion.insert({
    required String key,
    required String snapshotJson,
    required String pulledAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       snapshotJson = Value(snapshotJson),
       pulledAt = Value(pulledAt);
  static Insertable<IssueBaseSnapshotData> custom({
    Expression<String>? key,
    Expression<String>? snapshotJson,
    Expression<String>? pulledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (snapshotJson != null) 'snapshot_json': snapshotJson,
      if (pulledAt != null) 'pulled_at': pulledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IssueBaseSnapshotCompanion copyWith({
    Value<String>? key,
    Value<String>? snapshotJson,
    Value<String>? pulledAt,
    Value<int>? rowid,
  }) {
    return IssueBaseSnapshotCompanion(
      key: key ?? this.key,
      snapshotJson: snapshotJson ?? this.snapshotJson,
      pulledAt: pulledAt ?? this.pulledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (snapshotJson.present) {
      map['snapshot_json'] = Variable<String>(snapshotJson.value);
    }
    if (pulledAt.present) {
      map['pulled_at'] = Variable<String>(pulledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IssueBaseSnapshotCompanion(')
          ..write('key: $key, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('pulledAt: $pulledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IssueLinksTable extends IssueLinks
    with TableInfo<$IssueLinksTable, IssueLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IssueLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _srcKeyMeta = const VerificationMeta('srcKey');
  @override
  late final GeneratedColumn<String> srcKey = GeneratedColumn<String>(
    'src_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dstKeyMeta = const VerificationMeta('dstKey');
  @override
  late final GeneratedColumn<String> dstKey = GeneratedColumn<String>(
    'dst_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkTypeMeta = const VerificationMeta(
    'linkType',
  );
  @override
  late final GeneratedColumn<String> linkType = GeneratedColumn<String>(
    'link_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, srcKey, dstKey, linkType];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'issue_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<IssueLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('src_key')) {
      context.handle(
        _srcKeyMeta,
        srcKey.isAcceptableOrUnknown(data['src_key']!, _srcKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_srcKeyMeta);
    }
    if (data.containsKey('dst_key')) {
      context.handle(
        _dstKeyMeta,
        dstKey.isAcceptableOrUnknown(data['dst_key']!, _dstKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dstKeyMeta);
    }
    if (data.containsKey('link_type')) {
      context.handle(
        _linkTypeMeta,
        linkType.isAcceptableOrUnknown(data['link_type']!, _linkTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_linkTypeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IssueLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IssueLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      srcKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}src_key'],
      )!,
      dstKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dst_key'],
      )!,
      linkType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link_type'],
      )!,
    );
  }

  @override
  $IssueLinksTable createAlias(String alias) {
    return $IssueLinksTable(attachedDatabase, alias);
  }
}

class IssueLink extends DataClass implements Insertable<IssueLink> {
  final int id;
  final String srcKey;
  final String dstKey;
  final String linkType;
  const IssueLink({
    required this.id,
    required this.srcKey,
    required this.dstKey,
    required this.linkType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['src_key'] = Variable<String>(srcKey);
    map['dst_key'] = Variable<String>(dstKey);
    map['link_type'] = Variable<String>(linkType);
    return map;
  }

  IssueLinksCompanion toCompanion(bool nullToAbsent) {
    return IssueLinksCompanion(
      id: Value(id),
      srcKey: Value(srcKey),
      dstKey: Value(dstKey),
      linkType: Value(linkType),
    );
  }

  factory IssueLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IssueLink(
      id: serializer.fromJson<int>(json['id']),
      srcKey: serializer.fromJson<String>(json['srcKey']),
      dstKey: serializer.fromJson<String>(json['dstKey']),
      linkType: serializer.fromJson<String>(json['linkType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'srcKey': serializer.toJson<String>(srcKey),
      'dstKey': serializer.toJson<String>(dstKey),
      'linkType': serializer.toJson<String>(linkType),
    };
  }

  IssueLink copyWith({
    int? id,
    String? srcKey,
    String? dstKey,
    String? linkType,
  }) => IssueLink(
    id: id ?? this.id,
    srcKey: srcKey ?? this.srcKey,
    dstKey: dstKey ?? this.dstKey,
    linkType: linkType ?? this.linkType,
  );
  IssueLink copyWithCompanion(IssueLinksCompanion data) {
    return IssueLink(
      id: data.id.present ? data.id.value : this.id,
      srcKey: data.srcKey.present ? data.srcKey.value : this.srcKey,
      dstKey: data.dstKey.present ? data.dstKey.value : this.dstKey,
      linkType: data.linkType.present ? data.linkType.value : this.linkType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IssueLink(')
          ..write('id: $id, ')
          ..write('srcKey: $srcKey, ')
          ..write('dstKey: $dstKey, ')
          ..write('linkType: $linkType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, srcKey, dstKey, linkType);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IssueLink &&
          other.id == this.id &&
          other.srcKey == this.srcKey &&
          other.dstKey == this.dstKey &&
          other.linkType == this.linkType);
}

class IssueLinksCompanion extends UpdateCompanion<IssueLink> {
  final Value<int> id;
  final Value<String> srcKey;
  final Value<String> dstKey;
  final Value<String> linkType;
  const IssueLinksCompanion({
    this.id = const Value.absent(),
    this.srcKey = const Value.absent(),
    this.dstKey = const Value.absent(),
    this.linkType = const Value.absent(),
  });
  IssueLinksCompanion.insert({
    this.id = const Value.absent(),
    required String srcKey,
    required String dstKey,
    required String linkType,
  }) : srcKey = Value(srcKey),
       dstKey = Value(dstKey),
       linkType = Value(linkType);
  static Insertable<IssueLink> custom({
    Expression<int>? id,
    Expression<String>? srcKey,
    Expression<String>? dstKey,
    Expression<String>? linkType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (srcKey != null) 'src_key': srcKey,
      if (dstKey != null) 'dst_key': dstKey,
      if (linkType != null) 'link_type': linkType,
    });
  }

  IssueLinksCompanion copyWith({
    Value<int>? id,
    Value<String>? srcKey,
    Value<String>? dstKey,
    Value<String>? linkType,
  }) {
    return IssueLinksCompanion(
      id: id ?? this.id,
      srcKey: srcKey ?? this.srcKey,
      dstKey: dstKey ?? this.dstKey,
      linkType: linkType ?? this.linkType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (srcKey.present) {
      map['src_key'] = Variable<String>(srcKey.value);
    }
    if (dstKey.present) {
      map['dst_key'] = Variable<String>(dstKey.value);
    }
    if (linkType.present) {
      map['link_type'] = Variable<String>(linkType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IssueLinksCompanion(')
          ..write('id: $id, ')
          ..write('srcKey: $srcKey, ')
          ..write('dstKey: $dstKey, ')
          ..write('linkType: $linkType')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $IssuesTable issues = $IssuesTable(this);
  late final $ColumnsSchemaTable columnsSchema = $ColumnsSchemaTable(this);
  late final $SyncLogTable syncLog = $SyncLogTable(this);
  late final $IssueBaseSnapshotTable issueBaseSnapshot =
      $IssueBaseSnapshotTable(this);
  late final $IssueLinksTable issueLinks = $IssueLinksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    issues,
    columnsSchema,
    syncLog,
    issueBaseSnapshot,
    issueLinks,
  ];
}

typedef $$IssuesTableCreateCompanionBuilder =
    IssuesCompanion Function({
      required String key,
      required String projectKey,
      required String summary,
      required String issueType,
      required String status,
      required String statusCategory,
      Value<String?> priority,
      Value<String?> startDate,
      Value<String?> dueDate,
      Value<int?> originalEstimateS,
      Value<int> progressPercent,
      Value<int> localOrder,
      Value<String?> assigneeName,
      Value<String?> assigneeDisplay,
      Value<String?> parentKey,
      Value<String> labelsJson,
      required String updatedRemote,
      Value<String?> updatedLocal,
      Value<String> customFieldsJson,
      Value<int> isDirty,
      Value<int> deletedLocal,
      Value<int> rowid,
    });
typedef $$IssuesTableUpdateCompanionBuilder =
    IssuesCompanion Function({
      Value<String> key,
      Value<String> projectKey,
      Value<String> summary,
      Value<String> issueType,
      Value<String> status,
      Value<String> statusCategory,
      Value<String?> priority,
      Value<String?> startDate,
      Value<String?> dueDate,
      Value<int?> originalEstimateS,
      Value<int> progressPercent,
      Value<int> localOrder,
      Value<String?> assigneeName,
      Value<String?> assigneeDisplay,
      Value<String?> parentKey,
      Value<String> labelsJson,
      Value<String> updatedRemote,
      Value<String?> updatedLocal,
      Value<String> customFieldsJson,
      Value<int> isDirty,
      Value<int> deletedLocal,
      Value<int> rowid,
    });

class $$IssuesTableFilterComposer
    extends Composer<_$AppDatabase, $IssuesTable> {
  $$IssuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectKey => $composableBuilder(
    column: $table.projectKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issueType => $composableBuilder(
    column: $table.issueType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusCategory => $composableBuilder(
    column: $table.statusCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalEstimateS => $composableBuilder(
    column: $table.originalEstimateS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progressPercent => $composableBuilder(
    column: $table.progressPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localOrder => $composableBuilder(
    column: $table.localOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeDisplay => $composableBuilder(
    column: $table.assigneeDisplay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentKey => $composableBuilder(
    column: $table.parentKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedRemote => $composableBuilder(
    column: $table.updatedRemote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedLocal => $composableBuilder(
    column: $table.updatedLocal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedLocal => $composableBuilder(
    column: $table.deletedLocal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IssuesTableOrderingComposer
    extends Composer<_$AppDatabase, $IssuesTable> {
  $$IssuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectKey => $composableBuilder(
    column: $table.projectKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issueType => $composableBuilder(
    column: $table.issueType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusCategory => $composableBuilder(
    column: $table.statusCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalEstimateS => $composableBuilder(
    column: $table.originalEstimateS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progressPercent => $composableBuilder(
    column: $table.progressPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localOrder => $composableBuilder(
    column: $table.localOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeDisplay => $composableBuilder(
    column: $table.assigneeDisplay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentKey => $composableBuilder(
    column: $table.parentKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedRemote => $composableBuilder(
    column: $table.updatedRemote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedLocal => $composableBuilder(
    column: $table.updatedLocal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedLocal => $composableBuilder(
    column: $table.deletedLocal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IssuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IssuesTable> {
  $$IssuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get projectKey => $composableBuilder(
    column: $table.projectKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get issueType =>
      $composableBuilder(column: $table.issueType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get statusCategory => $composableBuilder(
    column: $table.statusCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get originalEstimateS => $composableBuilder(
    column: $table.originalEstimateS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get progressPercent => $composableBuilder(
    column: $table.progressPercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get localOrder => $composableBuilder(
    column: $table.localOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assigneeDisplay => $composableBuilder(
    column: $table.assigneeDisplay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parentKey =>
      $composableBuilder(column: $table.parentKey, builder: (column) => column);

  GeneratedColumn<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedRemote => $composableBuilder(
    column: $table.updatedRemote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedLocal => $composableBuilder(
    column: $table.updatedLocal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customFieldsJson => $composableBuilder(
    column: $table.customFieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isDirty =>
      $composableBuilder(column: $table.isDirty, builder: (column) => column);

  GeneratedColumn<int> get deletedLocal => $composableBuilder(
    column: $table.deletedLocal,
    builder: (column) => column,
  );
}

class $$IssuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IssuesTable,
          Issue,
          $$IssuesTableFilterComposer,
          $$IssuesTableOrderingComposer,
          $$IssuesTableAnnotationComposer,
          $$IssuesTableCreateCompanionBuilder,
          $$IssuesTableUpdateCompanionBuilder,
          (Issue, BaseReferences<_$AppDatabase, $IssuesTable, Issue>),
          Issue,
          PrefetchHooks Function()
        > {
  $$IssuesTableTableManager(_$AppDatabase db, $IssuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IssuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IssuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IssuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> projectKey = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> issueType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> statusCategory = const Value.absent(),
                Value<String?> priority = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<int?> originalEstimateS = const Value.absent(),
                Value<int> progressPercent = const Value.absent(),
                Value<int> localOrder = const Value.absent(),
                Value<String?> assigneeName = const Value.absent(),
                Value<String?> assigneeDisplay = const Value.absent(),
                Value<String?> parentKey = const Value.absent(),
                Value<String> labelsJson = const Value.absent(),
                Value<String> updatedRemote = const Value.absent(),
                Value<String?> updatedLocal = const Value.absent(),
                Value<String> customFieldsJson = const Value.absent(),
                Value<int> isDirty = const Value.absent(),
                Value<int> deletedLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IssuesCompanion(
                key: key,
                projectKey: projectKey,
                summary: summary,
                issueType: issueType,
                status: status,
                statusCategory: statusCategory,
                priority: priority,
                startDate: startDate,
                dueDate: dueDate,
                originalEstimateS: originalEstimateS,
                progressPercent: progressPercent,
                localOrder: localOrder,
                assigneeName: assigneeName,
                assigneeDisplay: assigneeDisplay,
                parentKey: parentKey,
                labelsJson: labelsJson,
                updatedRemote: updatedRemote,
                updatedLocal: updatedLocal,
                customFieldsJson: customFieldsJson,
                isDirty: isDirty,
                deletedLocal: deletedLocal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String projectKey,
                required String summary,
                required String issueType,
                required String status,
                required String statusCategory,
                Value<String?> priority = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<int?> originalEstimateS = const Value.absent(),
                Value<int> progressPercent = const Value.absent(),
                Value<int> localOrder = const Value.absent(),
                Value<String?> assigneeName = const Value.absent(),
                Value<String?> assigneeDisplay = const Value.absent(),
                Value<String?> parentKey = const Value.absent(),
                Value<String> labelsJson = const Value.absent(),
                required String updatedRemote,
                Value<String?> updatedLocal = const Value.absent(),
                Value<String> customFieldsJson = const Value.absent(),
                Value<int> isDirty = const Value.absent(),
                Value<int> deletedLocal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IssuesCompanion.insert(
                key: key,
                projectKey: projectKey,
                summary: summary,
                issueType: issueType,
                status: status,
                statusCategory: statusCategory,
                priority: priority,
                startDate: startDate,
                dueDate: dueDate,
                originalEstimateS: originalEstimateS,
                progressPercent: progressPercent,
                localOrder: localOrder,
                assigneeName: assigneeName,
                assigneeDisplay: assigneeDisplay,
                parentKey: parentKey,
                labelsJson: labelsJson,
                updatedRemote: updatedRemote,
                updatedLocal: updatedLocal,
                customFieldsJson: customFieldsJson,
                isDirty: isDirty,
                deletedLocal: deletedLocal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IssuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IssuesTable,
      Issue,
      $$IssuesTableFilterComposer,
      $$IssuesTableOrderingComposer,
      $$IssuesTableAnnotationComposer,
      $$IssuesTableCreateCompanionBuilder,
      $$IssuesTableUpdateCompanionBuilder,
      (Issue, BaseReferences<_$AppDatabase, $IssuesTable, Issue>),
      Issue,
      PrefetchHooks Function()
    >;
typedef $$ColumnsSchemaTableCreateCompanionBuilder =
    ColumnsSchemaCompanion Function({
      Value<int> id,
      required String displayName,
      required String jiraFieldId,
      required String columnType,
      required int orderIndex,
      Value<double> width,
      Value<int> visible,
    });
typedef $$ColumnsSchemaTableUpdateCompanionBuilder =
    ColumnsSchemaCompanion Function({
      Value<int> id,
      Value<String> displayName,
      Value<String> jiraFieldId,
      Value<String> columnType,
      Value<int> orderIndex,
      Value<double> width,
      Value<int> visible,
    });

class $$ColumnsSchemaTableFilterComposer
    extends Composer<_$AppDatabase, $ColumnsSchemaTable> {
  $$ColumnsSchemaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jiraFieldId => $composableBuilder(
    column: $table.jiraFieldId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get columnType => $composableBuilder(
    column: $table.columnType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get visible => $composableBuilder(
    column: $table.visible,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ColumnsSchemaTableOrderingComposer
    extends Composer<_$AppDatabase, $ColumnsSchemaTable> {
  $$ColumnsSchemaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jiraFieldId => $composableBuilder(
    column: $table.jiraFieldId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get columnType => $composableBuilder(
    column: $table.columnType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get visible => $composableBuilder(
    column: $table.visible,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ColumnsSchemaTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColumnsSchemaTable> {
  $$ColumnsSchemaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jiraFieldId => $composableBuilder(
    column: $table.jiraFieldId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get columnType => $composableBuilder(
    column: $table.columnType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<double> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get visible =>
      $composableBuilder(column: $table.visible, builder: (column) => column);
}

class $$ColumnsSchemaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ColumnsSchemaTable,
          ColumnsSchemaData,
          $$ColumnsSchemaTableFilterComposer,
          $$ColumnsSchemaTableOrderingComposer,
          $$ColumnsSchemaTableAnnotationComposer,
          $$ColumnsSchemaTableCreateCompanionBuilder,
          $$ColumnsSchemaTableUpdateCompanionBuilder,
          (
            ColumnsSchemaData,
            BaseReferences<
              _$AppDatabase,
              $ColumnsSchemaTable,
              ColumnsSchemaData
            >,
          ),
          ColumnsSchemaData,
          PrefetchHooks Function()
        > {
  $$ColumnsSchemaTableTableManager(_$AppDatabase db, $ColumnsSchemaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColumnsSchemaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColumnsSchemaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColumnsSchemaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> jiraFieldId = const Value.absent(),
                Value<String> columnType = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<double> width = const Value.absent(),
                Value<int> visible = const Value.absent(),
              }) => ColumnsSchemaCompanion(
                id: id,
                displayName: displayName,
                jiraFieldId: jiraFieldId,
                columnType: columnType,
                orderIndex: orderIndex,
                width: width,
                visible: visible,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String displayName,
                required String jiraFieldId,
                required String columnType,
                required int orderIndex,
                Value<double> width = const Value.absent(),
                Value<int> visible = const Value.absent(),
              }) => ColumnsSchemaCompanion.insert(
                id: id,
                displayName: displayName,
                jiraFieldId: jiraFieldId,
                columnType: columnType,
                orderIndex: orderIndex,
                width: width,
                visible: visible,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ColumnsSchemaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ColumnsSchemaTable,
      ColumnsSchemaData,
      $$ColumnsSchemaTableFilterComposer,
      $$ColumnsSchemaTableOrderingComposer,
      $$ColumnsSchemaTableAnnotationComposer,
      $$ColumnsSchemaTableCreateCompanionBuilder,
      $$ColumnsSchemaTableUpdateCompanionBuilder,
      (
        ColumnsSchemaData,
        BaseReferences<_$AppDatabase, $ColumnsSchemaTable, ColumnsSchemaData>,
      ),
      ColumnsSchemaData,
      PrefetchHooks Function()
    >;
typedef $$SyncLogTableCreateCompanionBuilder =
    SyncLogCompanion Function({
      Value<int> id,
      required String ts,
      required String direction,
      required String target,
      required String status,
      Value<String?> detail,
    });
typedef $$SyncLogTableUpdateCompanionBuilder =
    SyncLogCompanion Function({
      Value<int> id,
      Value<String> ts,
      Value<String> direction,
      Value<String> target,
      Value<String> status,
      Value<String?> detail,
    });

class $$SyncLogTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLogTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ts =>
      $composableBuilder(column: $table.ts, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);
}

class $$SyncLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLogTable,
          SyncLogData,
          $$SyncLogTableFilterComposer,
          $$SyncLogTableOrderingComposer,
          $$SyncLogTableAnnotationComposer,
          $$SyncLogTableCreateCompanionBuilder,
          $$SyncLogTableUpdateCompanionBuilder,
          (
            SyncLogData,
            BaseReferences<_$AppDatabase, $SyncLogTable, SyncLogData>,
          ),
          SyncLogData,
          PrefetchHooks Function()
        > {
  $$SyncLogTableTableManager(_$AppDatabase db, $SyncLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ts = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> detail = const Value.absent(),
              }) => SyncLogCompanion(
                id: id,
                ts: ts,
                direction: direction,
                target: target,
                status: status,
                detail: detail,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ts,
                required String direction,
                required String target,
                required String status,
                Value<String?> detail = const Value.absent(),
              }) => SyncLogCompanion.insert(
                id: id,
                ts: ts,
                direction: direction,
                target: target,
                status: status,
                detail: detail,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLogTable,
      SyncLogData,
      $$SyncLogTableFilterComposer,
      $$SyncLogTableOrderingComposer,
      $$SyncLogTableAnnotationComposer,
      $$SyncLogTableCreateCompanionBuilder,
      $$SyncLogTableUpdateCompanionBuilder,
      (SyncLogData, BaseReferences<_$AppDatabase, $SyncLogTable, SyncLogData>),
      SyncLogData,
      PrefetchHooks Function()
    >;
typedef $$IssueBaseSnapshotTableCreateCompanionBuilder =
    IssueBaseSnapshotCompanion Function({
      required String key,
      required String snapshotJson,
      required String pulledAt,
      Value<int> rowid,
    });
typedef $$IssueBaseSnapshotTableUpdateCompanionBuilder =
    IssueBaseSnapshotCompanion Function({
      Value<String> key,
      Value<String> snapshotJson,
      Value<String> pulledAt,
      Value<int> rowid,
    });

class $$IssueBaseSnapshotTableFilterComposer
    extends Composer<_$AppDatabase, $IssueBaseSnapshotTable> {
  $$IssueBaseSnapshotTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pulledAt => $composableBuilder(
    column: $table.pulledAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IssueBaseSnapshotTableOrderingComposer
    extends Composer<_$AppDatabase, $IssueBaseSnapshotTable> {
  $$IssueBaseSnapshotTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pulledAt => $composableBuilder(
    column: $table.pulledAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IssueBaseSnapshotTableAnnotationComposer
    extends Composer<_$AppDatabase, $IssueBaseSnapshotTable> {
  $$IssueBaseSnapshotTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pulledAt =>
      $composableBuilder(column: $table.pulledAt, builder: (column) => column);
}

class $$IssueBaseSnapshotTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IssueBaseSnapshotTable,
          IssueBaseSnapshotData,
          $$IssueBaseSnapshotTableFilterComposer,
          $$IssueBaseSnapshotTableOrderingComposer,
          $$IssueBaseSnapshotTableAnnotationComposer,
          $$IssueBaseSnapshotTableCreateCompanionBuilder,
          $$IssueBaseSnapshotTableUpdateCompanionBuilder,
          (
            IssueBaseSnapshotData,
            BaseReferences<
              _$AppDatabase,
              $IssueBaseSnapshotTable,
              IssueBaseSnapshotData
            >,
          ),
          IssueBaseSnapshotData,
          PrefetchHooks Function()
        > {
  $$IssueBaseSnapshotTableTableManager(
    _$AppDatabase db,
    $IssueBaseSnapshotTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IssueBaseSnapshotTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IssueBaseSnapshotTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IssueBaseSnapshotTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> snapshotJson = const Value.absent(),
                Value<String> pulledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IssueBaseSnapshotCompanion(
                key: key,
                snapshotJson: snapshotJson,
                pulledAt: pulledAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String snapshotJson,
                required String pulledAt,
                Value<int> rowid = const Value.absent(),
              }) => IssueBaseSnapshotCompanion.insert(
                key: key,
                snapshotJson: snapshotJson,
                pulledAt: pulledAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IssueBaseSnapshotTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IssueBaseSnapshotTable,
      IssueBaseSnapshotData,
      $$IssueBaseSnapshotTableFilterComposer,
      $$IssueBaseSnapshotTableOrderingComposer,
      $$IssueBaseSnapshotTableAnnotationComposer,
      $$IssueBaseSnapshotTableCreateCompanionBuilder,
      $$IssueBaseSnapshotTableUpdateCompanionBuilder,
      (
        IssueBaseSnapshotData,
        BaseReferences<
          _$AppDatabase,
          $IssueBaseSnapshotTable,
          IssueBaseSnapshotData
        >,
      ),
      IssueBaseSnapshotData,
      PrefetchHooks Function()
    >;
typedef $$IssueLinksTableCreateCompanionBuilder =
    IssueLinksCompanion Function({
      Value<int> id,
      required String srcKey,
      required String dstKey,
      required String linkType,
    });
typedef $$IssueLinksTableUpdateCompanionBuilder =
    IssueLinksCompanion Function({
      Value<int> id,
      Value<String> srcKey,
      Value<String> dstKey,
      Value<String> linkType,
    });

class $$IssueLinksTableFilterComposer
    extends Composer<_$AppDatabase, $IssueLinksTable> {
  $$IssueLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get srcKey => $composableBuilder(
    column: $table.srcKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dstKey => $composableBuilder(
    column: $table.dstKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkType => $composableBuilder(
    column: $table.linkType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IssueLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $IssueLinksTable> {
  $$IssueLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get srcKey => $composableBuilder(
    column: $table.srcKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dstKey => $composableBuilder(
    column: $table.dstKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkType => $composableBuilder(
    column: $table.linkType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IssueLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $IssueLinksTable> {
  $$IssueLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get srcKey =>
      $composableBuilder(column: $table.srcKey, builder: (column) => column);

  GeneratedColumn<String> get dstKey =>
      $composableBuilder(column: $table.dstKey, builder: (column) => column);

  GeneratedColumn<String> get linkType =>
      $composableBuilder(column: $table.linkType, builder: (column) => column);
}

class $$IssueLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IssueLinksTable,
          IssueLink,
          $$IssueLinksTableFilterComposer,
          $$IssueLinksTableOrderingComposer,
          $$IssueLinksTableAnnotationComposer,
          $$IssueLinksTableCreateCompanionBuilder,
          $$IssueLinksTableUpdateCompanionBuilder,
          (
            IssueLink,
            BaseReferences<_$AppDatabase, $IssueLinksTable, IssueLink>,
          ),
          IssueLink,
          PrefetchHooks Function()
        > {
  $$IssueLinksTableTableManager(_$AppDatabase db, $IssueLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IssueLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IssueLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IssueLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> srcKey = const Value.absent(),
                Value<String> dstKey = const Value.absent(),
                Value<String> linkType = const Value.absent(),
              }) => IssueLinksCompanion(
                id: id,
                srcKey: srcKey,
                dstKey: dstKey,
                linkType: linkType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String srcKey,
                required String dstKey,
                required String linkType,
              }) => IssueLinksCompanion.insert(
                id: id,
                srcKey: srcKey,
                dstKey: dstKey,
                linkType: linkType,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IssueLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IssueLinksTable,
      IssueLink,
      $$IssueLinksTableFilterComposer,
      $$IssueLinksTableOrderingComposer,
      $$IssueLinksTableAnnotationComposer,
      $$IssueLinksTableCreateCompanionBuilder,
      $$IssueLinksTableUpdateCompanionBuilder,
      (IssueLink, BaseReferences<_$AppDatabase, $IssueLinksTable, IssueLink>),
      IssueLink,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$IssuesTableTableManager get issues =>
      $$IssuesTableTableManager(_db, _db.issues);
  $$ColumnsSchemaTableTableManager get columnsSchema =>
      $$ColumnsSchemaTableTableManager(_db, _db.columnsSchema);
  $$SyncLogTableTableManager get syncLog =>
      $$SyncLogTableTableManager(_db, _db.syncLog);
  $$IssueBaseSnapshotTableTableManager get issueBaseSnapshot =>
      $$IssueBaseSnapshotTableTableManager(_db, _db.issueBaseSnapshot);
  $$IssueLinksTableTableManager get issueLinks =>
      $$IssueLinksTableTableManager(_db, _db.issueLinks);
}
