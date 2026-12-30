import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/theme/app_ui.dart';
import '../../../shared/widgets/content_constraints.dart';
import '../data/attachment_repository.dart';
import 'attachment_list.dart';

/// Files of the library that belong to no group or student.
class FilesScreen extends StatelessWidget {
  const FilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('attachments_general'.tr())),
      body: ContentConstraints(
        child: SingleChildScrollView(
          padding: screenPadding(context),
          child: const AttachmentsCard(scope: GeneralAttachments()),
        ),
      ),
    );
  }
}
