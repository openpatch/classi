import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/widgets/material_compat.dart';
import 'avatar_designer_screen.dart';

class AvatarDesignerApp extends StatelessWidget {
  const AvatarDesignerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => 'avatar_designer_title'.tr(),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: appLocalizationDelegates(context),
      builder: (context, child) => legacyMaterialBridge(child),
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3D5AFE),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF3D5AFE),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const AvatarDesignerScreen(),
    );
  }
}
