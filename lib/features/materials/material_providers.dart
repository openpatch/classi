import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../exams/exam_providers.dart';
import '../exams/typst/typst_service.dart';
import 'material_repository.dart';
import 'material_settings.dart';
import 'teaching_unit.dart';

final materialSettingsStoreProvider = Provider<MaterialSettingsStore>(
  (ref) => MaterialSettingsStore(),
);

/// The folder with the teacher's own material on this computer, or `null`
/// while none is set. Invalidate after changing it.
final materialRootProvider = FutureProvider<String?>(
  (ref) => ref.watch(materialSettingsStoreProvider).root(),
);

final lessonMaterialRepositoryProvider = Provider<LessonMaterialRepository>(
  (ref) => LessonMaterialRepository(ref.watch(databaseProvider)),
);

final lessonResourcesProvider = StreamProvider.autoDispose
    .family<List<LessonResource>, (int, DateTime)>(
      (ref, key) => ref
          .watch(lessonMaterialRepositoryProvider)
          .watchResources(key.$1, key.$2),
    );

final unitFoldersProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  final root = await ref.watch(materialRootProvider.future);
  return root == null ? const [] : findUnitFolders(root);
});

final teachingUnitReaderProvider = FutureProvider<TeachingUnitReader?>((
  ref,
) async {
  final root = await ref.watch(materialRootProvider.future);
  final binary = await ref.watch(typstBinaryPathProvider.future);
  return root == null
      ? null
      : TeachingUnitReader(
          root: root,
          typst: TypstService(configuredBinary: binary),
        );
});

final teachingUnitProvider = FutureProvider.autoDispose
    .family<TeachingUnit, String>((ref, path) async {
      final reader = await ref.watch(teachingUnitReaderProvider.future);
      return reader!.read(path);
    });
