import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A second instance of the desktop runner, with no library or app router.
/// The parent owns its lifetime. Only the window role goes in the environment.
class DesktopWindow {
  static const roleKey = 'CLASSI_CHILD_WINDOW';
  static const _ready = 'classi-window-ready';
  static const _prefix = 'classi-window:';
  Process? _process;
  int _generation = 0;

  void send(Map<String, Object?> message) {
    _process?.stdin.writeln(jsonEncode(message));
  }

  Future<bool> open(
    String role,
    Map<String, Object?> payload, {
    Uint8List? source,
    void Function(Map<String, dynamic>)? onMessage,
    void Function()? onExit,
  }) async {
    close();
    final generation = _generation;
    try {
      final child = await Process.start(
        Platform.resolvedExecutable,
        const [],
        environment: {roleKey: role},
      );
      if (generation != _generation) {
        child.kill();
        return false;
      }
      _process = child;
      final ready = Completer<bool>();
      child.stderr.drain<void>();
      child.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            (line) {
              if (_process != child) return;
              if (line == _ready && !ready.isCompleted) ready.complete(true);
              if (onMessage != null && line.startsWith(_prefix)) {
                onMessage(
                  jsonDecode(line.substring(_prefix.length))
                      as Map<String, dynamic>,
                );
              }
            },
            onError: (Object _) {
              if (!ready.isCompleted) ready.complete(false);
            },
          );
      child.exitCode.then((_) {
        if (_process == child) {
          _process = null;
          if (ready.isCompleted) onExit?.call();
        }
        if (!ready.isCompleted) ready.complete(false);
      });
      child.stdin.done.catchError((Object _) {});
      // Bound the size of individual lines for full-size PDF attachments.
      if (source != null) {
        const chunk = 48 * 1024;
        for (var start = 0; start < source.length; start += chunk) {
          if (_process != child) return false;
          final end = (start + chunk).clamp(0, source.length);
          child.stdin.writeln(
            '@${base64Encode(Uint8List.sublistView(source, start, end))}',
          );
          await child.stdin.flush().timeout(const Duration(seconds: 15));
        }
      }
      child.stdin.writeln(jsonEncode(payload));
      final started = await ready.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () => false,
      );
      if (started && _process == child) return true;
    } on TimeoutException {
      // A runner that never reads its pipe must not trap the editor.
    } on IOException {
      // The caller can still offer the embedded viewer.
    }
    if (generation == _generation) close();
    return false;
  }

  void close() {
    _generation++;
    _process?.kill();
    _process = null;
  }

  /// Keep listening after the initial message. EOF means the parent is gone,
  /// including after a crash or a forced exit.
  static Future<Map<String, dynamic>> receive({
    void Function(Map<String, dynamic>)? onMessage,
  }) {
    final bytes = BytesBuilder(copy: false);
    final message = Completer<Map<String, dynamic>>();
    stdin
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          (line) {
            if (!message.isCompleted && line.startsWith('@')) {
              bytes.add(base64Decode(line.substring(1)));
              return;
            }
            final data = jsonDecode(line) as Map<String, dynamic>;
            if (!message.isCompleted) {
              if (bytes.isNotEmpty) data['source'] = bytes.takeBytes();
              message.complete(data);
            } else {
              onMessage?.call(data);
            }
          },
          onDone: () => exit(0),
          onError: (Object _) => exit(1),
        );
    return message.future;
  }

  static void reply(Map<String, Object?> data) =>
      stdout.writeln('$_prefix${jsonEncode(data)}');

  static void reportReady() => stdout.writeln(_ready);
}
