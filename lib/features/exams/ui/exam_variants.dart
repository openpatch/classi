import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../data/exam_repository.dart';
import '../exam_providers.dart';
import 'exam_format.dart';

String _name(ExamSnapshot paper) =>
    paper.exam.variantName ?? 'variant_first'.tr();

String variantDescription(BuildContext context, ExamPapers papers, int id) {
  final active = papers.forStudent(id);
  final date = DateFormat.yMMMd(context.locale.toLanguageTag());
  return [
    '${_name(active)} · ${date.format(active.exam.date)}',
    for (final paper in papers.all)
      if (paper != active && paper.attendanceOf(id) != ExamAttendance.present)
        '${_name(paper)} · ${(paper.attendanceOf(id) == ExamAttendance.excused ? "exam_status_excused" : "exam_status_absent").tr()}',
  ].join(' · ');
}

enum _Mode { blank, copy, typst }

class VariantBar extends ConsumerWidget {
  const VariantBar({
    super.key,
    required this.papers,
    required this.students,
    required this.selected,
    required this.onSelect,
    required this.onImport,
  });
  final ExamPapers papers;
  final List<Student> students;
  final int selected;
  final ValueChanged<int> onSelect;
  final Future<bool> Function(int) onImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = papers.byId(selected) ?? papers.root;
    final pending = students.where((s) => papers.pending(s.id)).toList();
    final multiple = papers.all.length > 1;
    final date = DateFormat.yMMMd(context.locale.toLanguageTag());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              if (multiple) ...[
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: selected,
                    itemHeight: 64,
                    items: [
                      DropdownMenuItem(
                        value: 0,
                        child: Text('variant_all'.tr()),
                      ),
                      for (final paper in papers.all)
                        DropdownMenuItem(
                          value: paper.exam.id,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _name(paper),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'variant_summary'.tr(
                                  namedArgs: {
                                    'date': date.format(paper.exam.date),
                                    'count':
                                        '${papers.roster(paper.exam.id, students).length}',
                                    'points': formatPoints(
                                      context,
                                      paper.calculator.maxPoints,
                                    ),
                                  },
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (id) {
                      if (id != null) onSelect(id);
                    },
                  ),
                ),
                if (selected != 0)
                  IconButton(
                    tooltip: 'variant_manage'.tr(),
                    icon: const Icon(Icons.manage_accounts_outlined),
                    onPressed: () => _edit(context, ref, active, manage: true),
                  ),
                IconButton(
                  tooltip: 'variant_add'.tr(),
                  icon: const Icon(Icons.add),
                  onPressed: () => _edit(context, ref, active),
                ),
              ] else
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text('variant_add'.tr()),
                  onPressed: () => _edit(context, ref, active),
                ),
            ],
          ),
          if (pending.isNotEmpty)
            TextButton.icon(
              icon: const Icon(Icons.event_repeat),
              label: Text(
                'variant_schedule'.tr(
                  namedArgs: {'count': '${pending.length}'},
                ),
              ),
              onPressed: () => _edit(context, ref, active, makeup: pending),
            ),
        ],
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    ExamSnapshot source, {
    bool manage = false,
    List<Student>? makeup,
  }) async {
    final existing = papers.all.map(_name).toSet();
    var number = makeup == null ? papers.all.length + 1 : 1;
    String suggestion() => makeup == null
        ? 'variant_number'.tr(namedArgs: {'number': '$number'})
        : "${'variant_makeup'.tr()} $number";
    while (existing.contains(suggestion()) && number <= papers.all.length + 1) {
      number++;
    }
    final initial = manage ? _name(source) : suggestion();
    final selectedIds = {
      for (final student in makeup ?? <Student>[]) student.id,
    };
    var name = initial;
    var date = makeup == null ? source.exam.date : DateTime.now();
    var mode = _Mode.blank;
    final typst = ref.read(typstSupportedProvider);
    final candidates = manage
        ? students.where((s) => papers.forStudent(s.id) != source).toList()
        : students;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final valid =
              name.trim().isNotEmpty &&
              !papers.all.any(
                (p) => (!manage || p != source) && _name(p) == name.trim(),
              );
          return AlertDialog(
            title: Text(
              (manage
                      ? 'variant_manage'
                      : makeup != null
                      ? 'variant_makeup'
                      : 'variant_add')
                  .tr(),
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: initial,
                      onChanged: (v) => update(() => name = v),
                      decoration: InputDecoration(
                        labelText: 'variant_name'.tr(),
                        errorText: valid ? null : 'variant_unique'.tr(),
                      ),
                    ),
                    if (!manage) ...[
                      TextButton.icon(
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          DateFormat.yMMMd(
                            context.locale.toLanguageTag(),
                          ).format(date),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null && context.mounted) {
                            update(() => date = picked);
                          }
                        },
                      ),
                      DropdownButtonFormField<_Mode>(
                        initialValue: mode,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem(
                            value: _Mode.blank,
                            child: Text('variant_blank'.tr()),
                          ),
                          DropdownMenuItem(
                            value: _Mode.copy,
                            child: Text(
                              'variant_copy'.tr(
                                namedArgs: {'name': _name(source)},
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (typst)
                            DropdownMenuItem(
                              value: _Mode.typst,
                              child: Text('variant_typst'.tr()),
                            ),
                        ],
                        onChanged: (v) => update(() => mode = v!),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      'variant_move'.tr(
                        namedArgs: {'count': '${selectedIds.length}'},
                      ),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      'variant_move_hint'.tr(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (!manage && makeup == null)
                      Wrap(
                        children: [
                          for (final random in [false, true])
                            TextButton(
                              onPressed: () => update(() {
                                final roster = papers.roster(
                                  source.exam.id,
                                  students,
                                );
                                if (random) roster.shuffle();
                                selectedIds.clear();
                                for (var i = 1; i < roster.length; i += 2) {
                                  selectedIds.add(roster[i].id);
                                }
                              }),
                              child: Text(
                                (random
                                        ? 'variant_random'
                                        : 'variant_alternate')
                                    .tr(),
                              ),
                            ),
                        ],
                      ),
                    for (final student in candidates)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: selectedIds.contains(student.id),
                        title: Text(studentName(student)),
                        subtitle: Text(
                          [
                            _name(papers.forStudent(student.id)),
                            if (papers
                                .forStudent(student.id)
                                .scoresOf(student.id)
                                .isNotEmpty)
                              'variant_points_entered'.tr(),
                            if (papers.pending(student.id))
                              'variant_makeup'.tr(),
                          ].join(' · '),
                        ),
                        onChanged: (v) => update(() {
                          if (v!) {
                            selectedIds.add(student.id);
                          } else {
                            selectedIds.remove(student.id);
                          }
                        }),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('cancel'.tr()),
              ),
              FilledButton(
                onPressed: valid ? () => Navigator.pop(context, true) : null,
                child: Text('save'.tr()),
              ),
            ],
          );
        },
      ),
    );
    if (saved != true || !context.mounted) return;
    final repo = ref.read(examRepositoryProvider);
    if (manage) {
      await repo.renameVariant(source.exam.id, name);
      await repo.assignStudents(source.exam.id, selectedIds);
      return;
    }
    final id = await repo.createVariant(
      sourceId: source.exam.id,
      name: name,
      date: date,
      duplicate: mode == _Mode.copy,
      studentIds: mode == _Mode.typst ? {} : selectedIds,
    );
    if (mode == _Mode.typst) {
      if (!await onImport(id)) {
        await repo.deleteExam(id);
        return;
      }
      await repo.assignStudents(id, selectedIds);
    }
    onSelect(id);
  }
}
