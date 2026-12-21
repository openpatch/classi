import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Localization delegates for every `MaterialApp` in classi.
///
/// classi's own widgets come from `material_ui`, which looks up its own
/// [MaterialLocalizations]. easy_localization only adds the legacy
/// `flutter_localizations` delegates, so the `material_ui` ones are appended.
List<LocalizationsDelegate<dynamic>> appLocalizationDelegates(
  BuildContext context,
) => [
  ...context.localizationDelegates,
  ...GlobalMaterialLocalizations.delegates,
];

/// Wraps an app's content so widgets from packages that still import
/// `package:flutter/material.dart` (avatar_maker, table_calendar, printing,
/// updat, ...) see the app's theme and localizations.
///
/// Drop it once those packages have moved to `material_ui`.
Widget legacyMaterialBridge(Widget? child) =>
    // ignore: deprecated_member_use, temporary bridge until dependencies migrate
    MaterialUiCompatibilityBridge(child: child ?? const SizedBox.shrink());
