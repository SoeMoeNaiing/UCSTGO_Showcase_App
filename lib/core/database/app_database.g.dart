// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FeedbackEntriesTable extends FeedbackEntries
    with TableInfo<$FeedbackEntriesTable, FeedbackEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedbackEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentimentMeta = const VerificationMeta(
    'sentiment',
  );
  @override
  late final GeneratedColumn<String> sentiment = GeneratedColumn<String>(
    'sentiment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    deviceId,
    sentiment,
    note,
    createdAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feedback_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedbackEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('sentiment')) {
      context.handle(
        _sentimentMeta,
        sentiment.isAcceptableOrUnknown(data['sentiment']!, _sentimentMeta),
      );
    } else if (isInserting) {
      context.missing(_sentimentMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedbackEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedbackEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      sentiment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentiment'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $FeedbackEntriesTable createAlias(String alias) {
    return $FeedbackEntriesTable(attachedDatabase, alias);
  }
}

class FeedbackEntry extends DataClass implements Insertable<FeedbackEntry> {
  final int id;
  final String eventId;
  final String deviceId;
  final String sentiment;
  final String note;
  final DateTime createdAt;
  final bool synced;
  const FeedbackEntry({
    required this.id,
    required this.eventId,
    required this.deviceId,
    required this.sentiment,
    required this.note,
    required this.createdAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_id'] = Variable<String>(eventId);
    map['device_id'] = Variable<String>(deviceId);
    map['sentiment'] = Variable<String>(sentiment);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  FeedbackEntriesCompanion toCompanion(bool nullToAbsent) {
    return FeedbackEntriesCompanion(
      id: Value(id),
      eventId: Value(eventId),
      deviceId: Value(deviceId),
      sentiment: Value(sentiment),
      note: Value(note),
      createdAt: Value(createdAt),
      synced: Value(synced),
    );
  }

  factory FeedbackEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedbackEntry(
      id: serializer.fromJson<int>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      sentiment: serializer.fromJson<String>(json['sentiment']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventId': serializer.toJson<String>(eventId),
      'deviceId': serializer.toJson<String>(deviceId),
      'sentiment': serializer.toJson<String>(sentiment),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  FeedbackEntry copyWith({
    int? id,
    String? eventId,
    String? deviceId,
    String? sentiment,
    String? note,
    DateTime? createdAt,
    bool? synced,
  }) => FeedbackEntry(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    deviceId: deviceId ?? this.deviceId,
    sentiment: sentiment ?? this.sentiment,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );
  FeedbackEntry copyWithCompanion(FeedbackEntriesCompanion data) {
    return FeedbackEntry(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      sentiment: data.sentiment.present ? data.sentiment.value : this.sentiment,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackEntry(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('deviceId: $deviceId, ')
          ..write('sentiment: $sentiment, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventId, deviceId, sentiment, note, createdAt, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedbackEntry &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.deviceId == this.deviceId &&
          other.sentiment == this.sentiment &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.synced == this.synced);
}

class FeedbackEntriesCompanion extends UpdateCompanion<FeedbackEntry> {
  final Value<int> id;
  final Value<String> eventId;
  final Value<String> deviceId;
  final Value<String> sentiment;
  final Value<String> note;
  final Value<DateTime> createdAt;
  final Value<bool> synced;
  const FeedbackEntriesCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.sentiment = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
  });
  FeedbackEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String eventId,
    required String deviceId,
    required String sentiment,
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.synced = const Value.absent(),
  }) : eventId = Value(eventId),
       deviceId = Value(deviceId),
       sentiment = Value(sentiment),
       createdAt = Value(createdAt);
  static Insertable<FeedbackEntry> custom({
    Expression<int>? id,
    Expression<String>? eventId,
    Expression<String>? deviceId,
    Expression<String>? sentiment,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<bool>? synced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (deviceId != null) 'device_id': deviceId,
      if (sentiment != null) 'sentiment': sentiment,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (synced != null) 'synced': synced,
    });
  }

  FeedbackEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? eventId,
    Value<String>? deviceId,
    Value<String>? sentiment,
    Value<String>? note,
    Value<DateTime>? createdAt,
    Value<bool>? synced,
  }) {
    return FeedbackEntriesCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      deviceId: deviceId ?? this.deviceId,
      sentiment: sentiment ?? this.sentiment,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (sentiment.present) {
      map['sentiment'] = Variable<String>(sentiment.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackEntriesCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('deviceId: $deviceId, ')
          ..write('sentiment: $sentiment, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }
}

class $ProjectRatingsTable extends ProjectRatings
    with TableInfo<$ProjectRatingsTable, ProjectRating> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectRatingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectTitleMeta = const VerificationMeta(
    'projectTitle',
  );
  @override
  late final GeneratedColumn<String> projectTitle = GeneratedColumn<String>(
    'project_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    deviceId,
    projectId,
    projectTitle,
    score,
    createdAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_ratings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectRating> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('project_title')) {
      context.handle(
        _projectTitleMeta,
        projectTitle.isAcceptableOrUnknown(
          data['project_title']!,
          _projectTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_projectTitleMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectRating map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectRating(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      projectTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_title'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $ProjectRatingsTable createAlias(String alias) {
    return $ProjectRatingsTable(attachedDatabase, alias);
  }
}

class ProjectRating extends DataClass implements Insertable<ProjectRating> {
  final int id;
  final String eventId;
  final String deviceId;
  final String projectId;
  final String projectTitle;
  final int score;
  final DateTime createdAt;
  final bool synced;
  const ProjectRating({
    required this.id,
    required this.eventId,
    required this.deviceId,
    required this.projectId,
    required this.projectTitle,
    required this.score,
    required this.createdAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_id'] = Variable<String>(eventId);
    map['device_id'] = Variable<String>(deviceId);
    map['project_id'] = Variable<String>(projectId);
    map['project_title'] = Variable<String>(projectTitle);
    map['score'] = Variable<int>(score);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  ProjectRatingsCompanion toCompanion(bool nullToAbsent) {
    return ProjectRatingsCompanion(
      id: Value(id),
      eventId: Value(eventId),
      deviceId: Value(deviceId),
      projectId: Value(projectId),
      projectTitle: Value(projectTitle),
      score: Value(score),
      createdAt: Value(createdAt),
      synced: Value(synced),
    );
  }

  factory ProjectRating.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectRating(
      id: serializer.fromJson<int>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      projectTitle: serializer.fromJson<String>(json['projectTitle']),
      score: serializer.fromJson<int>(json['score']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventId': serializer.toJson<String>(eventId),
      'deviceId': serializer.toJson<String>(deviceId),
      'projectId': serializer.toJson<String>(projectId),
      'projectTitle': serializer.toJson<String>(projectTitle),
      'score': serializer.toJson<int>(score),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  ProjectRating copyWith({
    int? id,
    String? eventId,
    String? deviceId,
    String? projectId,
    String? projectTitle,
    int? score,
    DateTime? createdAt,
    bool? synced,
  }) => ProjectRating(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    deviceId: deviceId ?? this.deviceId,
    projectId: projectId ?? this.projectId,
    projectTitle: projectTitle ?? this.projectTitle,
    score: score ?? this.score,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );
  ProjectRating copyWithCompanion(ProjectRatingsCompanion data) {
    return ProjectRating(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      projectTitle: data.projectTitle.present
          ? data.projectTitle.value
          : this.projectTitle,
      score: data.score.present ? data.score.value : this.score,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRating(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('deviceId: $deviceId, ')
          ..write('projectId: $projectId, ')
          ..write('projectTitle: $projectTitle, ')
          ..write('score: $score, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventId,
    deviceId,
    projectId,
    projectTitle,
    score,
    createdAt,
    synced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectRating &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.deviceId == this.deviceId &&
          other.projectId == this.projectId &&
          other.projectTitle == this.projectTitle &&
          other.score == this.score &&
          other.createdAt == this.createdAt &&
          other.synced == this.synced);
}

class ProjectRatingsCompanion extends UpdateCompanion<ProjectRating> {
  final Value<int> id;
  final Value<String> eventId;
  final Value<String> deviceId;
  final Value<String> projectId;
  final Value<String> projectTitle;
  final Value<int> score;
  final Value<DateTime> createdAt;
  final Value<bool> synced;
  const ProjectRatingsCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.projectTitle = const Value.absent(),
    this.score = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
  });
  ProjectRatingsCompanion.insert({
    this.id = const Value.absent(),
    required String eventId,
    required String deviceId,
    required String projectId,
    required String projectTitle,
    required int score,
    required DateTime createdAt,
    this.synced = const Value.absent(),
  }) : eventId = Value(eventId),
       deviceId = Value(deviceId),
       projectId = Value(projectId),
       projectTitle = Value(projectTitle),
       score = Value(score),
       createdAt = Value(createdAt);
  static Insertable<ProjectRating> custom({
    Expression<int>? id,
    Expression<String>? eventId,
    Expression<String>? deviceId,
    Expression<String>? projectId,
    Expression<String>? projectTitle,
    Expression<int>? score,
    Expression<DateTime>? createdAt,
    Expression<bool>? synced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (deviceId != null) 'device_id': deviceId,
      if (projectId != null) 'project_id': projectId,
      if (projectTitle != null) 'project_title': projectTitle,
      if (score != null) 'score': score,
      if (createdAt != null) 'created_at': createdAt,
      if (synced != null) 'synced': synced,
    });
  }

  ProjectRatingsCompanion copyWith({
    Value<int>? id,
    Value<String>? eventId,
    Value<String>? deviceId,
    Value<String>? projectId,
    Value<String>? projectTitle,
    Value<int>? score,
    Value<DateTime>? createdAt,
    Value<bool>? synced,
  }) {
    return ProjectRatingsCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      deviceId: deviceId ?? this.deviceId,
      projectId: projectId ?? this.projectId,
      projectTitle: projectTitle ?? this.projectTitle,
      score: score ?? this.score,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (projectTitle.present) {
      map['project_title'] = Variable<String>(projectTitle.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRatingsCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('deviceId: $deviceId, ')
          ..write('projectId: $projectId, ')
          ..write('projectTitle: $projectTitle, ')
          ..write('score: $score, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }
}

class $ShowcaseProjectsTable extends ShowcaseProjects
    with TableInfo<$ShowcaseProjectsTable, ShowcaseProjectRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShowcaseProjectsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackMeta = const VerificationMeta('track');
  @override
  late final GeneratedColumn<String> track = GeneratedColumn<String>(
    'track',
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _teamMeta = const VerificationMeta('team');
  @override
  late final GeneratedColumn<String> team = GeneratedColumn<String>(
    'team',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _boothMeta = const VerificationMeta('booth');
  @override
  late final GeneratedColumn<String> booth = GeneratedColumn<String>(
    'booth',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _techStackJsonMeta = const VerificationMeta(
    'techStackJson',
  );
  @override
  late final GeneratedColumn<String> techStackJson = GeneratedColumn<String>(
    'tech_stack_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _accentHexMeta = const VerificationMeta(
    'accentHex',
  );
  @override
  late final GeneratedColumn<String> accentHex = GeneratedColumn<String>(
    'accent_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#00F5D4'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _approvedMeta = const VerificationMeta(
    'approved',
  );
  @override
  late final GeneratedColumn<bool> approved = GeneratedColumn<bool>(
    'approved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("approved" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    title,
    track,
    summary,
    team,
    booth,
    imageUrl,
    techStackJson,
    accentHex,
    sortOrder,
    approved,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'showcase_projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShowcaseProjectRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('track')) {
      context.handle(
        _trackMeta,
        track.isAcceptableOrUnknown(data['track']!, _trackMeta),
      );
    } else if (isInserting) {
      context.missing(_trackMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('team')) {
      context.handle(
        _teamMeta,
        team.isAcceptableOrUnknown(data['team']!, _teamMeta),
      );
    }
    if (data.containsKey('booth')) {
      context.handle(
        _boothMeta,
        booth.isAcceptableOrUnknown(data['booth']!, _boothMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('tech_stack_json')) {
      context.handle(
        _techStackJsonMeta,
        techStackJson.isAcceptableOrUnknown(
          data['tech_stack_json']!,
          _techStackJsonMeta,
        ),
      );
    }
    if (data.containsKey('accent_hex')) {
      context.handle(
        _accentHexMeta,
        accentHex.isAcceptableOrUnknown(data['accent_hex']!, _accentHexMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('approved')) {
      context.handle(
        _approvedMeta,
        approved.isAcceptableOrUnknown(data['approved']!, _approvedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShowcaseProjectRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShowcaseProjectRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      track: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      team: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}team'],
      )!,
      booth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}booth'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      techStackJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tech_stack_json'],
      )!,
      accentHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_hex'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      approved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}approved'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ShowcaseProjectsTable createAlias(String alias) {
    return $ShowcaseProjectsTable(attachedDatabase, alias);
  }
}

class ShowcaseProjectRow extends DataClass
    implements Insertable<ShowcaseProjectRow> {
  final int id;
  final String projectId;
  final String title;
  final String track;
  final String summary;
  final String team;
  final String booth;
  final String? imageUrl;
  final String techStackJson;
  final String accentHex;
  final int sortOrder;
  final bool approved;
  final DateTime updatedAt;
  const ShowcaseProjectRow({
    required this.id,
    required this.projectId,
    required this.title,
    required this.track,
    required this.summary,
    required this.team,
    required this.booth,
    this.imageUrl,
    required this.techStackJson,
    required this.accentHex,
    required this.sortOrder,
    required this.approved,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['project_id'] = Variable<String>(projectId);
    map['title'] = Variable<String>(title);
    map['track'] = Variable<String>(track);
    map['summary'] = Variable<String>(summary);
    map['team'] = Variable<String>(team);
    map['booth'] = Variable<String>(booth);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['tech_stack_json'] = Variable<String>(techStackJson);
    map['accent_hex'] = Variable<String>(accentHex);
    map['sort_order'] = Variable<int>(sortOrder);
    map['approved'] = Variable<bool>(approved);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ShowcaseProjectsCompanion toCompanion(bool nullToAbsent) {
    return ShowcaseProjectsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      title: Value(title),
      track: Value(track),
      summary: Value(summary),
      team: Value(team),
      booth: Value(booth),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      techStackJson: Value(techStackJson),
      accentHex: Value(accentHex),
      sortOrder: Value(sortOrder),
      approved: Value(approved),
      updatedAt: Value(updatedAt),
    );
  }

  factory ShowcaseProjectRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShowcaseProjectRow(
      id: serializer.fromJson<int>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      title: serializer.fromJson<String>(json['title']),
      track: serializer.fromJson<String>(json['track']),
      summary: serializer.fromJson<String>(json['summary']),
      team: serializer.fromJson<String>(json['team']),
      booth: serializer.fromJson<String>(json['booth']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      techStackJson: serializer.fromJson<String>(json['techStackJson']),
      accentHex: serializer.fromJson<String>(json['accentHex']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      approved: serializer.fromJson<bool>(json['approved']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'projectId': serializer.toJson<String>(projectId),
      'title': serializer.toJson<String>(title),
      'track': serializer.toJson<String>(track),
      'summary': serializer.toJson<String>(summary),
      'team': serializer.toJson<String>(team),
      'booth': serializer.toJson<String>(booth),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'techStackJson': serializer.toJson<String>(techStackJson),
      'accentHex': serializer.toJson<String>(accentHex),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'approved': serializer.toJson<bool>(approved),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ShowcaseProjectRow copyWith({
    int? id,
    String? projectId,
    String? title,
    String? track,
    String? summary,
    String? team,
    String? booth,
    Value<String?> imageUrl = const Value.absent(),
    String? techStackJson,
    String? accentHex,
    int? sortOrder,
    bool? approved,
    DateTime? updatedAt,
  }) => ShowcaseProjectRow(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    title: title ?? this.title,
    track: track ?? this.track,
    summary: summary ?? this.summary,
    team: team ?? this.team,
    booth: booth ?? this.booth,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    techStackJson: techStackJson ?? this.techStackJson,
    accentHex: accentHex ?? this.accentHex,
    sortOrder: sortOrder ?? this.sortOrder,
    approved: approved ?? this.approved,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ShowcaseProjectRow copyWithCompanion(ShowcaseProjectsCompanion data) {
    return ShowcaseProjectRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      title: data.title.present ? data.title.value : this.title,
      track: data.track.present ? data.track.value : this.track,
      summary: data.summary.present ? data.summary.value : this.summary,
      team: data.team.present ? data.team.value : this.team,
      booth: data.booth.present ? data.booth.value : this.booth,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      techStackJson: data.techStackJson.present
          ? data.techStackJson.value
          : this.techStackJson,
      accentHex: data.accentHex.present ? data.accentHex.value : this.accentHex,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      approved: data.approved.present ? data.approved.value : this.approved,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShowcaseProjectRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('track: $track, ')
          ..write('summary: $summary, ')
          ..write('team: $team, ')
          ..write('booth: $booth, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('techStackJson: $techStackJson, ')
          ..write('accentHex: $accentHex, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('approved: $approved, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    title,
    track,
    summary,
    team,
    booth,
    imageUrl,
    techStackJson,
    accentHex,
    sortOrder,
    approved,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShowcaseProjectRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.title == this.title &&
          other.track == this.track &&
          other.summary == this.summary &&
          other.team == this.team &&
          other.booth == this.booth &&
          other.imageUrl == this.imageUrl &&
          other.techStackJson == this.techStackJson &&
          other.accentHex == this.accentHex &&
          other.sortOrder == this.sortOrder &&
          other.approved == this.approved &&
          other.updatedAt == this.updatedAt);
}

class ShowcaseProjectsCompanion extends UpdateCompanion<ShowcaseProjectRow> {
  final Value<int> id;
  final Value<String> projectId;
  final Value<String> title;
  final Value<String> track;
  final Value<String> summary;
  final Value<String> team;
  final Value<String> booth;
  final Value<String?> imageUrl;
  final Value<String> techStackJson;
  final Value<String> accentHex;
  final Value<int> sortOrder;
  final Value<bool> approved;
  final Value<DateTime> updatedAt;
  const ShowcaseProjectsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.title = const Value.absent(),
    this.track = const Value.absent(),
    this.summary = const Value.absent(),
    this.team = const Value.absent(),
    this.booth = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.techStackJson = const Value.absent(),
    this.accentHex = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.approved = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ShowcaseProjectsCompanion.insert({
    this.id = const Value.absent(),
    required String projectId,
    required String title,
    required String track,
    this.summary = const Value.absent(),
    this.team = const Value.absent(),
    this.booth = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.techStackJson = const Value.absent(),
    this.accentHex = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.approved = const Value.absent(),
    required DateTime updatedAt,
  }) : projectId = Value(projectId),
       title = Value(title),
       track = Value(track),
       updatedAt = Value(updatedAt);
  static Insertable<ShowcaseProjectRow> custom({
    Expression<int>? id,
    Expression<String>? projectId,
    Expression<String>? title,
    Expression<String>? track,
    Expression<String>? summary,
    Expression<String>? team,
    Expression<String>? booth,
    Expression<String>? imageUrl,
    Expression<String>? techStackJson,
    Expression<String>? accentHex,
    Expression<int>? sortOrder,
    Expression<bool>? approved,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (title != null) 'title': title,
      if (track != null) 'track': track,
      if (summary != null) 'summary': summary,
      if (team != null) 'team': team,
      if (booth != null) 'booth': booth,
      if (imageUrl != null) 'image_url': imageUrl,
      if (techStackJson != null) 'tech_stack_json': techStackJson,
      if (accentHex != null) 'accent_hex': accentHex,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (approved != null) 'approved': approved,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ShowcaseProjectsCompanion copyWith({
    Value<int>? id,
    Value<String>? projectId,
    Value<String>? title,
    Value<String>? track,
    Value<String>? summary,
    Value<String>? team,
    Value<String>? booth,
    Value<String?>? imageUrl,
    Value<String>? techStackJson,
    Value<String>? accentHex,
    Value<int>? sortOrder,
    Value<bool>? approved,
    Value<DateTime>? updatedAt,
  }) {
    return ShowcaseProjectsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      track: track ?? this.track,
      summary: summary ?? this.summary,
      team: team ?? this.team,
      booth: booth ?? this.booth,
      imageUrl: imageUrl ?? this.imageUrl,
      techStackJson: techStackJson ?? this.techStackJson,
      accentHex: accentHex ?? this.accentHex,
      sortOrder: sortOrder ?? this.sortOrder,
      approved: approved ?? this.approved,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (track.present) {
      map['track'] = Variable<String>(track.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (team.present) {
      map['team'] = Variable<String>(team.value);
    }
    if (booth.present) {
      map['booth'] = Variable<String>(booth.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (techStackJson.present) {
      map['tech_stack_json'] = Variable<String>(techStackJson.value);
    }
    if (accentHex.present) {
      map['accent_hex'] = Variable<String>(accentHex.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (approved.present) {
      map['approved'] = Variable<bool>(approved.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShowcaseProjectsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('track: $track, ')
          ..write('summary: $summary, ')
          ..write('team: $team, ')
          ..write('booth: $booth, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('techStackJson: $techStackJson, ')
          ..write('accentHex: $accentHex, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('approved: $approved, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProjectMarksTable extends ProjectMarks
    with TableInfo<$ProjectMarksTable, ProjectMark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectMarksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _teacherNameMeta = const VerificationMeta(
    'teacherName',
  );
  @override
  late final GeneratedColumn<String> teacherName = GeneratedColumn<String>(
    'teacher_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teacherTypeMeta = const VerificationMeta(
    'teacherType',
  );
  @override
  late final GeneratedColumn<String> teacherType = GeneratedColumn<String>(
    'teacher_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectTitleMeta = const VerificationMeta(
    'projectTitle',
  );
  @override
  late final GeneratedColumn<String> projectTitle = GeneratedColumn<String>(
    'project_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _c1Meta = const VerificationMeta('c1');
  @override
  late final GeneratedColumn<double> c1 = GeneratedColumn<double>(
    'c1',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _c2Meta = const VerificationMeta('c2');
  @override
  late final GeneratedColumn<double> c2 = GeneratedColumn<double>(
    'c2',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _c3Meta = const VerificationMeta('c3');
  @override
  late final GeneratedColumn<double> c3 = GeneratedColumn<double>(
    'c3',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _c4Meta = const VerificationMeta('c4');
  @override
  late final GeneratedColumn<double> c4 = GeneratedColumn<double>(
    'c4',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _c5Meta = const VerificationMeta('c5');
  @override
  late final GeneratedColumn<double> c5 = GeneratedColumn<double>(
    'c5',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<double> total = GeneratedColumn<double>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _remarkC1Meta = const VerificationMeta(
    'remarkC1',
  );
  @override
  late final GeneratedColumn<String> remarkC1 = GeneratedColumn<String>(
    'remark_c1',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _remarkC2Meta = const VerificationMeta(
    'remarkC2',
  );
  @override
  late final GeneratedColumn<String> remarkC2 = GeneratedColumn<String>(
    'remark_c2',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _remarkC3Meta = const VerificationMeta(
    'remarkC3',
  );
  @override
  late final GeneratedColumn<String> remarkC3 = GeneratedColumn<String>(
    'remark_c3',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _remarkC4Meta = const VerificationMeta(
    'remarkC4',
  );
  @override
  late final GeneratedColumn<String> remarkC4 = GeneratedColumn<String>(
    'remark_c4',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _remarkC5Meta = const VerificationMeta(
    'remarkC5',
  );
  @override
  late final GeneratedColumn<String> remarkC5 = GeneratedColumn<String>(
    'remark_c5',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _overallRemarkMeta = const VerificationMeta(
    'overallRemark',
  );
  @override
  late final GeneratedColumn<String> overallRemark = GeneratedColumn<String>(
    'overall_remark',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    teacherName,
    teacherType,
    projectId,
    projectTitle,
    category,
    c1,
    c2,
    c3,
    c4,
    c5,
    total,
    remarkC1,
    remarkC2,
    remarkC3,
    remarkC4,
    remarkC5,
    overallRemark,
    createdAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectMark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('teacher_name')) {
      context.handle(
        _teacherNameMeta,
        teacherName.isAcceptableOrUnknown(
          data['teacher_name']!,
          _teacherNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_teacherNameMeta);
    }
    if (data.containsKey('teacher_type')) {
      context.handle(
        _teacherTypeMeta,
        teacherType.isAcceptableOrUnknown(
          data['teacher_type']!,
          _teacherTypeMeta,
        ),
      );
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('project_title')) {
      context.handle(
        _projectTitleMeta,
        projectTitle.isAcceptableOrUnknown(
          data['project_title']!,
          _projectTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_projectTitleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('c1')) {
      context.handle(_c1Meta, c1.isAcceptableOrUnknown(data['c1']!, _c1Meta));
    }
    if (data.containsKey('c2')) {
      context.handle(_c2Meta, c2.isAcceptableOrUnknown(data['c2']!, _c2Meta));
    }
    if (data.containsKey('c3')) {
      context.handle(_c3Meta, c3.isAcceptableOrUnknown(data['c3']!, _c3Meta));
    }
    if (data.containsKey('c4')) {
      context.handle(_c4Meta, c4.isAcceptableOrUnknown(data['c4']!, _c4Meta));
    }
    if (data.containsKey('c5')) {
      context.handle(_c5Meta, c5.isAcceptableOrUnknown(data['c5']!, _c5Meta));
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('remark_c1')) {
      context.handle(
        _remarkC1Meta,
        remarkC1.isAcceptableOrUnknown(data['remark_c1']!, _remarkC1Meta),
      );
    }
    if (data.containsKey('remark_c2')) {
      context.handle(
        _remarkC2Meta,
        remarkC2.isAcceptableOrUnknown(data['remark_c2']!, _remarkC2Meta),
      );
    }
    if (data.containsKey('remark_c3')) {
      context.handle(
        _remarkC3Meta,
        remarkC3.isAcceptableOrUnknown(data['remark_c3']!, _remarkC3Meta),
      );
    }
    if (data.containsKey('remark_c4')) {
      context.handle(
        _remarkC4Meta,
        remarkC4.isAcceptableOrUnknown(data['remark_c4']!, _remarkC4Meta),
      );
    }
    if (data.containsKey('remark_c5')) {
      context.handle(
        _remarkC5Meta,
        remarkC5.isAcceptableOrUnknown(data['remark_c5']!, _remarkC5Meta),
      );
    }
    if (data.containsKey('overall_remark')) {
      context.handle(
        _overallRemarkMeta,
        overallRemark.isAcceptableOrUnknown(
          data['overall_remark']!,
          _overallRemarkMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectMark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectMark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      teacherName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}teacher_name'],
      )!,
      teacherType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}teacher_type'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      projectTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      c1: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}c1'],
      )!,
      c2: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}c2'],
      )!,
      c3: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}c3'],
      )!,
      c4: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}c4'],
      )!,
      c5: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}c5'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total'],
      )!,
      remarkC1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark_c1'],
      )!,
      remarkC2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark_c2'],
      )!,
      remarkC3: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark_c3'],
      )!,
      remarkC4: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark_c4'],
      )!,
      remarkC5: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark_c5'],
      )!,
      overallRemark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overall_remark'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $ProjectMarksTable createAlias(String alias) {
    return $ProjectMarksTable(attachedDatabase, alias);
  }
}

class ProjectMark extends DataClass implements Insertable<ProjectMark> {
  final int id;
  final String eventId;
  final String teacherName;
  final String teacherType;
  final String projectId;
  final String projectTitle;
  final String category;
  final double c1;
  final double c2;
  final double c3;
  final double c4;
  final double c5;
  final double total;
  final String remarkC1;
  final String remarkC2;
  final String remarkC3;
  final String remarkC4;
  final String remarkC5;
  final String overallRemark;
  final DateTime createdAt;
  final bool synced;
  const ProjectMark({
    required this.id,
    required this.eventId,
    required this.teacherName,
    required this.teacherType,
    required this.projectId,
    required this.projectTitle,
    required this.category,
    required this.c1,
    required this.c2,
    required this.c3,
    required this.c4,
    required this.c5,
    required this.total,
    required this.remarkC1,
    required this.remarkC2,
    required this.remarkC3,
    required this.remarkC4,
    required this.remarkC5,
    required this.overallRemark,
    required this.createdAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_id'] = Variable<String>(eventId);
    map['teacher_name'] = Variable<String>(teacherName);
    map['teacher_type'] = Variable<String>(teacherType);
    map['project_id'] = Variable<String>(projectId);
    map['project_title'] = Variable<String>(projectTitle);
    map['category'] = Variable<String>(category);
    map['c1'] = Variable<double>(c1);
    map['c2'] = Variable<double>(c2);
    map['c3'] = Variable<double>(c3);
    map['c4'] = Variable<double>(c4);
    map['c5'] = Variable<double>(c5);
    map['total'] = Variable<double>(total);
    map['remark_c1'] = Variable<String>(remarkC1);
    map['remark_c2'] = Variable<String>(remarkC2);
    map['remark_c3'] = Variable<String>(remarkC3);
    map['remark_c4'] = Variable<String>(remarkC4);
    map['remark_c5'] = Variable<String>(remarkC5);
    map['overall_remark'] = Variable<String>(overallRemark);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  ProjectMarksCompanion toCompanion(bool nullToAbsent) {
    return ProjectMarksCompanion(
      id: Value(id),
      eventId: Value(eventId),
      teacherName: Value(teacherName),
      teacherType: Value(teacherType),
      projectId: Value(projectId),
      projectTitle: Value(projectTitle),
      category: Value(category),
      c1: Value(c1),
      c2: Value(c2),
      c3: Value(c3),
      c4: Value(c4),
      c5: Value(c5),
      total: Value(total),
      remarkC1: Value(remarkC1),
      remarkC2: Value(remarkC2),
      remarkC3: Value(remarkC3),
      remarkC4: Value(remarkC4),
      remarkC5: Value(remarkC5),
      overallRemark: Value(overallRemark),
      createdAt: Value(createdAt),
      synced: Value(synced),
    );
  }

  factory ProjectMark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectMark(
      id: serializer.fromJson<int>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      teacherName: serializer.fromJson<String>(json['teacherName']),
      teacherType: serializer.fromJson<String>(json['teacherType']),
      projectId: serializer.fromJson<String>(json['projectId']),
      projectTitle: serializer.fromJson<String>(json['projectTitle']),
      category: serializer.fromJson<String>(json['category']),
      c1: serializer.fromJson<double>(json['c1']),
      c2: serializer.fromJson<double>(json['c2']),
      c3: serializer.fromJson<double>(json['c3']),
      c4: serializer.fromJson<double>(json['c4']),
      c5: serializer.fromJson<double>(json['c5']),
      total: serializer.fromJson<double>(json['total']),
      remarkC1: serializer.fromJson<String>(json['remarkC1']),
      remarkC2: serializer.fromJson<String>(json['remarkC2']),
      remarkC3: serializer.fromJson<String>(json['remarkC3']),
      remarkC4: serializer.fromJson<String>(json['remarkC4']),
      remarkC5: serializer.fromJson<String>(json['remarkC5']),
      overallRemark: serializer.fromJson<String>(json['overallRemark']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventId': serializer.toJson<String>(eventId),
      'teacherName': serializer.toJson<String>(teacherName),
      'teacherType': serializer.toJson<String>(teacherType),
      'projectId': serializer.toJson<String>(projectId),
      'projectTitle': serializer.toJson<String>(projectTitle),
      'category': serializer.toJson<String>(category),
      'c1': serializer.toJson<double>(c1),
      'c2': serializer.toJson<double>(c2),
      'c3': serializer.toJson<double>(c3),
      'c4': serializer.toJson<double>(c4),
      'c5': serializer.toJson<double>(c5),
      'total': serializer.toJson<double>(total),
      'remarkC1': serializer.toJson<String>(remarkC1),
      'remarkC2': serializer.toJson<String>(remarkC2),
      'remarkC3': serializer.toJson<String>(remarkC3),
      'remarkC4': serializer.toJson<String>(remarkC4),
      'remarkC5': serializer.toJson<String>(remarkC5),
      'overallRemark': serializer.toJson<String>(overallRemark),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  ProjectMark copyWith({
    int? id,
    String? eventId,
    String? teacherName,
    String? teacherType,
    String? projectId,
    String? projectTitle,
    String? category,
    double? c1,
    double? c2,
    double? c3,
    double? c4,
    double? c5,
    double? total,
    String? remarkC1,
    String? remarkC2,
    String? remarkC3,
    String? remarkC4,
    String? remarkC5,
    String? overallRemark,
    DateTime? createdAt,
    bool? synced,
  }) => ProjectMark(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    teacherName: teacherName ?? this.teacherName,
    teacherType: teacherType ?? this.teacherType,
    projectId: projectId ?? this.projectId,
    projectTitle: projectTitle ?? this.projectTitle,
    category: category ?? this.category,
    c1: c1 ?? this.c1,
    c2: c2 ?? this.c2,
    c3: c3 ?? this.c3,
    c4: c4 ?? this.c4,
    c5: c5 ?? this.c5,
    total: total ?? this.total,
    remarkC1: remarkC1 ?? this.remarkC1,
    remarkC2: remarkC2 ?? this.remarkC2,
    remarkC3: remarkC3 ?? this.remarkC3,
    remarkC4: remarkC4 ?? this.remarkC4,
    remarkC5: remarkC5 ?? this.remarkC5,
    overallRemark: overallRemark ?? this.overallRemark,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );
  ProjectMark copyWithCompanion(ProjectMarksCompanion data) {
    return ProjectMark(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      teacherName: data.teacherName.present
          ? data.teacherName.value
          : this.teacherName,
      teacherType: data.teacherType.present
          ? data.teacherType.value
          : this.teacherType,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      projectTitle: data.projectTitle.present
          ? data.projectTitle.value
          : this.projectTitle,
      category: data.category.present ? data.category.value : this.category,
      c1: data.c1.present ? data.c1.value : this.c1,
      c2: data.c2.present ? data.c2.value : this.c2,
      c3: data.c3.present ? data.c3.value : this.c3,
      c4: data.c4.present ? data.c4.value : this.c4,
      c5: data.c5.present ? data.c5.value : this.c5,
      total: data.total.present ? data.total.value : this.total,
      remarkC1: data.remarkC1.present ? data.remarkC1.value : this.remarkC1,
      remarkC2: data.remarkC2.present ? data.remarkC2.value : this.remarkC2,
      remarkC3: data.remarkC3.present ? data.remarkC3.value : this.remarkC3,
      remarkC4: data.remarkC4.present ? data.remarkC4.value : this.remarkC4,
      remarkC5: data.remarkC5.present ? data.remarkC5.value : this.remarkC5,
      overallRemark: data.overallRemark.present
          ? data.overallRemark.value
          : this.overallRemark,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectMark(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('teacherName: $teacherName, ')
          ..write('teacherType: $teacherType, ')
          ..write('projectId: $projectId, ')
          ..write('projectTitle: $projectTitle, ')
          ..write('category: $category, ')
          ..write('c1: $c1, ')
          ..write('c2: $c2, ')
          ..write('c3: $c3, ')
          ..write('c4: $c4, ')
          ..write('c5: $c5, ')
          ..write('total: $total, ')
          ..write('remarkC1: $remarkC1, ')
          ..write('remarkC2: $remarkC2, ')
          ..write('remarkC3: $remarkC3, ')
          ..write('remarkC4: $remarkC4, ')
          ..write('remarkC5: $remarkC5, ')
          ..write('overallRemark: $overallRemark, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    eventId,
    teacherName,
    teacherType,
    projectId,
    projectTitle,
    category,
    c1,
    c2,
    c3,
    c4,
    c5,
    total,
    remarkC1,
    remarkC2,
    remarkC3,
    remarkC4,
    remarkC5,
    overallRemark,
    createdAt,
    synced,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectMark &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.teacherName == this.teacherName &&
          other.teacherType == this.teacherType &&
          other.projectId == this.projectId &&
          other.projectTitle == this.projectTitle &&
          other.category == this.category &&
          other.c1 == this.c1 &&
          other.c2 == this.c2 &&
          other.c3 == this.c3 &&
          other.c4 == this.c4 &&
          other.c5 == this.c5 &&
          other.total == this.total &&
          other.remarkC1 == this.remarkC1 &&
          other.remarkC2 == this.remarkC2 &&
          other.remarkC3 == this.remarkC3 &&
          other.remarkC4 == this.remarkC4 &&
          other.remarkC5 == this.remarkC5 &&
          other.overallRemark == this.overallRemark &&
          other.createdAt == this.createdAt &&
          other.synced == this.synced);
}

class ProjectMarksCompanion extends UpdateCompanion<ProjectMark> {
  final Value<int> id;
  final Value<String> eventId;
  final Value<String> teacherName;
  final Value<String> teacherType;
  final Value<String> projectId;
  final Value<String> projectTitle;
  final Value<String> category;
  final Value<double> c1;
  final Value<double> c2;
  final Value<double> c3;
  final Value<double> c4;
  final Value<double> c5;
  final Value<double> total;
  final Value<String> remarkC1;
  final Value<String> remarkC2;
  final Value<String> remarkC3;
  final Value<String> remarkC4;
  final Value<String> remarkC5;
  final Value<String> overallRemark;
  final Value<DateTime> createdAt;
  final Value<bool> synced;
  const ProjectMarksCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.teacherName = const Value.absent(),
    this.teacherType = const Value.absent(),
    this.projectId = const Value.absent(),
    this.projectTitle = const Value.absent(),
    this.category = const Value.absent(),
    this.c1 = const Value.absent(),
    this.c2 = const Value.absent(),
    this.c3 = const Value.absent(),
    this.c4 = const Value.absent(),
    this.c5 = const Value.absent(),
    this.total = const Value.absent(),
    this.remarkC1 = const Value.absent(),
    this.remarkC2 = const Value.absent(),
    this.remarkC3 = const Value.absent(),
    this.remarkC4 = const Value.absent(),
    this.remarkC5 = const Value.absent(),
    this.overallRemark = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
  });
  ProjectMarksCompanion.insert({
    this.id = const Value.absent(),
    required String eventId,
    required String teacherName,
    this.teacherType = const Value.absent(),
    required String projectId,
    required String projectTitle,
    this.category = const Value.absent(),
    this.c1 = const Value.absent(),
    this.c2 = const Value.absent(),
    this.c3 = const Value.absent(),
    this.c4 = const Value.absent(),
    this.c5 = const Value.absent(),
    this.total = const Value.absent(),
    this.remarkC1 = const Value.absent(),
    this.remarkC2 = const Value.absent(),
    this.remarkC3 = const Value.absent(),
    this.remarkC4 = const Value.absent(),
    this.remarkC5 = const Value.absent(),
    this.overallRemark = const Value.absent(),
    required DateTime createdAt,
    this.synced = const Value.absent(),
  }) : eventId = Value(eventId),
       teacherName = Value(teacherName),
       projectId = Value(projectId),
       projectTitle = Value(projectTitle),
       createdAt = Value(createdAt);
  static Insertable<ProjectMark> custom({
    Expression<int>? id,
    Expression<String>? eventId,
    Expression<String>? teacherName,
    Expression<String>? teacherType,
    Expression<String>? projectId,
    Expression<String>? projectTitle,
    Expression<String>? category,
    Expression<double>? c1,
    Expression<double>? c2,
    Expression<double>? c3,
    Expression<double>? c4,
    Expression<double>? c5,
    Expression<double>? total,
    Expression<String>? remarkC1,
    Expression<String>? remarkC2,
    Expression<String>? remarkC3,
    Expression<String>? remarkC4,
    Expression<String>? remarkC5,
    Expression<String>? overallRemark,
    Expression<DateTime>? createdAt,
    Expression<bool>? synced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (teacherName != null) 'teacher_name': teacherName,
      if (teacherType != null) 'teacher_type': teacherType,
      if (projectId != null) 'project_id': projectId,
      if (projectTitle != null) 'project_title': projectTitle,
      if (category != null) 'category': category,
      if (c1 != null) 'c1': c1,
      if (c2 != null) 'c2': c2,
      if (c3 != null) 'c3': c3,
      if (c4 != null) 'c4': c4,
      if (c5 != null) 'c5': c5,
      if (total != null) 'total': total,
      if (remarkC1 != null) 'remark_c1': remarkC1,
      if (remarkC2 != null) 'remark_c2': remarkC2,
      if (remarkC3 != null) 'remark_c3': remarkC3,
      if (remarkC4 != null) 'remark_c4': remarkC4,
      if (remarkC5 != null) 'remark_c5': remarkC5,
      if (overallRemark != null) 'overall_remark': overallRemark,
      if (createdAt != null) 'created_at': createdAt,
      if (synced != null) 'synced': synced,
    });
  }

  ProjectMarksCompanion copyWith({
    Value<int>? id,
    Value<String>? eventId,
    Value<String>? teacherName,
    Value<String>? teacherType,
    Value<String>? projectId,
    Value<String>? projectTitle,
    Value<String>? category,
    Value<double>? c1,
    Value<double>? c2,
    Value<double>? c3,
    Value<double>? c4,
    Value<double>? c5,
    Value<double>? total,
    Value<String>? remarkC1,
    Value<String>? remarkC2,
    Value<String>? remarkC3,
    Value<String>? remarkC4,
    Value<String>? remarkC5,
    Value<String>? overallRemark,
    Value<DateTime>? createdAt,
    Value<bool>? synced,
  }) {
    return ProjectMarksCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      teacherName: teacherName ?? this.teacherName,
      teacherType: teacherType ?? this.teacherType,
      projectId: projectId ?? this.projectId,
      projectTitle: projectTitle ?? this.projectTitle,
      category: category ?? this.category,
      c1: c1 ?? this.c1,
      c2: c2 ?? this.c2,
      c3: c3 ?? this.c3,
      c4: c4 ?? this.c4,
      c5: c5 ?? this.c5,
      total: total ?? this.total,
      remarkC1: remarkC1 ?? this.remarkC1,
      remarkC2: remarkC2 ?? this.remarkC2,
      remarkC3: remarkC3 ?? this.remarkC3,
      remarkC4: remarkC4 ?? this.remarkC4,
      remarkC5: remarkC5 ?? this.remarkC5,
      overallRemark: overallRemark ?? this.overallRemark,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (teacherName.present) {
      map['teacher_name'] = Variable<String>(teacherName.value);
    }
    if (teacherType.present) {
      map['teacher_type'] = Variable<String>(teacherType.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (projectTitle.present) {
      map['project_title'] = Variable<String>(projectTitle.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (c1.present) {
      map['c1'] = Variable<double>(c1.value);
    }
    if (c2.present) {
      map['c2'] = Variable<double>(c2.value);
    }
    if (c3.present) {
      map['c3'] = Variable<double>(c3.value);
    }
    if (c4.present) {
      map['c4'] = Variable<double>(c4.value);
    }
    if (c5.present) {
      map['c5'] = Variable<double>(c5.value);
    }
    if (total.present) {
      map['total'] = Variable<double>(total.value);
    }
    if (remarkC1.present) {
      map['remark_c1'] = Variable<String>(remarkC1.value);
    }
    if (remarkC2.present) {
      map['remark_c2'] = Variable<String>(remarkC2.value);
    }
    if (remarkC3.present) {
      map['remark_c3'] = Variable<String>(remarkC3.value);
    }
    if (remarkC4.present) {
      map['remark_c4'] = Variable<String>(remarkC4.value);
    }
    if (remarkC5.present) {
      map['remark_c5'] = Variable<String>(remarkC5.value);
    }
    if (overallRemark.present) {
      map['overall_remark'] = Variable<String>(overallRemark.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectMarksCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('teacherName: $teacherName, ')
          ..write('teacherType: $teacherType, ')
          ..write('projectId: $projectId, ')
          ..write('projectTitle: $projectTitle, ')
          ..write('category: $category, ')
          ..write('c1: $c1, ')
          ..write('c2: $c2, ')
          ..write('c3: $c3, ')
          ..write('c4: $c4, ')
          ..write('c5: $c5, ')
          ..write('total: $total, ')
          ..write('remarkC1: $remarkC1, ')
          ..write('remarkC2: $remarkC2, ')
          ..write('remarkC3: $remarkC3, ')
          ..write('remarkC4: $remarkC4, ')
          ..write('remarkC5: $remarkC5, ')
          ..write('overallRemark: $overallRemark, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FeedbackEntriesTable feedbackEntries = $FeedbackEntriesTable(
    this,
  );
  late final $ProjectRatingsTable projectRatings = $ProjectRatingsTable(this);
  late final $ShowcaseProjectsTable showcaseProjects = $ShowcaseProjectsTable(
    this,
  );
  late final $ProjectMarksTable projectMarks = $ProjectMarksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    feedbackEntries,
    projectRatings,
    showcaseProjects,
    projectMarks,
  ];
}

typedef $$FeedbackEntriesTableCreateCompanionBuilder =
    FeedbackEntriesCompanion Function({
      Value<int> id,
      required String eventId,
      required String deviceId,
      required String sentiment,
      Value<String> note,
      required DateTime createdAt,
      Value<bool> synced,
    });
typedef $$FeedbackEntriesTableUpdateCompanionBuilder =
    FeedbackEntriesCompanion Function({
      Value<int> id,
      Value<String> eventId,
      Value<String> deviceId,
      Value<String> sentiment,
      Value<String> note,
      Value<DateTime> createdAt,
      Value<bool> synced,
    });

class $$FeedbackEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableFilterComposer({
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

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentiment => $composableBuilder(
    column: $table.sentiment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedbackEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentiment => $composableBuilder(
    column: $table.sentiment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedbackEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get sentiment =>
      $composableBuilder(column: $table.sentiment, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$FeedbackEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedbackEntriesTable,
          FeedbackEntry,
          $$FeedbackEntriesTableFilterComposer,
          $$FeedbackEntriesTableOrderingComposer,
          $$FeedbackEntriesTableAnnotationComposer,
          $$FeedbackEntriesTableCreateCompanionBuilder,
          $$FeedbackEntriesTableUpdateCompanionBuilder,
          (
            FeedbackEntry,
            BaseReferences<_$AppDatabase, $FeedbackEntriesTable, FeedbackEntry>,
          ),
          FeedbackEntry,
          PrefetchHooks Function()
        > {
  $$FeedbackEntriesTableTableManager(
    _$AppDatabase db,
    $FeedbackEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedbackEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedbackEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedbackEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> sentiment = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => FeedbackEntriesCompanion(
                id: id,
                eventId: eventId,
                deviceId: deviceId,
                sentiment: sentiment,
                note: note,
                createdAt: createdAt,
                synced: synced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventId,
                required String deviceId,
                required String sentiment,
                Value<String> note = const Value.absent(),
                required DateTime createdAt,
                Value<bool> synced = const Value.absent(),
              }) => FeedbackEntriesCompanion.insert(
                id: id,
                eventId: eventId,
                deviceId: deviceId,
                sentiment: sentiment,
                note: note,
                createdAt: createdAt,
                synced: synced,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeedbackEntriesTable, FeedbackEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FeedbackEntriesTable,
                    FeedbackEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedbackEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedbackEntriesTable,
      FeedbackEntry,
      $$FeedbackEntriesTableFilterComposer,
      $$FeedbackEntriesTableOrderingComposer,
      $$FeedbackEntriesTableAnnotationComposer,
      $$FeedbackEntriesTableCreateCompanionBuilder,
      $$FeedbackEntriesTableUpdateCompanionBuilder,
      (
        FeedbackEntry,
        BaseReferences<_$AppDatabase, $FeedbackEntriesTable, FeedbackEntry>,
      ),
      FeedbackEntry,
      PrefetchHooks Function()
    >;
typedef $$ProjectRatingsTableCreateCompanionBuilder =
    ProjectRatingsCompanion Function({
      Value<int> id,
      required String eventId,
      required String deviceId,
      required String projectId,
      required String projectTitle,
      required int score,
      required DateTime createdAt,
      Value<bool> synced,
    });
typedef $$ProjectRatingsTableUpdateCompanionBuilder =
    ProjectRatingsCompanion Function({
      Value<int> id,
      Value<String> eventId,
      Value<String> deviceId,
      Value<String> projectId,
      Value<String> projectTitle,
      Value<int> score,
      Value<DateTime> createdAt,
      Value<bool> synced,
    });

class $$ProjectRatingsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectRatingsTable> {
  $$ProjectRatingsTableFilterComposer({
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

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectRatingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectRatingsTable> {
  $$ProjectRatingsTableOrderingComposer({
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

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectRatingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectRatingsTable> {
  $$ProjectRatingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$ProjectRatingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectRatingsTable,
          ProjectRating,
          $$ProjectRatingsTableFilterComposer,
          $$ProjectRatingsTableOrderingComposer,
          $$ProjectRatingsTableAnnotationComposer,
          $$ProjectRatingsTableCreateCompanionBuilder,
          $$ProjectRatingsTableUpdateCompanionBuilder,
          (
            ProjectRating,
            BaseReferences<_$AppDatabase, $ProjectRatingsTable, ProjectRating>,
          ),
          ProjectRating,
          PrefetchHooks Function()
        > {
  $$ProjectRatingsTableTableManager(
    _$AppDatabase db,
    $ProjectRatingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectRatingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectRatingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectRatingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> projectTitle = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => ProjectRatingsCompanion(
                id: id,
                eventId: eventId,
                deviceId: deviceId,
                projectId: projectId,
                projectTitle: projectTitle,
                score: score,
                createdAt: createdAt,
                synced: synced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventId,
                required String deviceId,
                required String projectId,
                required String projectTitle,
                required int score,
                required DateTime createdAt,
                Value<bool> synced = const Value.absent(),
              }) => ProjectRatingsCompanion.insert(
                id: id,
                eventId: eventId,
                deviceId: deviceId,
                projectId: projectId,
                projectTitle: projectTitle,
                score: score,
                createdAt: createdAt,
                synced: synced,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectRatingsTable, ProjectRating>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProjectRatingsTable,
                    ProjectRating
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectRatingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectRatingsTable,
      ProjectRating,
      $$ProjectRatingsTableFilterComposer,
      $$ProjectRatingsTableOrderingComposer,
      $$ProjectRatingsTableAnnotationComposer,
      $$ProjectRatingsTableCreateCompanionBuilder,
      $$ProjectRatingsTableUpdateCompanionBuilder,
      (
        ProjectRating,
        BaseReferences<_$AppDatabase, $ProjectRatingsTable, ProjectRating>,
      ),
      ProjectRating,
      PrefetchHooks Function()
    >;
typedef $$ShowcaseProjectsTableCreateCompanionBuilder =
    ShowcaseProjectsCompanion Function({
      Value<int> id,
      required String projectId,
      required String title,
      required String track,
      Value<String> summary,
      Value<String> team,
      Value<String> booth,
      Value<String?> imageUrl,
      Value<String> techStackJson,
      Value<String> accentHex,
      Value<int> sortOrder,
      Value<bool> approved,
      required DateTime updatedAt,
    });
typedef $$ShowcaseProjectsTableUpdateCompanionBuilder =
    ShowcaseProjectsCompanion Function({
      Value<int> id,
      Value<String> projectId,
      Value<String> title,
      Value<String> track,
      Value<String> summary,
      Value<String> team,
      Value<String> booth,
      Value<String?> imageUrl,
      Value<String> techStackJson,
      Value<String> accentHex,
      Value<int> sortOrder,
      Value<bool> approved,
      Value<DateTime> updatedAt,
    });

class $$ShowcaseProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ShowcaseProjectsTable> {
  $$ShowcaseProjectsTableFilterComposer({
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

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get track => $composableBuilder(
    column: $table.track,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get team => $composableBuilder(
    column: $table.team,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get booth => $composableBuilder(
    column: $table.booth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get techStackJson => $composableBuilder(
    column: $table.techStackJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentHex => $composableBuilder(
    column: $table.accentHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get approved => $composableBuilder(
    column: $table.approved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShowcaseProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShowcaseProjectsTable> {
  $$ShowcaseProjectsTableOrderingComposer({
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

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get track => $composableBuilder(
    column: $table.track,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get team => $composableBuilder(
    column: $table.team,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get booth => $composableBuilder(
    column: $table.booth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get techStackJson => $composableBuilder(
    column: $table.techStackJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentHex => $composableBuilder(
    column: $table.accentHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get approved => $composableBuilder(
    column: $table.approved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShowcaseProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShowcaseProjectsTable> {
  $$ShowcaseProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get track =>
      $composableBuilder(column: $table.track, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get team =>
      $composableBuilder(column: $table.team, builder: (column) => column);

  GeneratedColumn<String> get booth =>
      $composableBuilder(column: $table.booth, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get techStackJson => $composableBuilder(
    column: $table.techStackJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accentHex =>
      $composableBuilder(column: $table.accentHex, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get approved =>
      $composableBuilder(column: $table.approved, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ShowcaseProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShowcaseProjectsTable,
          ShowcaseProjectRow,
          $$ShowcaseProjectsTableFilterComposer,
          $$ShowcaseProjectsTableOrderingComposer,
          $$ShowcaseProjectsTableAnnotationComposer,
          $$ShowcaseProjectsTableCreateCompanionBuilder,
          $$ShowcaseProjectsTableUpdateCompanionBuilder,
          (
            ShowcaseProjectRow,
            BaseReferences<
              _$AppDatabase,
              $ShowcaseProjectsTable,
              ShowcaseProjectRow
            >,
          ),
          ShowcaseProjectRow,
          PrefetchHooks Function()
        > {
  $$ShowcaseProjectsTableTableManager(
    _$AppDatabase db,
    $ShowcaseProjectsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShowcaseProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShowcaseProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShowcaseProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> track = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> team = const Value.absent(),
                Value<String> booth = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String> techStackJson = const Value.absent(),
                Value<String> accentHex = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> approved = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ShowcaseProjectsCompanion(
                id: id,
                projectId: projectId,
                title: title,
                track: track,
                summary: summary,
                team: team,
                booth: booth,
                imageUrl: imageUrl,
                techStackJson: techStackJson,
                accentHex: accentHex,
                sortOrder: sortOrder,
                approved: approved,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String projectId,
                required String title,
                required String track,
                Value<String> summary = const Value.absent(),
                Value<String> team = const Value.absent(),
                Value<String> booth = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String> techStackJson = const Value.absent(),
                Value<String> accentHex = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> approved = const Value.absent(),
                required DateTime updatedAt,
              }) => ShowcaseProjectsCompanion.insert(
                id: id,
                projectId: projectId,
                title: title,
                track: track,
                summary: summary,
                team: team,
                booth: booth,
                imageUrl: imageUrl,
                techStackJson: techStackJson,
                accentHex: accentHex,
                sortOrder: sortOrder,
                approved: approved,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShowcaseProjectsTable, ShowcaseProjectRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ShowcaseProjectsTable,
                    ShowcaseProjectRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShowcaseProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShowcaseProjectsTable,
      ShowcaseProjectRow,
      $$ShowcaseProjectsTableFilterComposer,
      $$ShowcaseProjectsTableOrderingComposer,
      $$ShowcaseProjectsTableAnnotationComposer,
      $$ShowcaseProjectsTableCreateCompanionBuilder,
      $$ShowcaseProjectsTableUpdateCompanionBuilder,
      (
        ShowcaseProjectRow,
        BaseReferences<
          _$AppDatabase,
          $ShowcaseProjectsTable,
          ShowcaseProjectRow
        >,
      ),
      ShowcaseProjectRow,
      PrefetchHooks Function()
    >;
typedef $$ProjectMarksTableCreateCompanionBuilder =
    ProjectMarksCompanion Function({
      Value<int> id,
      required String eventId,
      required String teacherName,
      Value<String> teacherType,
      required String projectId,
      required String projectTitle,
      Value<String> category,
      Value<double> c1,
      Value<double> c2,
      Value<double> c3,
      Value<double> c4,
      Value<double> c5,
      Value<double> total,
      Value<String> remarkC1,
      Value<String> remarkC2,
      Value<String> remarkC3,
      Value<String> remarkC4,
      Value<String> remarkC5,
      Value<String> overallRemark,
      required DateTime createdAt,
      Value<bool> synced,
    });
typedef $$ProjectMarksTableUpdateCompanionBuilder =
    ProjectMarksCompanion Function({
      Value<int> id,
      Value<String> eventId,
      Value<String> teacherName,
      Value<String> teacherType,
      Value<String> projectId,
      Value<String> projectTitle,
      Value<String> category,
      Value<double> c1,
      Value<double> c2,
      Value<double> c3,
      Value<double> c4,
      Value<double> c5,
      Value<double> total,
      Value<String> remarkC1,
      Value<String> remarkC2,
      Value<String> remarkC3,
      Value<String> remarkC4,
      Value<String> remarkC5,
      Value<String> overallRemark,
      Value<DateTime> createdAt,
      Value<bool> synced,
    });

class $$ProjectMarksTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectMarksTable> {
  $$ProjectMarksTableFilterComposer({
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

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teacherName => $composableBuilder(
    column: $table.teacherName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teacherType => $composableBuilder(
    column: $table.teacherType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get c1 => $composableBuilder(
    column: $table.c1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get c2 => $composableBuilder(
    column: $table.c2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get c3 => $composableBuilder(
    column: $table.c3,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get c4 => $composableBuilder(
    column: $table.c4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get c5 => $composableBuilder(
    column: $table.c5,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remarkC1 => $composableBuilder(
    column: $table.remarkC1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remarkC2 => $composableBuilder(
    column: $table.remarkC2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remarkC3 => $composableBuilder(
    column: $table.remarkC3,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remarkC4 => $composableBuilder(
    column: $table.remarkC4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remarkC5 => $composableBuilder(
    column: $table.remarkC5,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overallRemark => $composableBuilder(
    column: $table.overallRemark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectMarksTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectMarksTable> {
  $$ProjectMarksTableOrderingComposer({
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

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teacherName => $composableBuilder(
    column: $table.teacherName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teacherType => $composableBuilder(
    column: $table.teacherType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get c1 => $composableBuilder(
    column: $table.c1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get c2 => $composableBuilder(
    column: $table.c2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get c3 => $composableBuilder(
    column: $table.c3,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get c4 => $composableBuilder(
    column: $table.c4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get c5 => $composableBuilder(
    column: $table.c5,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remarkC1 => $composableBuilder(
    column: $table.remarkC1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remarkC2 => $composableBuilder(
    column: $table.remarkC2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remarkC3 => $composableBuilder(
    column: $table.remarkC3,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remarkC4 => $composableBuilder(
    column: $table.remarkC4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remarkC5 => $composableBuilder(
    column: $table.remarkC5,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overallRemark => $composableBuilder(
    column: $table.overallRemark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectMarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectMarksTable> {
  $$ProjectMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get teacherName => $composableBuilder(
    column: $table.teacherName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get teacherType => $composableBuilder(
    column: $table.teacherType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get projectTitle => $composableBuilder(
    column: $table.projectTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get c1 =>
      $composableBuilder(column: $table.c1, builder: (column) => column);

  GeneratedColumn<double> get c2 =>
      $composableBuilder(column: $table.c2, builder: (column) => column);

  GeneratedColumn<double> get c3 =>
      $composableBuilder(column: $table.c3, builder: (column) => column);

  GeneratedColumn<double> get c4 =>
      $composableBuilder(column: $table.c4, builder: (column) => column);

  GeneratedColumn<double> get c5 =>
      $composableBuilder(column: $table.c5, builder: (column) => column);

  GeneratedColumn<double> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get remarkC1 =>
      $composableBuilder(column: $table.remarkC1, builder: (column) => column);

  GeneratedColumn<String> get remarkC2 =>
      $composableBuilder(column: $table.remarkC2, builder: (column) => column);

  GeneratedColumn<String> get remarkC3 =>
      $composableBuilder(column: $table.remarkC3, builder: (column) => column);

  GeneratedColumn<String> get remarkC4 =>
      $composableBuilder(column: $table.remarkC4, builder: (column) => column);

  GeneratedColumn<String> get remarkC5 =>
      $composableBuilder(column: $table.remarkC5, builder: (column) => column);

  GeneratedColumn<String> get overallRemark => $composableBuilder(
    column: $table.overallRemark,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$ProjectMarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectMarksTable,
          ProjectMark,
          $$ProjectMarksTableFilterComposer,
          $$ProjectMarksTableOrderingComposer,
          $$ProjectMarksTableAnnotationComposer,
          $$ProjectMarksTableCreateCompanionBuilder,
          $$ProjectMarksTableUpdateCompanionBuilder,
          (
            ProjectMark,
            BaseReferences<_$AppDatabase, $ProjectMarksTable, ProjectMark>,
          ),
          ProjectMark,
          PrefetchHooks Function()
        > {
  $$ProjectMarksTableTableManager(_$AppDatabase db, $ProjectMarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> teacherName = const Value.absent(),
                Value<String> teacherType = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> projectTitle = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> c1 = const Value.absent(),
                Value<double> c2 = const Value.absent(),
                Value<double> c3 = const Value.absent(),
                Value<double> c4 = const Value.absent(),
                Value<double> c5 = const Value.absent(),
                Value<double> total = const Value.absent(),
                Value<String> remarkC1 = const Value.absent(),
                Value<String> remarkC2 = const Value.absent(),
                Value<String> remarkC3 = const Value.absent(),
                Value<String> remarkC4 = const Value.absent(),
                Value<String> remarkC5 = const Value.absent(),
                Value<String> overallRemark = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => ProjectMarksCompanion(
                id: id,
                eventId: eventId,
                teacherName: teacherName,
                teacherType: teacherType,
                projectId: projectId,
                projectTitle: projectTitle,
                category: category,
                c1: c1,
                c2: c2,
                c3: c3,
                c4: c4,
                c5: c5,
                total: total,
                remarkC1: remarkC1,
                remarkC2: remarkC2,
                remarkC3: remarkC3,
                remarkC4: remarkC4,
                remarkC5: remarkC5,
                overallRemark: overallRemark,
                createdAt: createdAt,
                synced: synced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventId,
                required String teacherName,
                Value<String> teacherType = const Value.absent(),
                required String projectId,
                required String projectTitle,
                Value<String> category = const Value.absent(),
                Value<double> c1 = const Value.absent(),
                Value<double> c2 = const Value.absent(),
                Value<double> c3 = const Value.absent(),
                Value<double> c4 = const Value.absent(),
                Value<double> c5 = const Value.absent(),
                Value<double> total = const Value.absent(),
                Value<String> remarkC1 = const Value.absent(),
                Value<String> remarkC2 = const Value.absent(),
                Value<String> remarkC3 = const Value.absent(),
                Value<String> remarkC4 = const Value.absent(),
                Value<String> remarkC5 = const Value.absent(),
                Value<String> overallRemark = const Value.absent(),
                required DateTime createdAt,
                Value<bool> synced = const Value.absent(),
              }) => ProjectMarksCompanion.insert(
                id: id,
                eventId: eventId,
                teacherName: teacherName,
                teacherType: teacherType,
                projectId: projectId,
                projectTitle: projectTitle,
                category: category,
                c1: c1,
                c2: c2,
                c3: c3,
                c4: c4,
                c5: c5,
                total: total,
                remarkC1: remarkC1,
                remarkC2: remarkC2,
                remarkC3: remarkC3,
                remarkC4: remarkC4,
                remarkC5: remarkC5,
                overallRemark: overallRemark,
                createdAt: createdAt,
                synced: synced,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectMarksTable, ProjectMark>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProjectMarksTable,
                    ProjectMark
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectMarksTable,
      ProjectMark,
      $$ProjectMarksTableFilterComposer,
      $$ProjectMarksTableOrderingComposer,
      $$ProjectMarksTableAnnotationComposer,
      $$ProjectMarksTableCreateCompanionBuilder,
      $$ProjectMarksTableUpdateCompanionBuilder,
      (
        ProjectMark,
        BaseReferences<_$AppDatabase, $ProjectMarksTable, ProjectMark>,
      ),
      ProjectMark,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FeedbackEntriesTableTableManager get feedbackEntries =>
      $$FeedbackEntriesTableTableManager(_db, _db.feedbackEntries);
  $$ProjectRatingsTableTableManager get projectRatings =>
      $$ProjectRatingsTableTableManager(_db, _db.projectRatings);
  $$ShowcaseProjectsTableTableManager get showcaseProjects =>
      $$ShowcaseProjectsTableTableManager(_db, _db.showcaseProjects);
  $$ProjectMarksTableTableManager get projectMarks =>
      $$ProjectMarksTableTableManager(_db, _db.projectMarks);
}
