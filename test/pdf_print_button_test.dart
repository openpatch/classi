import 'dart:io';

import 'package:classi/shared/widgets/material_compat.dart';
import 'package:classi/shared/widgets/pdf_print_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_translation_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'prints original bytes, allows cancellation and reports read errors',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      const channel = MethodChannel('net.nfet.printing');
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return 1;
      });
      final bytes = Uint8List.fromList('%PDF-test'.codeUnits);
      var fail = false;
      await tester.pumpWidget(
        EasyLocalization(
          assetLoader: const TestTranslationLoader(),
          supportedLocales: const [Locale('en')],
          path: 'assets/translations',
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: appLocalizationDelegates(context),
              home: Scaffold(
                appBar: AppBar(
                  actions: [
                    PdfPrintButton(
                      name: 'Exam.pdf',
                      loadBytes: () {
                        if (fail) throw const FileSystemException();
                        return bytes;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final print = find.byTooltip('Print PDF');
      await tester.tap(print);
      await tester.pump();
      expect(calls.single.method, 'printPdf');
      final args = calls.single.arguments as Map;
      expect(args['name'], 'Exam.pdf');
      expect(args['dynamic'], false);
      expect(
        tester.widget<IconButton>(find.byType(IconButton)).onPressed,
        isNull,
      );

      Future<ByteData?> respond(String method, Map arguments) =>
          messenger.handlePlatformMessage(
            channel.name,
            channel.codec.encodeMethodCall(MethodCall(method, arguments)),
            null,
          );
      // Apple platforms return data through native FFI outside the channel.
      if (!Platform.isMacOS && !Platform.isIOS) {
        final reply = await respond('onLayout', args);
        expect(channel.codec.decodeEnvelope(reply!), bytes);
      }
      await respond('onCompleted', {'job': args['job'], 'completed': false});
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      fail = true;
      await tester.tap(print);
      await tester.pumpAndSettle();
      expect(find.text('Could not print the PDF.'), findsOneWidget);
      expect(calls, hasLength(1));
    },
  );
}
