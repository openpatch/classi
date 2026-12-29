/// Indexes for every foreign key and date column the app filters on.
///
/// Until schema version 25 the database had no indexes at all, so every lookup
/// by group, by student or by date was a full table scan, and every cascading
/// delete scanned each child table. The statements are `IF NOT EXISTS` and are
/// run both from `onCreate` (fresh libraries) and from the version 25 migration
/// step (existing ones), so the two paths cannot drift apart.
///
/// Naming: `idx_<table>_<columns>`.
const List<String> databaseIndexStatements = [
  // Students are always read through their group.
  'CREATE INDEX IF NOT EXISTS idx_students_group_id '
      'ON students_table (group_id)',

  // A WebUntis attendance sync looks students up by their WebUntis id.
  'CREATE INDEX IF NOT EXISTS idx_students_webuntis_student_id '
      'ON students_table (webuntis_student_id)',

  // Groups are listed per school year.
  'CREATE INDEX IF NOT EXISTS idx_groups_school_year_id '
      'ON groups_table (school_year_id)',

  // Grade entries are read per student, per day, and aggregated per category.
  'CREATE INDEX IF NOT EXISTS idx_grade_entries_student_id_date '
      'ON grade_entries_table (student_id, date)',
  'CREATE INDEX IF NOT EXISTS idx_grade_entries_date '
      'ON grade_entries_table (date)',
  'CREATE INDEX IF NOT EXISTS idx_grade_entries_category_id '
      'ON grade_entries_table (category_id)',

  // The three participation logs are all read by (student, date) and swept by
  // date range for a timeframe.
  'CREATE INDEX IF NOT EXISTS idx_attendance_logs_student_id_date '
      'ON attendance_logs_table (student_id, date)',
  'CREATE INDEX IF NOT EXISTS idx_attendance_logs_student_id_date_period '
      'ON attendance_logs_table (student_id, date, period_start)',
  'CREATE INDEX IF NOT EXISTS idx_attendance_logs_date '
      'ON attendance_logs_table (date)',
  'CREATE INDEX IF NOT EXISTS idx_homework_logs_student_id_date '
      'ON homework_logs_table (student_id, date)',
  'CREATE INDEX IF NOT EXISTS idx_homework_logs_student_id_date_period '
      'ON homework_logs_table (student_id, date, period_start)',
  'CREATE INDEX IF NOT EXISTS idx_homework_logs_date '
      'ON homework_logs_table (date)',
  'CREATE INDEX IF NOT EXISTS idx_material_logs_student_id_date '
      'ON material_logs_table (student_id, date)',
  'CREATE INDEX IF NOT EXISTS idx_material_logs_student_id_date_period '
      'ON material_logs_table (student_id, date, period_start)',
  'CREATE INDEX IF NOT EXISTS idx_material_logs_date '
      'ON material_logs_table (date)',

  // Exams are listed per group; their rows are read per exam.
  'CREATE INDEX IF NOT EXISTS idx_exams_group_id_date '
      'ON exams_table (group_id, date)',
  'CREATE INDEX IF NOT EXISTS idx_exam_expectations_exam_id '
      'ON exam_expectations_table (exam_id, sort_order)',
  'CREATE INDEX IF NOT EXISTS idx_exam_participants_exam_id '
      'ON exam_participants_table (exam_id)',
  'CREATE INDEX IF NOT EXISTS idx_exam_scores_exam_id_student_id '
      'ON exam_scores_table (exam_id, student_id)',
  'CREATE INDEX IF NOT EXISTS idx_exam_scores_student_id '
      'ON exam_scores_table (student_id)',
  // An exam owns at most one grade entry per student.
  'CREATE UNIQUE INDEX IF NOT EXISTS idx_grade_entries_exam_id_student_id '
      'ON grade_entries_table (exam_id, student_id) WHERE exam_id IS NOT NULL',

  // Sessions drive the timetable and lesson mode.
  'CREATE INDEX IF NOT EXISTS idx_sessions_group_id_date '
      'ON sessions_table (group_id, date)',

  // The weekly timetable reads every group's slots.
  'CREATE INDEX IF NOT EXISTS idx_lesson_slots_group_id '
      'ON lesson_slots_table (group_id)',

  // Links and textbook passages are listed per lesson day of a group. Reviews
  // are found through their unique key.
  'CREATE INDEX IF NOT EXISTS idx_lesson_resources_group_id_lesson_date '
      'ON lesson_resources_table (group_id, lesson_date)',

  // Notes and checklists filter by group.
  'CREATE INDEX IF NOT EXISTS idx_notes_group_id ON notes_table (group_id)',
  'CREATE INDEX IF NOT EXISTS idx_notes_student_id ON notes_table (student_id)',
  'CREATE INDEX IF NOT EXISTS idx_lists_group_id ON lists_table (group_id)',
  'CREATE INDEX IF NOT EXISTS idx_list_items_list_id '
      'ON list_items_table (list_id)',
  'CREATE INDEX IF NOT EXISTS idx_list_items_student_id '
      'ON list_items_table (student_id)',

  // Seating plans.
  'CREATE INDEX IF NOT EXISTS idx_seating_plans_group_id '
      'ON seating_plans_table (group_id)',
  'CREATE INDEX IF NOT EXISTS idx_seating_plan_positions_plan_id '
      'ON seating_plan_positions_table (seating_plan_id)',
  'CREATE INDEX IF NOT EXISTS idx_seating_plan_positions_student_id '
      'ON seating_plan_positions_table (student_id)',

  // Seating rules are read for a whole group through their students.
  'CREATE INDEX IF NOT EXISTS idx_student_relations_student_a_id '
      'ON student_relations_table (student_a_id)',
  'CREATE INDEX IF NOT EXISTS idx_student_relations_student_b_id '
      'ON student_relations_table (student_b_id)',

  // Timeframes hang off a school year, their grades off a timeframe.
  'CREATE INDEX IF NOT EXISTS idx_timeframes_school_year_id '
      'ON timeframes_table (school_year_id)',
  'CREATE INDEX IF NOT EXISTS idx_timeframe_grades_timeframe_id '
      'ON timeframe_grades_table (timeframe_id)',
  'CREATE INDEX IF NOT EXISTS idx_timeframe_grades_student_id '
      'ON timeframe_grades_table (student_id)',

  // Files are listed per group, per student, and per lesson day of a group.
  'CREATE INDEX IF NOT EXISTS idx_attachments_group_id_lesson_date '
      'ON attachments_table (group_id, lesson_date)',
  'CREATE INDEX IF NOT EXISTS idx_attachments_student_id '
      'ON attachments_table (student_id)',
];
