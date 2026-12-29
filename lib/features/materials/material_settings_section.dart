import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../shared/utils/file_dialogs.dart';
import '../reviews/review_providers.dart';
import 'material_providers.dart';

/// Lets the teacher pick the material folder. Returns the chosen path.
Future<String?> chooseMaterialRoot(WidgetRef ref) async {
  final session = ref.read(appSessionProvider);
  final store = ref.read(materialSettingsStoreProvider);
  session.suspendBackgroundLock();
  final String? path;
  try {
    path = await pickDirectoryPath(
      dialogTitle: 'material_folder_choose'.tr(),
      initialDirectory: await store.root(),
    );
  } finally {
    session.resumeBackgroundLock();
  }
  if (path == null) return null;
  await store.setRoot(path);
  ref.invalidate(materialRootProvider);
  return path;
}

/// Where the teacher's own material lives on this computer (desktop only).
class MaterialSettingsSection extends ConsumerWidget {
  const MaterialSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final root = ref.watch(materialRootProvider).value;
    final export = ref.watch(reviewExportProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('material_folder_hint'.tr(), style: theme.textTheme.bodySmall),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.folder_open_outlined),
          title: Text(root ?? 'material_folder_none'.tr()),
          subtitle: export.hasError
              ? Text(
                  'review_export_failed'.tr(
                    namedArgs: {'error': '${export.error}'},
                  ),
                  style: TextStyle(color: theme.colorScheme.error),
                )
              : null,
        ),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => chooseMaterialRoot(ref),
              child: Text('material_folder_choose'.tr()),
            ),
            if (root != null)
              TextButton(
                onPressed: () async {
                  await ref.read(materialSettingsStoreProvider).setRoot(null);
                  ref.invalidate(materialRootProvider);
                },
                child: Text('material_folder_remove'.tr()),
              ),
          ],
        ),
      ],
    );
  }
}
