// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SchoolYearsTableTable extends SchoolYearsTable
    with TableInfo<$SchoolYearsTableTable, SchoolYearsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchoolYearsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    startDate,
    endDate,
    archivedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'school_years_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SchoolYearsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SchoolYearsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SchoolYearsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SchoolYearsTableTable createAlias(String alias) {
    return $SchoolYearsTableTable(attachedDatabase, alias);
  }
}

class SchoolYearsTableData extends DataClass
    implements Insertable<SchoolYearsTableData> {
  final int id;
  final String label;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? archivedAt;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const SchoolYearsTableData({
    required this.id,
    required this.label,
    required this.startDate,
    required this.endDate,
    this.archivedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SchoolYearsTableCompanion toCompanion(bool nullToAbsent) {
    return SchoolYearsTableCompanion(
      id: Value(id),
      label: Value(label),
      startDate: Value(startDate),
      endDate: Value(endDate),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SchoolYearsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SchoolYearsTableData(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SchoolYearsTableData copyWith({
    int? id,
    String? label,
    DateTime? startDate,
    DateTime? endDate,
    Value<DateTime?> archivedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SchoolYearsTableData(
    id: id ?? this.id,
    label: label ?? this.label,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SchoolYearsTableData copyWithCompanion(SchoolYearsTableCompanion data) {
    return SchoolYearsTableData(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SchoolYearsTableData(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    startDate,
    endDate,
    archivedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SchoolYearsTableData &&
          other.id == this.id &&
          other.label == this.label &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.archivedAt == this.archivedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SchoolYearsTableCompanion extends UpdateCompanion<SchoolYearsTableData> {
  final Value<int> id;
  final Value<String> label;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<DateTime?> archivedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SchoolYearsTableCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SchoolYearsTableCompanion.insert({
    this.id = const Value.absent(),
    required String label,
    required DateTime startDate,
    required DateTime endDate,
    this.archivedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : label = Value(label),
       startDate = Value(startDate),
       endDate = Value(endDate);
  static Insertable<SchoolYearsTableData> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<DateTime>? archivedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SchoolYearsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
    Value<DateTime?>? archivedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SchoolYearsTableCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      archivedAt: archivedAt ?? this.archivedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchoolYearsTableCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $GroupsTableTable extends GroupsTable
    with TableInfo<$GroupsTableTable, GroupsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroupsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#FF1E88E5'),
  );
  static const VerificationMeta _gradeScaleJsonMeta = const VerificationMeta(
    'gradeScaleJson',
  );
  @override
  late final GeneratedColumn<String> gradeScaleJson = GeneratedColumn<String>(
    'grade_scale_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('["1","2","3","4","5","6"]'),
  );
  static const VerificationMeta _gradeCategoriesJsonMeta =
      const VerificationMeta('gradeCategoriesJson');
  @override
  late final GeneratedColumn<String> gradeCategoriesJson =
      GeneratedColumn<String>(
        'grade_categories_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(
          '[{"id":"sonstige-mitarbeit","name":"Sonstige Mitarbeit","weight":1.0,"color":"#FF1E88E5"},{"id":"klassenarbeit","name":"Klassenarbeit","weight":3.0,"color":"#FF8E24AA"},{"id":"praesentation","name":"Präsentation","weight":2.0,"color":"#FF00897B"}]',
        ),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schoolYearIdMeta = const VerificationMeta(
    'schoolYearId',
  );
  @override
  late final GeneratedColumn<int> schoolYearId = GeneratedColumn<int>(
    'school_year_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_years_table (id) ON DELETE SET NULL',
    ),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _webuntisKlasseIdMeta = const VerificationMeta(
    'webuntisKlasseId',
  );
  @override
  late final GeneratedColumn<int> webuntisKlasseId = GeneratedColumn<int>(
    'webuntis_klasse_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _webuntisLessonIdsMeta = const VerificationMeta(
    'webuntisLessonIds',
  );
  @override
  late final GeneratedColumn<String> webuntisLessonIds =
      GeneratedColumn<String>(
        'webuntis_lesson_ids',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    colorHex,
    gradeScaleJson,
    gradeCategoriesJson,
    createdAt,
    archivedAt,
    schoolYearId,
    updatedAt,
    webuntisKlasseId,
    webuntisLessonIds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'groups_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<GroupsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('grade_scale_json')) {
      context.handle(
        _gradeScaleJsonMeta,
        gradeScaleJson.isAcceptableOrUnknown(
          data['grade_scale_json']!,
          _gradeScaleJsonMeta,
        ),
      );
    }
    if (data.containsKey('grade_categories_json')) {
      context.handle(
        _gradeCategoriesJsonMeta,
        gradeCategoriesJson.isAcceptableOrUnknown(
          data['grade_categories_json']!,
          _gradeCategoriesJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('school_year_id')) {
      context.handle(
        _schoolYearIdMeta,
        schoolYearId.isAcceptableOrUnknown(
          data['school_year_id']!,
          _schoolYearIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('webuntis_klasse_id')) {
      context.handle(
        _webuntisKlasseIdMeta,
        webuntisKlasseId.isAcceptableOrUnknown(
          data['webuntis_klasse_id']!,
          _webuntisKlasseIdMeta,
        ),
      );
    }
    if (data.containsKey('webuntis_lesson_ids')) {
      context.handle(
        _webuntisLessonIdsMeta,
        webuntisLessonIds.isAcceptableOrUnknown(
          data['webuntis_lesson_ids']!,
          _webuntisLessonIdsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GroupsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroupsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      gradeScaleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_scale_json'],
      )!,
      gradeCategoriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_categories_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      schoolYearId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}school_year_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      webuntisKlasseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}webuntis_klasse_id'],
      ),
      webuntisLessonIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}webuntis_lesson_ids'],
      ),
    );
  }

  @override
  $GroupsTableTable createAlias(String alias) {
    return $GroupsTableTable(attachedDatabase, alias);
  }
}

class GroupsTableData extends DataClass implements Insertable<GroupsTableData> {
  final int id;
  final String name;
  final String colorHex;
  final String gradeScaleJson;
  final String gradeCategoriesJson;
  final DateTime createdAt;
  final DateTime? archivedAt;
  final int? schoolYearId;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;

  /// The id of the WebUntis class ("Klasse") this group was imported from.
  ///
  /// Kept so a later student or attendance sync knows which class register to
  /// read without asking the teacher to pick it again. `null` for groups that
  /// were created by hand.
  final int? webuntisKlasseId;

  /// The WebUntis lesson ids ("Unterricht") of the course this group stands
  /// for, comma-separated.
  ///
  /// A course, unlike a class, can hold part of one class or students of
  /// several, and its register lists exactly its own students. Takes
  /// precedence over [webuntisKlasseId]. `null` for groups not linked to a
  /// course.
  final String? webuntisLessonIds;
  const GroupsTableData({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.gradeScaleJson,
    required this.gradeCategoriesJson,
    required this.createdAt,
    this.archivedAt,
    this.schoolYearId,
    required this.updatedAt,
    this.webuntisKlasseId,
    this.webuntisLessonIds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<String>(colorHex);
    map['grade_scale_json'] = Variable<String>(gradeScaleJson);
    map['grade_categories_json'] = Variable<String>(gradeCategoriesJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    if (!nullToAbsent || schoolYearId != null) {
      map['school_year_id'] = Variable<int>(schoolYearId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || webuntisKlasseId != null) {
      map['webuntis_klasse_id'] = Variable<int>(webuntisKlasseId);
    }
    if (!nullToAbsent || webuntisLessonIds != null) {
      map['webuntis_lesson_ids'] = Variable<String>(webuntisLessonIds);
    }
    return map;
  }

  GroupsTableCompanion toCompanion(bool nullToAbsent) {
    return GroupsTableCompanion(
      id: Value(id),
      name: Value(name),
      colorHex: Value(colorHex),
      gradeScaleJson: Value(gradeScaleJson),
      gradeCategoriesJson: Value(gradeCategoriesJson),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      schoolYearId: schoolYearId == null && nullToAbsent
          ? const Value.absent()
          : Value(schoolYearId),
      updatedAt: Value(updatedAt),
      webuntisKlasseId: webuntisKlasseId == null && nullToAbsent
          ? const Value.absent()
          : Value(webuntisKlasseId),
      webuntisLessonIds: webuntisLessonIds == null && nullToAbsent
          ? const Value.absent()
          : Value(webuntisLessonIds),
    );
  }

  factory GroupsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroupsTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      gradeScaleJson: serializer.fromJson<String>(json['gradeScaleJson']),
      gradeCategoriesJson: serializer.fromJson<String>(
        json['gradeCategoriesJson'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      schoolYearId: serializer.fromJson<int?>(json['schoolYearId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      webuntisKlasseId: serializer.fromJson<int?>(json['webuntisKlasseId']),
      webuntisLessonIds: serializer.fromJson<String?>(
        json['webuntisLessonIds'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<String>(colorHex),
      'gradeScaleJson': serializer.toJson<String>(gradeScaleJson),
      'gradeCategoriesJson': serializer.toJson<String>(gradeCategoriesJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'schoolYearId': serializer.toJson<int?>(schoolYearId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'webuntisKlasseId': serializer.toJson<int?>(webuntisKlasseId),
      'webuntisLessonIds': serializer.toJson<String?>(webuntisLessonIds),
    };
  }

  GroupsTableData copyWith({
    int? id,
    String? name,
    String? colorHex,
    String? gradeScaleJson,
    String? gradeCategoriesJson,
    DateTime? createdAt,
    Value<DateTime?> archivedAt = const Value.absent(),
    Value<int?> schoolYearId = const Value.absent(),
    DateTime? updatedAt,
    Value<int?> webuntisKlasseId = const Value.absent(),
    Value<String?> webuntisLessonIds = const Value.absent(),
  }) => GroupsTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    gradeScaleJson: gradeScaleJson ?? this.gradeScaleJson,
    gradeCategoriesJson: gradeCategoriesJson ?? this.gradeCategoriesJson,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    schoolYearId: schoolYearId.present ? schoolYearId.value : this.schoolYearId,
    updatedAt: updatedAt ?? this.updatedAt,
    webuntisKlasseId: webuntisKlasseId.present
        ? webuntisKlasseId.value
        : this.webuntisKlasseId,
    webuntisLessonIds: webuntisLessonIds.present
        ? webuntisLessonIds.value
        : this.webuntisLessonIds,
  );
  GroupsTableData copyWithCompanion(GroupsTableCompanion data) {
    return GroupsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      gradeScaleJson: data.gradeScaleJson.present
          ? data.gradeScaleJson.value
          : this.gradeScaleJson,
      gradeCategoriesJson: data.gradeCategoriesJson.present
          ? data.gradeCategoriesJson.value
          : this.gradeCategoriesJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      schoolYearId: data.schoolYearId.present
          ? data.schoolYearId.value
          : this.schoolYearId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      webuntisKlasseId: data.webuntisKlasseId.present
          ? data.webuntisKlasseId.value
          : this.webuntisKlasseId,
      webuntisLessonIds: data.webuntisLessonIds.present
          ? data.webuntisLessonIds.value
          : this.webuntisLessonIds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroupsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('gradeScaleJson: $gradeScaleJson, ')
          ..write('gradeCategoriesJson: $gradeCategoriesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('schoolYearId: $schoolYearId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('webuntisKlasseId: $webuntisKlasseId, ')
          ..write('webuntisLessonIds: $webuntisLessonIds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    colorHex,
    gradeScaleJson,
    gradeCategoriesJson,
    createdAt,
    archivedAt,
    schoolYearId,
    updatedAt,
    webuntisKlasseId,
    webuntisLessonIds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroupsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.gradeScaleJson == this.gradeScaleJson &&
          other.gradeCategoriesJson == this.gradeCategoriesJson &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt &&
          other.schoolYearId == this.schoolYearId &&
          other.updatedAt == this.updatedAt &&
          other.webuntisKlasseId == this.webuntisKlasseId &&
          other.webuntisLessonIds == this.webuntisLessonIds);
}

class GroupsTableCompanion extends UpdateCompanion<GroupsTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> colorHex;
  final Value<String> gradeScaleJson;
  final Value<String> gradeCategoriesJson;
  final Value<DateTime> createdAt;
  final Value<DateTime?> archivedAt;
  final Value<int?> schoolYearId;
  final Value<DateTime> updatedAt;
  final Value<int?> webuntisKlasseId;
  final Value<String?> webuntisLessonIds;
  const GroupsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.gradeScaleJson = const Value.absent(),
    this.gradeCategoriesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.schoolYearId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.webuntisKlasseId = const Value.absent(),
    this.webuntisLessonIds = const Value.absent(),
  });
  GroupsTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.colorHex = const Value.absent(),
    this.gradeScaleJson = const Value.absent(),
    this.gradeCategoriesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.schoolYearId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.webuntisKlasseId = const Value.absent(),
    this.webuntisLessonIds = const Value.absent(),
  }) : name = Value(name);
  static Insertable<GroupsTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? colorHex,
    Expression<String>? gradeScaleJson,
    Expression<String>? gradeCategoriesJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? archivedAt,
    Expression<int>? schoolYearId,
    Expression<DateTime>? updatedAt,
    Expression<int>? webuntisKlasseId,
    Expression<String>? webuntisLessonIds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (gradeScaleJson != null) 'grade_scale_json': gradeScaleJson,
      if (gradeCategoriesJson != null)
        'grade_categories_json': gradeCategoriesJson,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (schoolYearId != null) 'school_year_id': schoolYearId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (webuntisKlasseId != null) 'webuntis_klasse_id': webuntisKlasseId,
      if (webuntisLessonIds != null) 'webuntis_lesson_ids': webuntisLessonIds,
    });
  }

  GroupsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? colorHex,
    Value<String>? gradeScaleJson,
    Value<String>? gradeCategoriesJson,
    Value<DateTime>? createdAt,
    Value<DateTime?>? archivedAt,
    Value<int?>? schoolYearId,
    Value<DateTime>? updatedAt,
    Value<int?>? webuntisKlasseId,
    Value<String?>? webuntisLessonIds,
  }) {
    return GroupsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      gradeScaleJson: gradeScaleJson ?? this.gradeScaleJson,
      gradeCategoriesJson: gradeCategoriesJson ?? this.gradeCategoriesJson,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
      schoolYearId: schoolYearId ?? this.schoolYearId,
      updatedAt: updatedAt ?? this.updatedAt,
      webuntisKlasseId: webuntisKlasseId ?? this.webuntisKlasseId,
      webuntisLessonIds: webuntisLessonIds ?? this.webuntisLessonIds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (gradeScaleJson.present) {
      map['grade_scale_json'] = Variable<String>(gradeScaleJson.value);
    }
    if (gradeCategoriesJson.present) {
      map['grade_categories_json'] = Variable<String>(
        gradeCategoriesJson.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (schoolYearId.present) {
      map['school_year_id'] = Variable<int>(schoolYearId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (webuntisKlasseId.present) {
      map['webuntis_klasse_id'] = Variable<int>(webuntisKlasseId.value);
    }
    if (webuntisLessonIds.present) {
      map['webuntis_lesson_ids'] = Variable<String>(webuntisLessonIds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('gradeScaleJson: $gradeScaleJson, ')
          ..write('gradeCategoriesJson: $gradeCategoriesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('schoolYearId: $schoolYearId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('webuntisKlasseId: $webuntisKlasseId, ')
          ..write('webuntisLessonIds: $webuntisLessonIds')
          ..write(')'))
        .toString();
  }
}

class $StudentsTableTable extends StudentsTable
    with TableInfo<$StudentsTableTable, StudentsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _callNameMeta = const VerificationMeta(
    'callName',
  );
  @override
  late final GeneratedColumn<String> callName = GeneratedColumn<String>(
    'call_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _originNoteMeta = const VerificationMeta(
    'originNote',
  );
  @override
  late final GeneratedColumn<String> originNote = GeneratedColumn<String>(
    'origin_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _avatarJsonMeta = const VerificationMeta(
    'avatarJson',
  );
  @override
  late final GeneratedColumn<String> avatarJson = GeneratedColumn<String>(
    'avatar_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seatIndexMeta = const VerificationMeta(
    'seatIndex',
  );
  @override
  late final GeneratedColumn<int> seatIndex = GeneratedColumn<int>(
    'seat_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _webuntisStudentIdMeta = const VerificationMeta(
    'webuntisStudentId',
  );
  @override
  late final GeneratedColumn<int> webuntisStudentId = GeneratedColumn<int>(
    'webuntis_student_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    firstName,
    lastName,
    callName,
    groupId,
    originNote,
    createdAt,
    avatarJson,
    seatIndex,
    updatedAt,
    webuntisStudentId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'students_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    } else if (isInserting) {
      context.missing(_lastNameMeta);
    }
    if (data.containsKey('call_name')) {
      context.handle(
        _callNameMeta,
        callName.isAcceptableOrUnknown(data['call_name']!, _callNameMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('origin_note')) {
      context.handle(
        _originNoteMeta,
        originNote.isAcceptableOrUnknown(data['origin_note']!, _originNoteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('avatar_json')) {
      context.handle(
        _avatarJsonMeta,
        avatarJson.isAcceptableOrUnknown(data['avatar_json']!, _avatarJsonMeta),
      );
    }
    if (data.containsKey('seat_index')) {
      context.handle(
        _seatIndexMeta,
        seatIndex.isAcceptableOrUnknown(data['seat_index']!, _seatIndexMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('webuntis_student_id')) {
      context.handle(
        _webuntisStudentIdMeta,
        webuntisStudentId.isAcceptableOrUnknown(
          data['webuntis_student_id']!,
          _webuntisStudentIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudentsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      )!,
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      )!,
      callName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}call_name'],
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      originNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      avatarJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_json'],
      ),
      seatIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seat_index'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      webuntisStudentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}webuntis_student_id'],
      ),
    );
  }

  @override
  $StudentsTableTable createAlias(String alias) {
    return $StudentsTableTable(attachedDatabase, alias);
  }
}

class StudentsTableData extends DataClass
    implements Insertable<StudentsTableData> {
  final int id;
  final String firstName;
  final String lastName;

  /// Informal name a teacher actually calls the student by (German
  /// "Rufname"), shown instead of [firstName] wherever the surname is
  /// still displayed alongside it. `null` means "same as firstName".
  final String? callName;
  final int groupId;
  final String? originNote;
  final DateTime createdAt;
  final String? avatarJson;
  final int? seatIndex;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;

  /// The id this student has in WebUntis.
  ///
  /// This is what makes an attendance sync stable: absences come back keyed by
  /// WebUntis student id, and matching those on names alone would break on
  /// every marriage, umlaut and spelling correction. `null` for students that
  /// were not imported from WebUntis.
  final int? webuntisStudentId;
  const StudentsTableData({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.callName,
    required this.groupId,
    this.originNote,
    required this.createdAt,
    this.avatarJson,
    this.seatIndex,
    required this.updatedAt,
    this.webuntisStudentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    if (!nullToAbsent || callName != null) {
      map['call_name'] = Variable<String>(callName);
    }
    map['group_id'] = Variable<int>(groupId);
    if (!nullToAbsent || originNote != null) {
      map['origin_note'] = Variable<String>(originNote);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || avatarJson != null) {
      map['avatar_json'] = Variable<String>(avatarJson);
    }
    if (!nullToAbsent || seatIndex != null) {
      map['seat_index'] = Variable<int>(seatIndex);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || webuntisStudentId != null) {
      map['webuntis_student_id'] = Variable<int>(webuntisStudentId);
    }
    return map;
  }

  StudentsTableCompanion toCompanion(bool nullToAbsent) {
    return StudentsTableCompanion(
      id: Value(id),
      firstName: Value(firstName),
      lastName: Value(lastName),
      callName: callName == null && nullToAbsent
          ? const Value.absent()
          : Value(callName),
      groupId: Value(groupId),
      originNote: originNote == null && nullToAbsent
          ? const Value.absent()
          : Value(originNote),
      createdAt: Value(createdAt),
      avatarJson: avatarJson == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarJson),
      seatIndex: seatIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(seatIndex),
      updatedAt: Value(updatedAt),
      webuntisStudentId: webuntisStudentId == null && nullToAbsent
          ? const Value.absent()
          : Value(webuntisStudentId),
    );
  }

  factory StudentsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentsTableData(
      id: serializer.fromJson<int>(json['id']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      callName: serializer.fromJson<String?>(json['callName']),
      groupId: serializer.fromJson<int>(json['groupId']),
      originNote: serializer.fromJson<String?>(json['originNote']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      avatarJson: serializer.fromJson<String?>(json['avatarJson']),
      seatIndex: serializer.fromJson<int?>(json['seatIndex']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      webuntisStudentId: serializer.fromJson<int?>(json['webuntisStudentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'callName': serializer.toJson<String?>(callName),
      'groupId': serializer.toJson<int>(groupId),
      'originNote': serializer.toJson<String?>(originNote),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'avatarJson': serializer.toJson<String?>(avatarJson),
      'seatIndex': serializer.toJson<int?>(seatIndex),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'webuntisStudentId': serializer.toJson<int?>(webuntisStudentId),
    };
  }

  StudentsTableData copyWith({
    int? id,
    String? firstName,
    String? lastName,
    Value<String?> callName = const Value.absent(),
    int? groupId,
    Value<String?> originNote = const Value.absent(),
    DateTime? createdAt,
    Value<String?> avatarJson = const Value.absent(),
    Value<int?> seatIndex = const Value.absent(),
    DateTime? updatedAt,
    Value<int?> webuntisStudentId = const Value.absent(),
  }) => StudentsTableData(
    id: id ?? this.id,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    callName: callName.present ? callName.value : this.callName,
    groupId: groupId ?? this.groupId,
    originNote: originNote.present ? originNote.value : this.originNote,
    createdAt: createdAt ?? this.createdAt,
    avatarJson: avatarJson.present ? avatarJson.value : this.avatarJson,
    seatIndex: seatIndex.present ? seatIndex.value : this.seatIndex,
    updatedAt: updatedAt ?? this.updatedAt,
    webuntisStudentId: webuntisStudentId.present
        ? webuntisStudentId.value
        : this.webuntisStudentId,
  );
  StudentsTableData copyWithCompanion(StudentsTableCompanion data) {
    return StudentsTableData(
      id: data.id.present ? data.id.value : this.id,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      callName: data.callName.present ? data.callName.value : this.callName,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      originNote: data.originNote.present
          ? data.originNote.value
          : this.originNote,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      avatarJson: data.avatarJson.present
          ? data.avatarJson.value
          : this.avatarJson,
      seatIndex: data.seatIndex.present ? data.seatIndex.value : this.seatIndex,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      webuntisStudentId: data.webuntisStudentId.present
          ? data.webuntisStudentId.value
          : this.webuntisStudentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentsTableData(')
          ..write('id: $id, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('callName: $callName, ')
          ..write('groupId: $groupId, ')
          ..write('originNote: $originNote, ')
          ..write('createdAt: $createdAt, ')
          ..write('avatarJson: $avatarJson, ')
          ..write('seatIndex: $seatIndex, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('webuntisStudentId: $webuntisStudentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    firstName,
    lastName,
    callName,
    groupId,
    originNote,
    createdAt,
    avatarJson,
    seatIndex,
    updatedAt,
    webuntisStudentId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentsTableData &&
          other.id == this.id &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.callName == this.callName &&
          other.groupId == this.groupId &&
          other.originNote == this.originNote &&
          other.createdAt == this.createdAt &&
          other.avatarJson == this.avatarJson &&
          other.seatIndex == this.seatIndex &&
          other.updatedAt == this.updatedAt &&
          other.webuntisStudentId == this.webuntisStudentId);
}

class StudentsTableCompanion extends UpdateCompanion<StudentsTableData> {
  final Value<int> id;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<String?> callName;
  final Value<int> groupId;
  final Value<String?> originNote;
  final Value<DateTime> createdAt;
  final Value<String?> avatarJson;
  final Value<int?> seatIndex;
  final Value<DateTime> updatedAt;
  final Value<int?> webuntisStudentId;
  const StudentsTableCompanion({
    this.id = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.callName = const Value.absent(),
    this.groupId = const Value.absent(),
    this.originNote = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.avatarJson = const Value.absent(),
    this.seatIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.webuntisStudentId = const Value.absent(),
  });
  StudentsTableCompanion.insert({
    this.id = const Value.absent(),
    required String firstName,
    required String lastName,
    this.callName = const Value.absent(),
    required int groupId,
    this.originNote = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.avatarJson = const Value.absent(),
    this.seatIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.webuntisStudentId = const Value.absent(),
  }) : firstName = Value(firstName),
       lastName = Value(lastName),
       groupId = Value(groupId);
  static Insertable<StudentsTableData> custom({
    Expression<int>? id,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? callName,
    Expression<int>? groupId,
    Expression<String>? originNote,
    Expression<DateTime>? createdAt,
    Expression<String>? avatarJson,
    Expression<int>? seatIndex,
    Expression<DateTime>? updatedAt,
    Expression<int>? webuntisStudentId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (callName != null) 'call_name': callName,
      if (groupId != null) 'group_id': groupId,
      if (originNote != null) 'origin_note': originNote,
      if (createdAt != null) 'created_at': createdAt,
      if (avatarJson != null) 'avatar_json': avatarJson,
      if (seatIndex != null) 'seat_index': seatIndex,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (webuntisStudentId != null) 'webuntis_student_id': webuntisStudentId,
    });
  }

  StudentsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? firstName,
    Value<String>? lastName,
    Value<String?>? callName,
    Value<int>? groupId,
    Value<String?>? originNote,
    Value<DateTime>? createdAt,
    Value<String?>? avatarJson,
    Value<int?>? seatIndex,
    Value<DateTime>? updatedAt,
    Value<int?>? webuntisStudentId,
  }) {
    return StudentsTableCompanion(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      callName: callName ?? this.callName,
      groupId: groupId ?? this.groupId,
      originNote: originNote ?? this.originNote,
      createdAt: createdAt ?? this.createdAt,
      avatarJson: avatarJson ?? this.avatarJson,
      seatIndex: seatIndex ?? this.seatIndex,
      updatedAt: updatedAt ?? this.updatedAt,
      webuntisStudentId: webuntisStudentId ?? this.webuntisStudentId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (callName.present) {
      map['call_name'] = Variable<String>(callName.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (originNote.present) {
      map['origin_note'] = Variable<String>(originNote.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (avatarJson.present) {
      map['avatar_json'] = Variable<String>(avatarJson.value);
    }
    if (seatIndex.present) {
      map['seat_index'] = Variable<int>(seatIndex.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (webuntisStudentId.present) {
      map['webuntis_student_id'] = Variable<int>(webuntisStudentId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentsTableCompanion(')
          ..write('id: $id, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('callName: $callName, ')
          ..write('groupId: $groupId, ')
          ..write('originNote: $originNote, ')
          ..write('createdAt: $createdAt, ')
          ..write('avatarJson: $avatarJson, ')
          ..write('seatIndex: $seatIndex, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('webuntisStudentId: $webuntisStudentId')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTableTable extends AttachmentsTable
    with TableInfo<$AttachmentsTableTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSha256Meta = const VerificationMeta(
    'fileSha256',
  );
  @override
  late final GeneratedColumn<String> fileSha256 = GeneratedColumn<String>(
    'file_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileKeyMeta = const VerificationMeta(
    'fileKey',
  );
  @override
  late final GeneratedColumn<String> fileKey = GeneratedColumn<String>(
    'file_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _annotationsJsonMeta = const VerificationMeta(
    'annotationsJson',
  );
  @override
  late final GeneratedColumn<String> annotationsJson = GeneratedColumn<String>(
    'annotations_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lessonDateMeta = const VerificationMeta(
    'lessonDate',
  );
  @override
  late final GeneratedColumn<DateTime> lessonDate = GeneratedColumn<DateTime>(
    'lesson_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourcePathMeta = const VerificationMeta(
    'sourcePath',
  );
  @override
  late final GeneratedColumn<String> sourcePath = GeneratedColumn<String>(
    'source_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceCommitMeta = const VerificationMeta(
    'sourceCommit',
  );
  @override
  late final GeneratedColumn<String> sourceCommit = GeneratedColumn<String>(
    'source_commit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    fileName,
    sizeBytes,
    fileSha256,
    fileKey,
    annotationsJson,
    note,
    tagsJson,
    groupId,
    studentId,
    lessonDate,
    sourcePath,
    sourceCommit,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('file_sha256')) {
      context.handle(
        _fileSha256Meta,
        fileSha256.isAcceptableOrUnknown(data['file_sha256']!, _fileSha256Meta),
      );
    } else if (isInserting) {
      context.missing(_fileSha256Meta);
    }
    if (data.containsKey('file_key')) {
      context.handle(
        _fileKeyMeta,
        fileKey.isAcceptableOrUnknown(data['file_key']!, _fileKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_fileKeyMeta);
    }
    if (data.containsKey('annotations_json')) {
      context.handle(
        _annotationsJsonMeta,
        annotationsJson.isAcceptableOrUnknown(
          data['annotations_json']!,
          _annotationsJsonMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    }
    if (data.containsKey('lesson_date')) {
      context.handle(
        _lessonDateMeta,
        lessonDate.isAcceptableOrUnknown(data['lesson_date']!, _lessonDateMeta),
      );
    }
    if (data.containsKey('source_path')) {
      context.handle(
        _sourcePathMeta,
        sourcePath.isAcceptableOrUnknown(data['source_path']!, _sourcePathMeta),
      );
    }
    if (data.containsKey('source_commit')) {
      context.handle(
        _sourceCommitMeta,
        sourceCommit.isAcceptableOrUnknown(
          data['source_commit']!,
          _sourceCommitMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      fileSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_sha256'],
      )!,
      fileKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_key'],
      )!,
      annotationsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}annotations_json'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      ),
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      ),
      lessonDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}lesson_date'],
      ),
      sourcePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_path'],
      ),
      sourceCommit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_commit'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AttachmentsTableTable createAlias(String alias) {
    return $AttachmentsTableTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final int id;

  /// Display name, editable; starts as the original file name.
  final String title;

  /// The name the file had when it was added. Its extension decides how the
  /// file is opened again.
  final String fileName;
  final int sizeBytes;

  /// SHA-256 of the encrypted file in the documents folder.
  final String fileSha256;

  /// Base64 AES-256-GCM key of the file.
  final String fileKey;

  /// An editable copy shares its immutable source file with the original.
  /// Only the copy has page strokes and appended board templates.
  final String? annotationsJson;
  final String? note;

  /// Tags (free text, also used as folders), as a JSON list of strings.
  final String tagsJson;
  final int? groupId;
  final int? studentId;

  /// The day of the group's lessons this file belongs to, at midnight local
  /// time. Only meaningful together with [groupId].
  final DateTime? lessonDate;

  /// The document this file was rendered from, relative to the material
  /// folder, and the Git commit it was rendered at (a trailing `+` means there
  /// were uncommitted changes). `null` for files added by hand.
  final String? sourcePath;
  final String? sourceCommit;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const Attachment({
    required this.id,
    required this.title,
    required this.fileName,
    required this.sizeBytes,
    required this.fileSha256,
    required this.fileKey,
    this.annotationsJson,
    this.note,
    required this.tagsJson,
    this.groupId,
    this.studentId,
    this.lessonDate,
    this.sourcePath,
    this.sourceCommit,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['file_name'] = Variable<String>(fileName);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['file_sha256'] = Variable<String>(fileSha256);
    map['file_key'] = Variable<String>(fileKey);
    if (!nullToAbsent || annotationsJson != null) {
      map['annotations_json'] = Variable<String>(annotationsJson);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<int>(groupId);
    }
    if (!nullToAbsent || studentId != null) {
      map['student_id'] = Variable<int>(studentId);
    }
    if (!nullToAbsent || lessonDate != null) {
      map['lesson_date'] = Variable<DateTime>(lessonDate);
    }
    if (!nullToAbsent || sourcePath != null) {
      map['source_path'] = Variable<String>(sourcePath);
    }
    if (!nullToAbsent || sourceCommit != null) {
      map['source_commit'] = Variable<String>(sourceCommit);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AttachmentsTableCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsTableCompanion(
      id: Value(id),
      title: Value(title),
      fileName: Value(fileName),
      sizeBytes: Value(sizeBytes),
      fileSha256: Value(fileSha256),
      fileKey: Value(fileKey),
      annotationsJson: annotationsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(annotationsJson),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      tagsJson: Value(tagsJson),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      studentId: studentId == null && nullToAbsent
          ? const Value.absent()
          : Value(studentId),
      lessonDate: lessonDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonDate),
      sourcePath: sourcePath == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePath),
      sourceCommit: sourceCommit == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceCommit),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      fileName: serializer.fromJson<String>(json['fileName']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      fileSha256: serializer.fromJson<String>(json['fileSha256']),
      fileKey: serializer.fromJson<String>(json['fileKey']),
      annotationsJson: serializer.fromJson<String?>(json['annotationsJson']),
      note: serializer.fromJson<String?>(json['note']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      groupId: serializer.fromJson<int?>(json['groupId']),
      studentId: serializer.fromJson<int?>(json['studentId']),
      lessonDate: serializer.fromJson<DateTime?>(json['lessonDate']),
      sourcePath: serializer.fromJson<String?>(json['sourcePath']),
      sourceCommit: serializer.fromJson<String?>(json['sourceCommit']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'fileName': serializer.toJson<String>(fileName),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'fileSha256': serializer.toJson<String>(fileSha256),
      'fileKey': serializer.toJson<String>(fileKey),
      'annotationsJson': serializer.toJson<String?>(annotationsJson),
      'note': serializer.toJson<String?>(note),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'groupId': serializer.toJson<int?>(groupId),
      'studentId': serializer.toJson<int?>(studentId),
      'lessonDate': serializer.toJson<DateTime?>(lessonDate),
      'sourcePath': serializer.toJson<String?>(sourcePath),
      'sourceCommit': serializer.toJson<String?>(sourceCommit),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Attachment copyWith({
    int? id,
    String? title,
    String? fileName,
    int? sizeBytes,
    String? fileSha256,
    String? fileKey,
    Value<String?> annotationsJson = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? tagsJson,
    Value<int?> groupId = const Value.absent(),
    Value<int?> studentId = const Value.absent(),
    Value<DateTime?> lessonDate = const Value.absent(),
    Value<String?> sourcePath = const Value.absent(),
    Value<String?> sourceCommit = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Attachment(
    id: id ?? this.id,
    title: title ?? this.title,
    fileName: fileName ?? this.fileName,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    fileSha256: fileSha256 ?? this.fileSha256,
    fileKey: fileKey ?? this.fileKey,
    annotationsJson: annotationsJson.present
        ? annotationsJson.value
        : this.annotationsJson,
    note: note.present ? note.value : this.note,
    tagsJson: tagsJson ?? this.tagsJson,
    groupId: groupId.present ? groupId.value : this.groupId,
    studentId: studentId.present ? studentId.value : this.studentId,
    lessonDate: lessonDate.present ? lessonDate.value : this.lessonDate,
    sourcePath: sourcePath.present ? sourcePath.value : this.sourcePath,
    sourceCommit: sourceCommit.present ? sourceCommit.value : this.sourceCommit,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Attachment copyWithCompanion(AttachmentsTableCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      fileSha256: data.fileSha256.present
          ? data.fileSha256.value
          : this.fileSha256,
      fileKey: data.fileKey.present ? data.fileKey.value : this.fileKey,
      annotationsJson: data.annotationsJson.present
          ? data.annotationsJson.value
          : this.annotationsJson,
      note: data.note.present ? data.note.value : this.note,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      lessonDate: data.lessonDate.present
          ? data.lessonDate.value
          : this.lessonDate,
      sourcePath: data.sourcePath.present
          ? data.sourcePath.value
          : this.sourcePath,
      sourceCommit: data.sourceCommit.present
          ? data.sourceCommit.value
          : this.sourceCommit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('fileName: $fileName, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('fileSha256: $fileSha256, ')
          ..write('fileKey: $fileKey, ')
          ..write('annotationsJson: $annotationsJson, ')
          ..write('note: $note, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('groupId: $groupId, ')
          ..write('studentId: $studentId, ')
          ..write('lessonDate: $lessonDate, ')
          ..write('sourcePath: $sourcePath, ')
          ..write('sourceCommit: $sourceCommit, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    fileName,
    sizeBytes,
    fileSha256,
    fileKey,
    annotationsJson,
    note,
    tagsJson,
    groupId,
    studentId,
    lessonDate,
    sourcePath,
    sourceCommit,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.title == this.title &&
          other.fileName == this.fileName &&
          other.sizeBytes == this.sizeBytes &&
          other.fileSha256 == this.fileSha256 &&
          other.fileKey == this.fileKey &&
          other.annotationsJson == this.annotationsJson &&
          other.note == this.note &&
          other.tagsJson == this.tagsJson &&
          other.groupId == this.groupId &&
          other.studentId == this.studentId &&
          other.lessonDate == this.lessonDate &&
          other.sourcePath == this.sourcePath &&
          other.sourceCommit == this.sourceCommit &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AttachmentsTableCompanion extends UpdateCompanion<Attachment> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> fileName;
  final Value<int> sizeBytes;
  final Value<String> fileSha256;
  final Value<String> fileKey;
  final Value<String?> annotationsJson;
  final Value<String?> note;
  final Value<String> tagsJson;
  final Value<int?> groupId;
  final Value<int?> studentId;
  final Value<DateTime?> lessonDate;
  final Value<String?> sourcePath;
  final Value<String?> sourceCommit;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AttachmentsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.fileName = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.fileSha256 = const Value.absent(),
    this.fileKey = const Value.absent(),
    this.annotationsJson = const Value.absent(),
    this.note = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.groupId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.lessonDate = const Value.absent(),
    this.sourcePath = const Value.absent(),
    this.sourceCommit = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AttachmentsTableCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String fileName,
    required int sizeBytes,
    required String fileSha256,
    required String fileKey,
    this.annotationsJson = const Value.absent(),
    this.note = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.groupId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.lessonDate = const Value.absent(),
    this.sourcePath = const Value.absent(),
    this.sourceCommit = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : title = Value(title),
       fileName = Value(fileName),
       sizeBytes = Value(sizeBytes),
       fileSha256 = Value(fileSha256),
       fileKey = Value(fileKey);
  static Insertable<Attachment> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? fileName,
    Expression<int>? sizeBytes,
    Expression<String>? fileSha256,
    Expression<String>? fileKey,
    Expression<String>? annotationsJson,
    Expression<String>? note,
    Expression<String>? tagsJson,
    Expression<int>? groupId,
    Expression<int>? studentId,
    Expression<DateTime>? lessonDate,
    Expression<String>? sourcePath,
    Expression<String>? sourceCommit,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (fileName != null) 'file_name': fileName,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (fileSha256 != null) 'file_sha256': fileSha256,
      if (fileKey != null) 'file_key': fileKey,
      if (annotationsJson != null) 'annotations_json': annotationsJson,
      if (note != null) 'note': note,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (groupId != null) 'group_id': groupId,
      if (studentId != null) 'student_id': studentId,
      if (lessonDate != null) 'lesson_date': lessonDate,
      if (sourcePath != null) 'source_path': sourcePath,
      if (sourceCommit != null) 'source_commit': sourceCommit,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AttachmentsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? fileName,
    Value<int>? sizeBytes,
    Value<String>? fileSha256,
    Value<String>? fileKey,
    Value<String?>? annotationsJson,
    Value<String?>? note,
    Value<String>? tagsJson,
    Value<int?>? groupId,
    Value<int?>? studentId,
    Value<DateTime?>? lessonDate,
    Value<String?>? sourcePath,
    Value<String?>? sourceCommit,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return AttachmentsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      fileName: fileName ?? this.fileName,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      fileSha256: fileSha256 ?? this.fileSha256,
      fileKey: fileKey ?? this.fileKey,
      annotationsJson: annotationsJson ?? this.annotationsJson,
      note: note ?? this.note,
      tagsJson: tagsJson ?? this.tagsJson,
      groupId: groupId ?? this.groupId,
      studentId: studentId ?? this.studentId,
      lessonDate: lessonDate ?? this.lessonDate,
      sourcePath: sourcePath ?? this.sourcePath,
      sourceCommit: sourceCommit ?? this.sourceCommit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (fileSha256.present) {
      map['file_sha256'] = Variable<String>(fileSha256.value);
    }
    if (fileKey.present) {
      map['file_key'] = Variable<String>(fileKey.value);
    }
    if (annotationsJson.present) {
      map['annotations_json'] = Variable<String>(annotationsJson.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (lessonDate.present) {
      map['lesson_date'] = Variable<DateTime>(lessonDate.value);
    }
    if (sourcePath.present) {
      map['source_path'] = Variable<String>(sourcePath.value);
    }
    if (sourceCommit.present) {
      map['source_commit'] = Variable<String>(sourceCommit.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('fileName: $fileName, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('fileSha256: $fileSha256, ')
          ..write('fileKey: $fileKey, ')
          ..write('annotationsJson: $annotationsJson, ')
          ..write('note: $note, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('groupId: $groupId, ')
          ..write('studentId: $studentId, ')
          ..write('lessonDate: $lessonDate, ')
          ..write('sourcePath: $sourcePath, ')
          ..write('sourceCommit: $sourceCommit, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AttendanceLogsTableTable extends AttendanceLogsTable
    with TableInfo<$AttendanceLogsTableTable, AttendanceLogsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceLogsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isAbsentMeta = const VerificationMeta(
    'isAbsent',
  );
  @override
  late final GeneratedColumn<bool> isAbsent = GeneratedColumn<bool>(
    'is_absent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_absent" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isExcusedMeta = const VerificationMeta(
    'isExcused',
  );
  @override
  late final GeneratedColumn<bool> isExcused = GeneratedColumn<bool>(
    'is_excused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_excused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isLateMeta = const VerificationMeta('isLate');
  @override
  late final GeneratedColumn<bool> isLate = GeneratedColumn<bool>(
    'is_late',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_late" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isActivityMeta = const VerificationMeta(
    'isActivity',
  );
  @override
  late final GeneratedColumn<bool> isActivity = GeneratedColumn<bool>(
    'is_activity',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_activity" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isExamMeta = const VerificationMeta('isExam');
  @override
  late final GeneratedColumn<bool> isExam = GeneratedColumn<bool>(
    'is_exam',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_exam" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    date,
    periodStart,
    isAbsent,
    isExcused,
    isLate,
    isActivity,
    isExam,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_logs_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceLogsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    }
    if (data.containsKey('is_absent')) {
      context.handle(
        _isAbsentMeta,
        isAbsent.isAcceptableOrUnknown(data['is_absent']!, _isAbsentMeta),
      );
    }
    if (data.containsKey('is_excused')) {
      context.handle(
        _isExcusedMeta,
        isExcused.isAcceptableOrUnknown(data['is_excused']!, _isExcusedMeta),
      );
    }
    if (data.containsKey('is_late')) {
      context.handle(
        _isLateMeta,
        isLate.isAcceptableOrUnknown(data['is_late']!, _isLateMeta),
      );
    }
    if (data.containsKey('is_activity')) {
      context.handle(
        _isActivityMeta,
        isActivity.isAcceptableOrUnknown(data['is_activity']!, _isActivityMeta),
      );
    }
    if (data.containsKey('is_exam')) {
      context.handle(
        _isExamMeta,
        isExam.isAcceptableOrUnknown(data['is_exam']!, _isExamMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceLogsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceLogsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      isAbsent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_absent'],
      )!,
      isExcused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_excused'],
      )!,
      isLate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_late'],
      )!,
      isActivity: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_activity'],
      )!,
      isExam: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_exam'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AttendanceLogsTableTable createAlias(String alias) {
    return $AttendanceLogsTableTable(attachedDatabase, alias);
  }
}

class AttendanceLogsTableData extends DataClass
    implements Insertable<AttendanceLogsTableData> {
  final int id;
  final int studentId;
  final DateTime date;

  /// First school period of the lesson this entry belongs to, or 0 for an
  /// entry that covers the whole day. Keeps two lessons of one group on the
  /// same day apart, the way WebUntis keeps its class register per lesson.
  final int periodStart;
  final bool isAbsent;
  final bool isExcused;

  /// The student came late but attended. Only meaningful on a present row
  /// ([isAbsent] false): late counts as present everywhere attendance is
  /// counted.
  final bool isLate;

  /// The student was away at another school appointment ("Aktivität" in
  /// WebUntis): a trip, a contest, the student council, or an exam written
  /// elsewhere ([isExam]). Only meaningful on an absent row ([isAbsent]
  /// true), which is then excused too. The student was not in the room, but
  /// the lesson does not count as missed.
  final bool isActivity;

  /// The appointment of an [isActivity] row was an exam written elsewhere
  /// ("in anderer Prüfung" in WebUntis).
  final bool isExam;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const AttendanceLogsTableData({
    required this.id,
    required this.studentId,
    required this.date,
    required this.periodStart,
    required this.isAbsent,
    required this.isExcused,
    required this.isLate,
    required this.isActivity,
    required this.isExam,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['date'] = Variable<DateTime>(date);
    map['period_start'] = Variable<int>(periodStart);
    map['is_absent'] = Variable<bool>(isAbsent);
    map['is_excused'] = Variable<bool>(isExcused);
    map['is_late'] = Variable<bool>(isLate);
    map['is_activity'] = Variable<bool>(isActivity);
    map['is_exam'] = Variable<bool>(isExam);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AttendanceLogsTableCompanion toCompanion(bool nullToAbsent) {
    return AttendanceLogsTableCompanion(
      id: Value(id),
      studentId: Value(studentId),
      date: Value(date),
      periodStart: Value(periodStart),
      isAbsent: Value(isAbsent),
      isExcused: Value(isExcused),
      isLate: Value(isLate),
      isActivity: Value(isActivity),
      isExam: Value(isExam),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AttendanceLogsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceLogsTableData(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      date: serializer.fromJson<DateTime>(json['date']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      isAbsent: serializer.fromJson<bool>(json['isAbsent']),
      isExcused: serializer.fromJson<bool>(json['isExcused']),
      isLate: serializer.fromJson<bool>(json['isLate']),
      isActivity: serializer.fromJson<bool>(json['isActivity']),
      isExam: serializer.fromJson<bool>(json['isExam']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'date': serializer.toJson<DateTime>(date),
      'periodStart': serializer.toJson<int>(periodStart),
      'isAbsent': serializer.toJson<bool>(isAbsent),
      'isExcused': serializer.toJson<bool>(isExcused),
      'isLate': serializer.toJson<bool>(isLate),
      'isActivity': serializer.toJson<bool>(isActivity),
      'isExam': serializer.toJson<bool>(isExam),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AttendanceLogsTableData copyWith({
    int? id,
    int? studentId,
    DateTime? date,
    int? periodStart,
    bool? isAbsent,
    bool? isExcused,
    bool? isLate,
    bool? isActivity,
    bool? isExam,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => AttendanceLogsTableData(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    date: date ?? this.date,
    periodStart: periodStart ?? this.periodStart,
    isAbsent: isAbsent ?? this.isAbsent,
    isExcused: isExcused ?? this.isExcused,
    isLate: isLate ?? this.isLate,
    isActivity: isActivity ?? this.isActivity,
    isExam: isExam ?? this.isExam,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AttendanceLogsTableData copyWithCompanion(AttendanceLogsTableCompanion data) {
    return AttendanceLogsTableData(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      date: data.date.present ? data.date.value : this.date,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      isAbsent: data.isAbsent.present ? data.isAbsent.value : this.isAbsent,
      isExcused: data.isExcused.present ? data.isExcused.value : this.isExcused,
      isLate: data.isLate.present ? data.isLate.value : this.isLate,
      isActivity: data.isActivity.present
          ? data.isActivity.value
          : this.isActivity,
      isExam: data.isExam.present ? data.isExam.value : this.isExam,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceLogsTableData(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('date: $date, ')
          ..write('periodStart: $periodStart, ')
          ..write('isAbsent: $isAbsent, ')
          ..write('isExcused: $isExcused, ')
          ..write('isLate: $isLate, ')
          ..write('isActivity: $isActivity, ')
          ..write('isExam: $isExam, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    date,
    periodStart,
    isAbsent,
    isExcused,
    isLate,
    isActivity,
    isExam,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceLogsTableData &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.date == this.date &&
          other.periodStart == this.periodStart &&
          other.isAbsent == this.isAbsent &&
          other.isExcused == this.isExcused &&
          other.isLate == this.isLate &&
          other.isActivity == this.isActivity &&
          other.isExam == this.isExam &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AttendanceLogsTableCompanion
    extends UpdateCompanion<AttendanceLogsTableData> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<DateTime> date;
  final Value<int> periodStart;
  final Value<bool> isAbsent;
  final Value<bool> isExcused;
  final Value<bool> isLate;
  final Value<bool> isActivity;
  final Value<bool> isExam;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AttendanceLogsTableCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.date = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.isAbsent = const Value.absent(),
    this.isExcused = const Value.absent(),
    this.isLate = const Value.absent(),
    this.isActivity = const Value.absent(),
    this.isExam = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AttendanceLogsTableCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required DateTime date,
    this.periodStart = const Value.absent(),
    this.isAbsent = const Value.absent(),
    this.isExcused = const Value.absent(),
    this.isLate = const Value.absent(),
    this.isActivity = const Value.absent(),
    this.isExam = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : studentId = Value(studentId),
       date = Value(date);
  static Insertable<AttendanceLogsTableData> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<DateTime>? date,
    Expression<int>? periodStart,
    Expression<bool>? isAbsent,
    Expression<bool>? isExcused,
    Expression<bool>? isLate,
    Expression<bool>? isActivity,
    Expression<bool>? isExam,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (date != null) 'date': date,
      if (periodStart != null) 'period_start': periodStart,
      if (isAbsent != null) 'is_absent': isAbsent,
      if (isExcused != null) 'is_excused': isExcused,
      if (isLate != null) 'is_late': isLate,
      if (isActivity != null) 'is_activity': isActivity,
      if (isExam != null) 'is_exam': isExam,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AttendanceLogsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<DateTime>? date,
    Value<int>? periodStart,
    Value<bool>? isAbsent,
    Value<bool>? isExcused,
    Value<bool>? isLate,
    Value<bool>? isActivity,
    Value<bool>? isExam,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return AttendanceLogsTableCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      date: date ?? this.date,
      periodStart: periodStart ?? this.periodStart,
      isAbsent: isAbsent ?? this.isAbsent,
      isExcused: isExcused ?? this.isExcused,
      isLate: isLate ?? this.isLate,
      isActivity: isActivity ?? this.isActivity,
      isExam: isExam ?? this.isExam,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (isAbsent.present) {
      map['is_absent'] = Variable<bool>(isAbsent.value);
    }
    if (isExcused.present) {
      map['is_excused'] = Variable<bool>(isExcused.value);
    }
    if (isLate.present) {
      map['is_late'] = Variable<bool>(isLate.value);
    }
    if (isActivity.present) {
      map['is_activity'] = Variable<bool>(isActivity.value);
    }
    if (isExam.present) {
      map['is_exam'] = Variable<bool>(isExam.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('date: $date, ')
          ..write('periodStart: $periodStart, ')
          ..write('isAbsent: $isAbsent, ')
          ..write('isExcused: $isExcused, ')
          ..write('isLate: $isLate, ')
          ..write('isActivity: $isActivity, ')
          ..write('isExam: $isExam, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ExamsTableTable extends ExamsTable
    with TableInfo<$ExamsTableTable, Exam> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _parentExamIdMeta = const VerificationMeta(
    'parentExamId',
  );
  @override
  late final GeneratedColumn<int> parentExamId = GeneratedColumn<int>(
    'parent_exam_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _variantNameMeta = const VerificationMeta(
    'variantName',
  );
  @override
  late final GeneratedColumn<String> variantName = GeneratedColumn<String>(
    'variant_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _gradeSchemeJsonMeta = const VerificationMeta(
    'gradeSchemeJson',
  );
  @override
  late final GeneratedColumn<String> gradeSchemeJson = GeneratedColumn<String>(
    'grade_scheme_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _structureJsonMeta = const VerificationMeta(
    'structureJson',
  );
  @override
  late final GeneratedColumn<String> structureJson = GeneratedColumn<String>(
    'structure_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _gradeLabelMappingJsonMeta =
      const VerificationMeta('gradeLabelMappingJson');
  @override
  late final GeneratedColumn<String> gradeLabelMappingJson =
      GeneratedColumn<String>(
        'grade_label_mapping_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _manifestSha256Meta = const VerificationMeta(
    'manifestSha256',
  );
  @override
  late final GeneratedColumn<String> manifestSha256 = GeneratedColumn<String>(
    'manifest_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assessioFormatMeta = const VerificationMeta(
    'assessioFormat',
  );
  @override
  late final GeneratedColumn<int> assessioFormat = GeneratedColumn<int>(
    'assessio_format',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastImportedAtMeta = const VerificationMeta(
    'lastImportedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastImportedAt =
      GeneratedColumn<DateTime>(
        'last_imported_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _taskSheetSha256Meta = const VerificationMeta(
    'taskSheetSha256',
  );
  @override
  late final GeneratedColumn<String> taskSheetSha256 = GeneratedColumn<String>(
    'task_sheet_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rubricSha256Meta = const VerificationMeta(
    'rubricSha256',
  );
  @override
  late final GeneratedColumn<String> rubricSha256 = GeneratedColumn<String>(
    'rubric_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _solutionSha256Meta = const VerificationMeta(
    'solutionSha256',
  );
  @override
  late final GeneratedColumn<String> solutionSha256 = GeneratedColumn<String>(
    'solution_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parentExamId,
    variantName,
    groupId,
    title,
    date,
    categoryId,
    categoryName,
    source,
    gradeSchemeJson,
    structureJson,
    gradeLabelMappingJson,
    manifestSha256,
    assessioFormat,
    lastImportedAt,
    taskSheetSha256,
    rubricSha256,
    solutionSha256,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exams_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exam> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('parent_exam_id')) {
      context.handle(
        _parentExamIdMeta,
        parentExamId.isAcceptableOrUnknown(
          data['parent_exam_id']!,
          _parentExamIdMeta,
        ),
      );
    }
    if (data.containsKey('variant_name')) {
      context.handle(
        _variantNameMeta,
        variantName.isAcceptableOrUnknown(
          data['variant_name']!,
          _variantNameMeta,
        ),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryNameMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('grade_scheme_json')) {
      context.handle(
        _gradeSchemeJsonMeta,
        gradeSchemeJson.isAcceptableOrUnknown(
          data['grade_scheme_json']!,
          _gradeSchemeJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gradeSchemeJsonMeta);
    }
    if (data.containsKey('structure_json')) {
      context.handle(
        _structureJsonMeta,
        structureJson.isAcceptableOrUnknown(
          data['structure_json']!,
          _structureJsonMeta,
        ),
      );
    }
    if (data.containsKey('grade_label_mapping_json')) {
      context.handle(
        _gradeLabelMappingJsonMeta,
        gradeLabelMappingJson.isAcceptableOrUnknown(
          data['grade_label_mapping_json']!,
          _gradeLabelMappingJsonMeta,
        ),
      );
    }
    if (data.containsKey('manifest_sha256')) {
      context.handle(
        _manifestSha256Meta,
        manifestSha256.isAcceptableOrUnknown(
          data['manifest_sha256']!,
          _manifestSha256Meta,
        ),
      );
    }
    if (data.containsKey('assessio_format')) {
      context.handle(
        _assessioFormatMeta,
        assessioFormat.isAcceptableOrUnknown(
          data['assessio_format']!,
          _assessioFormatMeta,
        ),
      );
    }
    if (data.containsKey('last_imported_at')) {
      context.handle(
        _lastImportedAtMeta,
        lastImportedAt.isAcceptableOrUnknown(
          data['last_imported_at']!,
          _lastImportedAtMeta,
        ),
      );
    }
    if (data.containsKey('task_sheet_sha256')) {
      context.handle(
        _taskSheetSha256Meta,
        taskSheetSha256.isAcceptableOrUnknown(
          data['task_sheet_sha256']!,
          _taskSheetSha256Meta,
        ),
      );
    }
    if (data.containsKey('rubric_sha256')) {
      context.handle(
        _rubricSha256Meta,
        rubricSha256.isAcceptableOrUnknown(
          data['rubric_sha256']!,
          _rubricSha256Meta,
        ),
      );
    }
    if (data.containsKey('solution_sha256')) {
      context.handle(
        _solutionSha256Meta,
        solutionSha256.isAcceptableOrUnknown(
          data['solution_sha256']!,
          _solutionSha256Meta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exam map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exam(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      parentExamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_exam_id'],
      ),
      variantName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_name'],
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      gradeSchemeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_scheme_json'],
      )!,
      structureJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}structure_json'],
      )!,
      gradeLabelMappingJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_label_mapping_json'],
      ),
      manifestSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manifest_sha256'],
      ),
      assessioFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assessio_format'],
      ),
      lastImportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_imported_at'],
      ),
      taskSheetSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_sheet_sha256'],
      ),
      rubricSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rubric_sha256'],
      ),
      solutionSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}solution_sha256'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExamsTableTable createAlias(String alias) {
    return $ExamsTableTable(attachedDatabase, alias);
  }
}

class Exam extends DataClass implements Insertable<Exam> {
  final int id;

  /// Null for the original exam, which doubles as its first variant.
  final int? parentExamId;
  final String? variantName;
  final int groupId;
  final String title;
  final DateTime date;

  /// Grade category the resulting grade entries are filed under.
  final String categoryId;
  final String categoryName;

  /// `manual` or `typst`. A Typst-linked exam takes its structure and grade
  /// scale from the document; both are read-only in the app.
  final String source;

  /// Snapshot of the grading scheme: thresholds from percent to grade label.
  /// Copied from a template (manual) or derived from the Typst scale.
  final String gradeSchemeJson;

  /// Task groups, elective groups (with counted tasks) and task titles.
  final String structureJson;

  /// Typst grade label -> grade label of the group's grade scale.
  final String? gradeLabelMappingJson;

  /// Hash of the last accepted assessio manifest, to notice document changes.
  final String? manifestSha256;
  final int? assessioFormat;
  final DateTime? lastImportedAt;

  /// Content hashes of the stored PDFs (files in the library's documents
  /// folder, not in the database).
  final String? taskSheetSha256;
  final String? rubricSha256;

  /// The rendered Modelllösung, when the Typst link names one.
  final String? solutionSha256;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const Exam({
    required this.id,
    this.parentExamId,
    this.variantName,
    required this.groupId,
    required this.title,
    required this.date,
    required this.categoryId,
    required this.categoryName,
    required this.source,
    required this.gradeSchemeJson,
    required this.structureJson,
    this.gradeLabelMappingJson,
    this.manifestSha256,
    this.assessioFormat,
    this.lastImportedAt,
    this.taskSheetSha256,
    this.rubricSha256,
    this.solutionSha256,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || parentExamId != null) {
      map['parent_exam_id'] = Variable<int>(parentExamId);
    }
    if (!nullToAbsent || variantName != null) {
      map['variant_name'] = Variable<String>(variantName);
    }
    map['group_id'] = Variable<int>(groupId);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<DateTime>(date);
    map['category_id'] = Variable<String>(categoryId);
    map['category_name'] = Variable<String>(categoryName);
    map['source'] = Variable<String>(source);
    map['grade_scheme_json'] = Variable<String>(gradeSchemeJson);
    map['structure_json'] = Variable<String>(structureJson);
    if (!nullToAbsent || gradeLabelMappingJson != null) {
      map['grade_label_mapping_json'] = Variable<String>(gradeLabelMappingJson);
    }
    if (!nullToAbsent || manifestSha256 != null) {
      map['manifest_sha256'] = Variable<String>(manifestSha256);
    }
    if (!nullToAbsent || assessioFormat != null) {
      map['assessio_format'] = Variable<int>(assessioFormat);
    }
    if (!nullToAbsent || lastImportedAt != null) {
      map['last_imported_at'] = Variable<DateTime>(lastImportedAt);
    }
    if (!nullToAbsent || taskSheetSha256 != null) {
      map['task_sheet_sha256'] = Variable<String>(taskSheetSha256);
    }
    if (!nullToAbsent || rubricSha256 != null) {
      map['rubric_sha256'] = Variable<String>(rubricSha256);
    }
    if (!nullToAbsent || solutionSha256 != null) {
      map['solution_sha256'] = Variable<String>(solutionSha256);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExamsTableCompanion toCompanion(bool nullToAbsent) {
    return ExamsTableCompanion(
      id: Value(id),
      parentExamId: parentExamId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentExamId),
      variantName: variantName == null && nullToAbsent
          ? const Value.absent()
          : Value(variantName),
      groupId: Value(groupId),
      title: Value(title),
      date: Value(date),
      categoryId: Value(categoryId),
      categoryName: Value(categoryName),
      source: Value(source),
      gradeSchemeJson: Value(gradeSchemeJson),
      structureJson: Value(structureJson),
      gradeLabelMappingJson: gradeLabelMappingJson == null && nullToAbsent
          ? const Value.absent()
          : Value(gradeLabelMappingJson),
      manifestSha256: manifestSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(manifestSha256),
      assessioFormat: assessioFormat == null && nullToAbsent
          ? const Value.absent()
          : Value(assessioFormat),
      lastImportedAt: lastImportedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastImportedAt),
      taskSheetSha256: taskSheetSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(taskSheetSha256),
      rubricSha256: rubricSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(rubricSha256),
      solutionSha256: solutionSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(solutionSha256),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Exam.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Exam(
      id: serializer.fromJson<int>(json['id']),
      parentExamId: serializer.fromJson<int?>(json['parentExamId']),
      variantName: serializer.fromJson<String?>(json['variantName']),
      groupId: serializer.fromJson<int>(json['groupId']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<DateTime>(json['date']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      source: serializer.fromJson<String>(json['source']),
      gradeSchemeJson: serializer.fromJson<String>(json['gradeSchemeJson']),
      structureJson: serializer.fromJson<String>(json['structureJson']),
      gradeLabelMappingJson: serializer.fromJson<String?>(
        json['gradeLabelMappingJson'],
      ),
      manifestSha256: serializer.fromJson<String?>(json['manifestSha256']),
      assessioFormat: serializer.fromJson<int?>(json['assessioFormat']),
      lastImportedAt: serializer.fromJson<DateTime?>(json['lastImportedAt']),
      taskSheetSha256: serializer.fromJson<String?>(json['taskSheetSha256']),
      rubricSha256: serializer.fromJson<String?>(json['rubricSha256']),
      solutionSha256: serializer.fromJson<String?>(json['solutionSha256']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'parentExamId': serializer.toJson<int?>(parentExamId),
      'variantName': serializer.toJson<String?>(variantName),
      'groupId': serializer.toJson<int>(groupId),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<DateTime>(date),
      'categoryId': serializer.toJson<String>(categoryId),
      'categoryName': serializer.toJson<String>(categoryName),
      'source': serializer.toJson<String>(source),
      'gradeSchemeJson': serializer.toJson<String>(gradeSchemeJson),
      'structureJson': serializer.toJson<String>(structureJson),
      'gradeLabelMappingJson': serializer.toJson<String?>(
        gradeLabelMappingJson,
      ),
      'manifestSha256': serializer.toJson<String?>(manifestSha256),
      'assessioFormat': serializer.toJson<int?>(assessioFormat),
      'lastImportedAt': serializer.toJson<DateTime?>(lastImportedAt),
      'taskSheetSha256': serializer.toJson<String?>(taskSheetSha256),
      'rubricSha256': serializer.toJson<String?>(rubricSha256),
      'solutionSha256': serializer.toJson<String?>(solutionSha256),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Exam copyWith({
    int? id,
    Value<int?> parentExamId = const Value.absent(),
    Value<String?> variantName = const Value.absent(),
    int? groupId,
    String? title,
    DateTime? date,
    String? categoryId,
    String? categoryName,
    String? source,
    String? gradeSchemeJson,
    String? structureJson,
    Value<String?> gradeLabelMappingJson = const Value.absent(),
    Value<String?> manifestSha256 = const Value.absent(),
    Value<int?> assessioFormat = const Value.absent(),
    Value<DateTime?> lastImportedAt = const Value.absent(),
    Value<String?> taskSheetSha256 = const Value.absent(),
    Value<String?> rubricSha256 = const Value.absent(),
    Value<String?> solutionSha256 = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Exam(
    id: id ?? this.id,
    parentExamId: parentExamId.present ? parentExamId.value : this.parentExamId,
    variantName: variantName.present ? variantName.value : this.variantName,
    groupId: groupId ?? this.groupId,
    title: title ?? this.title,
    date: date ?? this.date,
    categoryId: categoryId ?? this.categoryId,
    categoryName: categoryName ?? this.categoryName,
    source: source ?? this.source,
    gradeSchemeJson: gradeSchemeJson ?? this.gradeSchemeJson,
    structureJson: structureJson ?? this.structureJson,
    gradeLabelMappingJson: gradeLabelMappingJson.present
        ? gradeLabelMappingJson.value
        : this.gradeLabelMappingJson,
    manifestSha256: manifestSha256.present
        ? manifestSha256.value
        : this.manifestSha256,
    assessioFormat: assessioFormat.present
        ? assessioFormat.value
        : this.assessioFormat,
    lastImportedAt: lastImportedAt.present
        ? lastImportedAt.value
        : this.lastImportedAt,
    taskSheetSha256: taskSheetSha256.present
        ? taskSheetSha256.value
        : this.taskSheetSha256,
    rubricSha256: rubricSha256.present ? rubricSha256.value : this.rubricSha256,
    solutionSha256: solutionSha256.present
        ? solutionSha256.value
        : this.solutionSha256,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Exam copyWithCompanion(ExamsTableCompanion data) {
    return Exam(
      id: data.id.present ? data.id.value : this.id,
      parentExamId: data.parentExamId.present
          ? data.parentExamId.value
          : this.parentExamId,
      variantName: data.variantName.present
          ? data.variantName.value
          : this.variantName,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      source: data.source.present ? data.source.value : this.source,
      gradeSchemeJson: data.gradeSchemeJson.present
          ? data.gradeSchemeJson.value
          : this.gradeSchemeJson,
      structureJson: data.structureJson.present
          ? data.structureJson.value
          : this.structureJson,
      gradeLabelMappingJson: data.gradeLabelMappingJson.present
          ? data.gradeLabelMappingJson.value
          : this.gradeLabelMappingJson,
      manifestSha256: data.manifestSha256.present
          ? data.manifestSha256.value
          : this.manifestSha256,
      assessioFormat: data.assessioFormat.present
          ? data.assessioFormat.value
          : this.assessioFormat,
      lastImportedAt: data.lastImportedAt.present
          ? data.lastImportedAt.value
          : this.lastImportedAt,
      taskSheetSha256: data.taskSheetSha256.present
          ? data.taskSheetSha256.value
          : this.taskSheetSha256,
      rubricSha256: data.rubricSha256.present
          ? data.rubricSha256.value
          : this.rubricSha256,
      solutionSha256: data.solutionSha256.present
          ? data.solutionSha256.value
          : this.solutionSha256,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Exam(')
          ..write('id: $id, ')
          ..write('parentExamId: $parentExamId, ')
          ..write('variantName: $variantName, ')
          ..write('groupId: $groupId, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('source: $source, ')
          ..write('gradeSchemeJson: $gradeSchemeJson, ')
          ..write('structureJson: $structureJson, ')
          ..write('gradeLabelMappingJson: $gradeLabelMappingJson, ')
          ..write('manifestSha256: $manifestSha256, ')
          ..write('assessioFormat: $assessioFormat, ')
          ..write('lastImportedAt: $lastImportedAt, ')
          ..write('taskSheetSha256: $taskSheetSha256, ')
          ..write('rubricSha256: $rubricSha256, ')
          ..write('solutionSha256: $solutionSha256, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    parentExamId,
    variantName,
    groupId,
    title,
    date,
    categoryId,
    categoryName,
    source,
    gradeSchemeJson,
    structureJson,
    gradeLabelMappingJson,
    manifestSha256,
    assessioFormat,
    lastImportedAt,
    taskSheetSha256,
    rubricSha256,
    solutionSha256,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Exam &&
          other.id == this.id &&
          other.parentExamId == this.parentExamId &&
          other.variantName == this.variantName &&
          other.groupId == this.groupId &&
          other.title == this.title &&
          other.date == this.date &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.source == this.source &&
          other.gradeSchemeJson == this.gradeSchemeJson &&
          other.structureJson == this.structureJson &&
          other.gradeLabelMappingJson == this.gradeLabelMappingJson &&
          other.manifestSha256 == this.manifestSha256 &&
          other.assessioFormat == this.assessioFormat &&
          other.lastImportedAt == this.lastImportedAt &&
          other.taskSheetSha256 == this.taskSheetSha256 &&
          other.rubricSha256 == this.rubricSha256 &&
          other.solutionSha256 == this.solutionSha256 &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ExamsTableCompanion extends UpdateCompanion<Exam> {
  final Value<int> id;
  final Value<int?> parentExamId;
  final Value<String?> variantName;
  final Value<int> groupId;
  final Value<String> title;
  final Value<DateTime> date;
  final Value<String> categoryId;
  final Value<String> categoryName;
  final Value<String> source;
  final Value<String> gradeSchemeJson;
  final Value<String> structureJson;
  final Value<String?> gradeLabelMappingJson;
  final Value<String?> manifestSha256;
  final Value<int?> assessioFormat;
  final Value<DateTime?> lastImportedAt;
  final Value<String?> taskSheetSha256;
  final Value<String?> rubricSha256;
  final Value<String?> solutionSha256;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ExamsTableCompanion({
    this.id = const Value.absent(),
    this.parentExamId = const Value.absent(),
    this.variantName = const Value.absent(),
    this.groupId = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.source = const Value.absent(),
    this.gradeSchemeJson = const Value.absent(),
    this.structureJson = const Value.absent(),
    this.gradeLabelMappingJson = const Value.absent(),
    this.manifestSha256 = const Value.absent(),
    this.assessioFormat = const Value.absent(),
    this.lastImportedAt = const Value.absent(),
    this.taskSheetSha256 = const Value.absent(),
    this.rubricSha256 = const Value.absent(),
    this.solutionSha256 = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ExamsTableCompanion.insert({
    this.id = const Value.absent(),
    this.parentExamId = const Value.absent(),
    this.variantName = const Value.absent(),
    required int groupId,
    required String title,
    required DateTime date,
    required String categoryId,
    required String categoryName,
    this.source = const Value.absent(),
    required String gradeSchemeJson,
    this.structureJson = const Value.absent(),
    this.gradeLabelMappingJson = const Value.absent(),
    this.manifestSha256 = const Value.absent(),
    this.assessioFormat = const Value.absent(),
    this.lastImportedAt = const Value.absent(),
    this.taskSheetSha256 = const Value.absent(),
    this.rubricSha256 = const Value.absent(),
    this.solutionSha256 = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : groupId = Value(groupId),
       title = Value(title),
       date = Value(date),
       categoryId = Value(categoryId),
       categoryName = Value(categoryName),
       gradeSchemeJson = Value(gradeSchemeJson);
  static Insertable<Exam> custom({
    Expression<int>? id,
    Expression<int>? parentExamId,
    Expression<String>? variantName,
    Expression<int>? groupId,
    Expression<String>? title,
    Expression<DateTime>? date,
    Expression<String>? categoryId,
    Expression<String>? categoryName,
    Expression<String>? source,
    Expression<String>? gradeSchemeJson,
    Expression<String>? structureJson,
    Expression<String>? gradeLabelMappingJson,
    Expression<String>? manifestSha256,
    Expression<int>? assessioFormat,
    Expression<DateTime>? lastImportedAt,
    Expression<String>? taskSheetSha256,
    Expression<String>? rubricSha256,
    Expression<String>? solutionSha256,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentExamId != null) 'parent_exam_id': parentExamId,
      if (variantName != null) 'variant_name': variantName,
      if (groupId != null) 'group_id': groupId,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (source != null) 'source': source,
      if (gradeSchemeJson != null) 'grade_scheme_json': gradeSchemeJson,
      if (structureJson != null) 'structure_json': structureJson,
      if (gradeLabelMappingJson != null)
        'grade_label_mapping_json': gradeLabelMappingJson,
      if (manifestSha256 != null) 'manifest_sha256': manifestSha256,
      if (assessioFormat != null) 'assessio_format': assessioFormat,
      if (lastImportedAt != null) 'last_imported_at': lastImportedAt,
      if (taskSheetSha256 != null) 'task_sheet_sha256': taskSheetSha256,
      if (rubricSha256 != null) 'rubric_sha256': rubricSha256,
      if (solutionSha256 != null) 'solution_sha256': solutionSha256,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ExamsTableCompanion copyWith({
    Value<int>? id,
    Value<int?>? parentExamId,
    Value<String?>? variantName,
    Value<int>? groupId,
    Value<String>? title,
    Value<DateTime>? date,
    Value<String>? categoryId,
    Value<String>? categoryName,
    Value<String>? source,
    Value<String>? gradeSchemeJson,
    Value<String>? structureJson,
    Value<String?>? gradeLabelMappingJson,
    Value<String?>? manifestSha256,
    Value<int?>? assessioFormat,
    Value<DateTime?>? lastImportedAt,
    Value<String?>? taskSheetSha256,
    Value<String?>? rubricSha256,
    Value<String?>? solutionSha256,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ExamsTableCompanion(
      id: id ?? this.id,
      parentExamId: parentExamId ?? this.parentExamId,
      variantName: variantName ?? this.variantName,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      source: source ?? this.source,
      gradeSchemeJson: gradeSchemeJson ?? this.gradeSchemeJson,
      structureJson: structureJson ?? this.structureJson,
      gradeLabelMappingJson:
          gradeLabelMappingJson ?? this.gradeLabelMappingJson,
      manifestSha256: manifestSha256 ?? this.manifestSha256,
      assessioFormat: assessioFormat ?? this.assessioFormat,
      lastImportedAt: lastImportedAt ?? this.lastImportedAt,
      taskSheetSha256: taskSheetSha256 ?? this.taskSheetSha256,
      rubricSha256: rubricSha256 ?? this.rubricSha256,
      solutionSha256: solutionSha256 ?? this.solutionSha256,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (parentExamId.present) {
      map['parent_exam_id'] = Variable<int>(parentExamId.value);
    }
    if (variantName.present) {
      map['variant_name'] = Variable<String>(variantName.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (gradeSchemeJson.present) {
      map['grade_scheme_json'] = Variable<String>(gradeSchemeJson.value);
    }
    if (structureJson.present) {
      map['structure_json'] = Variable<String>(structureJson.value);
    }
    if (gradeLabelMappingJson.present) {
      map['grade_label_mapping_json'] = Variable<String>(
        gradeLabelMappingJson.value,
      );
    }
    if (manifestSha256.present) {
      map['manifest_sha256'] = Variable<String>(manifestSha256.value);
    }
    if (assessioFormat.present) {
      map['assessio_format'] = Variable<int>(assessioFormat.value);
    }
    if (lastImportedAt.present) {
      map['last_imported_at'] = Variable<DateTime>(lastImportedAt.value);
    }
    if (taskSheetSha256.present) {
      map['task_sheet_sha256'] = Variable<String>(taskSheetSha256.value);
    }
    if (rubricSha256.present) {
      map['rubric_sha256'] = Variable<String>(rubricSha256.value);
    }
    if (solutionSha256.present) {
      map['solution_sha256'] = Variable<String>(solutionSha256.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamsTableCompanion(')
          ..write('id: $id, ')
          ..write('parentExamId: $parentExamId, ')
          ..write('variantName: $variantName, ')
          ..write('groupId: $groupId, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('source: $source, ')
          ..write('gradeSchemeJson: $gradeSchemeJson, ')
          ..write('structureJson: $structureJson, ')
          ..write('gradeLabelMappingJson: $gradeLabelMappingJson, ')
          ..write('manifestSha256: $manifestSha256, ')
          ..write('assessioFormat: $assessioFormat, ')
          ..write('lastImportedAt: $lastImportedAt, ')
          ..write('taskSheetSha256: $taskSheetSha256, ')
          ..write('rubricSha256: $rubricSha256, ')
          ..write('solutionSha256: $solutionSha256, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ExamExpectationsTableTable extends ExamExpectationsTable
    with TableInfo<$ExamExpectationsTableTable, ExamExpectation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamExpectationsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<int> examId = GeneratedColumn<int>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _matchKeyMeta = const VerificationMeta(
    'matchKey',
  );
  @override
  late final GeneratedColumn<String> matchKey = GeneratedColumn<String>(
    'match_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('regular'),
  );
  static const VerificationMeta _taskMeta = const VerificationMeta('task');
  @override
  late final GeneratedColumn<String> task = GeneratedColumn<String>(
    'task',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _partMeta = const VerificationMeta('part');
  @override
  late final GeneratedColumn<String> part = GeneratedColumn<String>(
    'part',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupKeyMeta = const VerificationMeta(
    'groupKey',
  );
  @override
  late final GeneratedColumn<String> groupKey = GeneratedColumn<String>(
    'group_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreKeyMeta = const VerificationMeta(
    'scoreKey',
  );
  @override
  late final GeneratedColumn<String> scoreKey = GeneratedColumn<String>(
    'score_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxPointsMeta = const VerificationMeta(
    'maxPoints',
  );
  @override
  late final GeneratedColumn<double> maxPoints = GeneratedColumn<double>(
    'max_points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examId,
    matchKey,
    kind,
    task,
    part,
    groupKey,
    scoreKey,
    description,
    label,
    maxPoints,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_expectations_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamExpectation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('match_key')) {
      context.handle(
        _matchKeyMeta,
        matchKey.isAcceptableOrUnknown(data['match_key']!, _matchKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_matchKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('task')) {
      context.handle(
        _taskMeta,
        task.isAcceptableOrUnknown(data['task']!, _taskMeta),
      );
    }
    if (data.containsKey('part')) {
      context.handle(
        _partMeta,
        part.isAcceptableOrUnknown(data['part']!, _partMeta),
      );
    }
    if (data.containsKey('group_key')) {
      context.handle(
        _groupKeyMeta,
        groupKey.isAcceptableOrUnknown(data['group_key']!, _groupKeyMeta),
      );
    }
    if (data.containsKey('score_key')) {
      context.handle(
        _scoreKeyMeta,
        scoreKey.isAcceptableOrUnknown(data['score_key']!, _scoreKeyMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('max_points')) {
      context.handle(
        _maxPointsMeta,
        maxPoints.isAcceptableOrUnknown(data['max_points']!, _maxPointsMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {examId, matchKey},
  ];
  @override
  ExamExpectation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamExpectation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_id'],
      )!,
      matchKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      task: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task'],
      )!,
      part: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part'],
      ),
      groupKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_key'],
      ),
      scoreKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}score_key'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      maxPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_points'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExamExpectationsTableTable createAlias(String alias) {
    return $ExamExpectationsTableTable(attachedDatabase, alias);
  }
}

class ExamExpectation extends DataClass implements Insertable<ExamExpectation> {
  final int id;
  final int examId;

  /// Identity across Typst re-imports: `id:<assessio id>` or a key derived
  /// from kind, task, part and description.
  final String matchKey;

  /// `regular`, `elective`, `alternative` (0-point note) or `additional`.
  final String kind;
  final String task;
  final String? part;

  /// Task group (regular) or elective group (elective) id.
  final String? groupKey;

  /// assessio score key, e.g. `2a.3`; used for the rubric export.
  final String? scoreKey;
  final String description;

  /// Category label such as `AFB II`.
  final String? label;
  final double maxPoints;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ExamExpectation({
    required this.id,
    required this.examId,
    required this.matchKey,
    required this.kind,
    required this.task,
    this.part,
    this.groupKey,
    this.scoreKey,
    required this.description,
    this.label,
    required this.maxPoints,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exam_id'] = Variable<int>(examId);
    map['match_key'] = Variable<String>(matchKey);
    map['kind'] = Variable<String>(kind);
    map['task'] = Variable<String>(task);
    if (!nullToAbsent || part != null) {
      map['part'] = Variable<String>(part);
    }
    if (!nullToAbsent || groupKey != null) {
      map['group_key'] = Variable<String>(groupKey);
    }
    if (!nullToAbsent || scoreKey != null) {
      map['score_key'] = Variable<String>(scoreKey);
    }
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['max_points'] = Variable<double>(maxPoints);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExamExpectationsTableCompanion toCompanion(bool nullToAbsent) {
    return ExamExpectationsTableCompanion(
      id: Value(id),
      examId: Value(examId),
      matchKey: Value(matchKey),
      kind: Value(kind),
      task: Value(task),
      part: part == null && nullToAbsent ? const Value.absent() : Value(part),
      groupKey: groupKey == null && nullToAbsent
          ? const Value.absent()
          : Value(groupKey),
      scoreKey: scoreKey == null && nullToAbsent
          ? const Value.absent()
          : Value(scoreKey),
      description: Value(description),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      maxPoints: Value(maxPoints),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExamExpectation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamExpectation(
      id: serializer.fromJson<int>(json['id']),
      examId: serializer.fromJson<int>(json['examId']),
      matchKey: serializer.fromJson<String>(json['matchKey']),
      kind: serializer.fromJson<String>(json['kind']),
      task: serializer.fromJson<String>(json['task']),
      part: serializer.fromJson<String?>(json['part']),
      groupKey: serializer.fromJson<String?>(json['groupKey']),
      scoreKey: serializer.fromJson<String?>(json['scoreKey']),
      description: serializer.fromJson<String>(json['description']),
      label: serializer.fromJson<String?>(json['label']),
      maxPoints: serializer.fromJson<double>(json['maxPoints']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'examId': serializer.toJson<int>(examId),
      'matchKey': serializer.toJson<String>(matchKey),
      'kind': serializer.toJson<String>(kind),
      'task': serializer.toJson<String>(task),
      'part': serializer.toJson<String?>(part),
      'groupKey': serializer.toJson<String?>(groupKey),
      'scoreKey': serializer.toJson<String?>(scoreKey),
      'description': serializer.toJson<String>(description),
      'label': serializer.toJson<String?>(label),
      'maxPoints': serializer.toJson<double>(maxPoints),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExamExpectation copyWith({
    int? id,
    int? examId,
    String? matchKey,
    String? kind,
    String? task,
    Value<String?> part = const Value.absent(),
    Value<String?> groupKey = const Value.absent(),
    Value<String?> scoreKey = const Value.absent(),
    String? description,
    Value<String?> label = const Value.absent(),
    double? maxPoints,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ExamExpectation(
    id: id ?? this.id,
    examId: examId ?? this.examId,
    matchKey: matchKey ?? this.matchKey,
    kind: kind ?? this.kind,
    task: task ?? this.task,
    part: part.present ? part.value : this.part,
    groupKey: groupKey.present ? groupKey.value : this.groupKey,
    scoreKey: scoreKey.present ? scoreKey.value : this.scoreKey,
    description: description ?? this.description,
    label: label.present ? label.value : this.label,
    maxPoints: maxPoints ?? this.maxPoints,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ExamExpectation copyWithCompanion(ExamExpectationsTableCompanion data) {
    return ExamExpectation(
      id: data.id.present ? data.id.value : this.id,
      examId: data.examId.present ? data.examId.value : this.examId,
      matchKey: data.matchKey.present ? data.matchKey.value : this.matchKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      task: data.task.present ? data.task.value : this.task,
      part: data.part.present ? data.part.value : this.part,
      groupKey: data.groupKey.present ? data.groupKey.value : this.groupKey,
      scoreKey: data.scoreKey.present ? data.scoreKey.value : this.scoreKey,
      description: data.description.present
          ? data.description.value
          : this.description,
      label: data.label.present ? data.label.value : this.label,
      maxPoints: data.maxPoints.present ? data.maxPoints.value : this.maxPoints,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamExpectation(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('matchKey: $matchKey, ')
          ..write('kind: $kind, ')
          ..write('task: $task, ')
          ..write('part: $part, ')
          ..write('groupKey: $groupKey, ')
          ..write('scoreKey: $scoreKey, ')
          ..write('description: $description, ')
          ..write('label: $label, ')
          ..write('maxPoints: $maxPoints, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    examId,
    matchKey,
    kind,
    task,
    part,
    groupKey,
    scoreKey,
    description,
    label,
    maxPoints,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamExpectation &&
          other.id == this.id &&
          other.examId == this.examId &&
          other.matchKey == this.matchKey &&
          other.kind == this.kind &&
          other.task == this.task &&
          other.part == this.part &&
          other.groupKey == this.groupKey &&
          other.scoreKey == this.scoreKey &&
          other.description == this.description &&
          other.label == this.label &&
          other.maxPoints == this.maxPoints &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ExamExpectationsTableCompanion extends UpdateCompanion<ExamExpectation> {
  final Value<int> id;
  final Value<int> examId;
  final Value<String> matchKey;
  final Value<String> kind;
  final Value<String> task;
  final Value<String?> part;
  final Value<String?> groupKey;
  final Value<String?> scoreKey;
  final Value<String> description;
  final Value<String?> label;
  final Value<double> maxPoints;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ExamExpectationsTableCompanion({
    this.id = const Value.absent(),
    this.examId = const Value.absent(),
    this.matchKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.task = const Value.absent(),
    this.part = const Value.absent(),
    this.groupKey = const Value.absent(),
    this.scoreKey = const Value.absent(),
    this.description = const Value.absent(),
    this.label = const Value.absent(),
    this.maxPoints = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ExamExpectationsTableCompanion.insert({
    this.id = const Value.absent(),
    required int examId,
    required String matchKey,
    this.kind = const Value.absent(),
    this.task = const Value.absent(),
    this.part = const Value.absent(),
    this.groupKey = const Value.absent(),
    this.scoreKey = const Value.absent(),
    this.description = const Value.absent(),
    this.label = const Value.absent(),
    this.maxPoints = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : examId = Value(examId),
       matchKey = Value(matchKey);
  static Insertable<ExamExpectation> custom({
    Expression<int>? id,
    Expression<int>? examId,
    Expression<String>? matchKey,
    Expression<String>? kind,
    Expression<String>? task,
    Expression<String>? part,
    Expression<String>? groupKey,
    Expression<String>? scoreKey,
    Expression<String>? description,
    Expression<String>? label,
    Expression<double>? maxPoints,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examId != null) 'exam_id': examId,
      if (matchKey != null) 'match_key': matchKey,
      if (kind != null) 'kind': kind,
      if (task != null) 'task': task,
      if (part != null) 'part': part,
      if (groupKey != null) 'group_key': groupKey,
      if (scoreKey != null) 'score_key': scoreKey,
      if (description != null) 'description': description,
      if (label != null) 'label': label,
      if (maxPoints != null) 'max_points': maxPoints,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ExamExpectationsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? examId,
    Value<String>? matchKey,
    Value<String>? kind,
    Value<String>? task,
    Value<String?>? part,
    Value<String?>? groupKey,
    Value<String?>? scoreKey,
    Value<String>? description,
    Value<String?>? label,
    Value<double>? maxPoints,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ExamExpectationsTableCompanion(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      matchKey: matchKey ?? this.matchKey,
      kind: kind ?? this.kind,
      task: task ?? this.task,
      part: part ?? this.part,
      groupKey: groupKey ?? this.groupKey,
      scoreKey: scoreKey ?? this.scoreKey,
      description: description ?? this.description,
      label: label ?? this.label,
      maxPoints: maxPoints ?? this.maxPoints,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<int>(examId.value);
    }
    if (matchKey.present) {
      map['match_key'] = Variable<String>(matchKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (task.present) {
      map['task'] = Variable<String>(task.value);
    }
    if (part.present) {
      map['part'] = Variable<String>(part.value);
    }
    if (groupKey.present) {
      map['group_key'] = Variable<String>(groupKey.value);
    }
    if (scoreKey.present) {
      map['score_key'] = Variable<String>(scoreKey.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (maxPoints.present) {
      map['max_points'] = Variable<double>(maxPoints.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamExpectationsTableCompanion(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('matchKey: $matchKey, ')
          ..write('kind: $kind, ')
          ..write('task: $task, ')
          ..write('part: $part, ')
          ..write('groupKey: $groupKey, ')
          ..write('scoreKey: $scoreKey, ')
          ..write('description: $description, ')
          ..write('label: $label, ')
          ..write('maxPoints: $maxPoints, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ExamParticipantsTableTable extends ExamParticipantsTable
    with TableInfo<$ExamParticipantsTableTable, ExamParticipant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamParticipantsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<int> examId = GeneratedColumn<int>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('present'),
  );
  static const VerificationMeta _assignedVariantIdMeta = const VerificationMeta(
    'assignedVariantId',
  );
  @override
  late final GeneratedColumn<int> assignedVariantId = GeneratedColumn<int>(
    'assigned_variant_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams_table (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _makeupPendingMeta = const VerificationMeta(
    'makeupPending',
  );
  @override
  late final GeneratedColumn<bool> makeupPending = GeneratedColumn<bool>(
    'makeup_pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("makeup_pending" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _gradeOverrideMeta = const VerificationMeta(
    'gradeOverride',
  );
  @override
  late final GeneratedColumn<String> gradeOverride = GeneratedColumn<String>(
    'grade_override',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _overrideReasonMeta = const VerificationMeta(
    'overrideReason',
  );
  @override
  late final GeneratedColumn<String> overrideReason = GeneratedColumn<String>(
    'override_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examId,
    studentId,
    status,
    assignedVariantId,
    makeupPending,
    gradeOverride,
    overrideReason,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_participants_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamParticipant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('assigned_variant_id')) {
      context.handle(
        _assignedVariantIdMeta,
        assignedVariantId.isAcceptableOrUnknown(
          data['assigned_variant_id']!,
          _assignedVariantIdMeta,
        ),
      );
    }
    if (data.containsKey('makeup_pending')) {
      context.handle(
        _makeupPendingMeta,
        makeupPending.isAcceptableOrUnknown(
          data['makeup_pending']!,
          _makeupPendingMeta,
        ),
      );
    }
    if (data.containsKey('grade_override')) {
      context.handle(
        _gradeOverrideMeta,
        gradeOverride.isAcceptableOrUnknown(
          data['grade_override']!,
          _gradeOverrideMeta,
        ),
      );
    }
    if (data.containsKey('override_reason')) {
      context.handle(
        _overrideReasonMeta,
        overrideReason.isAcceptableOrUnknown(
          data['override_reason']!,
          _overrideReasonMeta,
        ),
      );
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
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {examId, studentId},
  ];
  @override
  ExamParticipant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamParticipant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      assignedVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assigned_variant_id'],
      ),
      makeupPending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}makeup_pending'],
      )!,
      gradeOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_override'],
      ),
      overrideReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}override_reason'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExamParticipantsTableTable createAlias(String alias) {
    return $ExamParticipantsTableTable(attachedDatabase, alias);
  }
}

class ExamParticipant extends DataClass implements Insertable<ExamParticipant> {
  final int id;
  final int examId;
  final int studentId;

  /// `present`, `absent` or `excused`. Absent and excused students get no
  /// grade.
  final String status;

  /// Only the original exam stores the assignment. Null selects the original.
  final int? assignedVariantId;
  final bool makeupPending;

  /// Replaces the computed grade, e.g. after an attempt to cheat.
  final String? gradeOverride;
  final String? overrideReason;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ExamParticipant({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.status,
    this.assignedVariantId,
    required this.makeupPending,
    this.gradeOverride,
    this.overrideReason,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exam_id'] = Variable<int>(examId);
    map['student_id'] = Variable<int>(studentId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || assignedVariantId != null) {
      map['assigned_variant_id'] = Variable<int>(assignedVariantId);
    }
    map['makeup_pending'] = Variable<bool>(makeupPending);
    if (!nullToAbsent || gradeOverride != null) {
      map['grade_override'] = Variable<String>(gradeOverride);
    }
    if (!nullToAbsent || overrideReason != null) {
      map['override_reason'] = Variable<String>(overrideReason);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExamParticipantsTableCompanion toCompanion(bool nullToAbsent) {
    return ExamParticipantsTableCompanion(
      id: Value(id),
      examId: Value(examId),
      studentId: Value(studentId),
      status: Value(status),
      assignedVariantId: assignedVariantId == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedVariantId),
      makeupPending: Value(makeupPending),
      gradeOverride: gradeOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(gradeOverride),
      overrideReason: overrideReason == null && nullToAbsent
          ? const Value.absent()
          : Value(overrideReason),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExamParticipant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamParticipant(
      id: serializer.fromJson<int>(json['id']),
      examId: serializer.fromJson<int>(json['examId']),
      studentId: serializer.fromJson<int>(json['studentId']),
      status: serializer.fromJson<String>(json['status']),
      assignedVariantId: serializer.fromJson<int?>(json['assignedVariantId']),
      makeupPending: serializer.fromJson<bool>(json['makeupPending']),
      gradeOverride: serializer.fromJson<String?>(json['gradeOverride']),
      overrideReason: serializer.fromJson<String?>(json['overrideReason']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'examId': serializer.toJson<int>(examId),
      'studentId': serializer.toJson<int>(studentId),
      'status': serializer.toJson<String>(status),
      'assignedVariantId': serializer.toJson<int?>(assignedVariantId),
      'makeupPending': serializer.toJson<bool>(makeupPending),
      'gradeOverride': serializer.toJson<String?>(gradeOverride),
      'overrideReason': serializer.toJson<String?>(overrideReason),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExamParticipant copyWith({
    int? id,
    int? examId,
    int? studentId,
    String? status,
    Value<int?> assignedVariantId = const Value.absent(),
    bool? makeupPending,
    Value<String?> gradeOverride = const Value.absent(),
    Value<String?> overrideReason = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ExamParticipant(
    id: id ?? this.id,
    examId: examId ?? this.examId,
    studentId: studentId ?? this.studentId,
    status: status ?? this.status,
    assignedVariantId: assignedVariantId.present
        ? assignedVariantId.value
        : this.assignedVariantId,
    makeupPending: makeupPending ?? this.makeupPending,
    gradeOverride: gradeOverride.present
        ? gradeOverride.value
        : this.gradeOverride,
    overrideReason: overrideReason.present
        ? overrideReason.value
        : this.overrideReason,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ExamParticipant copyWithCompanion(ExamParticipantsTableCompanion data) {
    return ExamParticipant(
      id: data.id.present ? data.id.value : this.id,
      examId: data.examId.present ? data.examId.value : this.examId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      status: data.status.present ? data.status.value : this.status,
      assignedVariantId: data.assignedVariantId.present
          ? data.assignedVariantId.value
          : this.assignedVariantId,
      makeupPending: data.makeupPending.present
          ? data.makeupPending.value
          : this.makeupPending,
      gradeOverride: data.gradeOverride.present
          ? data.gradeOverride.value
          : this.gradeOverride,
      overrideReason: data.overrideReason.present
          ? data.overrideReason.value
          : this.overrideReason,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamParticipant(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('studentId: $studentId, ')
          ..write('status: $status, ')
          ..write('assignedVariantId: $assignedVariantId, ')
          ..write('makeupPending: $makeupPending, ')
          ..write('gradeOverride: $gradeOverride, ')
          ..write('overrideReason: $overrideReason, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    examId,
    studentId,
    status,
    assignedVariantId,
    makeupPending,
    gradeOverride,
    overrideReason,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamParticipant &&
          other.id == this.id &&
          other.examId == this.examId &&
          other.studentId == this.studentId &&
          other.status == this.status &&
          other.assignedVariantId == this.assignedVariantId &&
          other.makeupPending == this.makeupPending &&
          other.gradeOverride == this.gradeOverride &&
          other.overrideReason == this.overrideReason &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ExamParticipantsTableCompanion extends UpdateCompanion<ExamParticipant> {
  final Value<int> id;
  final Value<int> examId;
  final Value<int> studentId;
  final Value<String> status;
  final Value<int?> assignedVariantId;
  final Value<bool> makeupPending;
  final Value<String?> gradeOverride;
  final Value<String?> overrideReason;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ExamParticipantsTableCompanion({
    this.id = const Value.absent(),
    this.examId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.status = const Value.absent(),
    this.assignedVariantId = const Value.absent(),
    this.makeupPending = const Value.absent(),
    this.gradeOverride = const Value.absent(),
    this.overrideReason = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ExamParticipantsTableCompanion.insert({
    this.id = const Value.absent(),
    required int examId,
    required int studentId,
    this.status = const Value.absent(),
    this.assignedVariantId = const Value.absent(),
    this.makeupPending = const Value.absent(),
    this.gradeOverride = const Value.absent(),
    this.overrideReason = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : examId = Value(examId),
       studentId = Value(studentId);
  static Insertable<ExamParticipant> custom({
    Expression<int>? id,
    Expression<int>? examId,
    Expression<int>? studentId,
    Expression<String>? status,
    Expression<int>? assignedVariantId,
    Expression<bool>? makeupPending,
    Expression<String>? gradeOverride,
    Expression<String>? overrideReason,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examId != null) 'exam_id': examId,
      if (studentId != null) 'student_id': studentId,
      if (status != null) 'status': status,
      if (assignedVariantId != null) 'assigned_variant_id': assignedVariantId,
      if (makeupPending != null) 'makeup_pending': makeupPending,
      if (gradeOverride != null) 'grade_override': gradeOverride,
      if (overrideReason != null) 'override_reason': overrideReason,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ExamParticipantsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? examId,
    Value<int>? studentId,
    Value<String>? status,
    Value<int?>? assignedVariantId,
    Value<bool>? makeupPending,
    Value<String?>? gradeOverride,
    Value<String?>? overrideReason,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ExamParticipantsTableCompanion(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      studentId: studentId ?? this.studentId,
      status: status ?? this.status,
      assignedVariantId: assignedVariantId ?? this.assignedVariantId,
      makeupPending: makeupPending ?? this.makeupPending,
      gradeOverride: gradeOverride ?? this.gradeOverride,
      overrideReason: overrideReason ?? this.overrideReason,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<int>(examId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (assignedVariantId.present) {
      map['assigned_variant_id'] = Variable<int>(assignedVariantId.value);
    }
    if (makeupPending.present) {
      map['makeup_pending'] = Variable<bool>(makeupPending.value);
    }
    if (gradeOverride.present) {
      map['grade_override'] = Variable<String>(gradeOverride.value);
    }
    if (overrideReason.present) {
      map['override_reason'] = Variable<String>(overrideReason.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamParticipantsTableCompanion(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('studentId: $studentId, ')
          ..write('status: $status, ')
          ..write('assignedVariantId: $assignedVariantId, ')
          ..write('makeupPending: $makeupPending, ')
          ..write('gradeOverride: $gradeOverride, ')
          ..write('overrideReason: $overrideReason, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ExamScoresTableTable extends ExamScoresTable
    with TableInfo<$ExamScoresTableTable, ExamScore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamScoresTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<int> examId = GeneratedColumn<int>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _expectationIdMeta = const VerificationMeta(
    'expectationId',
  );
  @override
  late final GeneratedColumn<int> expectationId = GeneratedColumn<int>(
    'expectation_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exam_expectations_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<double> points = GeneratedColumn<double>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examId,
    expectationId,
    studentId,
    points,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_scores_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamScore> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('expectation_id')) {
      context.handle(
        _expectationIdMeta,
        expectationId.isAcceptableOrUnknown(
          data['expectation_id']!,
          _expectationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectationIdMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {expectationId, studentId},
  ];
  @override
  ExamScore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamScore(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_id'],
      )!,
      expectationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expectation_id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExamScoresTableTable createAlias(String alias) {
    return $ExamScoresTableTable(attachedDatabase, alias);
  }
}

class ExamScore extends DataClass implements Insertable<ExamScore> {
  final int id;
  final int examId;
  final int expectationId;
  final int studentId;
  final double points;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ExamScore({
    required this.id,
    required this.examId,
    required this.expectationId,
    required this.studentId,
    required this.points,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exam_id'] = Variable<int>(examId);
    map['expectation_id'] = Variable<int>(expectationId);
    map['student_id'] = Variable<int>(studentId);
    map['points'] = Variable<double>(points);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExamScoresTableCompanion toCompanion(bool nullToAbsent) {
    return ExamScoresTableCompanion(
      id: Value(id),
      examId: Value(examId),
      expectationId: Value(expectationId),
      studentId: Value(studentId),
      points: Value(points),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExamScore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamScore(
      id: serializer.fromJson<int>(json['id']),
      examId: serializer.fromJson<int>(json['examId']),
      expectationId: serializer.fromJson<int>(json['expectationId']),
      studentId: serializer.fromJson<int>(json['studentId']),
      points: serializer.fromJson<double>(json['points']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'examId': serializer.toJson<int>(examId),
      'expectationId': serializer.toJson<int>(expectationId),
      'studentId': serializer.toJson<int>(studentId),
      'points': serializer.toJson<double>(points),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExamScore copyWith({
    int? id,
    int? examId,
    int? expectationId,
    int? studentId,
    double? points,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ExamScore(
    id: id ?? this.id,
    examId: examId ?? this.examId,
    expectationId: expectationId ?? this.expectationId,
    studentId: studentId ?? this.studentId,
    points: points ?? this.points,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ExamScore copyWithCompanion(ExamScoresTableCompanion data) {
    return ExamScore(
      id: data.id.present ? data.id.value : this.id,
      examId: data.examId.present ? data.examId.value : this.examId,
      expectationId: data.expectationId.present
          ? data.expectationId.value
          : this.expectationId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      points: data.points.present ? data.points.value : this.points,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamScore(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('expectationId: $expectationId, ')
          ..write('studentId: $studentId, ')
          ..write('points: $points, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    examId,
    expectationId,
    studentId,
    points,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamScore &&
          other.id == this.id &&
          other.examId == this.examId &&
          other.expectationId == this.expectationId &&
          other.studentId == this.studentId &&
          other.points == this.points &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ExamScoresTableCompanion extends UpdateCompanion<ExamScore> {
  final Value<int> id;
  final Value<int> examId;
  final Value<int> expectationId;
  final Value<int> studentId;
  final Value<double> points;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ExamScoresTableCompanion({
    this.id = const Value.absent(),
    this.examId = const Value.absent(),
    this.expectationId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.points = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ExamScoresTableCompanion.insert({
    this.id = const Value.absent(),
    required int examId,
    required int expectationId,
    required int studentId,
    required double points,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : examId = Value(examId),
       expectationId = Value(expectationId),
       studentId = Value(studentId),
       points = Value(points);
  static Insertable<ExamScore> custom({
    Expression<int>? id,
    Expression<int>? examId,
    Expression<int>? expectationId,
    Expression<int>? studentId,
    Expression<double>? points,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examId != null) 'exam_id': examId,
      if (expectationId != null) 'expectation_id': expectationId,
      if (studentId != null) 'student_id': studentId,
      if (points != null) 'points': points,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ExamScoresTableCompanion copyWith({
    Value<int>? id,
    Value<int>? examId,
    Value<int>? expectationId,
    Value<int>? studentId,
    Value<double>? points,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ExamScoresTableCompanion(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      expectationId: expectationId ?? this.expectationId,
      studentId: studentId ?? this.studentId,
      points: points ?? this.points,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<int>(examId.value);
    }
    if (expectationId.present) {
      map['expectation_id'] = Variable<int>(expectationId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (points.present) {
      map['points'] = Variable<double>(points.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamScoresTableCompanion(')
          ..write('id: $id, ')
          ..write('examId: $examId, ')
          ..write('expectationId: $expectationId, ')
          ..write('studentId: $studentId, ')
          ..write('points: $points, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StudentRelationsTableTable extends StudentRelationsTable
    with TableInfo<$StudentRelationsTableTable, StudentRelation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentRelationsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _studentAIdMeta = const VerificationMeta(
    'studentAId',
  );
  @override
  late final GeneratedColumn<int> studentAId = GeneratedColumn<int>(
    'student_a_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentBIdMeta = const VerificationMeta(
    'studentBId',
  );
  @override
  late final GeneratedColumn<int> studentBId = GeneratedColumn<int>(
    'student_b_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _isPositiveMeta = const VerificationMeta(
    'isPositive',
  );
  @override
  late final GeneratedColumn<bool> isPositive = GeneratedColumn<bool>(
    'is_positive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_positive" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentAId,
    studentBId,
    isPositive,
    comment,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'student_relations_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentRelation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_a_id')) {
      context.handle(
        _studentAIdMeta,
        studentAId.isAcceptableOrUnknown(
          data['student_a_id']!,
          _studentAIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentAIdMeta);
    }
    if (data.containsKey('student_b_id')) {
      context.handle(
        _studentBIdMeta,
        studentBId.isAcceptableOrUnknown(
          data['student_b_id']!,
          _studentBIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentBIdMeta);
    }
    if (data.containsKey('is_positive')) {
      context.handle(
        _isPositiveMeta,
        isPositive.isAcceptableOrUnknown(data['is_positive']!, _isPositiveMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {studentAId, studentBId},
  ];
  @override
  StudentRelation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentRelation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentAId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_a_id'],
      )!,
      studentBId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_b_id'],
      )!,
      isPositive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_positive'],
      )!,
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StudentRelationsTableTable createAlias(String alias) {
    return $StudentRelationsTableTable(attachedDatabase, alias);
  }
}

class StudentRelation extends DataClass implements Insertable<StudentRelation> {
  final int id;
  final int studentAId;
  final int studentBId;

  /// `true` when the two should sit together, `false` when they should not.
  final bool isPositive;

  /// Why the rule exists, e.g. "talks too much with him".
  final String? comment;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const StudentRelation({
    required this.id,
    required this.studentAId,
    required this.studentBId,
    required this.isPositive,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_a_id'] = Variable<int>(studentAId);
    map['student_b_id'] = Variable<int>(studentBId);
    map['is_positive'] = Variable<bool>(isPositive);
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StudentRelationsTableCompanion toCompanion(bool nullToAbsent) {
    return StudentRelationsTableCompanion(
      id: Value(id),
      studentAId: Value(studentAId),
      studentBId: Value(studentBId),
      isPositive: Value(isPositive),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory StudentRelation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentRelation(
      id: serializer.fromJson<int>(json['id']),
      studentAId: serializer.fromJson<int>(json['studentAId']),
      studentBId: serializer.fromJson<int>(json['studentBId']),
      isPositive: serializer.fromJson<bool>(json['isPositive']),
      comment: serializer.fromJson<String?>(json['comment']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentAId': serializer.toJson<int>(studentAId),
      'studentBId': serializer.toJson<int>(studentBId),
      'isPositive': serializer.toJson<bool>(isPositive),
      'comment': serializer.toJson<String?>(comment),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StudentRelation copyWith({
    int? id,
    int? studentAId,
    int? studentBId,
    bool? isPositive,
    Value<String?> comment = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => StudentRelation(
    id: id ?? this.id,
    studentAId: studentAId ?? this.studentAId,
    studentBId: studentBId ?? this.studentBId,
    isPositive: isPositive ?? this.isPositive,
    comment: comment.present ? comment.value : this.comment,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StudentRelation copyWithCompanion(StudentRelationsTableCompanion data) {
    return StudentRelation(
      id: data.id.present ? data.id.value : this.id,
      studentAId: data.studentAId.present
          ? data.studentAId.value
          : this.studentAId,
      studentBId: data.studentBId.present
          ? data.studentBId.value
          : this.studentBId,
      isPositive: data.isPositive.present
          ? data.isPositive.value
          : this.isPositive,
      comment: data.comment.present ? data.comment.value : this.comment,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentRelation(')
          ..write('id: $id, ')
          ..write('studentAId: $studentAId, ')
          ..write('studentBId: $studentBId, ')
          ..write('isPositive: $isPositive, ')
          ..write('comment: $comment, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentAId,
    studentBId,
    isPositive,
    comment,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentRelation &&
          other.id == this.id &&
          other.studentAId == this.studentAId &&
          other.studentBId == this.studentBId &&
          other.isPositive == this.isPositive &&
          other.comment == this.comment &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StudentRelationsTableCompanion extends UpdateCompanion<StudentRelation> {
  final Value<int> id;
  final Value<int> studentAId;
  final Value<int> studentBId;
  final Value<bool> isPositive;
  final Value<String?> comment;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const StudentRelationsTableCompanion({
    this.id = const Value.absent(),
    this.studentAId = const Value.absent(),
    this.studentBId = const Value.absent(),
    this.isPositive = const Value.absent(),
    this.comment = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StudentRelationsTableCompanion.insert({
    this.id = const Value.absent(),
    required int studentAId,
    required int studentBId,
    this.isPositive = const Value.absent(),
    this.comment = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : studentAId = Value(studentAId),
       studentBId = Value(studentBId);
  static Insertable<StudentRelation> custom({
    Expression<int>? id,
    Expression<int>? studentAId,
    Expression<int>? studentBId,
    Expression<bool>? isPositive,
    Expression<String>? comment,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentAId != null) 'student_a_id': studentAId,
      if (studentBId != null) 'student_b_id': studentBId,
      if (isPositive != null) 'is_positive': isPositive,
      if (comment != null) 'comment': comment,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StudentRelationsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? studentAId,
    Value<int>? studentBId,
    Value<bool>? isPositive,
    Value<String?>? comment,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return StudentRelationsTableCompanion(
      id: id ?? this.id,
      studentAId: studentAId ?? this.studentAId,
      studentBId: studentBId ?? this.studentBId,
      isPositive: isPositive ?? this.isPositive,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentAId.present) {
      map['student_a_id'] = Variable<int>(studentAId.value);
    }
    if (studentBId.present) {
      map['student_b_id'] = Variable<int>(studentBId.value);
    }
    if (isPositive.present) {
      map['is_positive'] = Variable<bool>(isPositive.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentRelationsTableCompanion(')
          ..write('id: $id, ')
          ..write('studentAId: $studentAId, ')
          ..write('studentBId: $studentBId, ')
          ..write('isPositive: $isPositive, ')
          ..write('comment: $comment, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $GradeEntriesTableTable extends GradeEntriesTable
    with TableInfo<$GradeEntriesTableTable, GradeEntriesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GradeEntriesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionLabelMeta = const VerificationMeta(
    'sessionLabel',
  );
  @override
  late final GeneratedColumn<String> sessionLabel = GeneratedColumn<String>(
    'session_label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 0,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 24,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sonstige-mitarbeit'),
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Sonstige Mitarbeit'),
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<int> examId = GeneratedColumn<int>(
    'exam_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams_table (id) ON DELETE SET NULL',
    ),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    date,
    sessionLabel,
    value,
    categoryId,
    categoryName,
    examId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grade_entries_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<GradeEntriesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('session_label')) {
      context.handle(
        _sessionLabelMeta,
        sessionLabel.isAcceptableOrUnknown(
          data['session_label']!,
          _sessionLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionLabelMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GradeEntriesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GradeEntriesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      sessionLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_label'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $GradeEntriesTableTable createAlias(String alias) {
    return $GradeEntriesTableTable(attachedDatabase, alias);
  }
}

class GradeEntriesTableData extends DataClass
    implements Insertable<GradeEntriesTableData> {
  final int id;
  final int studentId;
  final DateTime date;
  final String sessionLabel;
  final String value;
  final String categoryId;
  final String categoryName;

  /// The exam this grade was computed from. Such entries are owned by the
  /// exam: it creates, updates and deletes them.
  final int? examId;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const GradeEntriesTableData({
    required this.id,
    required this.studentId,
    required this.date,
    required this.sessionLabel,
    required this.value,
    required this.categoryId,
    required this.categoryName,
    this.examId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['date'] = Variable<DateTime>(date);
    map['session_label'] = Variable<String>(sessionLabel);
    map['value'] = Variable<String>(value);
    map['category_id'] = Variable<String>(categoryId);
    map['category_name'] = Variable<String>(categoryName);
    if (!nullToAbsent || examId != null) {
      map['exam_id'] = Variable<int>(examId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  GradeEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return GradeEntriesTableCompanion(
      id: Value(id),
      studentId: Value(studentId),
      date: Value(date),
      sessionLabel: Value(sessionLabel),
      value: Value(value),
      categoryId: Value(categoryId),
      categoryName: Value(categoryName),
      examId: examId == null && nullToAbsent
          ? const Value.absent()
          : Value(examId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory GradeEntriesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GradeEntriesTableData(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      date: serializer.fromJson<DateTime>(json['date']),
      sessionLabel: serializer.fromJson<String>(json['sessionLabel']),
      value: serializer.fromJson<String>(json['value']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      examId: serializer.fromJson<int?>(json['examId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'date': serializer.toJson<DateTime>(date),
      'sessionLabel': serializer.toJson<String>(sessionLabel),
      'value': serializer.toJson<String>(value),
      'categoryId': serializer.toJson<String>(categoryId),
      'categoryName': serializer.toJson<String>(categoryName),
      'examId': serializer.toJson<int?>(examId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  GradeEntriesTableData copyWith({
    int? id,
    int? studentId,
    DateTime? date,
    String? sessionLabel,
    String? value,
    String? categoryId,
    String? categoryName,
    Value<int?> examId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => GradeEntriesTableData(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    date: date ?? this.date,
    sessionLabel: sessionLabel ?? this.sessionLabel,
    value: value ?? this.value,
    categoryId: categoryId ?? this.categoryId,
    categoryName: categoryName ?? this.categoryName,
    examId: examId.present ? examId.value : this.examId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  GradeEntriesTableData copyWithCompanion(GradeEntriesTableCompanion data) {
    return GradeEntriesTableData(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      date: data.date.present ? data.date.value : this.date,
      sessionLabel: data.sessionLabel.present
          ? data.sessionLabel.value
          : this.sessionLabel,
      value: data.value.present ? data.value.value : this.value,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      examId: data.examId.present ? data.examId.value : this.examId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GradeEntriesTableData(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('date: $date, ')
          ..write('sessionLabel: $sessionLabel, ')
          ..write('value: $value, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('examId: $examId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    date,
    sessionLabel,
    value,
    categoryId,
    categoryName,
    examId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GradeEntriesTableData &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.date == this.date &&
          other.sessionLabel == this.sessionLabel &&
          other.value == this.value &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.examId == this.examId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class GradeEntriesTableCompanion
    extends UpdateCompanion<GradeEntriesTableData> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<DateTime> date;
  final Value<String> sessionLabel;
  final Value<String> value;
  final Value<String> categoryId;
  final Value<String> categoryName;
  final Value<int?> examId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const GradeEntriesTableCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.date = const Value.absent(),
    this.sessionLabel = const Value.absent(),
    this.value = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.examId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  GradeEntriesTableCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required DateTime date,
    required String sessionLabel,
    required String value,
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.examId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : studentId = Value(studentId),
       date = Value(date),
       sessionLabel = Value(sessionLabel),
       value = Value(value);
  static Insertable<GradeEntriesTableData> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<DateTime>? date,
    Expression<String>? sessionLabel,
    Expression<String>? value,
    Expression<String>? categoryId,
    Expression<String>? categoryName,
    Expression<int>? examId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (date != null) 'date': date,
      if (sessionLabel != null) 'session_label': sessionLabel,
      if (value != null) 'value': value,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (examId != null) 'exam_id': examId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  GradeEntriesTableCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<DateTime>? date,
    Value<String>? sessionLabel,
    Value<String>? value,
    Value<String>? categoryId,
    Value<String>? categoryName,
    Value<int?>? examId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return GradeEntriesTableCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      date: date ?? this.date,
      sessionLabel: sessionLabel ?? this.sessionLabel,
      value: value ?? this.value,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      examId: examId ?? this.examId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (sessionLabel.present) {
      map['session_label'] = Variable<String>(sessionLabel.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<int>(examId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GradeEntriesTableCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('date: $date, ')
          ..write('sessionLabel: $sessionLabel, ')
          ..write('value: $value, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('examId: $examId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MaterialLogsTableTable extends MaterialLogsTable
    with TableInfo<$MaterialLogsTableTable, MaterialLogsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaterialLogsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hadMaterialMeta = const VerificationMeta(
    'hadMaterial',
  );
  @override
  late final GeneratedColumn<bool> hadMaterial = GeneratedColumn<bool>(
    'had_material',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("had_material" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    date,
    periodStart,
    hadMaterial,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'material_logs_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaterialLogsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    }
    if (data.containsKey('had_material')) {
      context.handle(
        _hadMaterialMeta,
        hadMaterial.isAcceptableOrUnknown(
          data['had_material']!,
          _hadMaterialMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaterialLogsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaterialLogsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      hadMaterial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}had_material'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MaterialLogsTableTable createAlias(String alias) {
    return $MaterialLogsTableTable(attachedDatabase, alias);
  }
}

class MaterialLogsTableData extends DataClass
    implements Insertable<MaterialLogsTableData> {
  final int id;
  final int studentId;
  final DateTime date;

  /// First school period of the lesson this entry belongs to, or 0 for an
  /// entry that covers the whole day. Keeps two lessons of one group on the
  /// same day apart, the way WebUntis keeps its class register per lesson.
  final int periodStart;
  final bool hadMaterial;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const MaterialLogsTableData({
    required this.id,
    required this.studentId,
    required this.date,
    required this.periodStart,
    required this.hadMaterial,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['date'] = Variable<DateTime>(date);
    map['period_start'] = Variable<int>(periodStart);
    map['had_material'] = Variable<bool>(hadMaterial);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MaterialLogsTableCompanion toCompanion(bool nullToAbsent) {
    return MaterialLogsTableCompanion(
      id: Value(id),
      studentId: Value(studentId),
      date: Value(date),
      periodStart: Value(periodStart),
      hadMaterial: Value(hadMaterial),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MaterialLogsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaterialLogsTableData(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      date: serializer.fromJson<DateTime>(json['date']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      hadMaterial: serializer.fromJson<bool>(json['hadMaterial']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'date': serializer.toJson<DateTime>(date),
      'periodStart': serializer.toJson<int>(periodStart),
      'hadMaterial': serializer.toJson<bool>(hadMaterial),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MaterialLogsTableData copyWith({
    int? id,
    int? studentId,
    DateTime? date,
    int? periodStart,
    bool? hadMaterial,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MaterialLogsTableData(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    date: date ?? this.date,
    periodStart: periodStart ?? this.periodStart,
    hadMaterial: hadMaterial ?? this.hadMaterial,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MaterialLogsTableData copyWithCompanion(MaterialLogsTableCompanion data) {
    return MaterialLogsTableData(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      date: data.date.present ? data.date.value : this.date,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      hadMaterial: data.hadMaterial.present
          ? data.hadMaterial.value
          : this.hadMaterial,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaterialLogsTableData(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('date: $date, ')
          ..write('periodStart: $periodStart, ')
          ..write('hadMaterial: $hadMaterial, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    date,
    periodStart,
    hadMaterial,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaterialLogsTableData &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.date == this.date &&
          other.periodStart == this.periodStart &&
          other.hadMaterial == this.hadMaterial &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MaterialLogsTableCompanion
    extends UpdateCompanion<MaterialLogsTableData> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<DateTime> date;
  final Value<int> periodStart;
  final Value<bool> hadMaterial;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MaterialLogsTableCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.date = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.hadMaterial = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MaterialLogsTableCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required DateTime date,
    this.periodStart = const Value.absent(),
    this.hadMaterial = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : studentId = Value(studentId),
       date = Value(date);
  static Insertable<MaterialLogsTableData> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<DateTime>? date,
    Expression<int>? periodStart,
    Expression<bool>? hadMaterial,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (date != null) 'date': date,
      if (periodStart != null) 'period_start': periodStart,
      if (hadMaterial != null) 'had_material': hadMaterial,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MaterialLogsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<DateTime>? date,
    Value<int>? periodStart,
    Value<bool>? hadMaterial,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return MaterialLogsTableCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      date: date ?? this.date,
      periodStart: periodStart ?? this.periodStart,
      hadMaterial: hadMaterial ?? this.hadMaterial,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (hadMaterial.present) {
      map['had_material'] = Variable<bool>(hadMaterial.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaterialLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('date: $date, ')
          ..write('periodStart: $periodStart, ')
          ..write('hadMaterial: $hadMaterial, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $HomeworkLogsTableTable extends HomeworkLogsTable
    with TableInfo<$HomeworkLogsTableTable, HomeworkLogsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HomeworkLogsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hadHomeworkMeta = const VerificationMeta(
    'hadHomework',
  );
  @override
  late final GeneratedColumn<bool> hadHomework = GeneratedColumn<bool>(
    'had_homework',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("had_homework" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    date,
    periodStart,
    hadHomework,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'homework_logs_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<HomeworkLogsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    }
    if (data.containsKey('had_homework')) {
      context.handle(
        _hadHomeworkMeta,
        hadHomework.isAcceptableOrUnknown(
          data['had_homework']!,
          _hadHomeworkMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HomeworkLogsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HomeworkLogsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      hadHomework: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}had_homework'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $HomeworkLogsTableTable createAlias(String alias) {
    return $HomeworkLogsTableTable(attachedDatabase, alias);
  }
}

class HomeworkLogsTableData extends DataClass
    implements Insertable<HomeworkLogsTableData> {
  final int id;
  final int studentId;
  final DateTime date;

  /// First school period of the lesson this entry belongs to, or 0 for an
  /// entry that covers the whole day. Keeps two lessons of one group on the
  /// same day apart, the way WebUntis keeps its class register per lesson.
  final int periodStart;
  final bool hadHomework;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const HomeworkLogsTableData({
    required this.id,
    required this.studentId,
    required this.date,
    required this.periodStart,
    required this.hadHomework,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_id'] = Variable<int>(studentId);
    map['date'] = Variable<DateTime>(date);
    map['period_start'] = Variable<int>(periodStart);
    map['had_homework'] = Variable<bool>(hadHomework);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  HomeworkLogsTableCompanion toCompanion(bool nullToAbsent) {
    return HomeworkLogsTableCompanion(
      id: Value(id),
      studentId: Value(studentId),
      date: Value(date),
      periodStart: Value(periodStart),
      hadHomework: Value(hadHomework),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory HomeworkLogsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HomeworkLogsTableData(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int>(json['studentId']),
      date: serializer.fromJson<DateTime>(json['date']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      hadHomework: serializer.fromJson<bool>(json['hadHomework']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int>(studentId),
      'date': serializer.toJson<DateTime>(date),
      'periodStart': serializer.toJson<int>(periodStart),
      'hadHomework': serializer.toJson<bool>(hadHomework),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  HomeworkLogsTableData copyWith({
    int? id,
    int? studentId,
    DateTime? date,
    int? periodStart,
    bool? hadHomework,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => HomeworkLogsTableData(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    date: date ?? this.date,
    periodStart: periodStart ?? this.periodStart,
    hadHomework: hadHomework ?? this.hadHomework,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  HomeworkLogsTableData copyWithCompanion(HomeworkLogsTableCompanion data) {
    return HomeworkLogsTableData(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      date: data.date.present ? data.date.value : this.date,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      hadHomework: data.hadHomework.present
          ? data.hadHomework.value
          : this.hadHomework,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HomeworkLogsTableData(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('date: $date, ')
          ..write('periodStart: $periodStart, ')
          ..write('hadHomework: $hadHomework, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    date,
    periodStart,
    hadHomework,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HomeworkLogsTableData &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.date == this.date &&
          other.periodStart == this.periodStart &&
          other.hadHomework == this.hadHomework &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class HomeworkLogsTableCompanion
    extends UpdateCompanion<HomeworkLogsTableData> {
  final Value<int> id;
  final Value<int> studentId;
  final Value<DateTime> date;
  final Value<int> periodStart;
  final Value<bool> hadHomework;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const HomeworkLogsTableCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.date = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.hadHomework = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  HomeworkLogsTableCompanion.insert({
    this.id = const Value.absent(),
    required int studentId,
    required DateTime date,
    this.periodStart = const Value.absent(),
    this.hadHomework = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : studentId = Value(studentId),
       date = Value(date);
  static Insertable<HomeworkLogsTableData> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<DateTime>? date,
    Expression<int>? periodStart,
    Expression<bool>? hadHomework,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (date != null) 'date': date,
      if (periodStart != null) 'period_start': periodStart,
      if (hadHomework != null) 'had_homework': hadHomework,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  HomeworkLogsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? studentId,
    Value<DateTime>? date,
    Value<int>? periodStart,
    Value<bool>? hadHomework,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return HomeworkLogsTableCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      date: date ?? this.date,
      periodStart: periodStart ?? this.periodStart,
      hadHomework: hadHomework ?? this.hadHomework,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (hadHomework.present) {
      map['had_homework'] = Variable<bool>(hadHomework.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HomeworkLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('date: $date, ')
          ..write('periodStart: $periodStart, ')
          ..write('hadHomework: $hadHomework, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LessonResourcesTableTable extends LessonResourcesTable
    with TableInfo<$LessonResourcesTableTable, LessonResource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonResourcesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lessonDateMeta = const VerificationMeta(
    'lessonDate',
  );
  @override
  late final GeneratedColumn<DateTime> lessonDate = GeneratedColumn<DateTime>(
    'lesson_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 300,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourcePathMeta = const VerificationMeta(
    'sourcePath',
  );
  @override
  late final GeneratedColumn<String> sourcePath = GeneratedColumn<String>(
    'source_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    lessonDate,
    title,
    url,
    sourcePath,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_resources_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonResource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('lesson_date')) {
      context.handle(
        _lessonDateMeta,
        lessonDate.isAcceptableOrUnknown(data['lesson_date']!, _lessonDateMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonDateMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('source_path')) {
      context.handle(
        _sourcePathMeta,
        sourcePath.isAcceptableOrUnknown(data['source_path']!, _sourcePathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LessonResource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonResource(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      lessonDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}lesson_date'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      sourcePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LessonResourcesTableTable createAlias(String alias) {
    return $LessonResourcesTableTable(attachedDatabase, alias);
  }
}

class LessonResource extends DataClass implements Insertable<LessonResource> {
  final int id;
  final int groupId;

  /// The day of the group's lessons, at midnight local time.
  final DateTime lessonDate;
  final String title;

  /// The page to open, or `null` for a plain reference such as
  /// "EdM 7, S. 53–55".
  final String? url;

  /// The unit folder this came from, relative to the material folder.
  final String? sourcePath;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const LessonResource({
    required this.id,
    required this.groupId,
    required this.lessonDate,
    required this.title,
    this.url,
    this.sourcePath,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['lesson_date'] = Variable<DateTime>(lessonDate);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || sourcePath != null) {
      map['source_path'] = Variable<String>(sourcePath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LessonResourcesTableCompanion toCompanion(bool nullToAbsent) {
    return LessonResourcesTableCompanion(
      id: Value(id),
      groupId: Value(groupId),
      lessonDate: Value(lessonDate),
      title: Value(title),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      sourcePath: sourcePath == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LessonResource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonResource(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      lessonDate: serializer.fromJson<DateTime>(json['lessonDate']),
      title: serializer.fromJson<String>(json['title']),
      url: serializer.fromJson<String?>(json['url']),
      sourcePath: serializer.fromJson<String?>(json['sourcePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'lessonDate': serializer.toJson<DateTime>(lessonDate),
      'title': serializer.toJson<String>(title),
      'url': serializer.toJson<String?>(url),
      'sourcePath': serializer.toJson<String?>(sourcePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LessonResource copyWith({
    int? id,
    int? groupId,
    DateTime? lessonDate,
    String? title,
    Value<String?> url = const Value.absent(),
    Value<String?> sourcePath = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LessonResource(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    lessonDate: lessonDate ?? this.lessonDate,
    title: title ?? this.title,
    url: url.present ? url.value : this.url,
    sourcePath: sourcePath.present ? sourcePath.value : this.sourcePath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LessonResource copyWithCompanion(LessonResourcesTableCompanion data) {
    return LessonResource(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      lessonDate: data.lessonDate.present
          ? data.lessonDate.value
          : this.lessonDate,
      title: data.title.present ? data.title.value : this.title,
      url: data.url.present ? data.url.value : this.url,
      sourcePath: data.sourcePath.present
          ? data.sourcePath.value
          : this.sourcePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonResource(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('lessonDate: $lessonDate, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('sourcePath: $sourcePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    lessonDate,
    title,
    url,
    sourcePath,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonResource &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.lessonDate == this.lessonDate &&
          other.title == this.title &&
          other.url == this.url &&
          other.sourcePath == this.sourcePath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LessonResourcesTableCompanion extends UpdateCompanion<LessonResource> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<DateTime> lessonDate;
  final Value<String> title;
  final Value<String?> url;
  final Value<String?> sourcePath;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LessonResourcesTableCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.lessonDate = const Value.absent(),
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.sourcePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LessonResourcesTableCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required DateTime lessonDate,
    required String title,
    this.url = const Value.absent(),
    this.sourcePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : groupId = Value(groupId),
       lessonDate = Value(lessonDate),
       title = Value(title);
  static Insertable<LessonResource> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<DateTime>? lessonDate,
    Expression<String>? title,
    Expression<String>? url,
    Expression<String>? sourcePath,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (lessonDate != null) 'lesson_date': lessonDate,
      if (title != null) 'title': title,
      if (url != null) 'url': url,
      if (sourcePath != null) 'source_path': sourcePath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LessonResourcesTableCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<DateTime>? lessonDate,
    Value<String>? title,
    Value<String?>? url,
    Value<String?>? sourcePath,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return LessonResourcesTableCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      lessonDate: lessonDate ?? this.lessonDate,
      title: title ?? this.title,
      url: url ?? this.url,
      sourcePath: sourcePath ?? this.sourcePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (lessonDate.present) {
      map['lesson_date'] = Variable<DateTime>(lessonDate.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (sourcePath.present) {
      map['source_path'] = Variable<String>(sourcePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonResourcesTableCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('lessonDate: $lessonDate, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('sourcePath: $sourcePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LessonReviewsTableTable extends LessonReviewsTable
    with TableInfo<$LessonReviewsTableTable, LessonReview> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonReviewsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cancelledMeta = const VerificationMeta(
    'cancelled',
  );
  @override
  late final GeneratedColumn<bool> cancelled = GeneratedColumn<bool>(
    'cancelled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cancelled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<String> rating = GeneratedColumn<String>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<String> progress = GeneratedColumn<String>(
    'progress',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _continueAtMeta = const VerificationMeta(
    'continueAt',
  );
  @override
  late final GeneratedColumn<String> continueAt = GeneratedColumn<String>(
    'continue_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _issueMeta = const VerificationMeta('issue');
  @override
  late final GeneratedColumn<String> issue = GeneratedColumn<String>(
    'issue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _issueSourceMeta = const VerificationMeta(
    'issueSource',
  );
  @override
  late final GeneratedColumn<String> issueSource = GeneratedColumn<String>(
    'issue_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextTimeMeta = const VerificationMeta(
    'nextTime',
  );
  @override
  late final GeneratedColumn<String> nextTime = GeneratedColumn<String>(
    'next_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    date,
    periodStart,
    cancelled,
    rating,
    progress,
    continueAt,
    issue,
    issueSource,
    nextTime,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_reviews_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonReview> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    }
    if (data.containsKey('cancelled')) {
      context.handle(
        _cancelledMeta,
        cancelled.isAcceptableOrUnknown(data['cancelled']!, _cancelledMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('continue_at')) {
      context.handle(
        _continueAtMeta,
        continueAt.isAcceptableOrUnknown(data['continue_at']!, _continueAtMeta),
      );
    }
    if (data.containsKey('issue')) {
      context.handle(
        _issueMeta,
        issue.isAcceptableOrUnknown(data['issue']!, _issueMeta),
      );
    }
    if (data.containsKey('issue_source')) {
      context.handle(
        _issueSourceMeta,
        issueSource.isAcceptableOrUnknown(
          data['issue_source']!,
          _issueSourceMeta,
        ),
      );
    }
    if (data.containsKey('next_time')) {
      context.handle(
        _nextTimeMeta,
        nextTime.isAcceptableOrUnknown(data['next_time']!, _nextTimeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {groupId, date, periodStart},
  ];
  @override
  LessonReview map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonReview(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      cancelled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cancelled'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rating'],
      ),
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progress'],
      ),
      continueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}continue_at'],
      ),
      issue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issue'],
      ),
      issueSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issue_source'],
      ),
      nextTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_time'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LessonReviewsTableTable createAlias(String alias) {
    return $LessonReviewsTableTable(attachedDatabase, alias);
  }
}

class LessonReview extends DataClass implements Insertable<LessonReview> {
  final int id;
  final int groupId;

  /// The day of the lesson, at midnight local time.
  final DateTime date;

  /// First period of the lesson, 0 for a whole-day entry.
  final int periodStart;

  /// The lesson did not take place, so there is nothing to look back at.
  final bool cancelled;

  /// `good`, `mixed` or `poor`; `null` for a cancelled lesson.
  final String? rating;

  /// `done`, `unfinished` or `ahead`; `null` for a cancelled lesson.
  final String? progress;

  /// Where the next lesson picks up.
  final String? continueAt;

  /// A mistake in the material, and which file or page it is in.
  final String? issue;
  final String? issueSource;

  /// What to do differently next time.
  final String? nextTime;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const LessonReview({
    required this.id,
    required this.groupId,
    required this.date,
    required this.periodStart,
    required this.cancelled,
    this.rating,
    this.progress,
    this.continueAt,
    this.issue,
    this.issueSource,
    this.nextTime,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['date'] = Variable<DateTime>(date);
    map['period_start'] = Variable<int>(periodStart);
    map['cancelled'] = Variable<bool>(cancelled);
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<String>(rating);
    }
    if (!nullToAbsent || progress != null) {
      map['progress'] = Variable<String>(progress);
    }
    if (!nullToAbsent || continueAt != null) {
      map['continue_at'] = Variable<String>(continueAt);
    }
    if (!nullToAbsent || issue != null) {
      map['issue'] = Variable<String>(issue);
    }
    if (!nullToAbsent || issueSource != null) {
      map['issue_source'] = Variable<String>(issueSource);
    }
    if (!nullToAbsent || nextTime != null) {
      map['next_time'] = Variable<String>(nextTime);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LessonReviewsTableCompanion toCompanion(bool nullToAbsent) {
    return LessonReviewsTableCompanion(
      id: Value(id),
      groupId: Value(groupId),
      date: Value(date),
      periodStart: Value(periodStart),
      cancelled: Value(cancelled),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      progress: progress == null && nullToAbsent
          ? const Value.absent()
          : Value(progress),
      continueAt: continueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(continueAt),
      issue: issue == null && nullToAbsent
          ? const Value.absent()
          : Value(issue),
      issueSource: issueSource == null && nullToAbsent
          ? const Value.absent()
          : Value(issueSource),
      nextTime: nextTime == null && nullToAbsent
          ? const Value.absent()
          : Value(nextTime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LessonReview.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonReview(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      date: serializer.fromJson<DateTime>(json['date']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      cancelled: serializer.fromJson<bool>(json['cancelled']),
      rating: serializer.fromJson<String?>(json['rating']),
      progress: serializer.fromJson<String?>(json['progress']),
      continueAt: serializer.fromJson<String?>(json['continueAt']),
      issue: serializer.fromJson<String?>(json['issue']),
      issueSource: serializer.fromJson<String?>(json['issueSource']),
      nextTime: serializer.fromJson<String?>(json['nextTime']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'date': serializer.toJson<DateTime>(date),
      'periodStart': serializer.toJson<int>(periodStart),
      'cancelled': serializer.toJson<bool>(cancelled),
      'rating': serializer.toJson<String?>(rating),
      'progress': serializer.toJson<String?>(progress),
      'continueAt': serializer.toJson<String?>(continueAt),
      'issue': serializer.toJson<String?>(issue),
      'issueSource': serializer.toJson<String?>(issueSource),
      'nextTime': serializer.toJson<String?>(nextTime),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LessonReview copyWith({
    int? id,
    int? groupId,
    DateTime? date,
    int? periodStart,
    bool? cancelled,
    Value<String?> rating = const Value.absent(),
    Value<String?> progress = const Value.absent(),
    Value<String?> continueAt = const Value.absent(),
    Value<String?> issue = const Value.absent(),
    Value<String?> issueSource = const Value.absent(),
    Value<String?> nextTime = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LessonReview(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    date: date ?? this.date,
    periodStart: periodStart ?? this.periodStart,
    cancelled: cancelled ?? this.cancelled,
    rating: rating.present ? rating.value : this.rating,
    progress: progress.present ? progress.value : this.progress,
    continueAt: continueAt.present ? continueAt.value : this.continueAt,
    issue: issue.present ? issue.value : this.issue,
    issueSource: issueSource.present ? issueSource.value : this.issueSource,
    nextTime: nextTime.present ? nextTime.value : this.nextTime,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LessonReview copyWithCompanion(LessonReviewsTableCompanion data) {
    return LessonReview(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      date: data.date.present ? data.date.value : this.date,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      cancelled: data.cancelled.present ? data.cancelled.value : this.cancelled,
      rating: data.rating.present ? data.rating.value : this.rating,
      progress: data.progress.present ? data.progress.value : this.progress,
      continueAt: data.continueAt.present
          ? data.continueAt.value
          : this.continueAt,
      issue: data.issue.present ? data.issue.value : this.issue,
      issueSource: data.issueSource.present
          ? data.issueSource.value
          : this.issueSource,
      nextTime: data.nextTime.present ? data.nextTime.value : this.nextTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonReview(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('date: $date, ')
          ..write('periodStart: $periodStart, ')
          ..write('cancelled: $cancelled, ')
          ..write('rating: $rating, ')
          ..write('progress: $progress, ')
          ..write('continueAt: $continueAt, ')
          ..write('issue: $issue, ')
          ..write('issueSource: $issueSource, ')
          ..write('nextTime: $nextTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    date,
    periodStart,
    cancelled,
    rating,
    progress,
    continueAt,
    issue,
    issueSource,
    nextTime,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonReview &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.date == this.date &&
          other.periodStart == this.periodStart &&
          other.cancelled == this.cancelled &&
          other.rating == this.rating &&
          other.progress == this.progress &&
          other.continueAt == this.continueAt &&
          other.issue == this.issue &&
          other.issueSource == this.issueSource &&
          other.nextTime == this.nextTime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LessonReviewsTableCompanion extends UpdateCompanion<LessonReview> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<DateTime> date;
  final Value<int> periodStart;
  final Value<bool> cancelled;
  final Value<String?> rating;
  final Value<String?> progress;
  final Value<String?> continueAt;
  final Value<String?> issue;
  final Value<String?> issueSource;
  final Value<String?> nextTime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LessonReviewsTableCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.date = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.cancelled = const Value.absent(),
    this.rating = const Value.absent(),
    this.progress = const Value.absent(),
    this.continueAt = const Value.absent(),
    this.issue = const Value.absent(),
    this.issueSource = const Value.absent(),
    this.nextTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LessonReviewsTableCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required DateTime date,
    this.periodStart = const Value.absent(),
    this.cancelled = const Value.absent(),
    this.rating = const Value.absent(),
    this.progress = const Value.absent(),
    this.continueAt = const Value.absent(),
    this.issue = const Value.absent(),
    this.issueSource = const Value.absent(),
    this.nextTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : groupId = Value(groupId),
       date = Value(date);
  static Insertable<LessonReview> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<DateTime>? date,
    Expression<int>? periodStart,
    Expression<bool>? cancelled,
    Expression<String>? rating,
    Expression<String>? progress,
    Expression<String>? continueAt,
    Expression<String>? issue,
    Expression<String>? issueSource,
    Expression<String>? nextTime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (date != null) 'date': date,
      if (periodStart != null) 'period_start': periodStart,
      if (cancelled != null) 'cancelled': cancelled,
      if (rating != null) 'rating': rating,
      if (progress != null) 'progress': progress,
      if (continueAt != null) 'continue_at': continueAt,
      if (issue != null) 'issue': issue,
      if (issueSource != null) 'issue_source': issueSource,
      if (nextTime != null) 'next_time': nextTime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LessonReviewsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<DateTime>? date,
    Value<int>? periodStart,
    Value<bool>? cancelled,
    Value<String?>? rating,
    Value<String?>? progress,
    Value<String?>? continueAt,
    Value<String?>? issue,
    Value<String?>? issueSource,
    Value<String?>? nextTime,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return LessonReviewsTableCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      date: date ?? this.date,
      periodStart: periodStart ?? this.periodStart,
      cancelled: cancelled ?? this.cancelled,
      rating: rating ?? this.rating,
      progress: progress ?? this.progress,
      continueAt: continueAt ?? this.continueAt,
      issue: issue ?? this.issue,
      issueSource: issueSource ?? this.issueSource,
      nextTime: nextTime ?? this.nextTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (cancelled.present) {
      map['cancelled'] = Variable<bool>(cancelled.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(rating.value);
    }
    if (progress.present) {
      map['progress'] = Variable<String>(progress.value);
    }
    if (continueAt.present) {
      map['continue_at'] = Variable<String>(continueAt.value);
    }
    if (issue.present) {
      map['issue'] = Variable<String>(issue.value);
    }
    if (issueSource.present) {
      map['issue_source'] = Variable<String>(issueSource.value);
    }
    if (nextTime.present) {
      map['next_time'] = Variable<String>(nextTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonReviewsTableCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('date: $date, ')
          ..write('periodStart: $periodStart, ')
          ..write('cancelled: $cancelled, ')
          ..write('rating: $rating, ')
          ..write('progress: $progress, ')
          ..write('continueAt: $continueAt, ')
          ..write('issue: $issue, ')
          ..write('issueSource: $issueSource, ')
          ..write('nextTime: $nextTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LessonSlotsTableTable extends LessonSlotsTable
    with TableInfo<$LessonSlotsTableTable, LessonSlotsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonSlotsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<int> periodEnd = GeneratedColumn<int>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sonstige-mitarbeit'),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    weekday,
    periodStart,
    periodEnd,
    categoryId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_slots_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonSlotsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {groupId, weekday, periodStart},
  ];
  @override
  LessonSlotsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonSlotsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_end'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LessonSlotsTableTable createAlias(String alias) {
    return $LessonSlotsTableTable(attachedDatabase, alias);
  }
}

class LessonSlotsTableData extends DataClass
    implements Insertable<LessonSlotsTableData> {
  final int id;
  final int groupId;

  /// ISO weekday, [DateTime.monday] (1) through [DateTime.sunday] (7).
  final int weekday;

  /// First school period of the slot, 1-based.
  final int periodStart;

  /// Last school period of the slot, inclusive. Equals [periodStart] for a
  /// slot that is a single period long.
  final int periodEnd;

  /// Grade category that lessons planned from this slot default to.
  final String categoryId;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const LessonSlotsTableData({
    required this.id,
    required this.groupId,
    required this.weekday,
    required this.periodStart,
    required this.periodEnd,
    required this.categoryId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['weekday'] = Variable<int>(weekday);
    map['period_start'] = Variable<int>(periodStart);
    map['period_end'] = Variable<int>(periodEnd);
    map['category_id'] = Variable<String>(categoryId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LessonSlotsTableCompanion toCompanion(bool nullToAbsent) {
    return LessonSlotsTableCompanion(
      id: Value(id),
      groupId: Value(groupId),
      weekday: Value(weekday),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      categoryId: Value(categoryId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LessonSlotsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonSlotsTableData(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      weekday: serializer.fromJson<int>(json['weekday']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      periodEnd: serializer.fromJson<int>(json['periodEnd']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'weekday': serializer.toJson<int>(weekday),
      'periodStart': serializer.toJson<int>(periodStart),
      'periodEnd': serializer.toJson<int>(periodEnd),
      'categoryId': serializer.toJson<String>(categoryId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LessonSlotsTableData copyWith({
    int? id,
    int? groupId,
    int? weekday,
    int? periodStart,
    int? periodEnd,
    String? categoryId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LessonSlotsTableData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    weekday: weekday ?? this.weekday,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    categoryId: categoryId ?? this.categoryId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LessonSlotsTableData copyWithCompanion(LessonSlotsTableCompanion data) {
    return LessonSlotsTableData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonSlotsTableData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('weekday: $weekday, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    weekday,
    periodStart,
    periodEnd,
    categoryId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonSlotsTableData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.weekday == this.weekday &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.categoryId == this.categoryId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LessonSlotsTableCompanion extends UpdateCompanion<LessonSlotsTableData> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<int> weekday;
  final Value<int> periodStart;
  final Value<int> periodEnd;
  final Value<String> categoryId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LessonSlotsTableCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.weekday = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LessonSlotsTableCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required int weekday,
    required int periodStart,
    required int periodEnd,
    this.categoryId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : groupId = Value(groupId),
       weekday = Value(weekday),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd);
  static Insertable<LessonSlotsTableData> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<int>? weekday,
    Expression<int>? periodStart,
    Expression<int>? periodEnd,
    Expression<String>? categoryId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (weekday != null) 'weekday': weekday,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (categoryId != null) 'category_id': categoryId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LessonSlotsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<int>? weekday,
    Value<int>? periodStart,
    Value<int>? periodEnd,
    Value<String>? categoryId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return LessonSlotsTableCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      weekday: weekday ?? this.weekday,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<int>(periodEnd.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonSlotsTableCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('weekday: $weekday, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ListsTableTable extends ListsTable
    with TableInfo<$ListsTableTable, Checklist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _touchedAtMeta = const VerificationMeta(
    'touchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> touchedAt = GeneratedColumn<DateTime>(
    'touched_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    name,
    createdAt,
    archivedAt,
    touchedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lists_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<Checklist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('touched_at')) {
      context.handle(
        _touchedAtMeta,
        touchedAt.isAcceptableOrUnknown(data['touched_at']!, _touchedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Checklist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Checklist(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      touchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}touched_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ListsTableTable createAlias(String alias) {
    return $ListsTableTable(attachedDatabase, alias);
  }
}

class Checklist extends DataClass implements Insertable<Checklist> {
  final int id;
  final int? groupId;
  final String name;
  final DateTime createdAt;
  final DateTime? archivedAt;

  /// When the list was last worked on: an item added, ticked off, renamed or
  /// removed. `null` for lists nobody has touched since the column existed,
  /// which sort as if they were last used when they were made.
  final DateTime? touchedAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const Checklist({
    required this.id,
    this.groupId,
    required this.name,
    required this.createdAt,
    this.archivedAt,
    this.touchedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<int>(groupId);
    }
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    if (!nullToAbsent || touchedAt != null) {
      map['touched_at'] = Variable<DateTime>(touchedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ListsTableCompanion toCompanion(bool nullToAbsent) {
    return ListsTableCompanion(
      id: Value(id),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      name: Value(name),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      touchedAt: touchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(touchedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Checklist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Checklist(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int?>(json['groupId']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      touchedAt: serializer.fromJson<DateTime?>(json['touchedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int?>(groupId),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'touchedAt': serializer.toJson<DateTime?>(touchedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Checklist copyWith({
    int? id,
    Value<int?> groupId = const Value.absent(),
    String? name,
    DateTime? createdAt,
    Value<DateTime?> archivedAt = const Value.absent(),
    Value<DateTime?> touchedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => Checklist(
    id: id ?? this.id,
    groupId: groupId.present ? groupId.value : this.groupId,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    touchedAt: touchedAt.present ? touchedAt.value : this.touchedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Checklist copyWithCompanion(ListsTableCompanion data) {
    return Checklist(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      touchedAt: data.touchedAt.present ? data.touchedAt.value : this.touchedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Checklist(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('touchedAt: $touchedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    name,
    createdAt,
    archivedAt,
    touchedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Checklist &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt &&
          other.touchedAt == this.touchedAt &&
          other.updatedAt == this.updatedAt);
}

class ListsTableCompanion extends UpdateCompanion<Checklist> {
  final Value<int> id;
  final Value<int?> groupId;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<DateTime?> archivedAt;
  final Value<DateTime?> touchedAt;
  final Value<DateTime> updatedAt;
  const ListsTableCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.touchedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ListsTableCompanion.insert({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    required String name,
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.touchedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Checklist> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? archivedAt,
    Expression<DateTime>? touchedAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (touchedAt != null) 'touched_at': touchedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ListsTableCompanion copyWith({
    Value<int>? id,
    Value<int?>? groupId,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<DateTime?>? archivedAt,
    Value<DateTime?>? touchedAt,
    Value<DateTime>? updatedAt,
  }) {
    return ListsTableCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
      touchedAt: touchedAt ?? this.touchedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (touchedAt.present) {
      map['touched_at'] = Variable<DateTime>(touchedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListsTableCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('touchedAt: $touchedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ListItemsTableTable extends ListItemsTable
    with TableInfo<$ListItemsTableTable, ChecklistItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListItemsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<int> listId = GeneratedColumn<int>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lists_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _studentIdsJsonMeta = const VerificationMeta(
    'studentIdsJson',
  );
  @override
  late final GeneratedColumn<String> studentIdsJson = GeneratedColumn<String>(
    'student_ids_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 150,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkedAt = GeneratedColumn<DateTime>(
    'checked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    listId,
    studentId,
    studentIdsJson,
    label,
    checkedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_items_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    }
    if (data.containsKey('student_ids_json')) {
      context.handle(
        _studentIdsJsonMeta,
        studentIdsJson.isAcceptableOrUnknown(
          data['student_ids_json']!,
          _studentIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChecklistItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}list_id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      ),
      studentIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_ids_json'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ListItemsTableTable createAlias(String alias) {
    return $ListItemsTableTable(attachedDatabase, alias);
  }
}

class ChecklistItem extends DataClass implements Insertable<ChecklistItem> {
  final int id;
  final int listId;
  final int? studentId;
  final String? studentIdsJson;
  final String label;
  final DateTime? checkedAt;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const ChecklistItem({
    required this.id,
    required this.listId,
    this.studentId,
    this.studentIdsJson,
    required this.label,
    this.checkedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['list_id'] = Variable<int>(listId);
    if (!nullToAbsent || studentId != null) {
      map['student_id'] = Variable<int>(studentId);
    }
    if (!nullToAbsent || studentIdsJson != null) {
      map['student_ids_json'] = Variable<String>(studentIdsJson);
    }
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || checkedAt != null) {
      map['checked_at'] = Variable<DateTime>(checkedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ListItemsTableCompanion toCompanion(bool nullToAbsent) {
    return ListItemsTableCompanion(
      id: Value(id),
      listId: Value(listId),
      studentId: studentId == null && nullToAbsent
          ? const Value.absent()
          : Value(studentId),
      studentIdsJson: studentIdsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(studentIdsJson),
      label: Value(label),
      checkedAt: checkedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ChecklistItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistItem(
      id: serializer.fromJson<int>(json['id']),
      listId: serializer.fromJson<int>(json['listId']),
      studentId: serializer.fromJson<int?>(json['studentId']),
      studentIdsJson: serializer.fromJson<String?>(json['studentIdsJson']),
      label: serializer.fromJson<String>(json['label']),
      checkedAt: serializer.fromJson<DateTime?>(json['checkedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'listId': serializer.toJson<int>(listId),
      'studentId': serializer.toJson<int?>(studentId),
      'studentIdsJson': serializer.toJson<String?>(studentIdsJson),
      'label': serializer.toJson<String>(label),
      'checkedAt': serializer.toJson<DateTime?>(checkedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ChecklistItem copyWith({
    int? id,
    int? listId,
    Value<int?> studentId = const Value.absent(),
    Value<String?> studentIdsJson = const Value.absent(),
    String? label,
    Value<DateTime?> checkedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ChecklistItem(
    id: id ?? this.id,
    listId: listId ?? this.listId,
    studentId: studentId.present ? studentId.value : this.studentId,
    studentIdsJson: studentIdsJson.present
        ? studentIdsJson.value
        : this.studentIdsJson,
    label: label ?? this.label,
    checkedAt: checkedAt.present ? checkedAt.value : this.checkedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ChecklistItem copyWithCompanion(ListItemsTableCompanion data) {
    return ChecklistItem(
      id: data.id.present ? data.id.value : this.id,
      listId: data.listId.present ? data.listId.value : this.listId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      studentIdsJson: data.studentIdsJson.present
          ? data.studentIdsJson.value
          : this.studentIdsJson,
      label: data.label.present ? data.label.value : this.label,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistItem(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('studentId: $studentId, ')
          ..write('studentIdsJson: $studentIdsJson, ')
          ..write('label: $label, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    listId,
    studentId,
    studentIdsJson,
    label,
    checkedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistItem &&
          other.id == this.id &&
          other.listId == this.listId &&
          other.studentId == this.studentId &&
          other.studentIdsJson == this.studentIdsJson &&
          other.label == this.label &&
          other.checkedAt == this.checkedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ListItemsTableCompanion extends UpdateCompanion<ChecklistItem> {
  final Value<int> id;
  final Value<int> listId;
  final Value<int?> studentId;
  final Value<String?> studentIdsJson;
  final Value<String> label;
  final Value<DateTime?> checkedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ListItemsTableCompanion({
    this.id = const Value.absent(),
    this.listId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.studentIdsJson = const Value.absent(),
    this.label = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ListItemsTableCompanion.insert({
    this.id = const Value.absent(),
    required int listId,
    this.studentId = const Value.absent(),
    this.studentIdsJson = const Value.absent(),
    required String label,
    this.checkedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : listId = Value(listId),
       label = Value(label);
  static Insertable<ChecklistItem> custom({
    Expression<int>? id,
    Expression<int>? listId,
    Expression<int>? studentId,
    Expression<String>? studentIdsJson,
    Expression<String>? label,
    Expression<DateTime>? checkedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (listId != null) 'list_id': listId,
      if (studentId != null) 'student_id': studentId,
      if (studentIdsJson != null) 'student_ids_json': studentIdsJson,
      if (label != null) 'label': label,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ListItemsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? listId,
    Value<int?>? studentId,
    Value<String?>? studentIdsJson,
    Value<String>? label,
    Value<DateTime?>? checkedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ListItemsTableCompanion(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      studentId: studentId ?? this.studentId,
      studentIdsJson: studentIdsJson ?? this.studentIdsJson,
      label: label ?? this.label,
      checkedAt: checkedAt ?? this.checkedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<int>(listId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (studentIdsJson.present) {
      map['student_ids_json'] = Variable<String>(studentIdsJson.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<DateTime>(checkedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListItemsTableCompanion(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('studentId: $studentId, ')
          ..write('studentIdsJson: $studentIdsJson, ')
          ..write('label: $label, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $NotesTableTable extends NotesTable
    with TableInfo<$NotesTableTable, TeacherNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 5000,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _studentIdsJsonMeta = const VerificationMeta(
    'studentIdsJson',
  );
  @override
  late final GeneratedColumn<String> studentIdsJson = GeneratedColumn<String>(
    'student_ids_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTodoMeta = const VerificationMeta('isTodo');
  @override
  late final GeneratedColumn<bool> isTodo = GeneratedColumn<bool>(
    'is_todo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_todo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _todoDoneMeta = const VerificationMeta(
    'todoDone',
  );
  @override
  late final GeneratedColumn<bool> todoDone = GeneratedColumn<bool>(
    'todo_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("todo_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _todoDoneAtMeta = const VerificationMeta(
    'todoDoneAt',
  );
  @override
  late final GeneratedColumn<DateTime> todoDoneAt = GeneratedColumn<DateTime>(
    'todo_done_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    body,
    groupId,
    studentId,
    studentIdsJson,
    isTodo,
    todoDone,
    todoDoneAt,
    createdAt,
    archivedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<TeacherNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    }
    if (data.containsKey('student_ids_json')) {
      context.handle(
        _studentIdsJsonMeta,
        studentIdsJson.isAcceptableOrUnknown(
          data['student_ids_json']!,
          _studentIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_todo')) {
      context.handle(
        _isTodoMeta,
        isTodo.isAcceptableOrUnknown(data['is_todo']!, _isTodoMeta),
      );
    }
    if (data.containsKey('todo_done')) {
      context.handle(
        _todoDoneMeta,
        todoDone.isAcceptableOrUnknown(data['todo_done']!, _todoDoneMeta),
      );
    }
    if (data.containsKey('todo_done_at')) {
      context.handle(
        _todoDoneAtMeta,
        todoDoneAt.isAcceptableOrUnknown(
          data['todo_done_at']!,
          _todoDoneAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TeacherNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TeacherNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      ),
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      ),
      studentIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_ids_json'],
      ),
      isTodo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_todo'],
      )!,
      todoDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}todo_done'],
      )!,
      todoDoneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}todo_done_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotesTableTable createAlias(String alias) {
    return $NotesTableTable(attachedDatabase, alias);
  }
}

class TeacherNote extends DataClass implements Insertable<TeacherNote> {
  final int id;
  final String body;
  final int? groupId;
  final int? studentId;
  final String? studentIdsJson;
  final bool isTodo;
  final bool todoDone;
  final DateTime? todoDoneAt;
  final DateTime createdAt;
  final DateTime? archivedAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const TeacherNote({
    required this.id,
    required this.body,
    this.groupId,
    this.studentId,
    this.studentIdsJson,
    required this.isTodo,
    required this.todoDone,
    this.todoDoneAt,
    required this.createdAt,
    this.archivedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<int>(groupId);
    }
    if (!nullToAbsent || studentId != null) {
      map['student_id'] = Variable<int>(studentId);
    }
    if (!nullToAbsent || studentIdsJson != null) {
      map['student_ids_json'] = Variable<String>(studentIdsJson);
    }
    map['is_todo'] = Variable<bool>(isTodo);
    map['todo_done'] = Variable<bool>(todoDone);
    if (!nullToAbsent || todoDoneAt != null) {
      map['todo_done_at'] = Variable<DateTime>(todoDoneAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotesTableCompanion toCompanion(bool nullToAbsent) {
    return NotesTableCompanion(
      id: Value(id),
      body: Value(body),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      studentId: studentId == null && nullToAbsent
          ? const Value.absent()
          : Value(studentId),
      studentIdsJson: studentIdsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(studentIdsJson),
      isTodo: Value(isTodo),
      todoDone: Value(todoDone),
      todoDoneAt: todoDoneAt == null && nullToAbsent
          ? const Value.absent()
          : Value(todoDoneAt),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TeacherNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TeacherNote(
      id: serializer.fromJson<int>(json['id']),
      body: serializer.fromJson<String>(json['body']),
      groupId: serializer.fromJson<int?>(json['groupId']),
      studentId: serializer.fromJson<int?>(json['studentId']),
      studentIdsJson: serializer.fromJson<String?>(json['studentIdsJson']),
      isTodo: serializer.fromJson<bool>(json['isTodo']),
      todoDone: serializer.fromJson<bool>(json['todoDone']),
      todoDoneAt: serializer.fromJson<DateTime?>(json['todoDoneAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'body': serializer.toJson<String>(body),
      'groupId': serializer.toJson<int?>(groupId),
      'studentId': serializer.toJson<int?>(studentId),
      'studentIdsJson': serializer.toJson<String?>(studentIdsJson),
      'isTodo': serializer.toJson<bool>(isTodo),
      'todoDone': serializer.toJson<bool>(todoDone),
      'todoDoneAt': serializer.toJson<DateTime?>(todoDoneAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TeacherNote copyWith({
    int? id,
    String? body,
    Value<int?> groupId = const Value.absent(),
    Value<int?> studentId = const Value.absent(),
    Value<String?> studentIdsJson = const Value.absent(),
    bool? isTodo,
    bool? todoDone,
    Value<DateTime?> todoDoneAt = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> archivedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => TeacherNote(
    id: id ?? this.id,
    body: body ?? this.body,
    groupId: groupId.present ? groupId.value : this.groupId,
    studentId: studentId.present ? studentId.value : this.studentId,
    studentIdsJson: studentIdsJson.present
        ? studentIdsJson.value
        : this.studentIdsJson,
    isTodo: isTodo ?? this.isTodo,
    todoDone: todoDone ?? this.todoDone,
    todoDoneAt: todoDoneAt.present ? todoDoneAt.value : this.todoDoneAt,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TeacherNote copyWithCompanion(NotesTableCompanion data) {
    return TeacherNote(
      id: data.id.present ? data.id.value : this.id,
      body: data.body.present ? data.body.value : this.body,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      studentIdsJson: data.studentIdsJson.present
          ? data.studentIdsJson.value
          : this.studentIdsJson,
      isTodo: data.isTodo.present ? data.isTodo.value : this.isTodo,
      todoDone: data.todoDone.present ? data.todoDone.value : this.todoDone,
      todoDoneAt: data.todoDoneAt.present
          ? data.todoDoneAt.value
          : this.todoDoneAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TeacherNote(')
          ..write('id: $id, ')
          ..write('body: $body, ')
          ..write('groupId: $groupId, ')
          ..write('studentId: $studentId, ')
          ..write('studentIdsJson: $studentIdsJson, ')
          ..write('isTodo: $isTodo, ')
          ..write('todoDone: $todoDone, ')
          ..write('todoDoneAt: $todoDoneAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    body,
    groupId,
    studentId,
    studentIdsJson,
    isTodo,
    todoDone,
    todoDoneAt,
    createdAt,
    archivedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TeacherNote &&
          other.id == this.id &&
          other.body == this.body &&
          other.groupId == this.groupId &&
          other.studentId == this.studentId &&
          other.studentIdsJson == this.studentIdsJson &&
          other.isTodo == this.isTodo &&
          other.todoDone == this.todoDone &&
          other.todoDoneAt == this.todoDoneAt &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt &&
          other.updatedAt == this.updatedAt);
}

class NotesTableCompanion extends UpdateCompanion<TeacherNote> {
  final Value<int> id;
  final Value<String> body;
  final Value<int?> groupId;
  final Value<int?> studentId;
  final Value<String?> studentIdsJson;
  final Value<bool> isTodo;
  final Value<bool> todoDone;
  final Value<DateTime?> todoDoneAt;
  final Value<DateTime> createdAt;
  final Value<DateTime?> archivedAt;
  final Value<DateTime> updatedAt;
  const NotesTableCompanion({
    this.id = const Value.absent(),
    this.body = const Value.absent(),
    this.groupId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.studentIdsJson = const Value.absent(),
    this.isTodo = const Value.absent(),
    this.todoDone = const Value.absent(),
    this.todoDoneAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  NotesTableCompanion.insert({
    this.id = const Value.absent(),
    required String body,
    this.groupId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.studentIdsJson = const Value.absent(),
    this.isTodo = const Value.absent(),
    this.todoDone = const Value.absent(),
    this.todoDoneAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : body = Value(body);
  static Insertable<TeacherNote> custom({
    Expression<int>? id,
    Expression<String>? body,
    Expression<int>? groupId,
    Expression<int>? studentId,
    Expression<String>? studentIdsJson,
    Expression<bool>? isTodo,
    Expression<bool>? todoDone,
    Expression<DateTime>? todoDoneAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? archivedAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (body != null) 'body': body,
      if (groupId != null) 'group_id': groupId,
      if (studentId != null) 'student_id': studentId,
      if (studentIdsJson != null) 'student_ids_json': studentIdsJson,
      if (isTodo != null) 'is_todo': isTodo,
      if (todoDone != null) 'todo_done': todoDone,
      if (todoDoneAt != null) 'todo_done_at': todoDoneAt,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  NotesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? body,
    Value<int?>? groupId,
    Value<int?>? studentId,
    Value<String?>? studentIdsJson,
    Value<bool>? isTodo,
    Value<bool>? todoDone,
    Value<DateTime?>? todoDoneAt,
    Value<DateTime>? createdAt,
    Value<DateTime?>? archivedAt,
    Value<DateTime>? updatedAt,
  }) {
    return NotesTableCompanion(
      id: id ?? this.id,
      body: body ?? this.body,
      groupId: groupId ?? this.groupId,
      studentId: studentId ?? this.studentId,
      studentIdsJson: studentIdsJson ?? this.studentIdsJson,
      isTodo: isTodo ?? this.isTodo,
      todoDone: todoDone ?? this.todoDone,
      todoDoneAt: todoDoneAt ?? this.todoDoneAt,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (studentIdsJson.present) {
      map['student_ids_json'] = Variable<String>(studentIdsJson.value);
    }
    if (isTodo.present) {
      map['is_todo'] = Variable<bool>(isTodo.value);
    }
    if (todoDone.present) {
      map['todo_done'] = Variable<bool>(todoDone.value);
    }
    if (todoDoneAt.present) {
      map['todo_done_at'] = Variable<DateTime>(todoDoneAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesTableCompanion(')
          ..write('id: $id, ')
          ..write('body: $body, ')
          ..write('groupId: $groupId, ')
          ..write('studentId: $studentId, ')
          ..write('studentIdsJson: $studentIdsJson, ')
          ..write('isTodo: $isTodo, ')
          ..write('todoDone: $todoDone, ')
          ..write('todoDoneAt: $todoDoneAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SeatingPlansTableTable extends SeatingPlansTable
    with TableInfo<$SeatingPlansTableTable, SeatingPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeatingPlansTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _columnsMeta = const VerificationMeta(
    'columns',
  );
  @override
  late final GeneratedColumn<int> columns = GeneratedColumn<int>(
    'columns',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    name,
    columns,
    isDefault,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seating_plans_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeatingPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('columns')) {
      context.handle(
        _columnsMeta,
        columns.isAcceptableOrUnknown(data['columns']!, _columnsMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeatingPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeatingPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      columns: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}columns'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SeatingPlansTableTable createAlias(String alias) {
    return $SeatingPlansTableTable(attachedDatabase, alias);
  }
}

class SeatingPlan extends DataClass implements Insertable<SeatingPlan> {
  final int id;
  final int groupId;
  final String name;

  /// Number of columns in the seating grid.
  final int columns;

  /// Whether this plan is the default for its group.
  ///
  /// At most one plan per group should have this set to `true`.
  final bool isDefault;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const SeatingPlan({
    required this.id,
    required this.groupId,
    required this.name,
    required this.columns,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['name'] = Variable<String>(name);
    map['columns'] = Variable<int>(columns);
    map['is_default'] = Variable<bool>(isDefault);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SeatingPlansTableCompanion toCompanion(bool nullToAbsent) {
    return SeatingPlansTableCompanion(
      id: Value(id),
      groupId: Value(groupId),
      name: Value(name),
      columns: Value(columns),
      isDefault: Value(isDefault),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SeatingPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeatingPlan(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      name: serializer.fromJson<String>(json['name']),
      columns: serializer.fromJson<int>(json['columns']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'name': serializer.toJson<String>(name),
      'columns': serializer.toJson<int>(columns),
      'isDefault': serializer.toJson<bool>(isDefault),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SeatingPlan copyWith({
    int? id,
    int? groupId,
    String? name,
    int? columns,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SeatingPlan(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    name: name ?? this.name,
    columns: columns ?? this.columns,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SeatingPlan copyWithCompanion(SeatingPlansTableCompanion data) {
    return SeatingPlan(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      columns: data.columns.present ? data.columns.value : this.columns,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeatingPlan(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('columns: $columns, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, groupId, name, columns, isDefault, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeatingPlan &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.columns == this.columns &&
          other.isDefault == this.isDefault &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SeatingPlansTableCompanion extends UpdateCompanion<SeatingPlan> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<String> name;
  final Value<int> columns;
  final Value<bool> isDefault;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SeatingPlansTableCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.columns = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SeatingPlansTableCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required String name,
    this.columns = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : groupId = Value(groupId),
       name = Value(name);
  static Insertable<SeatingPlan> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<String>? name,
    Expression<int>? columns,
    Expression<bool>? isDefault,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (columns != null) 'columns': columns,
      if (isDefault != null) 'is_default': isDefault,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SeatingPlansTableCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<String>? name,
    Value<int>? columns,
    Value<bool>? isDefault,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SeatingPlansTableCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      columns: columns ?? this.columns,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (columns.present) {
      map['columns'] = Variable<int>(columns.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeatingPlansTableCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('columns: $columns, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SeatingPlanPositionsTableTable extends SeatingPlanPositionsTable
    with TableInfo<$SeatingPlanPositionsTableTable, SeatingPlanPosition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeatingPlanPositionsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _seatingPlanIdMeta = const VerificationMeta(
    'seatingPlanId',
  );
  @override
  late final GeneratedColumn<int> seatingPlanId = GeneratedColumn<int>(
    'seating_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES seating_plans_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _colIndexMeta = const VerificationMeta(
    'colIndex',
  );
  @override
  late final GeneratedColumn<int> colIndex = GeneratedColumn<int>(
    'col_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rowIndexMeta = const VerificationMeta(
    'rowIndex',
  );
  @override
  late final GeneratedColumn<int> rowIndex = GeneratedColumn<int>(
    'row_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    seatingPlanId,
    studentId,
    colIndex,
    rowIndex,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seating_plan_positions_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeatingPlanPosition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('seating_plan_id')) {
      context.handle(
        _seatingPlanIdMeta,
        seatingPlanId.isAcceptableOrUnknown(
          data['seating_plan_id']!,
          _seatingPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seatingPlanIdMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('col_index')) {
      context.handle(
        _colIndexMeta,
        colIndex.isAcceptableOrUnknown(data['col_index']!, _colIndexMeta),
      );
    }
    if (data.containsKey('row_index')) {
      context.handle(
        _rowIndexMeta,
        rowIndex.isAcceptableOrUnknown(data['row_index']!, _rowIndexMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {seatingPlanId, studentId},
  ];
  @override
  SeatingPlanPosition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeatingPlanPosition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      seatingPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seating_plan_id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      colIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}col_index'],
      )!,
      rowIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_index'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SeatingPlanPositionsTableTable createAlias(String alias) {
    return $SeatingPlanPositionsTableTable(attachedDatabase, alias);
  }
}

class SeatingPlanPosition extends DataClass
    implements Insertable<SeatingPlanPosition> {
  final int id;
  final int seatingPlanId;
  final int studentId;

  /// Zero-based column index within the seating grid.
  final int colIndex;

  /// Zero-based row index within the seating grid.
  final int rowIndex;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const SeatingPlanPosition({
    required this.id,
    required this.seatingPlanId,
    required this.studentId,
    required this.colIndex,
    required this.rowIndex,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['seating_plan_id'] = Variable<int>(seatingPlanId);
    map['student_id'] = Variable<int>(studentId);
    map['col_index'] = Variable<int>(colIndex);
    map['row_index'] = Variable<int>(rowIndex);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SeatingPlanPositionsTableCompanion toCompanion(bool nullToAbsent) {
    return SeatingPlanPositionsTableCompanion(
      id: Value(id),
      seatingPlanId: Value(seatingPlanId),
      studentId: Value(studentId),
      colIndex: Value(colIndex),
      rowIndex: Value(rowIndex),
      updatedAt: Value(updatedAt),
    );
  }

  factory SeatingPlanPosition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeatingPlanPosition(
      id: serializer.fromJson<int>(json['id']),
      seatingPlanId: serializer.fromJson<int>(json['seatingPlanId']),
      studentId: serializer.fromJson<int>(json['studentId']),
      colIndex: serializer.fromJson<int>(json['colIndex']),
      rowIndex: serializer.fromJson<int>(json['rowIndex']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'seatingPlanId': serializer.toJson<int>(seatingPlanId),
      'studentId': serializer.toJson<int>(studentId),
      'colIndex': serializer.toJson<int>(colIndex),
      'rowIndex': serializer.toJson<int>(rowIndex),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SeatingPlanPosition copyWith({
    int? id,
    int? seatingPlanId,
    int? studentId,
    int? colIndex,
    int? rowIndex,
    DateTime? updatedAt,
  }) => SeatingPlanPosition(
    id: id ?? this.id,
    seatingPlanId: seatingPlanId ?? this.seatingPlanId,
    studentId: studentId ?? this.studentId,
    colIndex: colIndex ?? this.colIndex,
    rowIndex: rowIndex ?? this.rowIndex,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SeatingPlanPosition copyWithCompanion(
    SeatingPlanPositionsTableCompanion data,
  ) {
    return SeatingPlanPosition(
      id: data.id.present ? data.id.value : this.id,
      seatingPlanId: data.seatingPlanId.present
          ? data.seatingPlanId.value
          : this.seatingPlanId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      colIndex: data.colIndex.present ? data.colIndex.value : this.colIndex,
      rowIndex: data.rowIndex.present ? data.rowIndex.value : this.rowIndex,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeatingPlanPosition(')
          ..write('id: $id, ')
          ..write('seatingPlanId: $seatingPlanId, ')
          ..write('studentId: $studentId, ')
          ..write('colIndex: $colIndex, ')
          ..write('rowIndex: $rowIndex, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, seatingPlanId, studentId, colIndex, rowIndex, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeatingPlanPosition &&
          other.id == this.id &&
          other.seatingPlanId == this.seatingPlanId &&
          other.studentId == this.studentId &&
          other.colIndex == this.colIndex &&
          other.rowIndex == this.rowIndex &&
          other.updatedAt == this.updatedAt);
}

class SeatingPlanPositionsTableCompanion
    extends UpdateCompanion<SeatingPlanPosition> {
  final Value<int> id;
  final Value<int> seatingPlanId;
  final Value<int> studentId;
  final Value<int> colIndex;
  final Value<int> rowIndex;
  final Value<DateTime> updatedAt;
  const SeatingPlanPositionsTableCompanion({
    this.id = const Value.absent(),
    this.seatingPlanId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.colIndex = const Value.absent(),
    this.rowIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SeatingPlanPositionsTableCompanion.insert({
    this.id = const Value.absent(),
    required int seatingPlanId,
    required int studentId,
    this.colIndex = const Value.absent(),
    this.rowIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : seatingPlanId = Value(seatingPlanId),
       studentId = Value(studentId);
  static Insertable<SeatingPlanPosition> custom({
    Expression<int>? id,
    Expression<int>? seatingPlanId,
    Expression<int>? studentId,
    Expression<int>? colIndex,
    Expression<int>? rowIndex,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (seatingPlanId != null) 'seating_plan_id': seatingPlanId,
      if (studentId != null) 'student_id': studentId,
      if (colIndex != null) 'col_index': colIndex,
      if (rowIndex != null) 'row_index': rowIndex,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SeatingPlanPositionsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? seatingPlanId,
    Value<int>? studentId,
    Value<int>? colIndex,
    Value<int>? rowIndex,
    Value<DateTime>? updatedAt,
  }) {
    return SeatingPlanPositionsTableCompanion(
      id: id ?? this.id,
      seatingPlanId: seatingPlanId ?? this.seatingPlanId,
      studentId: studentId ?? this.studentId,
      colIndex: colIndex ?? this.colIndex,
      rowIndex: rowIndex ?? this.rowIndex,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (seatingPlanId.present) {
      map['seating_plan_id'] = Variable<int>(seatingPlanId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (colIndex.present) {
      map['col_index'] = Variable<int>(colIndex.value);
    }
    if (rowIndex.present) {
      map['row_index'] = Variable<int>(rowIndex.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeatingPlanPositionsTableCompanion(')
          ..write('id: $id, ')
          ..write('seatingPlanId: $seatingPlanId, ')
          ..write('studentId: $studentId, ')
          ..write('colIndex: $colIndex, ')
          ..write('rowIndex: $rowIndex, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SessionsTableTable extends SessionsTable
    with TableInfo<$SessionsTableTable, SessionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES groups_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 0,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sonstige-mitarbeit'),
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Sonstige Mitarbeit'),
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<int> periodEnd = GeneratedColumn<int>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    date,
    label,
    description,
    categoryId,
    categoryName,
    periodStart,
    periodEnd,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {groupId, date, categoryId, periodStart},
  ];
  @override
  SessionsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_end'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SessionsTableTable createAlias(String alias) {
    return $SessionsTableTable(attachedDatabase, alias);
  }
}

class SessionsTableData extends DataClass
    implements Insertable<SessionsTableData> {
  final int id;
  final int groupId;
  final DateTime date;
  final String label;
  final String? description;
  final String categoryId;
  final String categoryName;

  /// First school period of the lesson, 1-based, or 0 when the lesson is not
  /// tied to a period. Lessons planned from a group's weekly schedule carry
  /// the periods of the slot they came from.
  final int periodStart;

  /// Last school period of the lesson, inclusive. Equals [periodStart] for a
  /// single-period lesson, 0 when [periodStart] is 0.
  final int periodEnd;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const SessionsTableData({
    required this.id,
    required this.groupId,
    required this.date,
    required this.label,
    this.description,
    required this.categoryId,
    required this.categoryName,
    required this.periodStart,
    required this.periodEnd,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['date'] = Variable<DateTime>(date);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['category_id'] = Variable<String>(categoryId);
    map['category_name'] = Variable<String>(categoryName);
    map['period_start'] = Variable<int>(periodStart);
    map['period_end'] = Variable<int>(periodEnd);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SessionsTableCompanion toCompanion(bool nullToAbsent) {
    return SessionsTableCompanion(
      id: Value(id),
      groupId: Value(groupId),
      date: Value(date),
      label: Value(label),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      categoryId: Value(categoryId),
      categoryName: Value(categoryName),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SessionsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionsTableData(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      date: serializer.fromJson<DateTime>(json['date']),
      label: serializer.fromJson<String>(json['label']),
      description: serializer.fromJson<String?>(json['description']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      periodEnd: serializer.fromJson<int>(json['periodEnd']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'date': serializer.toJson<DateTime>(date),
      'label': serializer.toJson<String>(label),
      'description': serializer.toJson<String?>(description),
      'categoryId': serializer.toJson<String>(categoryId),
      'categoryName': serializer.toJson<String>(categoryName),
      'periodStart': serializer.toJson<int>(periodStart),
      'periodEnd': serializer.toJson<int>(periodEnd),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SessionsTableData copyWith({
    int? id,
    int? groupId,
    DateTime? date,
    String? label,
    Value<String?> description = const Value.absent(),
    String? categoryId,
    String? categoryName,
    int? periodStart,
    int? periodEnd,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SessionsTableData(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    date: date ?? this.date,
    label: label ?? this.label,
    description: description.present ? description.value : this.description,
    categoryId: categoryId ?? this.categoryId,
    categoryName: categoryName ?? this.categoryName,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SessionsTableData copyWithCompanion(SessionsTableCompanion data) {
    return SessionsTableData(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      date: data.date.present ? data.date.value : this.date,
      label: data.label.present ? data.label.value : this.label,
      description: data.description.present
          ? data.description.value
          : this.description,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionsTableData(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('date: $date, ')
          ..write('label: $label, ')
          ..write('description: $description, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    date,
    label,
    description,
    categoryId,
    categoryName,
    periodStart,
    periodEnd,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionsTableData &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.date == this.date &&
          other.label == this.label &&
          other.description == this.description &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SessionsTableCompanion extends UpdateCompanion<SessionsTableData> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<DateTime> date;
  final Value<String> label;
  final Value<String?> description;
  final Value<String> categoryId;
  final Value<String> categoryName;
  final Value<int> periodStart;
  final Value<int> periodEnd;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SessionsTableCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.date = const Value.absent(),
    this.label = const Value.absent(),
    this.description = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SessionsTableCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required DateTime date,
    required String label,
    this.description = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : groupId = Value(groupId),
       date = Value(date),
       label = Value(label);
  static Insertable<SessionsTableData> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<DateTime>? date,
    Expression<String>? label,
    Expression<String>? description,
    Expression<String>? categoryId,
    Expression<String>? categoryName,
    Expression<int>? periodStart,
    Expression<int>? periodEnd,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (date != null) 'date': date,
      if (label != null) 'label': label,
      if (description != null) 'description': description,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SessionsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<DateTime>? date,
    Value<String>? label,
    Value<String?>? description,
    Value<String>? categoryId,
    Value<String>? categoryName,
    Value<int>? periodStart,
    Value<int>? periodEnd,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SessionsTableCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      date: date ?? this.date,
      label: label ?? this.label,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<int>(periodEnd.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsTableCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('date: $date, ')
          ..write('label: $label, ')
          ..write('description: $description, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TimeframesTableTable extends TimeframesTable
    with TableInfo<$TimeframesTableTable, TimeframesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimeframesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _schoolYearIdMeta = const VerificationMeta(
    'schoolYearId',
  );
  @override
  late final GeneratedColumn<int> schoolYearId = GeneratedColumn<int>(
    'school_year_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_years_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    schoolYearId,
    label,
    startDate,
    endDate,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timeframes_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimeframesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('school_year_id')) {
      context.handle(
        _schoolYearIdMeta,
        schoolYearId.isAcceptableOrUnknown(
          data['school_year_id']!,
          _schoolYearIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schoolYearIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimeframesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimeframesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      schoolYearId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}school_year_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TimeframesTableTable createAlias(String alias) {
    return $TimeframesTableTable(attachedDatabase, alias);
  }
}

class TimeframesTableData extends DataClass
    implements Insertable<TimeframesTableData> {
  final int id;
  final int schoolYearId;
  final String label;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const TimeframesTableData({
    required this.id,
    required this.schoolYearId,
    required this.label,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['school_year_id'] = Variable<int>(schoolYearId);
    map['label'] = Variable<String>(label);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TimeframesTableCompanion toCompanion(bool nullToAbsent) {
    return TimeframesTableCompanion(
      id: Value(id),
      schoolYearId: Value(schoolYearId),
      label: Value(label),
      startDate: Value(startDate),
      endDate: Value(endDate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TimeframesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimeframesTableData(
      id: serializer.fromJson<int>(json['id']),
      schoolYearId: serializer.fromJson<int>(json['schoolYearId']),
      label: serializer.fromJson<String>(json['label']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'schoolYearId': serializer.toJson<int>(schoolYearId),
      'label': serializer.toJson<String>(label),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TimeframesTableData copyWith({
    int? id,
    int? schoolYearId,
    String? label,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TimeframesTableData(
    id: id ?? this.id,
    schoolYearId: schoolYearId ?? this.schoolYearId,
    label: label ?? this.label,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TimeframesTableData copyWithCompanion(TimeframesTableCompanion data) {
    return TimeframesTableData(
      id: data.id.present ? data.id.value : this.id,
      schoolYearId: data.schoolYearId.present
          ? data.schoolYearId.value
          : this.schoolYearId,
      label: data.label.present ? data.label.value : this.label,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimeframesTableData(')
          ..write('id: $id, ')
          ..write('schoolYearId: $schoolYearId, ')
          ..write('label: $label, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    schoolYearId,
    label,
    startDate,
    endDate,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimeframesTableData &&
          other.id == this.id &&
          other.schoolYearId == this.schoolYearId &&
          other.label == this.label &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TimeframesTableCompanion extends UpdateCompanion<TimeframesTableData> {
  final Value<int> id;
  final Value<int> schoolYearId;
  final Value<String> label;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const TimeframesTableCompanion({
    this.id = const Value.absent(),
    this.schoolYearId = const Value.absent(),
    this.label = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TimeframesTableCompanion.insert({
    this.id = const Value.absent(),
    required int schoolYearId,
    required String label,
    required DateTime startDate,
    required DateTime endDate,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : schoolYearId = Value(schoolYearId),
       label = Value(label),
       startDate = Value(startDate),
       endDate = Value(endDate);
  static Insertable<TimeframesTableData> custom({
    Expression<int>? id,
    Expression<int>? schoolYearId,
    Expression<String>? label,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (schoolYearId != null) 'school_year_id': schoolYearId,
      if (label != null) 'label': label,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TimeframesTableCompanion copyWith({
    Value<int>? id,
    Value<int>? schoolYearId,
    Value<String>? label,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return TimeframesTableCompanion(
      id: id ?? this.id,
      schoolYearId: schoolYearId ?? this.schoolYearId,
      label: label ?? this.label,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (schoolYearId.present) {
      map['school_year_id'] = Variable<int>(schoolYearId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimeframesTableCompanion(')
          ..write('id: $id, ')
          ..write('schoolYearId: $schoolYearId, ')
          ..write('label: $label, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TimeframeGradesTableTable extends TimeframeGradesTable
    with TableInfo<$TimeframeGradesTableTable, TimeframeGradesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimeframeGradesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _timeframeIdMeta = const VerificationMeta(
    'timeframeId',
  );
  @override
  late final GeneratedColumn<int> timeframeId = GeneratedColumn<int>(
    'timeframe_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES timeframes_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES students_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<String> grade = GeneratedColumn<String>(
    'grade',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timeframeId,
    studentId,
    grade,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timeframe_grades_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimeframeGradesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('timeframe_id')) {
      context.handle(
        _timeframeIdMeta,
        timeframeId.isAcceptableOrUnknown(
          data['timeframe_id']!,
          _timeframeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeframeIdMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {timeframeId, studentId},
  ];
  @override
  TimeframeGradesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimeframeGradesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      timeframeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timeframe_id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TimeframeGradesTableTable createAlias(String alias) {
    return $TimeframeGradesTableTable(attachedDatabase, alias);
  }
}

class TimeframeGradesTableData extends DataClass
    implements Insertable<TimeframeGradesTableData> {
  final int id;
  final int timeframeId;
  final int studentId;
  final String grade;

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  final DateTime updatedAt;
  const TimeframeGradesTableData({
    required this.id,
    required this.timeframeId,
    required this.studentId,
    required this.grade,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['timeframe_id'] = Variable<int>(timeframeId);
    map['student_id'] = Variable<int>(studentId);
    map['grade'] = Variable<String>(grade);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TimeframeGradesTableCompanion toCompanion(bool nullToAbsent) {
    return TimeframeGradesTableCompanion(
      id: Value(id),
      timeframeId: Value(timeframeId),
      studentId: Value(studentId),
      grade: Value(grade),
      updatedAt: Value(updatedAt),
    );
  }

  factory TimeframeGradesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimeframeGradesTableData(
      id: serializer.fromJson<int>(json['id']),
      timeframeId: serializer.fromJson<int>(json['timeframeId']),
      studentId: serializer.fromJson<int>(json['studentId']),
      grade: serializer.fromJson<String>(json['grade']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'timeframeId': serializer.toJson<int>(timeframeId),
      'studentId': serializer.toJson<int>(studentId),
      'grade': serializer.toJson<String>(grade),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TimeframeGradesTableData copyWith({
    int? id,
    int? timeframeId,
    int? studentId,
    String? grade,
    DateTime? updatedAt,
  }) => TimeframeGradesTableData(
    id: id ?? this.id,
    timeframeId: timeframeId ?? this.timeframeId,
    studentId: studentId ?? this.studentId,
    grade: grade ?? this.grade,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TimeframeGradesTableData copyWithCompanion(
    TimeframeGradesTableCompanion data,
  ) {
    return TimeframeGradesTableData(
      id: data.id.present ? data.id.value : this.id,
      timeframeId: data.timeframeId.present
          ? data.timeframeId.value
          : this.timeframeId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      grade: data.grade.present ? data.grade.value : this.grade,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimeframeGradesTableData(')
          ..write('id: $id, ')
          ..write('timeframeId: $timeframeId, ')
          ..write('studentId: $studentId, ')
          ..write('grade: $grade, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, timeframeId, studentId, grade, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimeframeGradesTableData &&
          other.id == this.id &&
          other.timeframeId == this.timeframeId &&
          other.studentId == this.studentId &&
          other.grade == this.grade &&
          other.updatedAt == this.updatedAt);
}

class TimeframeGradesTableCompanion
    extends UpdateCompanion<TimeframeGradesTableData> {
  final Value<int> id;
  final Value<int> timeframeId;
  final Value<int> studentId;
  final Value<String> grade;
  final Value<DateTime> updatedAt;
  const TimeframeGradesTableCompanion({
    this.id = const Value.absent(),
    this.timeframeId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.grade = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TimeframeGradesTableCompanion.insert({
    this.id = const Value.absent(),
    required int timeframeId,
    required int studentId,
    required String grade,
    this.updatedAt = const Value.absent(),
  }) : timeframeId = Value(timeframeId),
       studentId = Value(studentId),
       grade = Value(grade);
  static Insertable<TimeframeGradesTableData> custom({
    Expression<int>? id,
    Expression<int>? timeframeId,
    Expression<int>? studentId,
    Expression<String>? grade,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timeframeId != null) 'timeframe_id': timeframeId,
      if (studentId != null) 'student_id': studentId,
      if (grade != null) 'grade': grade,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TimeframeGradesTableCompanion copyWith({
    Value<int>? id,
    Value<int>? timeframeId,
    Value<int>? studentId,
    Value<String>? grade,
    Value<DateTime>? updatedAt,
  }) {
    return TimeframeGradesTableCompanion(
      id: id ?? this.id,
      timeframeId: timeframeId ?? this.timeframeId,
      studentId: studentId ?? this.studentId,
      grade: grade ?? this.grade,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (timeframeId.present) {
      map['timeframe_id'] = Variable<int>(timeframeId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(grade.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimeframeGradesTableCompanion(')
          ..write('id: $id, ')
          ..write('timeframeId: $timeframeId, ')
          ..write('studentId: $studentId, ')
          ..write('grade: $grade, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SchoolYearsTableTable schoolYearsTable = $SchoolYearsTableTable(
    this,
  );
  late final $GroupsTableTable groupsTable = $GroupsTableTable(this);
  late final $StudentsTableTable studentsTable = $StudentsTableTable(this);
  late final $AttachmentsTableTable attachmentsTable = $AttachmentsTableTable(
    this,
  );
  late final $AttendanceLogsTableTable attendanceLogsTable =
      $AttendanceLogsTableTable(this);
  late final $ExamsTableTable examsTable = $ExamsTableTable(this);
  late final $ExamExpectationsTableTable examExpectationsTable =
      $ExamExpectationsTableTable(this);
  late final $ExamParticipantsTableTable examParticipantsTable =
      $ExamParticipantsTableTable(this);
  late final $ExamScoresTableTable examScoresTable = $ExamScoresTableTable(
    this,
  );
  late final $StudentRelationsTableTable studentRelationsTable =
      $StudentRelationsTableTable(this);
  late final $GradeEntriesTableTable gradeEntriesTable =
      $GradeEntriesTableTable(this);
  late final $MaterialLogsTableTable materialLogsTable =
      $MaterialLogsTableTable(this);
  late final $HomeworkLogsTableTable homeworkLogsTable =
      $HomeworkLogsTableTable(this);
  late final $LessonResourcesTableTable lessonResourcesTable =
      $LessonResourcesTableTable(this);
  late final $LessonReviewsTableTable lessonReviewsTable =
      $LessonReviewsTableTable(this);
  late final $LessonSlotsTableTable lessonSlotsTable = $LessonSlotsTableTable(
    this,
  );
  late final $ListsTableTable listsTable = $ListsTableTable(this);
  late final $ListItemsTableTable listItemsTable = $ListItemsTableTable(this);
  late final $NotesTableTable notesTable = $NotesTableTable(this);
  late final $SeatingPlansTableTable seatingPlansTable =
      $SeatingPlansTableTable(this);
  late final $SeatingPlanPositionsTableTable seatingPlanPositionsTable =
      $SeatingPlanPositionsTableTable(this);
  late final $SessionsTableTable sessionsTable = $SessionsTableTable(this);
  late final $TimeframesTableTable timeframesTable = $TimeframesTableTable(
    this,
  );
  late final $TimeframeGradesTableTable timeframeGradesTable =
      $TimeframeGradesTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    schoolYearsTable,
    groupsTable,
    studentsTable,
    attachmentsTable,
    attendanceLogsTable,
    examsTable,
    examExpectationsTable,
    examParticipantsTable,
    examScoresTable,
    studentRelationsTable,
    gradeEntriesTable,
    materialLogsTable,
    homeworkLogsTable,
    lessonResourcesTable,
    lessonReviewsTable,
    lessonSlotsTable,
    listsTable,
    listItemsTable,
    notesTable,
    seatingPlansTable,
    seatingPlanPositionsTable,
    sessionsTable,
    timeframesTable,
    timeframeGradesTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_years_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('groups_table', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('students_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attendance_logs_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exams_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exams_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_expectations_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_participants_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_participants_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_participants_table', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_scores_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exam_expectations_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_scores_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_scores_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('student_relations_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('student_relations_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('grade_entries_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('grade_entries_table', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('material_logs_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('homework_logs_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lesson_resources_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lesson_reviews_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lesson_slots_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lists_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lists_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('list_items_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('list_items_table', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes_table', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes_table', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('seating_plans_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'seating_plans_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('seating_plan_positions_table', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('seating_plan_positions_table', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'groups_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_years_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('timeframes_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'timeframes_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('timeframe_grades_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'students_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('timeframe_grades_table', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SchoolYearsTableTableCreateCompanionBuilder =
    SchoolYearsTableCompanion Function({
      Value<int> id,
      required String label,
      required DateTime startDate,
      required DateTime endDate,
      Value<DateTime?> archivedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$SchoolYearsTableTableUpdateCompanionBuilder =
    SchoolYearsTableCompanion Function({
      Value<int> id,
      Value<String> label,
      Value<DateTime> startDate,
      Value<DateTime> endDate,
      Value<DateTime?> archivedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$SchoolYearsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SchoolYearsTableTable,
          SchoolYearsTableData
        > {
  $$SchoolYearsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$GroupsTableTable, List<GroupsTableData>>
  _groupsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.groupsTable,
    aliasName: 'school_years_table__id__groups_table__school_year_id',
  );

  $$GroupsTableTableProcessedTableManager get groupsTableRefs {
    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.schoolYearId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_groupsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TimeframesTableTable, List<TimeframesTableData>>
  _timeframesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.timeframesTable,
    aliasName: 'school_years_table__id__timeframes_table__school_year_id',
  );

  $$TimeframesTableTableProcessedTableManager get timeframesTableRefs {
    final manager = $$TimeframesTableTableTableManager(
      $_db,
      $_db.timeframesTable,
    ).filter((f) => f.schoolYearId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _timeframesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SchoolYearsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SchoolYearsTableTable> {
  $$SchoolYearsTableTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> groupsTableRefs(
    Expression<bool> Function($$GroupsTableTableFilterComposer f) f,
  ) {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.schoolYearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> timeframesTableRefs(
    Expression<bool> Function($$TimeframesTableTableFilterComposer f) f,
  ) {
    final $$TimeframesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeframesTable,
      getReferencedColumn: (t) => t.schoolYearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeframesTableTableFilterComposer(
            $db: $db,
            $table: $db.timeframesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchoolYearsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SchoolYearsTableTable> {
  $$SchoolYearsTableTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SchoolYearsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchoolYearsTableTable> {
  $$SchoolYearsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> groupsTableRefs<T extends Object>(
    Expression<T> Function($$GroupsTableTableAnnotationComposer a) f,
  ) {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.schoolYearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> timeframesTableRefs<T extends Object>(
    Expression<T> Function($$TimeframesTableTableAnnotationComposer a) f,
  ) {
    final $$TimeframesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeframesTable,
      getReferencedColumn: (t) => t.schoolYearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeframesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.timeframesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchoolYearsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchoolYearsTableTable,
          SchoolYearsTableData,
          $$SchoolYearsTableTableFilterComposer,
          $$SchoolYearsTableTableOrderingComposer,
          $$SchoolYearsTableTableAnnotationComposer,
          $$SchoolYearsTableTableCreateCompanionBuilder,
          $$SchoolYearsTableTableUpdateCompanionBuilder,
          (SchoolYearsTableData, $$SchoolYearsTableTableReferences),
          SchoolYearsTableData,
          PrefetchHooks Function({
            bool groupsTableRefs,
            bool timeframesTableRefs,
          })
        > {
  $$SchoolYearsTableTableTableManager(
    _$AppDatabase db,
    $SchoolYearsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchoolYearsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchoolYearsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SchoolYearsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> endDate = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SchoolYearsTableCompanion(
                id: id,
                label: label,
                startDate: startDate,
                endDate: endDate,
                archivedAt: archivedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String label,
                required DateTime startDate,
                required DateTime endDate,
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SchoolYearsTableCompanion.insert(
                id: id,
                label: label,
                startDate: startDate,
                endDate: endDate,
                archivedAt: archivedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SchoolYearsTableTable, SchoolYearsTableData>(
                    table,
                  ),
                  $$SchoolYearsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({groupsTableRefs = false, timeframesTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (groupsTableRefs) db.groupsTable,
                    if (timeframesTableRefs) db.timeframesTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (groupsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          SchoolYearsTableData,
                          $SchoolYearsTableTable,
                          GroupsTableData,
                          $GroupsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolYearsTableTableReferences
                              ._groupsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolYearsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).groupsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'school_year_id',
                          typedResults: items,
                        ),
                      if (timeframesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          SchoolYearsTableData,
                          $SchoolYearsTableTable,
                          TimeframesTableData,
                          $TimeframesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolYearsTableTableReferences
                              ._timeframesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolYearsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).timeframesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'school_year_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SchoolYearsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchoolYearsTableTable,
      SchoolYearsTableData,
      $$SchoolYearsTableTableFilterComposer,
      $$SchoolYearsTableTableOrderingComposer,
      $$SchoolYearsTableTableAnnotationComposer,
      $$SchoolYearsTableTableCreateCompanionBuilder,
      $$SchoolYearsTableTableUpdateCompanionBuilder,
      (SchoolYearsTableData, $$SchoolYearsTableTableReferences),
      SchoolYearsTableData,
      PrefetchHooks Function({bool groupsTableRefs, bool timeframesTableRefs})
    >;
typedef $$GroupsTableTableCreateCompanionBuilder =
    GroupsTableCompanion Function({
      Value<int> id,
      required String name,
      Value<String> colorHex,
      Value<String> gradeScaleJson,
      Value<String> gradeCategoriesJson,
      Value<DateTime> createdAt,
      Value<DateTime?> archivedAt,
      Value<int?> schoolYearId,
      Value<DateTime> updatedAt,
      Value<int?> webuntisKlasseId,
      Value<String?> webuntisLessonIds,
    });
typedef $$GroupsTableTableUpdateCompanionBuilder =
    GroupsTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> colorHex,
      Value<String> gradeScaleJson,
      Value<String> gradeCategoriesJson,
      Value<DateTime> createdAt,
      Value<DateTime?> archivedAt,
      Value<int?> schoolYearId,
      Value<DateTime> updatedAt,
      Value<int?> webuntisKlasseId,
      Value<String?> webuntisLessonIds,
    });

final class $$GroupsTableTableReferences
    extends BaseReferences<_$AppDatabase, $GroupsTableTable, GroupsTableData> {
  $$GroupsTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchoolYearsTableTable _schoolYearIdTable(_$AppDatabase db) => db
      .schoolYearsTable
      .createAlias('groups_table__school_year_id__school_years_table__id');

  $$SchoolYearsTableTableProcessedTableManager? get schoolYearId {
    final $_column = $_itemColumn<int>('school_year_id');
    if ($_column == null) return null;
    final manager = $$SchoolYearsTableTableTableManager(
      $_db,
      $_db.schoolYearsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_schoolYearIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StudentsTableTable, List<StudentsTableData>>
  _studentsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studentsTable,
    aliasName: 'groups_table__id__students_table__group_id',
  );

  $$StudentsTableTableProcessedTableManager get studentsTableRefs {
    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_studentsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTableTable, List<Attachment>>
  _attachmentsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachmentsTable,
    aliasName: 'groups_table__id__attachments_table__group_id',
  );

  $$AttachmentsTableTableProcessedTableManager get attachmentsTableRefs {
    final manager = $$AttachmentsTableTableTableManager(
      $_db,
      $_db.attachmentsTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attachmentsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamsTableTable, List<Exam>> _examsTableRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.examsTable,
    aliasName: 'groups_table__id__exams_table__group_id',
  );

  $$ExamsTableTableProcessedTableManager get examsTableRefs {
    final manager = $$ExamsTableTableTableManager(
      $_db,
      $_db.examsTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_examsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LessonResourcesTableTable, List<LessonResource>>
  _lessonResourcesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.lessonResourcesTable,
        aliasName: 'groups_table__id__lesson_resources_table__group_id',
      );

  $$LessonResourcesTableTableProcessedTableManager
  get lessonResourcesTableRefs {
    final manager = $$LessonResourcesTableTableTableManager(
      $_db,
      $_db.lessonResourcesTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _lessonResourcesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LessonReviewsTableTable, List<LessonReview>>
  _lessonReviewsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.lessonReviewsTable,
        aliasName: 'groups_table__id__lesson_reviews_table__group_id',
      );

  $$LessonReviewsTableTableProcessedTableManager get lessonReviewsTableRefs {
    final manager = $$LessonReviewsTableTableTableManager(
      $_db,
      $_db.lessonReviewsTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _lessonReviewsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LessonSlotsTableTable, List<LessonSlotsTableData>>
  _lessonSlotsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lessonSlotsTable,
    aliasName: 'groups_table__id__lesson_slots_table__group_id',
  );

  $$LessonSlotsTableTableProcessedTableManager get lessonSlotsTableRefs {
    final manager = $$LessonSlotsTableTableTableManager(
      $_db,
      $_db.lessonSlotsTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _lessonSlotsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ListsTableTable, List<Checklist>>
  _listsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.listsTable,
    aliasName: 'groups_table__id__lists_table__group_id',
  );

  $$ListsTableTableProcessedTableManager get listsTableRefs {
    final manager = $$ListsTableTableTableManager(
      $_db,
      $_db.listsTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_listsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTableTable, List<TeacherNote>>
  _notesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.notesTable,
    aliasName: 'groups_table__id__notes_table__group_id',
  );

  $$NotesTableTableProcessedTableManager get notesTableRefs {
    final manager = $$NotesTableTableTableManager(
      $_db,
      $_db.notesTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SeatingPlansTableTable, List<SeatingPlan>>
  _seatingPlansTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.seatingPlansTable,
        aliasName: 'groups_table__id__seating_plans_table__group_id',
      );

  $$SeatingPlansTableTableProcessedTableManager get seatingPlansTableRefs {
    final manager = $$SeatingPlansTableTableTableManager(
      $_db,
      $_db.seatingPlansTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _seatingPlansTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsTableTable, List<SessionsTableData>>
  _sessionsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionsTable,
    aliasName: 'groups_table__id__sessions_table__group_id',
  );

  $$SessionsTableTableProcessedTableManager get sessionsTableRefs {
    final manager = $$SessionsTableTableTableManager(
      $_db,
      $_db.sessionsTable,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GroupsTableTableFilterComposer
    extends Composer<_$AppDatabase, $GroupsTableTable> {
  $$GroupsTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeScaleJson => $composableBuilder(
    column: $table.gradeScaleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeCategoriesJson => $composableBuilder(
    column: $table.gradeCategoriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get webuntisKlasseId => $composableBuilder(
    column: $table.webuntisKlasseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get webuntisLessonIds => $composableBuilder(
    column: $table.webuntisLessonIds,
    builder: (column) => ColumnFilters(column),
  );

  $$SchoolYearsTableTableFilterComposer get schoolYearId {
    final $$SchoolYearsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schoolYearId,
      referencedTable: $db.schoolYearsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolYearsTableTableFilterComposer(
            $db: $db,
            $table: $db.schoolYearsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> studentsTableRefs(
    Expression<bool> Function($$StudentsTableTableFilterComposer f) f,
  ) {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsTableRefs(
    Expression<bool> Function($$AttachmentsTableTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachmentsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableTableFilterComposer(
            $db: $db,
            $table: $db.attachmentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> examsTableRefs(
    Expression<bool> Function($$ExamsTableTableFilterComposer f) f,
  ) {
    final $$ExamsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableFilterComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lessonResourcesTableRefs(
    Expression<bool> Function($$LessonResourcesTableTableFilterComposer f) f,
  ) {
    final $$LessonResourcesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonResourcesTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonResourcesTableTableFilterComposer(
            $db: $db,
            $table: $db.lessonResourcesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lessonReviewsTableRefs(
    Expression<bool> Function($$LessonReviewsTableTableFilterComposer f) f,
  ) {
    final $$LessonReviewsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonReviewsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonReviewsTableTableFilterComposer(
            $db: $db,
            $table: $db.lessonReviewsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lessonSlotsTableRefs(
    Expression<bool> Function($$LessonSlotsTableTableFilterComposer f) f,
  ) {
    final $$LessonSlotsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonSlotsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonSlotsTableTableFilterComposer(
            $db: $db,
            $table: $db.lessonSlotsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> listsTableRefs(
    Expression<bool> Function($$ListsTableTableFilterComposer f) f,
  ) {
    final $$ListsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListsTableTableFilterComposer(
            $db: $db,
            $table: $db.listsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesTableRefs(
    Expression<bool> Function($$NotesTableTableFilterComposer f) f,
  ) {
    final $$NotesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notesTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableTableFilterComposer(
            $db: $db,
            $table: $db.notesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> seatingPlansTableRefs(
    Expression<bool> Function($$SeatingPlansTableTableFilterComposer f) f,
  ) {
    final $$SeatingPlansTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seatingPlansTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeatingPlansTableTableFilterComposer(
            $db: $db,
            $table: $db.seatingPlansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsTableRefs(
    Expression<bool> Function($$SessionsTableTableFilterComposer f) f,
  ) {
    final $$SessionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableTableFilterComposer(
            $db: $db,
            $table: $db.sessionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GroupsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $GroupsTableTable> {
  $$GroupsTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeScaleJson => $composableBuilder(
    column: $table.gradeScaleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeCategoriesJson => $composableBuilder(
    column: $table.gradeCategoriesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get webuntisKlasseId => $composableBuilder(
    column: $table.webuntisKlasseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get webuntisLessonIds => $composableBuilder(
    column: $table.webuntisLessonIds,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchoolYearsTableTableOrderingComposer get schoolYearId {
    final $$SchoolYearsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schoolYearId,
      referencedTable: $db.schoolYearsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolYearsTableTableOrderingComposer(
            $db: $db,
            $table: $db.schoolYearsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GroupsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $GroupsTableTable> {
  $$GroupsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<String> get gradeScaleJson => $composableBuilder(
    column: $table.gradeScaleJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gradeCategoriesJson => $composableBuilder(
    column: $table.gradeCategoriesJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get webuntisKlasseId => $composableBuilder(
    column: $table.webuntisKlasseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get webuntisLessonIds => $composableBuilder(
    column: $table.webuntisLessonIds,
    builder: (column) => column,
  );

  $$SchoolYearsTableTableAnnotationComposer get schoolYearId {
    final $$SchoolYearsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schoolYearId,
      referencedTable: $db.schoolYearsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolYearsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolYearsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> studentsTableRefs<T extends Object>(
    Expression<T> Function($$StudentsTableTableAnnotationComposer a) f,
  ) {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsTableRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachmentsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.attachmentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> examsTableRefs<T extends Object>(
    Expression<T> Function($$ExamsTableTableAnnotationComposer a) f,
  ) {
    final $$ExamsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lessonResourcesTableRefs<T extends Object>(
    Expression<T> Function($$LessonResourcesTableTableAnnotationComposer a) f,
  ) {
    final $$LessonResourcesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.lessonResourcesTable,
          getReferencedColumn: (t) => t.groupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LessonResourcesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.lessonResourcesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> lessonReviewsTableRefs<T extends Object>(
    Expression<T> Function($$LessonReviewsTableTableAnnotationComposer a) f,
  ) {
    final $$LessonReviewsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.lessonReviewsTable,
          getReferencedColumn: (t) => t.groupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LessonReviewsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.lessonReviewsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> lessonSlotsTableRefs<T extends Object>(
    Expression<T> Function($$LessonSlotsTableTableAnnotationComposer a) f,
  ) {
    final $$LessonSlotsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonSlotsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonSlotsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.lessonSlotsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> listsTableRefs<T extends Object>(
    Expression<T> Function($$ListsTableTableAnnotationComposer a) f,
  ) {
    final $$ListsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.listsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesTableRefs<T extends Object>(
    Expression<T> Function($$NotesTableTableAnnotationComposer a) f,
  ) {
    final $$NotesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notesTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.notesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> seatingPlansTableRefs<T extends Object>(
    Expression<T> Function($$SeatingPlansTableTableAnnotationComposer a) f,
  ) {
    final $$SeatingPlansTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.seatingPlansTable,
          getReferencedColumn: (t) => t.groupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SeatingPlansTableTableAnnotationComposer(
                $db: $db,
                $table: $db.seatingPlansTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> sessionsTableRefs<T extends Object>(
    Expression<T> Function($$SessionsTableTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionsTable,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GroupsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GroupsTableTable,
          GroupsTableData,
          $$GroupsTableTableFilterComposer,
          $$GroupsTableTableOrderingComposer,
          $$GroupsTableTableAnnotationComposer,
          $$GroupsTableTableCreateCompanionBuilder,
          $$GroupsTableTableUpdateCompanionBuilder,
          (GroupsTableData, $$GroupsTableTableReferences),
          GroupsTableData,
          PrefetchHooks Function({
            bool schoolYearId,
            bool studentsTableRefs,
            bool attachmentsTableRefs,
            bool examsTableRefs,
            bool lessonResourcesTableRefs,
            bool lessonReviewsTableRefs,
            bool lessonSlotsTableRefs,
            bool listsTableRefs,
            bool notesTableRefs,
            bool seatingPlansTableRefs,
            bool sessionsTableRefs,
          })
        > {
  $$GroupsTableTableTableManager(_$AppDatabase db, $GroupsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroupsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroupsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroupsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<String> gradeScaleJson = const Value.absent(),
                Value<String> gradeCategoriesJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<int?> schoolYearId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> webuntisKlasseId = const Value.absent(),
                Value<String?> webuntisLessonIds = const Value.absent(),
              }) => GroupsTableCompanion(
                id: id,
                name: name,
                colorHex: colorHex,
                gradeScaleJson: gradeScaleJson,
                gradeCategoriesJson: gradeCategoriesJson,
                createdAt: createdAt,
                archivedAt: archivedAt,
                schoolYearId: schoolYearId,
                updatedAt: updatedAt,
                webuntisKlasseId: webuntisKlasseId,
                webuntisLessonIds: webuntisLessonIds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> colorHex = const Value.absent(),
                Value<String> gradeScaleJson = const Value.absent(),
                Value<String> gradeCategoriesJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<int?> schoolYearId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> webuntisKlasseId = const Value.absent(),
                Value<String?> webuntisLessonIds = const Value.absent(),
              }) => GroupsTableCompanion.insert(
                id: id,
                name: name,
                colorHex: colorHex,
                gradeScaleJson: gradeScaleJson,
                gradeCategoriesJson: gradeCategoriesJson,
                createdAt: createdAt,
                archivedAt: archivedAt,
                schoolYearId: schoolYearId,
                updatedAt: updatedAt,
                webuntisKlasseId: webuntisKlasseId,
                webuntisLessonIds: webuntisLessonIds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GroupsTableTable, GroupsTableData>(table),
                  $$GroupsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                schoolYearId = false,
                studentsTableRefs = false,
                attachmentsTableRefs = false,
                examsTableRefs = false,
                lessonResourcesTableRefs = false,
                lessonReviewsTableRefs = false,
                lessonSlotsTableRefs = false,
                listsTableRefs = false,
                notesTableRefs = false,
                seatingPlansTableRefs = false,
                sessionsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (studentsTableRefs) db.studentsTable,
                    if (attachmentsTableRefs) db.attachmentsTable,
                    if (examsTableRefs) db.examsTable,
                    if (lessonResourcesTableRefs) db.lessonResourcesTable,
                    if (lessonReviewsTableRefs) db.lessonReviewsTable,
                    if (lessonSlotsTableRefs) db.lessonSlotsTable,
                    if (listsTableRefs) db.listsTable,
                    if (notesTableRefs) db.notesTable,
                    if (seatingPlansTableRefs) db.seatingPlansTable,
                    if (sessionsTableRefs) db.sessionsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (schoolYearId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.schoolYearId,
                            referencedTable: $$GroupsTableTableReferences
                                ._schoolYearIdTable(db),
                            referencedColumn: $$GroupsTableTableReferences
                                ._schoolYearIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (studentsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          StudentsTableData,
                          $StudentsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._studentsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).studentsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (attachmentsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          Attachment,
                          $AttachmentsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._attachmentsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (examsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          Exam,
                          $ExamsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._examsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).examsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (lessonResourcesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          LessonResource,
                          $LessonResourcesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._lessonResourcesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).lessonResourcesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (lessonReviewsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          LessonReview,
                          $LessonReviewsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._lessonReviewsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).lessonReviewsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (lessonSlotsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          LessonSlotsTableData,
                          $LessonSlotsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._lessonSlotsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).lessonSlotsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (listsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          Checklist,
                          $ListsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._listsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).listsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (notesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          TeacherNote,
                          $NotesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._notesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).notesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (seatingPlansTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          SeatingPlan,
                          $SeatingPlansTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._seatingPlansTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).seatingPlansTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (sessionsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          GroupsTableData,
                          $GroupsTableTable,
                          SessionsTableData,
                          $SessionsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$GroupsTableTableReferences
                              ._sessionsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GroupsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GroupsTableTable,
      GroupsTableData,
      $$GroupsTableTableFilterComposer,
      $$GroupsTableTableOrderingComposer,
      $$GroupsTableTableAnnotationComposer,
      $$GroupsTableTableCreateCompanionBuilder,
      $$GroupsTableTableUpdateCompanionBuilder,
      (GroupsTableData, $$GroupsTableTableReferences),
      GroupsTableData,
      PrefetchHooks Function({
        bool schoolYearId,
        bool studentsTableRefs,
        bool attachmentsTableRefs,
        bool examsTableRefs,
        bool lessonResourcesTableRefs,
        bool lessonReviewsTableRefs,
        bool lessonSlotsTableRefs,
        bool listsTableRefs,
        bool notesTableRefs,
        bool seatingPlansTableRefs,
        bool sessionsTableRefs,
      })
    >;
typedef $$StudentsTableTableCreateCompanionBuilder =
    StudentsTableCompanion Function({
      Value<int> id,
      required String firstName,
      required String lastName,
      Value<String?> callName,
      required int groupId,
      Value<String?> originNote,
      Value<DateTime> createdAt,
      Value<String?> avatarJson,
      Value<int?> seatIndex,
      Value<DateTime> updatedAt,
      Value<int?> webuntisStudentId,
    });
typedef $$StudentsTableTableUpdateCompanionBuilder =
    StudentsTableCompanion Function({
      Value<int> id,
      Value<String> firstName,
      Value<String> lastName,
      Value<String?> callName,
      Value<int> groupId,
      Value<String?> originNote,
      Value<DateTime> createdAt,
      Value<String?> avatarJson,
      Value<int?> seatIndex,
      Value<DateTime> updatedAt,
      Value<int?> webuntisStudentId,
    });

final class $$StudentsTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $StudentsTableTable, StudentsTableData> {
  $$StudentsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) =>
      db.groupsTable.createAlias('students_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AttachmentsTableTable, List<Attachment>>
  _attachmentsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachmentsTable,
    aliasName: 'students_table__id__attachments_table__student_id',
  );

  $$AttachmentsTableTableProcessedTableManager get attachmentsTableRefs {
    final manager = $$AttachmentsTableTableTableManager(
      $_db,
      $_db.attachmentsTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attachmentsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AttendanceLogsTableTable,
    List<AttendanceLogsTableData>
  >
  _attendanceLogsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attendanceLogsTable,
        aliasName: 'students_table__id__attendance_logs_table__student_id',
      );

  $$AttendanceLogsTableTableProcessedTableManager get attendanceLogsTableRefs {
    final manager = $$AttendanceLogsTableTableTableManager(
      $_db,
      $_db.attendanceLogsTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attendanceLogsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamParticipantsTableTable, List<ExamParticipant>>
  _examParticipantsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.examParticipantsTable,
        aliasName: 'students_table__id__exam_participants_table__student_id',
      );

  $$ExamParticipantsTableTableProcessedTableManager
  get examParticipantsTableRefs {
    final manager = $$ExamParticipantsTableTableTableManager(
      $_db,
      $_db.examParticipantsTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _examParticipantsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamScoresTableTable, List<ExamScore>>
  _examScoresTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examScoresTable,
    aliasName: 'students_table__id__exam_scores_table__student_id',
  );

  $$ExamScoresTableTableProcessedTableManager get examScoresTableRefs {
    final manager = $$ExamScoresTableTableTableManager(
      $_db,
      $_db.examScoresTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _examScoresTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudentRelationsTableTable, List<StudentRelation>>
  _relationsAsStudentATable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studentRelationsTable,
    aliasName: 'students_table__id__student_relations_table__student_a_id',
  );

  $$StudentRelationsTableTableProcessedTableManager get relationsAsStudentA {
    final manager = $$StudentRelationsTableTableTableManager(
      $_db,
      $_db.studentRelationsTable,
    ).filter((f) => f.studentAId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _relationsAsStudentATable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudentRelationsTableTable, List<StudentRelation>>
  _relationsAsStudentBTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studentRelationsTable,
    aliasName: 'students_table__id__student_relations_table__student_b_id',
  );

  $$StudentRelationsTableTableProcessedTableManager get relationsAsStudentB {
    final manager = $$StudentRelationsTableTableTableManager(
      $_db,
      $_db.studentRelationsTable,
    ).filter((f) => f.studentBId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _relationsAsStudentBTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $GradeEntriesTableTable,
    List<GradeEntriesTableData>
  >
  _gradeEntriesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.gradeEntriesTable,
        aliasName: 'students_table__id__grade_entries_table__student_id',
      );

  $$GradeEntriesTableTableProcessedTableManager get gradeEntriesTableRefs {
    final manager = $$GradeEntriesTableTableTableManager(
      $_db,
      $_db.gradeEntriesTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _gradeEntriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MaterialLogsTableTable,
    List<MaterialLogsTableData>
  >
  _materialLogsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.materialLogsTable,
        aliasName: 'students_table__id__material_logs_table__student_id',
      );

  $$MaterialLogsTableTableProcessedTableManager get materialLogsTableRefs {
    final manager = $$MaterialLogsTableTableTableManager(
      $_db,
      $_db.materialLogsTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _materialLogsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $HomeworkLogsTableTable,
    List<HomeworkLogsTableData>
  >
  _homeworkLogsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.homeworkLogsTable,
        aliasName: 'students_table__id__homework_logs_table__student_id',
      );

  $$HomeworkLogsTableTableProcessedTableManager get homeworkLogsTableRefs {
    final manager = $$HomeworkLogsTableTableTableManager(
      $_db,
      $_db.homeworkLogsTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _homeworkLogsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ListItemsTableTable, List<ChecklistItem>>
  _listItemsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.listItemsTable,
    aliasName: 'students_table__id__list_items_table__student_id',
  );

  $$ListItemsTableTableProcessedTableManager get listItemsTableRefs {
    final manager = $$ListItemsTableTableTableManager(
      $_db,
      $_db.listItemsTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_listItemsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTableTable, List<TeacherNote>>
  _notesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.notesTable,
    aliasName: 'students_table__id__notes_table__student_id',
  );

  $$NotesTableTableProcessedTableManager get notesTableRefs {
    final manager = $$NotesTableTableTableManager(
      $_db,
      $_db.notesTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $SeatingPlanPositionsTableTable,
    List<SeatingPlanPosition>
  >
  _seatingPlanPositionsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.seatingPlanPositionsTable,
        aliasName:
            'students_table__id__seating_plan_positions_table__student_id',
      );

  $$SeatingPlanPositionsTableTableProcessedTableManager
  get seatingPlanPositionsTableRefs {
    final manager = $$SeatingPlanPositionsTableTableTableManager(
      $_db,
      $_db.seatingPlanPositionsTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _seatingPlanPositionsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $TimeframeGradesTableTable,
    List<TimeframeGradesTableData>
  >
  _timeframeGradesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.timeframeGradesTable,
        aliasName: 'students_table__id__timeframe_grades_table__student_id',
      );

  $$TimeframeGradesTableTableProcessedTableManager
  get timeframeGradesTableRefs {
    final manager = $$TimeframeGradesTableTableTableManager(
      $_db,
      $_db.timeframeGradesTable,
    ).filter((f) => f.studentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _timeframeGradesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StudentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $StudentsTableTable> {
  $$StudentsTableTableFilterComposer({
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

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get callName => $composableBuilder(
    column: $table.callName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originNote => $composableBuilder(
    column: $table.originNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarJson => $composableBuilder(
    column: $table.avatarJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seatIndex => $composableBuilder(
    column: $table.seatIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get webuntisStudentId => $composableBuilder(
    column: $table.webuntisStudentId,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> attachmentsTableRefs(
    Expression<bool> Function($$AttachmentsTableTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachmentsTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableTableFilterComposer(
            $db: $db,
            $table: $db.attachmentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attendanceLogsTableRefs(
    Expression<bool> Function($$AttendanceLogsTableTableFilterComposer f) f,
  ) {
    final $$AttendanceLogsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceLogsTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceLogsTableTableFilterComposer(
            $db: $db,
            $table: $db.attendanceLogsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> examParticipantsTableRefs(
    Expression<bool> Function($$ExamParticipantsTableTableFilterComposer f) f,
  ) {
    final $$ExamParticipantsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.examParticipantsTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamParticipantsTableTableFilterComposer(
                $db: $db,
                $table: $db.examParticipantsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> examScoresTableRefs(
    Expression<bool> Function($$ExamScoresTableTableFilterComposer f) f,
  ) {
    final $$ExamScoresTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examScoresTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamScoresTableTableFilterComposer(
            $db: $db,
            $table: $db.examScoresTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> relationsAsStudentA(
    Expression<bool> Function($$StudentRelationsTableTableFilterComposer f) f,
  ) {
    final $$StudentRelationsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studentRelationsTable,
          getReferencedColumn: (t) => t.studentAId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudentRelationsTableTableFilterComposer(
                $db: $db,
                $table: $db.studentRelationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> relationsAsStudentB(
    Expression<bool> Function($$StudentRelationsTableTableFilterComposer f) f,
  ) {
    final $$StudentRelationsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studentRelationsTable,
          getReferencedColumn: (t) => t.studentBId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudentRelationsTableTableFilterComposer(
                $db: $db,
                $table: $db.studentRelationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> gradeEntriesTableRefs(
    Expression<bool> Function($$GradeEntriesTableTableFilterComposer f) f,
  ) {
    final $$GradeEntriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gradeEntriesTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradeEntriesTableTableFilterComposer(
            $db: $db,
            $table: $db.gradeEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> materialLogsTableRefs(
    Expression<bool> Function($$MaterialLogsTableTableFilterComposer f) f,
  ) {
    final $$MaterialLogsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.materialLogsTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaterialLogsTableTableFilterComposer(
            $db: $db,
            $table: $db.materialLogsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> homeworkLogsTableRefs(
    Expression<bool> Function($$HomeworkLogsTableTableFilterComposer f) f,
  ) {
    final $$HomeworkLogsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.homeworkLogsTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HomeworkLogsTableTableFilterComposer(
            $db: $db,
            $table: $db.homeworkLogsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> listItemsTableRefs(
    Expression<bool> Function($$ListItemsTableTableFilterComposer f) f,
  ) {
    final $$ListItemsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listItemsTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListItemsTableTableFilterComposer(
            $db: $db,
            $table: $db.listItemsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesTableRefs(
    Expression<bool> Function($$NotesTableTableFilterComposer f) f,
  ) {
    final $$NotesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notesTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableTableFilterComposer(
            $db: $db,
            $table: $db.notesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> seatingPlanPositionsTableRefs(
    Expression<bool> Function($$SeatingPlanPositionsTableTableFilterComposer f)
    f,
  ) {
    final $$SeatingPlanPositionsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.seatingPlanPositionsTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SeatingPlanPositionsTableTableFilterComposer(
                $db: $db,
                $table: $db.seatingPlanPositionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> timeframeGradesTableRefs(
    Expression<bool> Function($$TimeframeGradesTableTableFilterComposer f) f,
  ) {
    final $$TimeframeGradesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeframeGradesTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeframeGradesTableTableFilterComposer(
            $db: $db,
            $table: $db.timeframeGradesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StudentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentsTableTable> {
  $$StudentsTableTableOrderingComposer({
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

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get callName => $composableBuilder(
    column: $table.callName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originNote => $composableBuilder(
    column: $table.originNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarJson => $composableBuilder(
    column: $table.avatarJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seatIndex => $composableBuilder(
    column: $table.seatIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get webuntisStudentId => $composableBuilder(
    column: $table.webuntisStudentId,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentsTableTable> {
  $$StudentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get callName =>
      $composableBuilder(column: $table.callName, builder: (column) => column);

  GeneratedColumn<String> get originNote => $composableBuilder(
    column: $table.originNote,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get avatarJson => $composableBuilder(
    column: $table.avatarJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seatIndex =>
      $composableBuilder(column: $table.seatIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get webuntisStudentId => $composableBuilder(
    column: $table.webuntisStudentId,
    builder: (column) => column,
  );

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> attachmentsTableRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachmentsTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.attachmentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attendanceLogsTableRefs<T extends Object>(
    Expression<T> Function($$AttendanceLogsTableTableAnnotationComposer a) f,
  ) {
    final $$AttendanceLogsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attendanceLogsTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttendanceLogsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.attendanceLogsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> examParticipantsTableRefs<T extends Object>(
    Expression<T> Function($$ExamParticipantsTableTableAnnotationComposer a) f,
  ) {
    final $$ExamParticipantsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.examParticipantsTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamParticipantsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.examParticipantsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> examScoresTableRefs<T extends Object>(
    Expression<T> Function($$ExamScoresTableTableAnnotationComposer a) f,
  ) {
    final $$ExamScoresTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examScoresTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamScoresTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examScoresTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> relationsAsStudentA<T extends Object>(
    Expression<T> Function($$StudentRelationsTableTableAnnotationComposer a) f,
  ) {
    final $$StudentRelationsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studentRelationsTable,
          getReferencedColumn: (t) => t.studentAId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudentRelationsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.studentRelationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> relationsAsStudentB<T extends Object>(
    Expression<T> Function($$StudentRelationsTableTableAnnotationComposer a) f,
  ) {
    final $$StudentRelationsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studentRelationsTable,
          getReferencedColumn: (t) => t.studentBId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudentRelationsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.studentRelationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> gradeEntriesTableRefs<T extends Object>(
    Expression<T> Function($$GradeEntriesTableTableAnnotationComposer a) f,
  ) {
    final $$GradeEntriesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.gradeEntriesTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$GradeEntriesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.gradeEntriesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> materialLogsTableRefs<T extends Object>(
    Expression<T> Function($$MaterialLogsTableTableAnnotationComposer a) f,
  ) {
    final $$MaterialLogsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.materialLogsTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaterialLogsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.materialLogsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> homeworkLogsTableRefs<T extends Object>(
    Expression<T> Function($$HomeworkLogsTableTableAnnotationComposer a) f,
  ) {
    final $$HomeworkLogsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.homeworkLogsTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HomeworkLogsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.homeworkLogsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> listItemsTableRefs<T extends Object>(
    Expression<T> Function($$ListItemsTableTableAnnotationComposer a) f,
  ) {
    final $$ListItemsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listItemsTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListItemsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.listItemsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesTableRefs<T extends Object>(
    Expression<T> Function($$NotesTableTableAnnotationComposer a) f,
  ) {
    final $$NotesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notesTable,
      getReferencedColumn: (t) => t.studentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.notesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> seatingPlanPositionsTableRefs<T extends Object>(
    Expression<T> Function($$SeatingPlanPositionsTableTableAnnotationComposer a)
    f,
  ) {
    final $$SeatingPlanPositionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.seatingPlanPositionsTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SeatingPlanPositionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.seatingPlanPositionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> timeframeGradesTableRefs<T extends Object>(
    Expression<T> Function($$TimeframeGradesTableTableAnnotationComposer a) f,
  ) {
    final $$TimeframeGradesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.timeframeGradesTable,
          getReferencedColumn: (t) => t.studentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TimeframeGradesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.timeframeGradesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$StudentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentsTableTable,
          StudentsTableData,
          $$StudentsTableTableFilterComposer,
          $$StudentsTableTableOrderingComposer,
          $$StudentsTableTableAnnotationComposer,
          $$StudentsTableTableCreateCompanionBuilder,
          $$StudentsTableTableUpdateCompanionBuilder,
          (StudentsTableData, $$StudentsTableTableReferences),
          StudentsTableData,
          PrefetchHooks Function({
            bool groupId,
            bool attachmentsTableRefs,
            bool attendanceLogsTableRefs,
            bool examParticipantsTableRefs,
            bool examScoresTableRefs,
            bool relationsAsStudentA,
            bool relationsAsStudentB,
            bool gradeEntriesTableRefs,
            bool materialLogsTableRefs,
            bool homeworkLogsTableRefs,
            bool listItemsTableRefs,
            bool notesTableRefs,
            bool seatingPlanPositionsTableRefs,
            bool timeframeGradesTableRefs,
          })
        > {
  $$StudentsTableTableTableManager(_$AppDatabase db, $StudentsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String?> callName = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<String?> originNote = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> avatarJson = const Value.absent(),
                Value<int?> seatIndex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> webuntisStudentId = const Value.absent(),
              }) => StudentsTableCompanion(
                id: id,
                firstName: firstName,
                lastName: lastName,
                callName: callName,
                groupId: groupId,
                originNote: originNote,
                createdAt: createdAt,
                avatarJson: avatarJson,
                seatIndex: seatIndex,
                updatedAt: updatedAt,
                webuntisStudentId: webuntisStudentId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String firstName,
                required String lastName,
                Value<String?> callName = const Value.absent(),
                required int groupId,
                Value<String?> originNote = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> avatarJson = const Value.absent(),
                Value<int?> seatIndex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> webuntisStudentId = const Value.absent(),
              }) => StudentsTableCompanion.insert(
                id: id,
                firstName: firstName,
                lastName: lastName,
                callName: callName,
                groupId: groupId,
                originNote: originNote,
                createdAt: createdAt,
                avatarJson: avatarJson,
                seatIndex: seatIndex,
                updatedAt: updatedAt,
                webuntisStudentId: webuntisStudentId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentsTableTable, StudentsTableData>(table),
                  $$StudentsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                groupId = false,
                attachmentsTableRefs = false,
                attendanceLogsTableRefs = false,
                examParticipantsTableRefs = false,
                examScoresTableRefs = false,
                relationsAsStudentA = false,
                relationsAsStudentB = false,
                gradeEntriesTableRefs = false,
                materialLogsTableRefs = false,
                homeworkLogsTableRefs = false,
                listItemsTableRefs = false,
                notesTableRefs = false,
                seatingPlanPositionsTableRefs = false,
                timeframeGradesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attachmentsTableRefs) db.attachmentsTable,
                    if (attendanceLogsTableRefs) db.attendanceLogsTable,
                    if (examParticipantsTableRefs) db.examParticipantsTable,
                    if (examScoresTableRefs) db.examScoresTable,
                    if (relationsAsStudentA) db.studentRelationsTable,
                    if (relationsAsStudentB) db.studentRelationsTable,
                    if (gradeEntriesTableRefs) db.gradeEntriesTable,
                    if (materialLogsTableRefs) db.materialLogsTable,
                    if (homeworkLogsTableRefs) db.homeworkLogsTable,
                    if (listItemsTableRefs) db.listItemsTable,
                    if (notesTableRefs) db.notesTable,
                    if (seatingPlanPositionsTableRefs)
                      db.seatingPlanPositionsTable,
                    if (timeframeGradesTableRefs) db.timeframeGradesTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$StudentsTableTableReferences
                                ._groupIdTable(db),
                            referencedColumn: $$StudentsTableTableReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attachmentsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          Attachment,
                          $AttachmentsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._attachmentsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (attendanceLogsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          AttendanceLogsTableData,
                          $AttendanceLogsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._attendanceLogsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceLogsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (examParticipantsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          ExamParticipant,
                          $ExamParticipantsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._examParticipantsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).examParticipantsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (examScoresTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          ExamScore,
                          $ExamScoresTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._examScoresTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).examScoresTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (relationsAsStudentA)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          StudentRelation,
                          $StudentRelationsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._relationsAsStudentATable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).relationsAsStudentA,
                          currentColumn: 'id',
                          referencedColumn: 'student_a_id',
                          typedResults: items,
                        ),
                      if (relationsAsStudentB)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          StudentRelation,
                          $StudentRelationsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._relationsAsStudentBTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).relationsAsStudentB,
                          currentColumn: 'id',
                          referencedColumn: 'student_b_id',
                          typedResults: items,
                        ),
                      if (gradeEntriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          GradeEntriesTableData,
                          $GradeEntriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._gradeEntriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).gradeEntriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (materialLogsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          MaterialLogsTableData,
                          $MaterialLogsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._materialLogsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).materialLogsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (homeworkLogsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          HomeworkLogsTableData,
                          $HomeworkLogsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._homeworkLogsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).homeworkLogsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (listItemsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          ChecklistItem,
                          $ListItemsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._listItemsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).listItemsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (notesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          TeacherNote,
                          $NotesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._notesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).notesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (seatingPlanPositionsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          SeatingPlanPosition,
                          $SeatingPlanPositionsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._seatingPlanPositionsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).seatingPlanPositionsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                      if (timeframeGradesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          StudentsTableData,
                          $StudentsTableTable,
                          TimeframeGradesTableData,
                          $TimeframeGradesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudentsTableTableReferences
                              ._timeframeGradesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudentsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).timeframeGradesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'student_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StudentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentsTableTable,
      StudentsTableData,
      $$StudentsTableTableFilterComposer,
      $$StudentsTableTableOrderingComposer,
      $$StudentsTableTableAnnotationComposer,
      $$StudentsTableTableCreateCompanionBuilder,
      $$StudentsTableTableUpdateCompanionBuilder,
      (StudentsTableData, $$StudentsTableTableReferences),
      StudentsTableData,
      PrefetchHooks Function({
        bool groupId,
        bool attachmentsTableRefs,
        bool attendanceLogsTableRefs,
        bool examParticipantsTableRefs,
        bool examScoresTableRefs,
        bool relationsAsStudentA,
        bool relationsAsStudentB,
        bool gradeEntriesTableRefs,
        bool materialLogsTableRefs,
        bool homeworkLogsTableRefs,
        bool listItemsTableRefs,
        bool notesTableRefs,
        bool seatingPlanPositionsTableRefs,
        bool timeframeGradesTableRefs,
      })
    >;
typedef $$AttachmentsTableTableCreateCompanionBuilder =
    AttachmentsTableCompanion Function({
      Value<int> id,
      required String title,
      required String fileName,
      required int sizeBytes,
      required String fileSha256,
      required String fileKey,
      Value<String?> annotationsJson,
      Value<String?> note,
      Value<String> tagsJson,
      Value<int?> groupId,
      Value<int?> studentId,
      Value<DateTime?> lessonDate,
      Value<String?> sourcePath,
      Value<String?> sourceCommit,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$AttachmentsTableTableUpdateCompanionBuilder =
    AttachmentsTableCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> fileName,
      Value<int> sizeBytes,
      Value<String> fileSha256,
      Value<String> fileKey,
      Value<String?> annotationsJson,
      Value<String?> note,
      Value<String> tagsJson,
      Value<int?> groupId,
      Value<int?> studentId,
      Value<DateTime?> lessonDate,
      Value<String?> sourcePath,
      Value<String?> sourceCommit,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$AttachmentsTableTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTableTable, Attachment> {
  $$AttachmentsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) => db.groupsTable
      .createAlias('attachments_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager? get groupId {
    final $_column = $_itemColumn<int>('group_id');
    if ($_column == null) return null;
    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('attachments_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager? get studentId {
    final $_column = $_itemColumn<int>('student_id');
    if ($_column == null) return null;
    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTableTable> {
  $$AttachmentsTableTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileSha256 => $composableBuilder(
    column: $table.fileSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileKey => $composableBuilder(
    column: $table.fileKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lessonDate => $composableBuilder(
    column: $table.lessonDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceCommit => $composableBuilder(
    column: $table.sourceCommit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTableTable> {
  $$AttachmentsTableTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileSha256 => $composableBuilder(
    column: $table.fileSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileKey => $composableBuilder(
    column: $table.fileKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lessonDate => $composableBuilder(
    column: $table.lessonDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceCommit => $composableBuilder(
    column: $table.sourceCommit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTableTable> {
  $$AttachmentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get fileSha256 => $composableBuilder(
    column: $table.fileSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileKey =>
      $composableBuilder(column: $table.fileKey, builder: (column) => column);

  GeneratedColumn<String> get annotationsJson => $composableBuilder(
    column: $table.annotationsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get lessonDate => $composableBuilder(
    column: $table.lessonDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceCommit => $composableBuilder(
    column: $table.sourceCommit,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTableTable,
          Attachment,
          $$AttachmentsTableTableFilterComposer,
          $$AttachmentsTableTableOrderingComposer,
          $$AttachmentsTableTableAnnotationComposer,
          $$AttachmentsTableTableCreateCompanionBuilder,
          $$AttachmentsTableTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableTableReferences),
          Attachment,
          PrefetchHooks Function({bool groupId, bool studentId})
        > {
  $$AttachmentsTableTableTableManager(
    _$AppDatabase db,
    $AttachmentsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> fileSha256 = const Value.absent(),
                Value<String> fileKey = const Value.absent(),
                Value<String?> annotationsJson = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<int?> studentId = const Value.absent(),
                Value<DateTime?> lessonDate = const Value.absent(),
                Value<String?> sourcePath = const Value.absent(),
                Value<String?> sourceCommit = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AttachmentsTableCompanion(
                id: id,
                title: title,
                fileName: fileName,
                sizeBytes: sizeBytes,
                fileSha256: fileSha256,
                fileKey: fileKey,
                annotationsJson: annotationsJson,
                note: note,
                tagsJson: tagsJson,
                groupId: groupId,
                studentId: studentId,
                lessonDate: lessonDate,
                sourcePath: sourcePath,
                sourceCommit: sourceCommit,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String fileName,
                required int sizeBytes,
                required String fileSha256,
                required String fileKey,
                Value<String?> annotationsJson = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<int?> studentId = const Value.absent(),
                Value<DateTime?> lessonDate = const Value.absent(),
                Value<String?> sourcePath = const Value.absent(),
                Value<String?> sourceCommit = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AttachmentsTableCompanion.insert(
                id: id,
                title: title,
                fileName: fileName,
                sizeBytes: sizeBytes,
                fileSha256: fileSha256,
                fileKey: fileKey,
                annotationsJson: annotationsJson,
                note: note,
                tagsJson: tagsJson,
                groupId: groupId,
                studentId: studentId,
                lessonDate: lessonDate,
                sourcePath: sourcePath,
                sourceCommit: sourceCommit,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTableTable, Attachment>(table),
                  $$AttachmentsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false, studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$AttachmentsTableTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$AttachmentsTableTableReferences
                            ._groupIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$AttachmentsTableTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$AttachmentsTableTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AttachmentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTableTable,
      Attachment,
      $$AttachmentsTableTableFilterComposer,
      $$AttachmentsTableTableOrderingComposer,
      $$AttachmentsTableTableAnnotationComposer,
      $$AttachmentsTableTableCreateCompanionBuilder,
      $$AttachmentsTableTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableTableReferences),
      Attachment,
      PrefetchHooks Function({bool groupId, bool studentId})
    >;
typedef $$AttendanceLogsTableTableCreateCompanionBuilder =
    AttendanceLogsTableCompanion Function({
      Value<int> id,
      required int studentId,
      required DateTime date,
      Value<int> periodStart,
      Value<bool> isAbsent,
      Value<bool> isExcused,
      Value<bool> isLate,
      Value<bool> isActivity,
      Value<bool> isExam,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$AttendanceLogsTableTableUpdateCompanionBuilder =
    AttendanceLogsTableCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<DateTime> date,
      Value<int> periodStart,
      Value<bool> isAbsent,
      Value<bool> isExcused,
      Value<bool> isLate,
      Value<bool> isActivity,
      Value<bool> isExam,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$AttendanceLogsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AttendanceLogsTableTable,
          AttendanceLogsTableData
        > {
  $$AttendanceLogsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('attendance_logs_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttendanceLogsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceLogsTableTable> {
  $$AttendanceLogsTableTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAbsent => $composableBuilder(
    column: $table.isAbsent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExcused => $composableBuilder(
    column: $table.isExcused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLate => $composableBuilder(
    column: $table.isLate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActivity => $composableBuilder(
    column: $table.isActivity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExam => $composableBuilder(
    column: $table.isExam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceLogsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceLogsTableTable> {
  $$AttendanceLogsTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAbsent => $composableBuilder(
    column: $table.isAbsent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExcused => $composableBuilder(
    column: $table.isExcused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLate => $composableBuilder(
    column: $table.isLate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActivity => $composableBuilder(
    column: $table.isActivity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExam => $composableBuilder(
    column: $table.isExam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceLogsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceLogsTableTable> {
  $$AttendanceLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAbsent =>
      $composableBuilder(column: $table.isAbsent, builder: (column) => column);

  GeneratedColumn<bool> get isExcused =>
      $composableBuilder(column: $table.isExcused, builder: (column) => column);

  GeneratedColumn<bool> get isLate =>
      $composableBuilder(column: $table.isLate, builder: (column) => column);

  GeneratedColumn<bool> get isActivity => $composableBuilder(
    column: $table.isActivity,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isExam =>
      $composableBuilder(column: $table.isExam, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceLogsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendanceLogsTableTable,
          AttendanceLogsTableData,
          $$AttendanceLogsTableTableFilterComposer,
          $$AttendanceLogsTableTableOrderingComposer,
          $$AttendanceLogsTableTableAnnotationComposer,
          $$AttendanceLogsTableTableCreateCompanionBuilder,
          $$AttendanceLogsTableTableUpdateCompanionBuilder,
          (AttendanceLogsTableData, $$AttendanceLogsTableTableReferences),
          AttendanceLogsTableData,
          PrefetchHooks Function({bool studentId})
        > {
  $$AttendanceLogsTableTableTableManager(
    _$AppDatabase db,
    $AttendanceLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceLogsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AttendanceLogsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<bool> isAbsent = const Value.absent(),
                Value<bool> isExcused = const Value.absent(),
                Value<bool> isLate = const Value.absent(),
                Value<bool> isActivity = const Value.absent(),
                Value<bool> isExam = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AttendanceLogsTableCompanion(
                id: id,
                studentId: studentId,
                date: date,
                periodStart: periodStart,
                isAbsent: isAbsent,
                isExcused: isExcused,
                isLate: isLate,
                isActivity: isActivity,
                isExam: isExam,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required DateTime date,
                Value<int> periodStart = const Value.absent(),
                Value<bool> isAbsent = const Value.absent(),
                Value<bool> isExcused = const Value.absent(),
                Value<bool> isLate = const Value.absent(),
                Value<bool> isActivity = const Value.absent(),
                Value<bool> isExam = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AttendanceLogsTableCompanion.insert(
                id: id,
                studentId: studentId,
                date: date,
                periodStart: periodStart,
                isAbsent: isAbsent,
                isExcused: isExcused,
                isLate: isLate,
                isActivity: isActivity,
                isExam: isExam,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AttendanceLogsTableTable,
                    AttendanceLogsTableData
                  >(table),
                  $$AttendanceLogsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$AttendanceLogsTableTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$AttendanceLogsTableTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AttendanceLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendanceLogsTableTable,
      AttendanceLogsTableData,
      $$AttendanceLogsTableTableFilterComposer,
      $$AttendanceLogsTableTableOrderingComposer,
      $$AttendanceLogsTableTableAnnotationComposer,
      $$AttendanceLogsTableTableCreateCompanionBuilder,
      $$AttendanceLogsTableTableUpdateCompanionBuilder,
      (AttendanceLogsTableData, $$AttendanceLogsTableTableReferences),
      AttendanceLogsTableData,
      PrefetchHooks Function({bool studentId})
    >;
typedef $$ExamsTableTableCreateCompanionBuilder = ExamsTableCompanion Function({
  Value<int> id,
  Value<int?> parentExamId,
  Value<String?> variantName,
  required int groupId,
  required String title,
  required DateTime date,
  required String categoryId,
  required String categoryName,
  Value<String> source,
  required String gradeSchemeJson,
  Value<String> structureJson,
  Value<String?> gradeLabelMappingJson,
  Value<String?> manifestSha256,
  Value<int?> assessioFormat,
  Value<DateTime?> lastImportedAt,
  Value<String?> taskSheetSha256,
  Value<String?> rubricSha256,
  Value<String?> solutionSha256,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$ExamsTableTableUpdateCompanionBuilder = ExamsTableCompanion Function({
  Value<int> id,
  Value<int?> parentExamId,
  Value<String?> variantName,
  Value<int> groupId,
  Value<String> title,
  Value<DateTime> date,
  Value<String> categoryId,
  Value<String> categoryName,
  Value<String> source,
  Value<String> gradeSchemeJson,
  Value<String> structureJson,
  Value<String?> gradeLabelMappingJson,
  Value<String?> manifestSha256,
  Value<int?> assessioFormat,
  Value<DateTime?> lastImportedAt,
  Value<String?> taskSheetSha256,
  Value<String?> rubricSha256,
  Value<String?> solutionSha256,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$ExamsTableTableReferences
    extends BaseReferences<_$AppDatabase, $ExamsTableTable, Exam> {
  $$ExamsTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamsTableTable _parentExamIdTable(_$AppDatabase db) =>
      db.examsTable.createAlias('exams_table__parent_exam_id__exams_table__id');

  $$ExamsTableTableProcessedTableManager? get parentExamId {
    final $_column = $_itemColumn<int>('parent_exam_id');
    if ($_column == null) return null;
    final manager = $$ExamsTableTableTableManager(
      $_db,
      $_db.examsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentExamIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) =>
      db.groupsTable.createAlias('exams_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExamExpectationsTableTable, List<ExamExpectation>>
  _examExpectationsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.examExpectationsTable,
        aliasName: 'exams_table__id__exam_expectations_table__exam_id',
      );

  $$ExamExpectationsTableTableProcessedTableManager
  get examExpectationsTableRefs {
    final manager = $$ExamExpectationsTableTableTableManager(
      $_db,
      $_db.examExpectationsTable,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _examExpectationsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamParticipantsTableTable, List<ExamParticipant>>
  _examParticipantsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.examParticipantsTable,
        aliasName: 'exams_table__id__exam_participants_table__exam_id',
      );

  $$ExamParticipantsTableTableProcessedTableManager
  get examParticipantsTableRefs {
    final manager = $$ExamParticipantsTableTableTableManager(
      $_db,
      $_db.examParticipantsTable,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _examParticipantsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamParticipantsTableTable, List<ExamParticipant>>
  _assignedParticipantsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examParticipantsTable,
    aliasName: 'exams_table__id__exam_participants_table__assigned_variant_id',
  );

  $$ExamParticipantsTableTableProcessedTableManager get assignedParticipants {
    final manager = $$ExamParticipantsTableTableTableManager(
      $_db,
      $_db.examParticipantsTable,
    ).filter((f) => f.assignedVariantId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _assignedParticipantsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamScoresTableTable, List<ExamScore>>
  _examScoresTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examScoresTable,
    aliasName: 'exams_table__id__exam_scores_table__exam_id',
  );

  $$ExamScoresTableTableProcessedTableManager get examScoresTableRefs {
    final manager = $$ExamScoresTableTableTableManager(
      $_db,
      $_db.examScoresTable,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _examScoresTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $GradeEntriesTableTable,
    List<GradeEntriesTableData>
  >
  _gradeEntriesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.gradeEntriesTable,
        aliasName: 'exams_table__id__grade_entries_table__exam_id',
      );

  $$GradeEntriesTableTableProcessedTableManager get gradeEntriesTableRefs {
    final manager = $$GradeEntriesTableTableTableManager(
      $_db,
      $_db.gradeEntriesTable,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _gradeEntriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExamsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExamsTableTable> {
  $$ExamsTableTableFilterComposer({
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

  ColumnFilters<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeSchemeJson => $composableBuilder(
    column: $table.gradeSchemeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get structureJson => $composableBuilder(
    column: $table.structureJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeLabelMappingJson => $composableBuilder(
    column: $table.gradeLabelMappingJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manifestSha256 => $composableBuilder(
    column: $table.manifestSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get assessioFormat => $composableBuilder(
    column: $table.assessioFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastImportedAt => $composableBuilder(
    column: $table.lastImportedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskSheetSha256 => $composableBuilder(
    column: $table.taskSheetSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rubricSha256 => $composableBuilder(
    column: $table.rubricSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get solutionSha256 => $composableBuilder(
    column: $table.solutionSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableTableFilterComposer get parentExamId {
    final $$ExamsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentExamId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableFilterComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> examExpectationsTableRefs(
    Expression<bool> Function($$ExamExpectationsTableTableFilterComposer f) f,
  ) {
    final $$ExamExpectationsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.examExpectationsTable,
          getReferencedColumn: (t) => t.examId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamExpectationsTableTableFilterComposer(
                $db: $db,
                $table: $db.examExpectationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> examParticipantsTableRefs(
    Expression<bool> Function($$ExamParticipantsTableTableFilterComposer f) f,
  ) {
    final $$ExamParticipantsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.examParticipantsTable,
          getReferencedColumn: (t) => t.examId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamParticipantsTableTableFilterComposer(
                $db: $db,
                $table: $db.examParticipantsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> assignedParticipants(
    Expression<bool> Function($$ExamParticipantsTableTableFilterComposer f) f,
  ) {
    final $$ExamParticipantsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.examParticipantsTable,
          getReferencedColumn: (t) => t.assignedVariantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamParticipantsTableTableFilterComposer(
                $db: $db,
                $table: $db.examParticipantsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> examScoresTableRefs(
    Expression<bool> Function($$ExamScoresTableTableFilterComposer f) f,
  ) {
    final $$ExamScoresTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examScoresTable,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamScoresTableTableFilterComposer(
            $db: $db,
            $table: $db.examScoresTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gradeEntriesTableRefs(
    Expression<bool> Function($$GradeEntriesTableTableFilterComposer f) f,
  ) {
    final $$GradeEntriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gradeEntriesTable,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradeEntriesTableTableFilterComposer(
            $db: $db,
            $table: $db.gradeEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamsTableTable> {
  $$ExamsTableTableOrderingComposer({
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

  ColumnOrderings<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeSchemeJson => $composableBuilder(
    column: $table.gradeSchemeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get structureJson => $composableBuilder(
    column: $table.structureJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeLabelMappingJson => $composableBuilder(
    column: $table.gradeLabelMappingJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manifestSha256 => $composableBuilder(
    column: $table.manifestSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get assessioFormat => $composableBuilder(
    column: $table.assessioFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastImportedAt => $composableBuilder(
    column: $table.lastImportedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskSheetSha256 => $composableBuilder(
    column: $table.taskSheetSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rubricSha256 => $composableBuilder(
    column: $table.rubricSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get solutionSha256 => $composableBuilder(
    column: $table.solutionSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableTableOrderingComposer get parentExamId {
    final $$ExamsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentExamId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableOrderingComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamsTableTable> {
  $$ExamsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get gradeSchemeJson => $composableBuilder(
    column: $table.gradeSchemeJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get structureJson => $composableBuilder(
    column: $table.structureJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gradeLabelMappingJson => $composableBuilder(
    column: $table.gradeLabelMappingJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manifestSha256 => $composableBuilder(
    column: $table.manifestSha256,
    builder: (column) => column,
  );

  GeneratedColumn<int> get assessioFormat => $composableBuilder(
    column: $table.assessioFormat,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastImportedAt => $composableBuilder(
    column: $table.lastImportedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskSheetSha256 => $composableBuilder(
    column: $table.taskSheetSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rubricSha256 => $composableBuilder(
    column: $table.rubricSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get solutionSha256 => $composableBuilder(
    column: $table.solutionSha256,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ExamsTableTableAnnotationComposer get parentExamId {
    final $$ExamsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentExamId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> examExpectationsTableRefs<T extends Object>(
    Expression<T> Function($$ExamExpectationsTableTableAnnotationComposer a) f,
  ) {
    final $$ExamExpectationsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.examExpectationsTable,
          getReferencedColumn: (t) => t.examId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamExpectationsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.examExpectationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> examParticipantsTableRefs<T extends Object>(
    Expression<T> Function($$ExamParticipantsTableTableAnnotationComposer a) f,
  ) {
    final $$ExamParticipantsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.examParticipantsTable,
          getReferencedColumn: (t) => t.examId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamParticipantsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.examParticipantsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> assignedParticipants<T extends Object>(
    Expression<T> Function($$ExamParticipantsTableTableAnnotationComposer a) f,
  ) {
    final $$ExamParticipantsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.examParticipantsTable,
          getReferencedColumn: (t) => t.assignedVariantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamParticipantsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.examParticipantsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> examScoresTableRefs<T extends Object>(
    Expression<T> Function($$ExamScoresTableTableAnnotationComposer a) f,
  ) {
    final $$ExamScoresTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examScoresTable,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamScoresTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examScoresTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gradeEntriesTableRefs<T extends Object>(
    Expression<T> Function($$GradeEntriesTableTableAnnotationComposer a) f,
  ) {
    final $$GradeEntriesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.gradeEntriesTable,
          getReferencedColumn: (t) => t.examId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$GradeEntriesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.gradeEntriesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExamsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamsTableTable,
          Exam,
          $$ExamsTableTableFilterComposer,
          $$ExamsTableTableOrderingComposer,
          $$ExamsTableTableAnnotationComposer,
          $$ExamsTableTableCreateCompanionBuilder,
          $$ExamsTableTableUpdateCompanionBuilder,
          (Exam, $$ExamsTableTableReferences),
          Exam,
          PrefetchHooks Function({
            bool parentExamId,
            bool groupId,
            bool examExpectationsTableRefs,
            bool examParticipantsTableRefs,
            bool assignedParticipants,
            bool examScoresTableRefs,
            bool gradeEntriesTableRefs,
          })
        > {
  $$ExamsTableTableTableManager(_$AppDatabase db, $ExamsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> parentExamId = const Value.absent(),
                Value<String?> variantName = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> gradeSchemeJson = const Value.absent(),
                Value<String> structureJson = const Value.absent(),
                Value<String?> gradeLabelMappingJson = const Value.absent(),
                Value<String?> manifestSha256 = const Value.absent(),
                Value<int?> assessioFormat = const Value.absent(),
                Value<DateTime?> lastImportedAt = const Value.absent(),
                Value<String?> taskSheetSha256 = const Value.absent(),
                Value<String?> rubricSha256 = const Value.absent(),
                Value<String?> solutionSha256 = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ExamsTableCompanion(
                id: id,
                parentExamId: parentExamId,
                variantName: variantName,
                groupId: groupId,
                title: title,
                date: date,
                categoryId: categoryId,
                categoryName: categoryName,
                source: source,
                gradeSchemeJson: gradeSchemeJson,
                structureJson: structureJson,
                gradeLabelMappingJson: gradeLabelMappingJson,
                manifestSha256: manifestSha256,
                assessioFormat: assessioFormat,
                lastImportedAt: lastImportedAt,
                taskSheetSha256: taskSheetSha256,
                rubricSha256: rubricSha256,
                solutionSha256: solutionSha256,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> parentExamId = const Value.absent(),
                Value<String?> variantName = const Value.absent(),
                required int groupId,
                required String title,
                required DateTime date,
                required String categoryId,
                required String categoryName,
                Value<String> source = const Value.absent(),
                required String gradeSchemeJson,
                Value<String> structureJson = const Value.absent(),
                Value<String?> gradeLabelMappingJson = const Value.absent(),
                Value<String?> manifestSha256 = const Value.absent(),
                Value<int?> assessioFormat = const Value.absent(),
                Value<DateTime?> lastImportedAt = const Value.absent(),
                Value<String?> taskSheetSha256 = const Value.absent(),
                Value<String?> rubricSha256 = const Value.absent(),
                Value<String?> solutionSha256 = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ExamsTableCompanion.insert(
                id: id,
                parentExamId: parentExamId,
                variantName: variantName,
                groupId: groupId,
                title: title,
                date: date,
                categoryId: categoryId,
                categoryName: categoryName,
                source: source,
                gradeSchemeJson: gradeSchemeJson,
                structureJson: structureJson,
                gradeLabelMappingJson: gradeLabelMappingJson,
                manifestSha256: manifestSha256,
                assessioFormat: assessioFormat,
                lastImportedAt: lastImportedAt,
                taskSheetSha256: taskSheetSha256,
                rubricSha256: rubricSha256,
                solutionSha256: solutionSha256,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamsTableTable, Exam>(table),
                  $$ExamsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                parentExamId = false,
                groupId = false,
                examExpectationsTableRefs = false,
                examParticipantsTableRefs = false,
                assignedParticipants = false,
                examScoresTableRefs = false,
                gradeEntriesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (examExpectationsTableRefs) db.examExpectationsTable,
                    if (examParticipantsTableRefs) db.examParticipantsTable,
                    if (assignedParticipants) db.examParticipantsTable,
                    if (examScoresTableRefs) db.examScoresTable,
                    if (gradeEntriesTableRefs) db.gradeEntriesTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (parentExamId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentExamId,
                            referencedTable: $$ExamsTableTableReferences
                                ._parentExamIdTable(db),
                            referencedColumn: $$ExamsTableTableReferences
                                ._parentExamIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$ExamsTableTableReferences
                                ._groupIdTable(db),
                            referencedColumn: $$ExamsTableTableReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (examExpectationsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTableTable,
                          ExamExpectation,
                          $ExamExpectationsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableTableReferences
                              ._examExpectationsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).examExpectationsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                      if (examParticipantsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTableTable,
                          ExamParticipant,
                          $ExamParticipantsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableTableReferences
                              ._examParticipantsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).examParticipantsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                      if (assignedParticipants)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTableTable,
                          ExamParticipant,
                          $ExamParticipantsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableTableReferences
                              ._assignedParticipantsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).assignedParticipants,
                          currentColumn: 'id',
                          referencedColumn: 'assigned_variant_id',
                          typedResults: items,
                        ),
                      if (examScoresTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTableTable,
                          ExamScore,
                          $ExamScoresTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableTableReferences
                              ._examScoresTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).examScoresTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                      if (gradeEntriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Exam,
                          $ExamsTableTable,
                          GradeEntriesTableData,
                          $GradeEntriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableTableReferences
                              ._gradeEntriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).gradeEntriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExamsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamsTableTable,
      Exam,
      $$ExamsTableTableFilterComposer,
      $$ExamsTableTableOrderingComposer,
      $$ExamsTableTableAnnotationComposer,
      $$ExamsTableTableCreateCompanionBuilder,
      $$ExamsTableTableUpdateCompanionBuilder,
      (Exam, $$ExamsTableTableReferences),
      Exam,
      PrefetchHooks Function({
        bool parentExamId,
        bool groupId,
        bool examExpectationsTableRefs,
        bool examParticipantsTableRefs,
        bool assignedParticipants,
        bool examScoresTableRefs,
        bool gradeEntriesTableRefs,
      })
    >;
typedef $$ExamExpectationsTableTableCreateCompanionBuilder =
    ExamExpectationsTableCompanion Function({
      Value<int> id,
      required int examId,
      required String matchKey,
      Value<String> kind,
      Value<String> task,
      Value<String?> part,
      Value<String?> groupKey,
      Value<String?> scoreKey,
      Value<String> description,
      Value<String?> label,
      Value<double> maxPoints,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$ExamExpectationsTableTableUpdateCompanionBuilder =
    ExamExpectationsTableCompanion Function({
      Value<int> id,
      Value<int> examId,
      Value<String> matchKey,
      Value<String> kind,
      Value<String> task,
      Value<String?> part,
      Value<String?> groupKey,
      Value<String?> scoreKey,
      Value<String> description,
      Value<String?> label,
      Value<double> maxPoints,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$ExamExpectationsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExamExpectationsTableTable,
          ExamExpectation
        > {
  $$ExamExpectationsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExamsTableTable _examIdTable(_$AppDatabase db) => db.examsTable
      .createAlias('exam_expectations_table__exam_id__exams_table__id');

  $$ExamsTableTableProcessedTableManager get examId {
    final $_column = $_itemColumn<int>('exam_id')!;

    final manager = $$ExamsTableTableTableManager(
      $_db,
      $_db.examsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExamScoresTableTable, List<ExamScore>>
  _examScoresTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examScoresTable,
    aliasName: 'exam_expectations_table__id__exam_scores_table__expectation_id',
  );

  $$ExamScoresTableTableProcessedTableManager get examScoresTableRefs {
    final manager = $$ExamScoresTableTableTableManager(
      $_db,
      $_db.examScoresTable,
    ).filter((f) => f.expectationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _examScoresTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExamExpectationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExamExpectationsTableTable> {
  $$ExamExpectationsTableTableFilterComposer({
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

  ColumnFilters<String> get matchKey => $composableBuilder(
    column: $table.matchKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get task => $composableBuilder(
    column: $table.task,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get part => $composableBuilder(
    column: $table.part,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupKey => $composableBuilder(
    column: $table.groupKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scoreKey => $composableBuilder(
    column: $table.scoreKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxPoints => $composableBuilder(
    column: $table.maxPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableTableFilterComposer get examId {
    final $$ExamsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableFilterComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> examScoresTableRefs(
    Expression<bool> Function($$ExamScoresTableTableFilterComposer f) f,
  ) {
    final $$ExamScoresTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examScoresTable,
      getReferencedColumn: (t) => t.expectationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamScoresTableTableFilterComposer(
            $db: $db,
            $table: $db.examScoresTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamExpectationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamExpectationsTableTable> {
  $$ExamExpectationsTableTableOrderingComposer({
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

  ColumnOrderings<String> get matchKey => $composableBuilder(
    column: $table.matchKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get task => $composableBuilder(
    column: $table.task,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get part => $composableBuilder(
    column: $table.part,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupKey => $composableBuilder(
    column: $table.groupKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scoreKey => $composableBuilder(
    column: $table.scoreKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxPoints => $composableBuilder(
    column: $table.maxPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableTableOrderingComposer get examId {
    final $$ExamsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableOrderingComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamExpectationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamExpectationsTableTable> {
  $$ExamExpectationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get matchKey =>
      $composableBuilder(column: $table.matchKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get task =>
      $composableBuilder(column: $table.task, builder: (column) => column);

  GeneratedColumn<String> get part =>
      $composableBuilder(column: $table.part, builder: (column) => column);

  GeneratedColumn<String> get groupKey =>
      $composableBuilder(column: $table.groupKey, builder: (column) => column);

  GeneratedColumn<String> get scoreKey =>
      $composableBuilder(column: $table.scoreKey, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<double> get maxPoints =>
      $composableBuilder(column: $table.maxPoints, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ExamsTableTableAnnotationComposer get examId {
    final $$ExamsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> examScoresTableRefs<T extends Object>(
    Expression<T> Function($$ExamScoresTableTableAnnotationComposer a) f,
  ) {
    final $$ExamScoresTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examScoresTable,
      getReferencedColumn: (t) => t.expectationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamScoresTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examScoresTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamExpectationsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamExpectationsTableTable,
          ExamExpectation,
          $$ExamExpectationsTableTableFilterComposer,
          $$ExamExpectationsTableTableOrderingComposer,
          $$ExamExpectationsTableTableAnnotationComposer,
          $$ExamExpectationsTableTableCreateCompanionBuilder,
          $$ExamExpectationsTableTableUpdateCompanionBuilder,
          (ExamExpectation, $$ExamExpectationsTableTableReferences),
          ExamExpectation,
          PrefetchHooks Function({bool examId, bool examScoresTableRefs})
        > {
  $$ExamExpectationsTableTableTableManager(
    _$AppDatabase db,
    $ExamExpectationsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamExpectationsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExamExpectationsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExamExpectationsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> examId = const Value.absent(),
                Value<String> matchKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> task = const Value.absent(),
                Value<String?> part = const Value.absent(),
                Value<String?> groupKey = const Value.absent(),
                Value<String?> scoreKey = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<double> maxPoints = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ExamExpectationsTableCompanion(
                id: id,
                examId: examId,
                matchKey: matchKey,
                kind: kind,
                task: task,
                part: part,
                groupKey: groupKey,
                scoreKey: scoreKey,
                description: description,
                label: label,
                maxPoints: maxPoints,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int examId,
                required String matchKey,
                Value<String> kind = const Value.absent(),
                Value<String> task = const Value.absent(),
                Value<String?> part = const Value.absent(),
                Value<String?> groupKey = const Value.absent(),
                Value<String?> scoreKey = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<double> maxPoints = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ExamExpectationsTableCompanion.insert(
                id: id,
                examId: examId,
                matchKey: matchKey,
                kind: kind,
                task: task,
                part: part,
                groupKey: groupKey,
                scoreKey: scoreKey,
                description: description,
                label: label,
                maxPoints: maxPoints,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamExpectationsTableTable, ExamExpectation>(
                    table,
                  ),
                  $$ExamExpectationsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({examId = false, examScoresTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (examScoresTableRefs) db.examScoresTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (examId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.examId,
                            referencedTable:
                                $$ExamExpectationsTableTableReferences
                                    ._examIdTable(db),
                            referencedColumn:
                                $$ExamExpectationsTableTableReferences
                                    ._examIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (examScoresTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamExpectation,
                          $ExamExpectationsTableTable,
                          ExamScore,
                          $ExamScoresTableTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ExamExpectationsTableTableReferences
                                  ._examScoresTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamExpectationsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).examScoresTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'expectation_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExamExpectationsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamExpectationsTableTable,
      ExamExpectation,
      $$ExamExpectationsTableTableFilterComposer,
      $$ExamExpectationsTableTableOrderingComposer,
      $$ExamExpectationsTableTableAnnotationComposer,
      $$ExamExpectationsTableTableCreateCompanionBuilder,
      $$ExamExpectationsTableTableUpdateCompanionBuilder,
      (ExamExpectation, $$ExamExpectationsTableTableReferences),
      ExamExpectation,
      PrefetchHooks Function({bool examId, bool examScoresTableRefs})
    >;
typedef $$ExamParticipantsTableTableCreateCompanionBuilder =
    ExamParticipantsTableCompanion Function({
      Value<int> id,
      required int examId,
      required int studentId,
      Value<String> status,
      Value<int?> assignedVariantId,
      Value<bool> makeupPending,
      Value<String?> gradeOverride,
      Value<String?> overrideReason,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$ExamParticipantsTableTableUpdateCompanionBuilder =
    ExamParticipantsTableCompanion Function({
      Value<int> id,
      Value<int> examId,
      Value<int> studentId,
      Value<String> status,
      Value<int?> assignedVariantId,
      Value<bool> makeupPending,
      Value<String?> gradeOverride,
      Value<String?> overrideReason,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$ExamParticipantsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExamParticipantsTableTable,
          ExamParticipant
        > {
  $$ExamParticipantsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExamsTableTable _examIdTable(_$AppDatabase db) => db.examsTable
      .createAlias('exam_participants_table__exam_id__exams_table__id');

  $$ExamsTableTableProcessedTableManager get examId {
    final $_column = $_itemColumn<int>('exam_id')!;

    final manager = $$ExamsTableTableTableManager(
      $_db,
      $_db.examsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('exam_participants_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExamsTableTable _assignedVariantIdTable(_$AppDatabase db) =>
      db.examsTable.createAlias(
        'exam_participants_table__assigned_variant_id__exams_table__id',
      );

  $$ExamsTableTableProcessedTableManager? get assignedVariantId {
    final $_column = $_itemColumn<int>('assigned_variant_id');
    if ($_column == null) return null;
    final manager = $$ExamsTableTableTableManager(
      $_db,
      $_db.examsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assignedVariantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExamParticipantsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExamParticipantsTableTable> {
  $$ExamParticipantsTableTableFilterComposer({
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

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get makeupPending => $composableBuilder(
    column: $table.makeupPending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeOverride => $composableBuilder(
    column: $table.gradeOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overrideReason => $composableBuilder(
    column: $table.overrideReason,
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableTableFilterComposer get examId {
    final $$ExamsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableFilterComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableTableFilterComposer get assignedVariantId {
    final $$ExamsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignedVariantId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableFilterComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamParticipantsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamParticipantsTableTable> {
  $$ExamParticipantsTableTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get makeupPending => $composableBuilder(
    column: $table.makeupPending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeOverride => $composableBuilder(
    column: $table.gradeOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overrideReason => $composableBuilder(
    column: $table.overrideReason,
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableTableOrderingComposer get examId {
    final $$ExamsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableOrderingComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableTableOrderingComposer get assignedVariantId {
    final $$ExamsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignedVariantId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableOrderingComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamParticipantsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamParticipantsTableTable> {
  $$ExamParticipantsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get makeupPending => $composableBuilder(
    column: $table.makeupPending,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gradeOverride => $composableBuilder(
    column: $table.gradeOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overrideReason => $composableBuilder(
    column: $table.overrideReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ExamsTableTableAnnotationComposer get examId {
    final $$ExamsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableTableAnnotationComposer get assignedVariantId {
    final $$ExamsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignedVariantId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamParticipantsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamParticipantsTableTable,
          ExamParticipant,
          $$ExamParticipantsTableTableFilterComposer,
          $$ExamParticipantsTableTableOrderingComposer,
          $$ExamParticipantsTableTableAnnotationComposer,
          $$ExamParticipantsTableTableCreateCompanionBuilder,
          $$ExamParticipantsTableTableUpdateCompanionBuilder,
          (ExamParticipant, $$ExamParticipantsTableTableReferences),
          ExamParticipant,
          PrefetchHooks Function({
            bool examId,
            bool studentId,
            bool assignedVariantId,
          })
        > {
  $$ExamParticipantsTableTableTableManager(
    _$AppDatabase db,
    $ExamParticipantsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamParticipantsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExamParticipantsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExamParticipantsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> examId = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> assignedVariantId = const Value.absent(),
                Value<bool> makeupPending = const Value.absent(),
                Value<String?> gradeOverride = const Value.absent(),
                Value<String?> overrideReason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ExamParticipantsTableCompanion(
                id: id,
                examId: examId,
                studentId: studentId,
                status: status,
                assignedVariantId: assignedVariantId,
                makeupPending: makeupPending,
                gradeOverride: gradeOverride,
                overrideReason: overrideReason,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int examId,
                required int studentId,
                Value<String> status = const Value.absent(),
                Value<int?> assignedVariantId = const Value.absent(),
                Value<bool> makeupPending = const Value.absent(),
                Value<String?> gradeOverride = const Value.absent(),
                Value<String?> overrideReason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ExamParticipantsTableCompanion.insert(
                id: id,
                examId: examId,
                studentId: studentId,
                status: status,
                assignedVariantId: assignedVariantId,
                makeupPending: makeupPending,
                gradeOverride: gradeOverride,
                overrideReason: overrideReason,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamParticipantsTableTable, ExamParticipant>(
                    table,
                  ),
                  $$ExamParticipantsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({examId = false, studentId = false, assignedVariantId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (examId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.examId,
                            referencedTable:
                                $$ExamParticipantsTableTableReferences
                                    ._examIdTable(db),
                            referencedColumn:
                                $$ExamParticipantsTableTableReferences
                                    ._examIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (studentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.studentId,
                            referencedTable:
                                $$ExamParticipantsTableTableReferences
                                    ._studentIdTable(db),
                            referencedColumn:
                                $$ExamParticipantsTableTableReferences
                                    ._studentIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (assignedVariantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.assignedVariantId,
                            referencedTable:
                                $$ExamParticipantsTableTableReferences
                                    ._assignedVariantIdTable(db),
                            referencedColumn:
                                $$ExamParticipantsTableTableReferences
                                    ._assignedVariantIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ExamParticipantsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamParticipantsTableTable,
      ExamParticipant,
      $$ExamParticipantsTableTableFilterComposer,
      $$ExamParticipantsTableTableOrderingComposer,
      $$ExamParticipantsTableTableAnnotationComposer,
      $$ExamParticipantsTableTableCreateCompanionBuilder,
      $$ExamParticipantsTableTableUpdateCompanionBuilder,
      (ExamParticipant, $$ExamParticipantsTableTableReferences),
      ExamParticipant,
      PrefetchHooks Function({
        bool examId,
        bool studentId,
        bool assignedVariantId,
      })
    >;
typedef $$ExamScoresTableTableCreateCompanionBuilder =
    ExamScoresTableCompanion Function({
      Value<int> id,
      required int examId,
      required int expectationId,
      required int studentId,
      required double points,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$ExamScoresTableTableUpdateCompanionBuilder =
    ExamScoresTableCompanion Function({
      Value<int> id,
      Value<int> examId,
      Value<int> expectationId,
      Value<int> studentId,
      Value<double> points,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$ExamScoresTableTableReferences
    extends BaseReferences<_$AppDatabase, $ExamScoresTableTable, ExamScore> {
  $$ExamScoresTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExamsTableTable _examIdTable(_$AppDatabase db) =>
      db.examsTable.createAlias('exam_scores_table__exam_id__exams_table__id');

  $$ExamsTableTableProcessedTableManager get examId {
    final $_column = $_itemColumn<int>('exam_id')!;

    final manager = $$ExamsTableTableTableManager(
      $_db,
      $_db.examsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExamExpectationsTableTable _expectationIdTable(_$AppDatabase db) =>
      db.examExpectationsTable.createAlias(
        'exam_scores_table__expectation_id__exam_expectations_table__id',
      );

  $$ExamExpectationsTableTableProcessedTableManager get expectationId {
    final $_column = $_itemColumn<int>('expectation_id')!;

    final manager = $$ExamExpectationsTableTableTableManager(
      $_db,
      $_db.examExpectationsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_expectationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('exam_scores_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExamScoresTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExamScoresTableTable> {
  $$ExamScoresTableTableFilterComposer({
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

  ColumnFilters<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableTableFilterComposer get examId {
    final $$ExamsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableFilterComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamExpectationsTableTableFilterComposer get expectationId {
    final $$ExamExpectationsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.expectationId,
          referencedTable: $db.examExpectationsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamExpectationsTableTableFilterComposer(
                $db: $db,
                $table: $db.examExpectationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamScoresTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamScoresTableTable> {
  $$ExamScoresTableTableOrderingComposer({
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

  ColumnOrderings<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableTableOrderingComposer get examId {
    final $$ExamsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableOrderingComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamExpectationsTableTableOrderingComposer get expectationId {
    final $$ExamExpectationsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.expectationId,
          referencedTable: $db.examExpectationsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamExpectationsTableTableOrderingComposer(
                $db: $db,
                $table: $db.examExpectationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamScoresTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamScoresTableTable> {
  $$ExamScoresTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ExamsTableTableAnnotationComposer get examId {
    final $$ExamsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamExpectationsTableTableAnnotationComposer get expectationId {
    final $$ExamExpectationsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.expectationId,
          referencedTable: $db.examExpectationsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExamExpectationsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.examExpectationsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamScoresTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamScoresTableTable,
          ExamScore,
          $$ExamScoresTableTableFilterComposer,
          $$ExamScoresTableTableOrderingComposer,
          $$ExamScoresTableTableAnnotationComposer,
          $$ExamScoresTableTableCreateCompanionBuilder,
          $$ExamScoresTableTableUpdateCompanionBuilder,
          (ExamScore, $$ExamScoresTableTableReferences),
          ExamScore,
          PrefetchHooks Function({
            bool examId,
            bool expectationId,
            bool studentId,
          })
        > {
  $$ExamScoresTableTableTableManager(
    _$AppDatabase db,
    $ExamScoresTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamScoresTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamScoresTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamScoresTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> examId = const Value.absent(),
                Value<int> expectationId = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<double> points = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ExamScoresTableCompanion(
                id: id,
                examId: examId,
                expectationId: expectationId,
                studentId: studentId,
                points: points,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int examId,
                required int expectationId,
                required int studentId,
                required double points,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ExamScoresTableCompanion.insert(
                id: id,
                examId: examId,
                expectationId: expectationId,
                studentId: studentId,
                points: points,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamScoresTableTable, ExamScore>(table),
                  $$ExamScoresTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({examId = false, expectationId = false, studentId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (examId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.examId,
                            referencedTable: $$ExamScoresTableTableReferences
                                ._examIdTable(db),
                            referencedColumn: $$ExamScoresTableTableReferences
                                ._examIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (expectationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.expectationId,
                            referencedTable: $$ExamScoresTableTableReferences
                                ._expectationIdTable(db),
                            referencedColumn: $$ExamScoresTableTableReferences
                                ._expectationIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (studentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.studentId,
                            referencedTable: $$ExamScoresTableTableReferences
                                ._studentIdTable(db),
                            referencedColumn: $$ExamScoresTableTableReferences
                                ._studentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ExamScoresTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamScoresTableTable,
      ExamScore,
      $$ExamScoresTableTableFilterComposer,
      $$ExamScoresTableTableOrderingComposer,
      $$ExamScoresTableTableAnnotationComposer,
      $$ExamScoresTableTableCreateCompanionBuilder,
      $$ExamScoresTableTableUpdateCompanionBuilder,
      (ExamScore, $$ExamScoresTableTableReferences),
      ExamScore,
      PrefetchHooks Function({bool examId, bool expectationId, bool studentId})
    >;
typedef $$StudentRelationsTableTableCreateCompanionBuilder =
    StudentRelationsTableCompanion Function({
      Value<int> id,
      required int studentAId,
      required int studentBId,
      Value<bool> isPositive,
      Value<String?> comment,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$StudentRelationsTableTableUpdateCompanionBuilder =
    StudentRelationsTableCompanion Function({
      Value<int> id,
      Value<int> studentAId,
      Value<int> studentBId,
      Value<bool> isPositive,
      Value<String?> comment,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$StudentRelationsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StudentRelationsTableTable,
          StudentRelation
        > {
  $$StudentRelationsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTableTable _studentAIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('student_relations_table__student_a_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentAId {
    final $_column = $_itemColumn<int>('student_a_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentAIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StudentsTableTable _studentBIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('student_relations_table__student_b_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentBId {
    final $_column = $_itemColumn<int>('student_b_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentBIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudentRelationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $StudentRelationsTableTable> {
  $$StudentRelationsTableTableFilterComposer({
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

  ColumnFilters<bool> get isPositive => $composableBuilder(
    column: $table.isPositive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableTableFilterComposer get studentAId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentAId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableFilterComposer get studentBId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentBId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentRelationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentRelationsTableTable> {
  $$StudentRelationsTableTableOrderingComposer({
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

  ColumnOrderings<bool> get isPositive => $composableBuilder(
    column: $table.isPositive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableTableOrderingComposer get studentAId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentAId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableOrderingComposer get studentBId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentBId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentRelationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentRelationsTableTable> {
  $$StudentRelationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isPositive => $composableBuilder(
    column: $table.isPositive,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$StudentsTableTableAnnotationComposer get studentAId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentAId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableAnnotationComposer get studentBId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentBId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentRelationsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentRelationsTableTable,
          StudentRelation,
          $$StudentRelationsTableTableFilterComposer,
          $$StudentRelationsTableTableOrderingComposer,
          $$StudentRelationsTableTableAnnotationComposer,
          $$StudentRelationsTableTableCreateCompanionBuilder,
          $$StudentRelationsTableTableUpdateCompanionBuilder,
          (StudentRelation, $$StudentRelationsTableTableReferences),
          StudentRelation,
          PrefetchHooks Function({bool studentAId, bool studentBId})
        > {
  $$StudentRelationsTableTableTableManager(
    _$AppDatabase db,
    $StudentRelationsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentRelationsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$StudentRelationsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StudentRelationsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentAId = const Value.absent(),
                Value<int> studentBId = const Value.absent(),
                Value<bool> isPositive = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StudentRelationsTableCompanion(
                id: id,
                studentAId: studentAId,
                studentBId: studentBId,
                isPositive: isPositive,
                comment: comment,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentAId,
                required int studentBId,
                Value<bool> isPositive = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StudentRelationsTableCompanion.insert(
                id: id,
                studentAId: studentAId,
                studentBId: studentBId,
                isPositive: isPositive,
                comment: comment,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentRelationsTableTable, StudentRelation>(
                    table,
                  ),
                  $$StudentRelationsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentAId = false, studentBId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentAId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentAId,
                        referencedTable: $$StudentRelationsTableTableReferences
                            ._studentAIdTable(db),
                        referencedColumn: $$StudentRelationsTableTableReferences
                            ._studentAIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (studentBId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentBId,
                        referencedTable: $$StudentRelationsTableTableReferences
                            ._studentBIdTable(db),
                        referencedColumn: $$StudentRelationsTableTableReferences
                            ._studentBIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StudentRelationsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentRelationsTableTable,
      StudentRelation,
      $$StudentRelationsTableTableFilterComposer,
      $$StudentRelationsTableTableOrderingComposer,
      $$StudentRelationsTableTableAnnotationComposer,
      $$StudentRelationsTableTableCreateCompanionBuilder,
      $$StudentRelationsTableTableUpdateCompanionBuilder,
      (StudentRelation, $$StudentRelationsTableTableReferences),
      StudentRelation,
      PrefetchHooks Function({bool studentAId, bool studentBId})
    >;
typedef $$GradeEntriesTableTableCreateCompanionBuilder =
    GradeEntriesTableCompanion Function({
      Value<int> id,
      required int studentId,
      required DateTime date,
      required String sessionLabel,
      required String value,
      Value<String> categoryId,
      Value<String> categoryName,
      Value<int?> examId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$GradeEntriesTableTableUpdateCompanionBuilder =
    GradeEntriesTableCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<DateTime> date,
      Value<String> sessionLabel,
      Value<String> value,
      Value<String> categoryId,
      Value<String> categoryName,
      Value<int?> examId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$GradeEntriesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $GradeEntriesTableTable,
          GradeEntriesTableData
        > {
  $$GradeEntriesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('grade_entries_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExamsTableTable _examIdTable(_$AppDatabase db) => db.examsTable
      .createAlias('grade_entries_table__exam_id__exams_table__id');

  $$ExamsTableTableProcessedTableManager? get examId {
    final $_column = $_itemColumn<int>('exam_id');
    if ($_column == null) return null;
    final manager = $$ExamsTableTableTableManager(
      $_db,
      $_db.examsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GradeEntriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $GradeEntriesTableTable> {
  $$GradeEntriesTableTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionLabel => $composableBuilder(
    column: $table.sessionLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableTableFilterComposer get examId {
    final $$ExamsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableFilterComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GradeEntriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $GradeEntriesTableTable> {
  $$GradeEntriesTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionLabel => $composableBuilder(
    column: $table.sessionLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableTableOrderingComposer get examId {
    final $$ExamsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableOrderingComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GradeEntriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $GradeEntriesTableTable> {
  $$GradeEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get sessionLabel => $composableBuilder(
    column: $table.sessionLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExamsTableTableAnnotationComposer get examId {
    final $$ExamsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.examsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.examsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GradeEntriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GradeEntriesTableTable,
          GradeEntriesTableData,
          $$GradeEntriesTableTableFilterComposer,
          $$GradeEntriesTableTableOrderingComposer,
          $$GradeEntriesTableTableAnnotationComposer,
          $$GradeEntriesTableTableCreateCompanionBuilder,
          $$GradeEntriesTableTableUpdateCompanionBuilder,
          (GradeEntriesTableData, $$GradeEntriesTableTableReferences),
          GradeEntriesTableData,
          PrefetchHooks Function({bool studentId, bool examId})
        > {
  $$GradeEntriesTableTableTableManager(
    _$AppDatabase db,
    $GradeEntriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GradeEntriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GradeEntriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GradeEntriesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> sessionLabel = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<int?> examId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => GradeEntriesTableCompanion(
                id: id,
                studentId: studentId,
                date: date,
                sessionLabel: sessionLabel,
                value: value,
                categoryId: categoryId,
                categoryName: categoryName,
                examId: examId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required DateTime date,
                required String sessionLabel,
                required String value,
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<int?> examId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => GradeEntriesTableCompanion.insert(
                id: id,
                studentId: studentId,
                date: date,
                sessionLabel: sessionLabel,
                value: value,
                categoryId: categoryId,
                categoryName: categoryName,
                examId: examId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GradeEntriesTableTable, GradeEntriesTableData>(
                    table,
                  ),
                  $$GradeEntriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false, examId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$GradeEntriesTableTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$GradeEntriesTableTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (examId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examId,
                        referencedTable: $$GradeEntriesTableTableReferences
                            ._examIdTable(db),
                        referencedColumn: $$GradeEntriesTableTableReferences
                            ._examIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GradeEntriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GradeEntriesTableTable,
      GradeEntriesTableData,
      $$GradeEntriesTableTableFilterComposer,
      $$GradeEntriesTableTableOrderingComposer,
      $$GradeEntriesTableTableAnnotationComposer,
      $$GradeEntriesTableTableCreateCompanionBuilder,
      $$GradeEntriesTableTableUpdateCompanionBuilder,
      (GradeEntriesTableData, $$GradeEntriesTableTableReferences),
      GradeEntriesTableData,
      PrefetchHooks Function({bool studentId, bool examId})
    >;
typedef $$MaterialLogsTableTableCreateCompanionBuilder =
    MaterialLogsTableCompanion Function({
      Value<int> id,
      required int studentId,
      required DateTime date,
      Value<int> periodStart,
      Value<bool> hadMaterial,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$MaterialLogsTableTableUpdateCompanionBuilder =
    MaterialLogsTableCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<DateTime> date,
      Value<int> periodStart,
      Value<bool> hadMaterial,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$MaterialLogsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MaterialLogsTableTable,
          MaterialLogsTableData
        > {
  $$MaterialLogsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('material_logs_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MaterialLogsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MaterialLogsTableTable> {
  $$MaterialLogsTableTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hadMaterial => $composableBuilder(
    column: $table.hadMaterial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaterialLogsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MaterialLogsTableTable> {
  $$MaterialLogsTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hadMaterial => $composableBuilder(
    column: $table.hadMaterial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaterialLogsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaterialLogsTableTable> {
  $$MaterialLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hadMaterial => $composableBuilder(
    column: $table.hadMaterial,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaterialLogsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaterialLogsTableTable,
          MaterialLogsTableData,
          $$MaterialLogsTableTableFilterComposer,
          $$MaterialLogsTableTableOrderingComposer,
          $$MaterialLogsTableTableAnnotationComposer,
          $$MaterialLogsTableTableCreateCompanionBuilder,
          $$MaterialLogsTableTableUpdateCompanionBuilder,
          (MaterialLogsTableData, $$MaterialLogsTableTableReferences),
          MaterialLogsTableData,
          PrefetchHooks Function({bool studentId})
        > {
  $$MaterialLogsTableTableTableManager(
    _$AppDatabase db,
    $MaterialLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaterialLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaterialLogsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaterialLogsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<bool> hadMaterial = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MaterialLogsTableCompanion(
                id: id,
                studentId: studentId,
                date: date,
                periodStart: periodStart,
                hadMaterial: hadMaterial,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required DateTime date,
                Value<int> periodStart = const Value.absent(),
                Value<bool> hadMaterial = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MaterialLogsTableCompanion.insert(
                id: id,
                studentId: studentId,
                date: date,
                periodStart: periodStart,
                hadMaterial: hadMaterial,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaterialLogsTableTable, MaterialLogsTableData>(
                    table,
                  ),
                  $$MaterialLogsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$MaterialLogsTableTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$MaterialLogsTableTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MaterialLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaterialLogsTableTable,
      MaterialLogsTableData,
      $$MaterialLogsTableTableFilterComposer,
      $$MaterialLogsTableTableOrderingComposer,
      $$MaterialLogsTableTableAnnotationComposer,
      $$MaterialLogsTableTableCreateCompanionBuilder,
      $$MaterialLogsTableTableUpdateCompanionBuilder,
      (MaterialLogsTableData, $$MaterialLogsTableTableReferences),
      MaterialLogsTableData,
      PrefetchHooks Function({bool studentId})
    >;
typedef $$HomeworkLogsTableTableCreateCompanionBuilder =
    HomeworkLogsTableCompanion Function({
      Value<int> id,
      required int studentId,
      required DateTime date,
      Value<int> periodStart,
      Value<bool> hadHomework,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$HomeworkLogsTableTableUpdateCompanionBuilder =
    HomeworkLogsTableCompanion Function({
      Value<int> id,
      Value<int> studentId,
      Value<DateTime> date,
      Value<int> periodStart,
      Value<bool> hadHomework,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$HomeworkLogsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HomeworkLogsTableTable,
          HomeworkLogsTableData
        > {
  $$HomeworkLogsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('homework_logs_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HomeworkLogsTableTableFilterComposer
    extends Composer<_$AppDatabase, $HomeworkLogsTableTable> {
  $$HomeworkLogsTableTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hadHomework => $composableBuilder(
    column: $table.hadHomework,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HomeworkLogsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $HomeworkLogsTableTable> {
  $$HomeworkLogsTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hadHomework => $composableBuilder(
    column: $table.hadHomework,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HomeworkLogsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $HomeworkLogsTableTable> {
  $$HomeworkLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hadHomework => $composableBuilder(
    column: $table.hadHomework,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HomeworkLogsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HomeworkLogsTableTable,
          HomeworkLogsTableData,
          $$HomeworkLogsTableTableFilterComposer,
          $$HomeworkLogsTableTableOrderingComposer,
          $$HomeworkLogsTableTableAnnotationComposer,
          $$HomeworkLogsTableTableCreateCompanionBuilder,
          $$HomeworkLogsTableTableUpdateCompanionBuilder,
          (HomeworkLogsTableData, $$HomeworkLogsTableTableReferences),
          HomeworkLogsTableData,
          PrefetchHooks Function({bool studentId})
        > {
  $$HomeworkLogsTableTableTableManager(
    _$AppDatabase db,
    $HomeworkLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HomeworkLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HomeworkLogsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HomeworkLogsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<bool> hadHomework = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => HomeworkLogsTableCompanion(
                id: id,
                studentId: studentId,
                date: date,
                periodStart: periodStart,
                hadHomework: hadHomework,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int studentId,
                required DateTime date,
                Value<int> periodStart = const Value.absent(),
                Value<bool> hadHomework = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => HomeworkLogsTableCompanion.insert(
                id: id,
                studentId: studentId,
                date: date,
                periodStart: periodStart,
                hadHomework: hadHomework,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HomeworkLogsTableTable, HomeworkLogsTableData>(
                    table,
                  ),
                  $$HomeworkLogsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$HomeworkLogsTableTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$HomeworkLogsTableTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HomeworkLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HomeworkLogsTableTable,
      HomeworkLogsTableData,
      $$HomeworkLogsTableTableFilterComposer,
      $$HomeworkLogsTableTableOrderingComposer,
      $$HomeworkLogsTableTableAnnotationComposer,
      $$HomeworkLogsTableTableCreateCompanionBuilder,
      $$HomeworkLogsTableTableUpdateCompanionBuilder,
      (HomeworkLogsTableData, $$HomeworkLogsTableTableReferences),
      HomeworkLogsTableData,
      PrefetchHooks Function({bool studentId})
    >;
typedef $$LessonResourcesTableTableCreateCompanionBuilder =
    LessonResourcesTableCompanion Function({
      Value<int> id,
      required int groupId,
      required DateTime lessonDate,
      required String title,
      Value<String?> url,
      Value<String?> sourcePath,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$LessonResourcesTableTableUpdateCompanionBuilder =
    LessonResourcesTableCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<DateTime> lessonDate,
      Value<String> title,
      Value<String?> url,
      Value<String?> sourcePath,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$LessonResourcesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LessonResourcesTableTable,
          LessonResource
        > {
  $$LessonResourcesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) => db.groupsTable
      .createAlias('lesson_resources_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LessonResourcesTableTableFilterComposer
    extends Composer<_$AppDatabase, $LessonResourcesTableTable> {
  $$LessonResourcesTableTableFilterComposer({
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

  ColumnFilters<DateTime> get lessonDate => $composableBuilder(
    column: $table.lessonDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonResourcesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonResourcesTableTable> {
  $$LessonResourcesTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get lessonDate => $composableBuilder(
    column: $table.lessonDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonResourcesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonResourcesTableTable> {
  $$LessonResourcesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get lessonDate => $composableBuilder(
    column: $table.lessonDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get sourcePath => $composableBuilder(
    column: $table.sourcePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonResourcesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonResourcesTableTable,
          LessonResource,
          $$LessonResourcesTableTableFilterComposer,
          $$LessonResourcesTableTableOrderingComposer,
          $$LessonResourcesTableTableAnnotationComposer,
          $$LessonResourcesTableTableCreateCompanionBuilder,
          $$LessonResourcesTableTableUpdateCompanionBuilder,
          (LessonResource, $$LessonResourcesTableTableReferences),
          LessonResource,
          PrefetchHooks Function({bool groupId})
        > {
  $$LessonResourcesTableTableTableManager(
    _$AppDatabase db,
    $LessonResourcesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonResourcesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonResourcesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LessonResourcesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<DateTime> lessonDate = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> sourcePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LessonResourcesTableCompanion(
                id: id,
                groupId: groupId,
                lessonDate: lessonDate,
                title: title,
                url: url,
                sourcePath: sourcePath,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required DateTime lessonDate,
                required String title,
                Value<String?> url = const Value.absent(),
                Value<String?> sourcePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LessonResourcesTableCompanion.insert(
                id: id,
                groupId: groupId,
                lessonDate: lessonDate,
                title: title,
                url: url,
                sourcePath: sourcePath,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonResourcesTableTable, LessonResource>(
                    table,
                  ),
                  $$LessonResourcesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$LessonResourcesTableTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$LessonResourcesTableTableReferences
                            ._groupIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LessonResourcesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonResourcesTableTable,
      LessonResource,
      $$LessonResourcesTableTableFilterComposer,
      $$LessonResourcesTableTableOrderingComposer,
      $$LessonResourcesTableTableAnnotationComposer,
      $$LessonResourcesTableTableCreateCompanionBuilder,
      $$LessonResourcesTableTableUpdateCompanionBuilder,
      (LessonResource, $$LessonResourcesTableTableReferences),
      LessonResource,
      PrefetchHooks Function({bool groupId})
    >;
typedef $$LessonReviewsTableTableCreateCompanionBuilder =
    LessonReviewsTableCompanion Function({
      Value<int> id,
      required int groupId,
      required DateTime date,
      Value<int> periodStart,
      Value<bool> cancelled,
      Value<String?> rating,
      Value<String?> progress,
      Value<String?> continueAt,
      Value<String?> issue,
      Value<String?> issueSource,
      Value<String?> nextTime,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$LessonReviewsTableTableUpdateCompanionBuilder =
    LessonReviewsTableCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<DateTime> date,
      Value<int> periodStart,
      Value<bool> cancelled,
      Value<String?> rating,
      Value<String?> progress,
      Value<String?> continueAt,
      Value<String?> issue,
      Value<String?> issueSource,
      Value<String?> nextTime,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$LessonReviewsTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $LessonReviewsTableTable, LessonReview> {
  $$LessonReviewsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) => db.groupsTable
      .createAlias('lesson_reviews_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LessonReviewsTableTableFilterComposer
    extends Composer<_$AppDatabase, $LessonReviewsTableTable> {
  $$LessonReviewsTableTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cancelled => $composableBuilder(
    column: $table.cancelled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get continueAt => $composableBuilder(
    column: $table.continueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issue => $composableBuilder(
    column: $table.issue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issueSource => $composableBuilder(
    column: $table.issueSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextTime => $composableBuilder(
    column: $table.nextTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonReviewsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonReviewsTableTable> {
  $$LessonReviewsTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cancelled => $composableBuilder(
    column: $table.cancelled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get continueAt => $composableBuilder(
    column: $table.continueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issue => $composableBuilder(
    column: $table.issue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issueSource => $composableBuilder(
    column: $table.issueSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextTime => $composableBuilder(
    column: $table.nextTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonReviewsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonReviewsTableTable> {
  $$LessonReviewsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get cancelled =>
      $composableBuilder(column: $table.cancelled, builder: (column) => column);

  GeneratedColumn<String> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get continueAt => $composableBuilder(
    column: $table.continueAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get issue =>
      $composableBuilder(column: $table.issue, builder: (column) => column);

  GeneratedColumn<String> get issueSource => $composableBuilder(
    column: $table.issueSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextTime =>
      $composableBuilder(column: $table.nextTime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonReviewsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonReviewsTableTable,
          LessonReview,
          $$LessonReviewsTableTableFilterComposer,
          $$LessonReviewsTableTableOrderingComposer,
          $$LessonReviewsTableTableAnnotationComposer,
          $$LessonReviewsTableTableCreateCompanionBuilder,
          $$LessonReviewsTableTableUpdateCompanionBuilder,
          (LessonReview, $$LessonReviewsTableTableReferences),
          LessonReview,
          PrefetchHooks Function({bool groupId})
        > {
  $$LessonReviewsTableTableTableManager(
    _$AppDatabase db,
    $LessonReviewsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonReviewsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonReviewsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonReviewsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<bool> cancelled = const Value.absent(),
                Value<String?> rating = const Value.absent(),
                Value<String?> progress = const Value.absent(),
                Value<String?> continueAt = const Value.absent(),
                Value<String?> issue = const Value.absent(),
                Value<String?> issueSource = const Value.absent(),
                Value<String?> nextTime = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LessonReviewsTableCompanion(
                id: id,
                groupId: groupId,
                date: date,
                periodStart: periodStart,
                cancelled: cancelled,
                rating: rating,
                progress: progress,
                continueAt: continueAt,
                issue: issue,
                issueSource: issueSource,
                nextTime: nextTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required DateTime date,
                Value<int> periodStart = const Value.absent(),
                Value<bool> cancelled = const Value.absent(),
                Value<String?> rating = const Value.absent(),
                Value<String?> progress = const Value.absent(),
                Value<String?> continueAt = const Value.absent(),
                Value<String?> issue = const Value.absent(),
                Value<String?> issueSource = const Value.absent(),
                Value<String?> nextTime = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LessonReviewsTableCompanion.insert(
                id: id,
                groupId: groupId,
                date: date,
                periodStart: periodStart,
                cancelled: cancelled,
                rating: rating,
                progress: progress,
                continueAt: continueAt,
                issue: issue,
                issueSource: issueSource,
                nextTime: nextTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonReviewsTableTable, LessonReview>(table),
                  $$LessonReviewsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$LessonReviewsTableTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$LessonReviewsTableTableReferences
                            ._groupIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LessonReviewsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonReviewsTableTable,
      LessonReview,
      $$LessonReviewsTableTableFilterComposer,
      $$LessonReviewsTableTableOrderingComposer,
      $$LessonReviewsTableTableAnnotationComposer,
      $$LessonReviewsTableTableCreateCompanionBuilder,
      $$LessonReviewsTableTableUpdateCompanionBuilder,
      (LessonReview, $$LessonReviewsTableTableReferences),
      LessonReview,
      PrefetchHooks Function({bool groupId})
    >;
typedef $$LessonSlotsTableTableCreateCompanionBuilder =
    LessonSlotsTableCompanion Function({
      Value<int> id,
      required int groupId,
      required int weekday,
      required int periodStart,
      required int periodEnd,
      Value<String> categoryId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$LessonSlotsTableTableUpdateCompanionBuilder =
    LessonSlotsTableCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<int> weekday,
      Value<int> periodStart,
      Value<int> periodEnd,
      Value<String> categoryId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$LessonSlotsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LessonSlotsTableTable,
          LessonSlotsTableData
        > {
  $$LessonSlotsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) => db.groupsTable
      .createAlias('lesson_slots_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LessonSlotsTableTableFilterComposer
    extends Composer<_$AppDatabase, $LessonSlotsTableTable> {
  $$LessonSlotsTableTableFilterComposer({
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

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonSlotsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonSlotsTableTable> {
  $$LessonSlotsTableTableOrderingComposer({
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

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonSlotsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonSlotsTableTable> {
  $$LessonSlotsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonSlotsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonSlotsTableTable,
          LessonSlotsTableData,
          $$LessonSlotsTableTableFilterComposer,
          $$LessonSlotsTableTableOrderingComposer,
          $$LessonSlotsTableTableAnnotationComposer,
          $$LessonSlotsTableTableCreateCompanionBuilder,
          $$LessonSlotsTableTableUpdateCompanionBuilder,
          (LessonSlotsTableData, $$LessonSlotsTableTableReferences),
          LessonSlotsTableData,
          PrefetchHooks Function({bool groupId})
        > {
  $$LessonSlotsTableTableTableManager(
    _$AppDatabase db,
    $LessonSlotsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonSlotsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonSlotsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonSlotsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<int> periodEnd = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LessonSlotsTableCompanion(
                id: id,
                groupId: groupId,
                weekday: weekday,
                periodStart: periodStart,
                periodEnd: periodEnd,
                categoryId: categoryId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required int weekday,
                required int periodStart,
                required int periodEnd,
                Value<String> categoryId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LessonSlotsTableCompanion.insert(
                id: id,
                groupId: groupId,
                weekday: weekday,
                periodStart: periodStart,
                periodEnd: periodEnd,
                categoryId: categoryId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonSlotsTableTable, LessonSlotsTableData>(
                    table,
                  ),
                  $$LessonSlotsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$LessonSlotsTableTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$LessonSlotsTableTableReferences
                            ._groupIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LessonSlotsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonSlotsTableTable,
      LessonSlotsTableData,
      $$LessonSlotsTableTableFilterComposer,
      $$LessonSlotsTableTableOrderingComposer,
      $$LessonSlotsTableTableAnnotationComposer,
      $$LessonSlotsTableTableCreateCompanionBuilder,
      $$LessonSlotsTableTableUpdateCompanionBuilder,
      (LessonSlotsTableData, $$LessonSlotsTableTableReferences),
      LessonSlotsTableData,
      PrefetchHooks Function({bool groupId})
    >;
typedef $$ListsTableTableCreateCompanionBuilder = ListsTableCompanion Function({
  Value<int> id,
  Value<int?> groupId,
  required String name,
  Value<DateTime> createdAt,
  Value<DateTime?> archivedAt,
  Value<DateTime?> touchedAt,
  Value<DateTime> updatedAt,
});
typedef $$ListsTableTableUpdateCompanionBuilder = ListsTableCompanion Function({
  Value<int> id,
  Value<int?> groupId,
  Value<String> name,
  Value<DateTime> createdAt,
  Value<DateTime?> archivedAt,
  Value<DateTime?> touchedAt,
  Value<DateTime> updatedAt,
});

final class $$ListsTableTableReferences
    extends BaseReferences<_$AppDatabase, $ListsTableTable, Checklist> {
  $$ListsTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) =>
      db.groupsTable.createAlias('lists_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager? get groupId {
    final $_column = $_itemColumn<int>('group_id');
    if ($_column == null) return null;
    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ListItemsTableTable, List<ChecklistItem>>
  _listItemsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.listItemsTable,
    aliasName: 'lists_table__id__list_items_table__list_id',
  );

  $$ListItemsTableTableProcessedTableManager get listItemsTableRefs {
    final manager = $$ListItemsTableTableTableManager(
      $_db,
      $_db.listItemsTable,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_listItemsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ListsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ListsTableTable> {
  $$ListsTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get touchedAt => $composableBuilder(
    column: $table.touchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> listItemsTableRefs(
    Expression<bool> Function($$ListItemsTableTableFilterComposer f) f,
  ) {
    final $$ListItemsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listItemsTable,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListItemsTableTableFilterComposer(
            $db: $db,
            $table: $db.listItemsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ListsTableTable> {
  $$ListsTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get touchedAt => $composableBuilder(
    column: $table.touchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListsTableTable> {
  $$ListsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get touchedAt =>
      $composableBuilder(column: $table.touchedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> listItemsTableRefs<T extends Object>(
    Expression<T> Function($$ListItemsTableTableAnnotationComposer a) f,
  ) {
    final $$ListItemsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listItemsTable,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListItemsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.listItemsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListsTableTable,
          Checklist,
          $$ListsTableTableFilterComposer,
          $$ListsTableTableOrderingComposer,
          $$ListsTableTableAnnotationComposer,
          $$ListsTableTableCreateCompanionBuilder,
          $$ListsTableTableUpdateCompanionBuilder,
          (Checklist, $$ListsTableTableReferences),
          Checklist,
          PrefetchHooks Function({bool groupId, bool listItemsTableRefs})
        > {
  $$ListsTableTableTableManager(_$AppDatabase db, $ListsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime?> touchedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ListsTableCompanion(
                id: id,
                groupId: groupId,
                name: name,
                createdAt: createdAt,
                archivedAt: archivedAt,
                touchedAt: touchedAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime?> touchedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ListsTableCompanion.insert(
                id: id,
                groupId: groupId,
                name: name,
                createdAt: createdAt,
                archivedAt: archivedAt,
                touchedAt: touchedAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListsTableTable, Checklist>(table),
                  $$ListsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({groupId = false, listItemsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (listItemsTableRefs) db.listItemsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$ListsTableTableReferences
                                ._groupIdTable(db),
                            referencedColumn: $$ListsTableTableReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (listItemsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Checklist,
                          $ListsTableTable,
                          ChecklistItem,
                          $ListItemsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ListsTableTableReferences
                              ._listItemsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ListsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).listItemsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'list_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ListsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListsTableTable,
      Checklist,
      $$ListsTableTableFilterComposer,
      $$ListsTableTableOrderingComposer,
      $$ListsTableTableAnnotationComposer,
      $$ListsTableTableCreateCompanionBuilder,
      $$ListsTableTableUpdateCompanionBuilder,
      (Checklist, $$ListsTableTableReferences),
      Checklist,
      PrefetchHooks Function({bool groupId, bool listItemsTableRefs})
    >;
typedef $$ListItemsTableTableCreateCompanionBuilder =
    ListItemsTableCompanion Function({
      Value<int> id,
      required int listId,
      Value<int?> studentId,
      Value<String?> studentIdsJson,
      required String label,
      Value<DateTime?> checkedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$ListItemsTableTableUpdateCompanionBuilder =
    ListItemsTableCompanion Function({
      Value<int> id,
      Value<int> listId,
      Value<int?> studentId,
      Value<String?> studentIdsJson,
      Value<String> label,
      Value<DateTime?> checkedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$ListItemsTableTableReferences
    extends BaseReferences<_$AppDatabase, $ListItemsTableTable, ChecklistItem> {
  $$ListItemsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ListsTableTable _listIdTable(_$AppDatabase db) =>
      db.listsTable.createAlias('list_items_table__list_id__lists_table__id');

  $$ListsTableTableProcessedTableManager get listId {
    final $_column = $_itemColumn<int>('list_id')!;

    final manager = $$ListsTableTableTableManager(
      $_db,
      $_db.listsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('list_items_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager? get studentId {
    final $_column = $_itemColumn<int>('student_id');
    if ($_column == null) return null;
    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ListItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ListItemsTableTable> {
  $$ListItemsTableTableFilterComposer({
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

  ColumnFilters<String> get studentIdsJson => $composableBuilder(
    column: $table.studentIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ListsTableTableFilterComposer get listId {
    final $$ListsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.listsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListsTableTableFilterComposer(
            $db: $db,
            $table: $db.listsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ListItemsTableTable> {
  $$ListItemsTableTableOrderingComposer({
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

  ColumnOrderings<String> get studentIdsJson => $composableBuilder(
    column: $table.studentIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ListsTableTableOrderingComposer get listId {
    final $$ListsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.listsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListsTableTableOrderingComposer(
            $db: $db,
            $table: $db.listsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListItemsTableTable> {
  $$ListItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get studentIdsJson => $composableBuilder(
    column: $table.studentIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ListsTableTableAnnotationComposer get listId {
    final $$ListsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.listsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.listsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListItemsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListItemsTableTable,
          ChecklistItem,
          $$ListItemsTableTableFilterComposer,
          $$ListItemsTableTableOrderingComposer,
          $$ListItemsTableTableAnnotationComposer,
          $$ListItemsTableTableCreateCompanionBuilder,
          $$ListItemsTableTableUpdateCompanionBuilder,
          (ChecklistItem, $$ListItemsTableTableReferences),
          ChecklistItem,
          PrefetchHooks Function({bool listId, bool studentId})
        > {
  $$ListItemsTableTableTableManager(
    _$AppDatabase db,
    $ListItemsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListItemsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListItemsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> listId = const Value.absent(),
                Value<int?> studentId = const Value.absent(),
                Value<String?> studentIdsJson = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<DateTime?> checkedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ListItemsTableCompanion(
                id: id,
                listId: listId,
                studentId: studentId,
                studentIdsJson: studentIdsJson,
                label: label,
                checkedAt: checkedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int listId,
                Value<int?> studentId = const Value.absent(),
                Value<String?> studentIdsJson = const Value.absent(),
                required String label,
                Value<DateTime?> checkedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ListItemsTableCompanion.insert(
                id: id,
                listId: listId,
                studentId: studentId,
                studentIdsJson: studentIdsJson,
                label: label,
                checkedAt: checkedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListItemsTableTable, ChecklistItem>(table),
                  $$ListItemsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false, studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listId,
                        referencedTable: $$ListItemsTableTableReferences
                            ._listIdTable(db),
                        referencedColumn: $$ListItemsTableTableReferences
                            ._listIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$ListItemsTableTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$ListItemsTableTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ListItemsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListItemsTableTable,
      ChecklistItem,
      $$ListItemsTableTableFilterComposer,
      $$ListItemsTableTableOrderingComposer,
      $$ListItemsTableTableAnnotationComposer,
      $$ListItemsTableTableCreateCompanionBuilder,
      $$ListItemsTableTableUpdateCompanionBuilder,
      (ChecklistItem, $$ListItemsTableTableReferences),
      ChecklistItem,
      PrefetchHooks Function({bool listId, bool studentId})
    >;
typedef $$NotesTableTableCreateCompanionBuilder = NotesTableCompanion Function({
  Value<int> id,
  required String body,
  Value<int?> groupId,
  Value<int?> studentId,
  Value<String?> studentIdsJson,
  Value<bool> isTodo,
  Value<bool> todoDone,
  Value<DateTime?> todoDoneAt,
  Value<DateTime> createdAt,
  Value<DateTime?> archivedAt,
  Value<DateTime> updatedAt,
});
typedef $$NotesTableTableUpdateCompanionBuilder = NotesTableCompanion Function({
  Value<int> id,
  Value<String> body,
  Value<int?> groupId,
  Value<int?> studentId,
  Value<String?> studentIdsJson,
  Value<bool> isTodo,
  Value<bool> todoDone,
  Value<DateTime?> todoDoneAt,
  Value<DateTime> createdAt,
  Value<DateTime?> archivedAt,
  Value<DateTime> updatedAt,
});

final class $$NotesTableTableReferences
    extends BaseReferences<_$AppDatabase, $NotesTableTable, TeacherNote> {
  $$NotesTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) =>
      db.groupsTable.createAlias('notes_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager? get groupId {
    final $_column = $_itemColumn<int>('group_id');
    if ($_column == null) return null;
    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('notes_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager? get studentId {
    final $_column = $_itemColumn<int>('student_id');
    if ($_column == null) return null;
    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NotesTableTableFilterComposer
    extends Composer<_$AppDatabase, $NotesTableTable> {
  $$NotesTableTableFilterComposer({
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

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentIdsJson => $composableBuilder(
    column: $table.studentIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTodo => $composableBuilder(
    column: $table.isTodo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get todoDone => $composableBuilder(
    column: $table.todoDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get todoDoneAt => $composableBuilder(
    column: $table.todoDoneAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTableTable> {
  $$NotesTableTableOrderingComposer({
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

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentIdsJson => $composableBuilder(
    column: $table.studentIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTodo => $composableBuilder(
    column: $table.isTodo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get todoDone => $composableBuilder(
    column: $table.todoDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get todoDoneAt => $composableBuilder(
    column: $table.todoDoneAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTableTable> {
  $$NotesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get studentIdsJson => $composableBuilder(
    column: $table.studentIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTodo =>
      $composableBuilder(column: $table.isTodo, builder: (column) => column);

  GeneratedColumn<bool> get todoDone =>
      $composableBuilder(column: $table.todoDone, builder: (column) => column);

  GeneratedColumn<DateTime> get todoDoneAt => $composableBuilder(
    column: $table.todoDoneAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTableTable,
          TeacherNote,
          $$NotesTableTableFilterComposer,
          $$NotesTableTableOrderingComposer,
          $$NotesTableTableAnnotationComposer,
          $$NotesTableTableCreateCompanionBuilder,
          $$NotesTableTableUpdateCompanionBuilder,
          (TeacherNote, $$NotesTableTableReferences),
          TeacherNote,
          PrefetchHooks Function({bool groupId, bool studentId})
        > {
  $$NotesTableTableTableManager(_$AppDatabase db, $NotesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<int?> studentId = const Value.absent(),
                Value<String?> studentIdsJson = const Value.absent(),
                Value<bool> isTodo = const Value.absent(),
                Value<bool> todoDone = const Value.absent(),
                Value<DateTime?> todoDoneAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => NotesTableCompanion(
                id: id,
                body: body,
                groupId: groupId,
                studentId: studentId,
                studentIdsJson: studentIdsJson,
                isTodo: isTodo,
                todoDone: todoDone,
                todoDoneAt: todoDoneAt,
                createdAt: createdAt,
                archivedAt: archivedAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String body,
                Value<int?> groupId = const Value.absent(),
                Value<int?> studentId = const Value.absent(),
                Value<String?> studentIdsJson = const Value.absent(),
                Value<bool> isTodo = const Value.absent(),
                Value<bool> todoDone = const Value.absent(),
                Value<DateTime?> todoDoneAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => NotesTableCompanion.insert(
                id: id,
                body: body,
                groupId: groupId,
                studentId: studentId,
                studentIdsJson: studentIdsJson,
                isTodo: isTodo,
                todoDone: todoDone,
                todoDoneAt: todoDoneAt,
                createdAt: createdAt,
                archivedAt: archivedAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTableTable, TeacherNote>(table),
                  $$NotesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false, studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$NotesTableTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$NotesTableTableReferences
                            ._groupIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$NotesTableTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$NotesTableTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NotesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTableTable,
      TeacherNote,
      $$NotesTableTableFilterComposer,
      $$NotesTableTableOrderingComposer,
      $$NotesTableTableAnnotationComposer,
      $$NotesTableTableCreateCompanionBuilder,
      $$NotesTableTableUpdateCompanionBuilder,
      (TeacherNote, $$NotesTableTableReferences),
      TeacherNote,
      PrefetchHooks Function({bool groupId, bool studentId})
    >;
typedef $$SeatingPlansTableTableCreateCompanionBuilder =
    SeatingPlansTableCompanion Function({
      Value<int> id,
      required int groupId,
      required String name,
      Value<int> columns,
      Value<bool> isDefault,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$SeatingPlansTableTableUpdateCompanionBuilder =
    SeatingPlansTableCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<String> name,
      Value<int> columns,
      Value<bool> isDefault,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$SeatingPlansTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $SeatingPlansTableTable, SeatingPlan> {
  $$SeatingPlansTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) => db.groupsTable
      .createAlias('seating_plans_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $SeatingPlanPositionsTableTable,
    List<SeatingPlanPosition>
  >
  _seatingPlanPositionsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.seatingPlanPositionsTable,
        aliasName: 'seating_plans_table__id__seating_plan_positions_table__seating_plan_id',
      );

  $$SeatingPlanPositionsTableTableProcessedTableManager
  get seatingPlanPositionsTableRefs {
    final manager = $$SeatingPlanPositionsTableTableTableManager(
      $_db,
      $_db.seatingPlanPositionsTable,
    ).filter((f) => f.seatingPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _seatingPlanPositionsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SeatingPlansTableTableFilterComposer
    extends Composer<_$AppDatabase, $SeatingPlansTableTable> {
  $$SeatingPlansTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get columns => $composableBuilder(
    column: $table.columns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> seatingPlanPositionsTableRefs(
    Expression<bool> Function($$SeatingPlanPositionsTableTableFilterComposer f)
    f,
  ) {
    final $$SeatingPlanPositionsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.seatingPlanPositionsTable,
          getReferencedColumn: (t) => t.seatingPlanId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SeatingPlanPositionsTableTableFilterComposer(
                $db: $db,
                $table: $db.seatingPlanPositionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SeatingPlansTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SeatingPlansTableTable> {
  $$SeatingPlansTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get columns => $composableBuilder(
    column: $table.columns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeatingPlansTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeatingPlansTableTable> {
  $$SeatingPlansTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get columns =>
      $composableBuilder(column: $table.columns, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> seatingPlanPositionsTableRefs<T extends Object>(
    Expression<T> Function($$SeatingPlanPositionsTableTableAnnotationComposer a)
    f,
  ) {
    final $$SeatingPlanPositionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.seatingPlanPositionsTable,
          getReferencedColumn: (t) => t.seatingPlanId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SeatingPlanPositionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.seatingPlanPositionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SeatingPlansTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeatingPlansTableTable,
          SeatingPlan,
          $$SeatingPlansTableTableFilterComposer,
          $$SeatingPlansTableTableOrderingComposer,
          $$SeatingPlansTableTableAnnotationComposer,
          $$SeatingPlansTableTableCreateCompanionBuilder,
          $$SeatingPlansTableTableUpdateCompanionBuilder,
          (SeatingPlan, $$SeatingPlansTableTableReferences),
          SeatingPlan,
          PrefetchHooks Function({
            bool groupId,
            bool seatingPlanPositionsTableRefs,
          })
        > {
  $$SeatingPlansTableTableTableManager(
    _$AppDatabase db,
    $SeatingPlansTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeatingPlansTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeatingPlansTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeatingPlansTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> columns = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SeatingPlansTableCompanion(
                id: id,
                groupId: groupId,
                name: name,
                columns: columns,
                isDefault: isDefault,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required String name,
                Value<int> columns = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SeatingPlansTableCompanion.insert(
                id: id,
                groupId: groupId,
                name: name,
                columns: columns,
                isDefault: isDefault,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeatingPlansTableTable, SeatingPlan>(table),
                  $$SeatingPlansTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({groupId = false, seatingPlanPositionsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (seatingPlanPositionsTableRefs)
                      db.seatingPlanPositionsTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$SeatingPlansTableTableReferences
                                ._groupIdTable(db),
                            referencedColumn: $$SeatingPlansTableTableReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (seatingPlanPositionsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          SeatingPlan,
                          $SeatingPlansTableTable,
                          SeatingPlanPosition,
                          $SeatingPlanPositionsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$SeatingPlansTableTableReferences
                              ._seatingPlanPositionsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SeatingPlansTableTableReferences(
                                db,
                                table,
                                p0,
                              ).seatingPlanPositionsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'seating_plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SeatingPlansTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeatingPlansTableTable,
      SeatingPlan,
      $$SeatingPlansTableTableFilterComposer,
      $$SeatingPlansTableTableOrderingComposer,
      $$SeatingPlansTableTableAnnotationComposer,
      $$SeatingPlansTableTableCreateCompanionBuilder,
      $$SeatingPlansTableTableUpdateCompanionBuilder,
      (SeatingPlan, $$SeatingPlansTableTableReferences),
      SeatingPlan,
      PrefetchHooks Function({bool groupId, bool seatingPlanPositionsTableRefs})
    >;
typedef $$SeatingPlanPositionsTableTableCreateCompanionBuilder =
    SeatingPlanPositionsTableCompanion Function({
      Value<int> id,
      required int seatingPlanId,
      required int studentId,
      Value<int> colIndex,
      Value<int> rowIndex,
      Value<DateTime> updatedAt,
    });
typedef $$SeatingPlanPositionsTableTableUpdateCompanionBuilder =
    SeatingPlanPositionsTableCompanion Function({
      Value<int> id,
      Value<int> seatingPlanId,
      Value<int> studentId,
      Value<int> colIndex,
      Value<int> rowIndex,
      Value<DateTime> updatedAt,
    });

final class $$SeatingPlanPositionsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SeatingPlanPositionsTableTable,
          SeatingPlanPosition
        > {
  $$SeatingPlanPositionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SeatingPlansTableTable _seatingPlanIdTable(
    _$AppDatabase db,
  ) => db.seatingPlansTable.createAlias(
    'seating_plan_positions_table__seating_plan_id__seating_plans_table__id',
  );

  $$SeatingPlansTableTableProcessedTableManager get seatingPlanId {
    final $_column = $_itemColumn<int>('seating_plan_id')!;

    final manager = $$SeatingPlansTableTableTableManager(
      $_db,
      $_db.seatingPlansTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seatingPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) =>
      db.studentsTable.createAlias(
        'seating_plan_positions_table__student_id__students_table__id',
      );

  $$StudentsTableTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SeatingPlanPositionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SeatingPlanPositionsTableTable> {
  $$SeatingPlanPositionsTableTableFilterComposer({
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

  ColumnFilters<int> get colIndex => $composableBuilder(
    column: $table.colIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowIndex => $composableBuilder(
    column: $table.rowIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SeatingPlansTableTableFilterComposer get seatingPlanId {
    final $$SeatingPlansTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seatingPlanId,
      referencedTable: $db.seatingPlansTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeatingPlansTableTableFilterComposer(
            $db: $db,
            $table: $db.seatingPlansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeatingPlanPositionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SeatingPlanPositionsTableTable> {
  $$SeatingPlanPositionsTableTableOrderingComposer({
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

  ColumnOrderings<int> get colIndex => $composableBuilder(
    column: $table.colIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowIndex => $composableBuilder(
    column: $table.rowIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SeatingPlansTableTableOrderingComposer get seatingPlanId {
    final $$SeatingPlansTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seatingPlanId,
      referencedTable: $db.seatingPlansTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeatingPlansTableTableOrderingComposer(
            $db: $db,
            $table: $db.seatingPlansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeatingPlanPositionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeatingPlanPositionsTableTable> {
  $$SeatingPlanPositionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get colIndex =>
      $composableBuilder(column: $table.colIndex, builder: (column) => column);

  GeneratedColumn<int> get rowIndex =>
      $composableBuilder(column: $table.rowIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SeatingPlansTableTableAnnotationComposer get seatingPlanId {
    final $$SeatingPlansTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.seatingPlanId,
          referencedTable: $db.seatingPlansTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SeatingPlansTableTableAnnotationComposer(
                $db: $db,
                $table: $db.seatingPlansTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeatingPlanPositionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeatingPlanPositionsTableTable,
          SeatingPlanPosition,
          $$SeatingPlanPositionsTableTableFilterComposer,
          $$SeatingPlanPositionsTableTableOrderingComposer,
          $$SeatingPlanPositionsTableTableAnnotationComposer,
          $$SeatingPlanPositionsTableTableCreateCompanionBuilder,
          $$SeatingPlanPositionsTableTableUpdateCompanionBuilder,
          (SeatingPlanPosition, $$SeatingPlanPositionsTableTableReferences),
          SeatingPlanPosition,
          PrefetchHooks Function({bool seatingPlanId, bool studentId})
        > {
  $$SeatingPlanPositionsTableTableTableManager(
    _$AppDatabase db,
    $SeatingPlanPositionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeatingPlanPositionsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SeatingPlanPositionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SeatingPlanPositionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> seatingPlanId = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<int> colIndex = const Value.absent(),
                Value<int> rowIndex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SeatingPlanPositionsTableCompanion(
                id: id,
                seatingPlanId: seatingPlanId,
                studentId: studentId,
                colIndex: colIndex,
                rowIndex: rowIndex,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int seatingPlanId,
                required int studentId,
                Value<int> colIndex = const Value.absent(),
                Value<int> rowIndex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SeatingPlanPositionsTableCompanion.insert(
                id: id,
                seatingPlanId: seatingPlanId,
                studentId: studentId,
                colIndex: colIndex,
                rowIndex: rowIndex,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SeatingPlanPositionsTableTable,
                    SeatingPlanPosition
                  >(table),
                  $$SeatingPlanPositionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({seatingPlanId = false, studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (seatingPlanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.seatingPlanId,
                        referencedTable:
                            $$SeatingPlanPositionsTableTableReferences
                                ._seatingPlanIdTable(db),
                        referencedColumn:
                            $$SeatingPlanPositionsTableTableReferences
                                ._seatingPlanIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable:
                            $$SeatingPlanPositionsTableTableReferences
                                ._studentIdTable(db),
                        referencedColumn:
                            $$SeatingPlanPositionsTableTableReferences
                                ._studentIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SeatingPlanPositionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeatingPlanPositionsTableTable,
      SeatingPlanPosition,
      $$SeatingPlanPositionsTableTableFilterComposer,
      $$SeatingPlanPositionsTableTableOrderingComposer,
      $$SeatingPlanPositionsTableTableAnnotationComposer,
      $$SeatingPlanPositionsTableTableCreateCompanionBuilder,
      $$SeatingPlanPositionsTableTableUpdateCompanionBuilder,
      (SeatingPlanPosition, $$SeatingPlanPositionsTableTableReferences),
      SeatingPlanPosition,
      PrefetchHooks Function({bool seatingPlanId, bool studentId})
    >;
typedef $$SessionsTableTableCreateCompanionBuilder =
    SessionsTableCompanion Function({
      Value<int> id,
      required int groupId,
      required DateTime date,
      required String label,
      Value<String?> description,
      Value<String> categoryId,
      Value<String> categoryName,
      Value<int> periodStart,
      Value<int> periodEnd,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$SessionsTableTableUpdateCompanionBuilder =
    SessionsTableCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<DateTime> date,
      Value<String> label,
      Value<String?> description,
      Value<String> categoryId,
      Value<String> categoryName,
      Value<int> periodStart,
      Value<int> periodEnd,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$SessionsTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionsTableTable, SessionsTableData> {
  $$SessionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GroupsTableTable _groupIdTable(_$AppDatabase db) =>
      db.groupsTable.createAlias('sessions_table__group_id__groups_table__id');

  $$GroupsTableTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$GroupsTableTableTableManager(
      $_db,
      $_db.groupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTableTable> {
  $$SessionsTableTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GroupsTableTableFilterComposer get groupId {
    final $$GroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTableTable> {
  $$SessionsTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GroupsTableTableOrderingComposer get groupId {
    final $$GroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTableTable> {
  $$SessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$GroupsTableTableAnnotationComposer get groupId {
    final $$GroupsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.groupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GroupsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.groupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTableTable,
          SessionsTableData,
          $$SessionsTableTableFilterComposer,
          $$SessionsTableTableOrderingComposer,
          $$SessionsTableTableAnnotationComposer,
          $$SessionsTableTableCreateCompanionBuilder,
          $$SessionsTableTableUpdateCompanionBuilder,
          (SessionsTableData, $$SessionsTableTableReferences),
          SessionsTableData,
          PrefetchHooks Function({bool groupId})
        > {
  $$SessionsTableTableTableManager(_$AppDatabase db, $SessionsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<int> periodEnd = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SessionsTableCompanion(
                id: id,
                groupId: groupId,
                date: date,
                label: label,
                description: description,
                categoryId: categoryId,
                categoryName: categoryName,
                periodStart: periodStart,
                periodEnd: periodEnd,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required DateTime date,
                required String label,
                Value<String?> description = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<int> periodEnd = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SessionsTableCompanion.insert(
                id: id,
                groupId: groupId,
                date: date,
                label: label,
                description: description,
                categoryId: categoryId,
                categoryName: categoryName,
                periodStart: periodStart,
                periodEnd: periodEnd,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTableTable, SessionsTableData>(table),
                  $$SessionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$SessionsTableTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$SessionsTableTableReferences
                            ._groupIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTableTable,
      SessionsTableData,
      $$SessionsTableTableFilterComposer,
      $$SessionsTableTableOrderingComposer,
      $$SessionsTableTableAnnotationComposer,
      $$SessionsTableTableCreateCompanionBuilder,
      $$SessionsTableTableUpdateCompanionBuilder,
      (SessionsTableData, $$SessionsTableTableReferences),
      SessionsTableData,
      PrefetchHooks Function({bool groupId})
    >;
typedef $$TimeframesTableTableCreateCompanionBuilder =
    TimeframesTableCompanion Function({
      Value<int> id,
      required int schoolYearId,
      required String label,
      required DateTime startDate,
      required DateTime endDate,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$TimeframesTableTableUpdateCompanionBuilder =
    TimeframesTableCompanion Function({
      Value<int> id,
      Value<int> schoolYearId,
      Value<String> label,
      Value<DateTime> startDate,
      Value<DateTime> endDate,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$TimeframesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TimeframesTableTable,
          TimeframesTableData
        > {
  $$TimeframesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SchoolYearsTableTable _schoolYearIdTable(_$AppDatabase db) => db
      .schoolYearsTable
      .createAlias('timeframes_table__school_year_id__school_years_table__id');

  $$SchoolYearsTableTableProcessedTableManager get schoolYearId {
    final $_column = $_itemColumn<int>('school_year_id')!;

    final manager = $$SchoolYearsTableTableTableManager(
      $_db,
      $_db.schoolYearsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_schoolYearIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $TimeframeGradesTableTable,
    List<TimeframeGradesTableData>
  >
  _timeframeGradesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.timeframeGradesTable,
        aliasName: 'timeframes_table__id__timeframe_grades_table__timeframe_id',
      );

  $$TimeframeGradesTableTableProcessedTableManager
  get timeframeGradesTableRefs {
    final manager = $$TimeframeGradesTableTableTableManager(
      $_db,
      $_db.timeframeGradesTable,
    ).filter((f) => f.timeframeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _timeframeGradesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TimeframesTableTableFilterComposer
    extends Composer<_$AppDatabase, $TimeframesTableTable> {
  $$TimeframesTableTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SchoolYearsTableTableFilterComposer get schoolYearId {
    final $$SchoolYearsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schoolYearId,
      referencedTable: $db.schoolYearsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolYearsTableTableFilterComposer(
            $db: $db,
            $table: $db.schoolYearsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> timeframeGradesTableRefs(
    Expression<bool> Function($$TimeframeGradesTableTableFilterComposer f) f,
  ) {
    final $$TimeframeGradesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timeframeGradesTable,
      getReferencedColumn: (t) => t.timeframeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeframeGradesTableTableFilterComposer(
            $db: $db,
            $table: $db.timeframeGradesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TimeframesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TimeframesTableTable> {
  $$TimeframesTableTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchoolYearsTableTableOrderingComposer get schoolYearId {
    final $$SchoolYearsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schoolYearId,
      referencedTable: $db.schoolYearsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolYearsTableTableOrderingComposer(
            $db: $db,
            $table: $db.schoolYearsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimeframesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimeframesTableTable> {
  $$TimeframesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SchoolYearsTableTableAnnotationComposer get schoolYearId {
    final $$SchoolYearsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schoolYearId,
      referencedTable: $db.schoolYearsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolYearsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolYearsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> timeframeGradesTableRefs<T extends Object>(
    Expression<T> Function($$TimeframeGradesTableTableAnnotationComposer a) f,
  ) {
    final $$TimeframeGradesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.timeframeGradesTable,
          getReferencedColumn: (t) => t.timeframeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TimeframeGradesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.timeframeGradesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TimeframesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimeframesTableTable,
          TimeframesTableData,
          $$TimeframesTableTableFilterComposer,
          $$TimeframesTableTableOrderingComposer,
          $$TimeframesTableTableAnnotationComposer,
          $$TimeframesTableTableCreateCompanionBuilder,
          $$TimeframesTableTableUpdateCompanionBuilder,
          (TimeframesTableData, $$TimeframesTableTableReferences),
          TimeframesTableData,
          PrefetchHooks Function({
            bool schoolYearId,
            bool timeframeGradesTableRefs,
          })
        > {
  $$TimeframesTableTableTableManager(
    _$AppDatabase db,
    $TimeframesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimeframesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimeframesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimeframesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> schoolYearId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> endDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TimeframesTableCompanion(
                id: id,
                schoolYearId: schoolYearId,
                label: label,
                startDate: startDate,
                endDate: endDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int schoolYearId,
                required String label,
                required DateTime startDate,
                required DateTime endDate,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TimeframesTableCompanion.insert(
                id: id,
                schoolYearId: schoolYearId,
                label: label,
                startDate: startDate,
                endDate: endDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimeframesTableTable, TimeframesTableData>(
                    table,
                  ),
                  $$TimeframesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({schoolYearId = false, timeframeGradesTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (timeframeGradesTableRefs) db.timeframeGradesTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (schoolYearId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.schoolYearId,
                            referencedTable: $$TimeframesTableTableReferences
                                ._schoolYearIdTable(db),
                            referencedColumn: $$TimeframesTableTableReferences
                                ._schoolYearIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (timeframeGradesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          TimeframesTableData,
                          $TimeframesTableTable,
                          TimeframeGradesTableData,
                          $TimeframeGradesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$TimeframesTableTableReferences
                              ._timeframeGradesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TimeframesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).timeframeGradesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'timeframe_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TimeframesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimeframesTableTable,
      TimeframesTableData,
      $$TimeframesTableTableFilterComposer,
      $$TimeframesTableTableOrderingComposer,
      $$TimeframesTableTableAnnotationComposer,
      $$TimeframesTableTableCreateCompanionBuilder,
      $$TimeframesTableTableUpdateCompanionBuilder,
      (TimeframesTableData, $$TimeframesTableTableReferences),
      TimeframesTableData,
      PrefetchHooks Function({bool schoolYearId, bool timeframeGradesTableRefs})
    >;
typedef $$TimeframeGradesTableTableCreateCompanionBuilder =
    TimeframeGradesTableCompanion Function({
      Value<int> id,
      required int timeframeId,
      required int studentId,
      required String grade,
      Value<DateTime> updatedAt,
    });
typedef $$TimeframeGradesTableTableUpdateCompanionBuilder =
    TimeframeGradesTableCompanion Function({
      Value<int> id,
      Value<int> timeframeId,
      Value<int> studentId,
      Value<String> grade,
      Value<DateTime> updatedAt,
    });

final class $$TimeframeGradesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TimeframeGradesTableTable,
          TimeframeGradesTableData
        > {
  $$TimeframeGradesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TimeframesTableTable _timeframeIdTable(_$AppDatabase db) =>
      db.timeframesTable.createAlias(
        'timeframe_grades_table__timeframe_id__timeframes_table__id',
      );

  $$TimeframesTableTableProcessedTableManager get timeframeId {
    final $_column = $_itemColumn<int>('timeframe_id')!;

    final manager = $$TimeframesTableTableTableManager(
      $_db,
      $_db.timeframesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_timeframeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StudentsTableTable _studentIdTable(_$AppDatabase db) => db
      .studentsTable
      .createAlias('timeframe_grades_table__student_id__students_table__id');

  $$StudentsTableTableProcessedTableManager get studentId {
    final $_column = $_itemColumn<int>('student_id')!;

    final manager = $$StudentsTableTableTableManager(
      $_db,
      $_db.studentsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TimeframeGradesTableTableFilterComposer
    extends Composer<_$AppDatabase, $TimeframeGradesTableTable> {
  $$TimeframeGradesTableTableFilterComposer({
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

  ColumnFilters<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TimeframesTableTableFilterComposer get timeframeId {
    final $$TimeframesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.timeframeId,
      referencedTable: $db.timeframesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeframesTableTableFilterComposer(
            $db: $db,
            $table: $db.timeframesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableFilterComposer get studentId {
    final $$StudentsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableFilterComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimeframeGradesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TimeframeGradesTableTable> {
  $$TimeframeGradesTableTableOrderingComposer({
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

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TimeframesTableTableOrderingComposer get timeframeId {
    final $$TimeframesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.timeframeId,
      referencedTable: $db.timeframesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeframesTableTableOrderingComposer(
            $db: $db,
            $table: $db.timeframesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableOrderingComposer get studentId {
    final $$StudentsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableOrderingComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimeframeGradesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimeframeGradesTableTable> {
  $$TimeframeGradesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$TimeframesTableTableAnnotationComposer get timeframeId {
    final $$TimeframesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.timeframeId,
      referencedTable: $db.timeframesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimeframesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.timeframesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StudentsTableTableAnnotationComposer get studentId {
    final $$StudentsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studentId,
      referencedTable: $db.studentsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.studentsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimeframeGradesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimeframeGradesTableTable,
          TimeframeGradesTableData,
          $$TimeframeGradesTableTableFilterComposer,
          $$TimeframeGradesTableTableOrderingComposer,
          $$TimeframeGradesTableTableAnnotationComposer,
          $$TimeframeGradesTableTableCreateCompanionBuilder,
          $$TimeframeGradesTableTableUpdateCompanionBuilder,
          (TimeframeGradesTableData, $$TimeframeGradesTableTableReferences),
          TimeframeGradesTableData,
          PrefetchHooks Function({bool timeframeId, bool studentId})
        > {
  $$TimeframeGradesTableTableTableManager(
    _$AppDatabase db,
    $TimeframeGradesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimeframeGradesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimeframeGradesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TimeframeGradesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> timeframeId = const Value.absent(),
                Value<int> studentId = const Value.absent(),
                Value<String> grade = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TimeframeGradesTableCompanion(
                id: id,
                timeframeId: timeframeId,
                studentId: studentId,
                grade: grade,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int timeframeId,
                required int studentId,
                required String grade,
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TimeframeGradesTableCompanion.insert(
                id: id,
                timeframeId: timeframeId,
                studentId: studentId,
                grade: grade,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $TimeframeGradesTableTable,
                    TimeframeGradesTableData
                  >(table),
                  $$TimeframeGradesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({timeframeId = false, studentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (timeframeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.timeframeId,
                        referencedTable: $$TimeframeGradesTableTableReferences
                            ._timeframeIdTable(db),
                        referencedColumn: $$TimeframeGradesTableTableReferences
                            ._timeframeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (studentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studentId,
                        referencedTable: $$TimeframeGradesTableTableReferences
                            ._studentIdTable(db),
                        referencedColumn: $$TimeframeGradesTableTableReferences
                            ._studentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TimeframeGradesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimeframeGradesTableTable,
      TimeframeGradesTableData,
      $$TimeframeGradesTableTableFilterComposer,
      $$TimeframeGradesTableTableOrderingComposer,
      $$TimeframeGradesTableTableAnnotationComposer,
      $$TimeframeGradesTableTableCreateCompanionBuilder,
      $$TimeframeGradesTableTableUpdateCompanionBuilder,
      (TimeframeGradesTableData, $$TimeframeGradesTableTableReferences),
      TimeframeGradesTableData,
      PrefetchHooks Function({bool timeframeId, bool studentId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SchoolYearsTableTableTableManager get schoolYearsTable =>
      $$SchoolYearsTableTableTableManager(_db, _db.schoolYearsTable);
  $$GroupsTableTableTableManager get groupsTable =>
      $$GroupsTableTableTableManager(_db, _db.groupsTable);
  $$StudentsTableTableTableManager get studentsTable =>
      $$StudentsTableTableTableManager(_db, _db.studentsTable);
  $$AttachmentsTableTableTableManager get attachmentsTable =>
      $$AttachmentsTableTableTableManager(_db, _db.attachmentsTable);
  $$AttendanceLogsTableTableTableManager get attendanceLogsTable =>
      $$AttendanceLogsTableTableTableManager(_db, _db.attendanceLogsTable);
  $$ExamsTableTableTableManager get examsTable =>
      $$ExamsTableTableTableManager(_db, _db.examsTable);
  $$ExamExpectationsTableTableTableManager get examExpectationsTable =>
      $$ExamExpectationsTableTableTableManager(_db, _db.examExpectationsTable);
  $$ExamParticipantsTableTableTableManager get examParticipantsTable =>
      $$ExamParticipantsTableTableTableManager(_db, _db.examParticipantsTable);
  $$ExamScoresTableTableTableManager get examScoresTable =>
      $$ExamScoresTableTableTableManager(_db, _db.examScoresTable);
  $$StudentRelationsTableTableTableManager get studentRelationsTable =>
      $$StudentRelationsTableTableTableManager(_db, _db.studentRelationsTable);
  $$GradeEntriesTableTableTableManager get gradeEntriesTable =>
      $$GradeEntriesTableTableTableManager(_db, _db.gradeEntriesTable);
  $$MaterialLogsTableTableTableManager get materialLogsTable =>
      $$MaterialLogsTableTableTableManager(_db, _db.materialLogsTable);
  $$HomeworkLogsTableTableTableManager get homeworkLogsTable =>
      $$HomeworkLogsTableTableTableManager(_db, _db.homeworkLogsTable);
  $$LessonResourcesTableTableTableManager get lessonResourcesTable =>
      $$LessonResourcesTableTableTableManager(_db, _db.lessonResourcesTable);
  $$LessonReviewsTableTableTableManager get lessonReviewsTable =>
      $$LessonReviewsTableTableTableManager(_db, _db.lessonReviewsTable);
  $$LessonSlotsTableTableTableManager get lessonSlotsTable =>
      $$LessonSlotsTableTableTableManager(_db, _db.lessonSlotsTable);
  $$ListsTableTableTableManager get listsTable =>
      $$ListsTableTableTableManager(_db, _db.listsTable);
  $$ListItemsTableTableTableManager get listItemsTable =>
      $$ListItemsTableTableTableManager(_db, _db.listItemsTable);
  $$NotesTableTableTableManager get notesTable =>
      $$NotesTableTableTableManager(_db, _db.notesTable);
  $$SeatingPlansTableTableTableManager get seatingPlansTable =>
      $$SeatingPlansTableTableTableManager(_db, _db.seatingPlansTable);
  $$SeatingPlanPositionsTableTableTableManager get seatingPlanPositionsTable =>
      $$SeatingPlanPositionsTableTableTableManager(
        _db,
        _db.seatingPlanPositionsTable,
      );
  $$SessionsTableTableTableManager get sessionsTable =>
      $$SessionsTableTableTableManager(_db, _db.sessionsTable);
  $$TimeframesTableTableTableManager get timeframesTable =>
      $$TimeframesTableTableTableManager(_db, _db.timeframesTable);
  $$TimeframeGradesTableTableTableManager get timeframeGradesTable =>
      $$TimeframeGradesTableTableTableManager(_db, _db.timeframeGradesTable);
}
