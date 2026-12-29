import 'package:barcode/barcode.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/database/app_database.dart';
import '../../shared/theme/app_ui.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/surface_list_tile.dart';
import '../exams/exam_providers.dart';
import 'material_providers.dart';
import 'unit_import_sheet.dart';

/// Links and textbook passages of a lesson day, and on desktop the way to
/// take over a whole unit from the material folder.
class LessonResourcesSection extends ConsumerWidget {
  const LessonResourcesSection({
    required this.groupId,
    required this.date,
    super.key,
  });

  final int groupId;
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resources =
        ref.watch(lessonResourcesProvider((groupId, date))).value ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final resource in resources)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.small),
            child: _ResourceTile(resource: resource),
          ),
        if (ref.watch(typstSupportedProvider))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () =>
                  showUnitImportSheet(context, groupId: groupId, date: date),
              icon: const Icon(Icons.drive_folder_upload_outlined),
              label: Text('unit_import'.tr()),
            ),
          ),
      ],
    );
  }
}

class _ResourceTile extends ConsumerWidget {
  const _ResourceTile({required this.resource});

  final LessonResource resource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = resource.url;
    return SurfaceListTile(
      leading: Icon(url == null ? Icons.menu_book_outlined : Icons.link),
      title: Text(resource.title),
      subtitle: url == null
          ? null
          : Text(url, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: url == null ? null : () => _open(context, url),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (url != null)
            IconButton(
              onPressed: () => showQrCode(context, resource.title, url),
              icon: const Icon(Icons.qr_code_2),
              tooltip: 'show_qr_code'.tr(),
            ),
          IconButton(
            onPressed: () => ref
                .read(lessonMaterialRepositoryProvider)
                .deleteResource(resource.id),
            icon: const Icon(Icons.close),
            tooltip: 'delete'.tr(),
          ),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      showErrorSnackBar(context, 'link_open_failed'.tr());
    }
  }
}

/// Shows [url] as a QR code large enough for a projector.
Future<void> showQrCode(BuildContext context, String title, String url) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final size = MediaQuery.sizeOf(context).shortestSide * 0.7;
      return Dialog(
        // Scanners need dark on light, whatever the theme.
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SvgPicture.string(
                  Barcode.qrCode().toSvg(
                    url,
                    width: 400,
                    height: 400,
                    drawText: false,
                  ),
                  width: size,
                  height: size,
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.black),
              ),
              Text(
                url,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87),
              ),
            ],
          ),
        ),
      );
    },
  );
}
