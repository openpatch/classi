import 'dart:async';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart' show Printing;

/// Opens the system print dialog with the original PDF from the preview.
class PdfPrintButton extends StatefulWidget {
  const PdfPrintButton({
    required this.name,
    required this.loadBytes,
    super.key,
  });

  final String name;
  final FutureOr<Uint8List> Function() loadBytes;

  @override
  State<PdfPrintButton> createState() => _PdfPrintButtonState();
}

class _PdfPrintButtonState extends State<PdfPrintButton> {
  bool _printing = false;

  Future<void> _print() async {
    if (_printing) return;
    setState(() => _printing = true);
    try {
      final bytes = await widget.loadBytes();
      if (!mounted) return;
      await Printing.layoutPdf(
        name: widget.name,
        dynamicLayout: false,
        onLayout: (_) => bytes,
      );
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('pdf_print_failed'.tr())));
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'pdf_print'.tr(),
    icon: const Icon(Icons.print_outlined),
    onPressed: _printing ? null : _print,
  );
}
