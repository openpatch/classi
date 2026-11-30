import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;

import '../../../core/storage/database_path_service.dart';

/// Largest file the library accepts. Files are encrypted in memory, so this
/// keeps a phone from running out of it.
const int maxAttachmentBytes = 100 * 1024 * 1024;

/// A file written by [AttachmentStore.put]: the hash it is stored under and
/// the key that decrypts it. Both go into the attachment's database row.
class StoredAttachmentFile {
  const StoredAttachmentFile({required this.sha256, required this.key});

  final String sha256;

  /// Base64 AES-256-GCM key.
  final String key;
}

/// Attachments stored encrypted next to the library, in the same documents
/// folder as the exam PDFs, so backups and restores carry them along.
///
/// Every file gets its own random AES-256-GCM key; the key lives only in the
/// encrypted database. A file on disk is
/// `magic (4) | nonce (12) | ciphertext | MAC (16)` and is named after the
/// SHA-256 of exactly those bytes, so a damaged or swapped file is caught
/// before it is decrypted, and the MAC catches the rest.
class AttachmentStore {
  AttachmentStore(this.databasePath);

  final String databasePath;

  static const String extension = 'enc';
  static const List<int> _magic = [0x43, 0x4C, 0x41, 0x31]; // "CLA1"
  static const int _nonceBytes = 12;
  static const int _macBytes = 16;

  Directory get directory =>
      Directory(DatabasePathService.documentsDirectoryFor(databasePath));

  File fileFor(String sha256) =>
      File(p.join(directory.path, '$sha256.$extension'));

  /// Encrypts [plain] under a fresh key and stores it. Writing is atomic: a
  /// partial file is never visible under its final name.
  Future<StoredAttachmentFile> put(Uint8List plain) async {
    if (plain.length > maxAttachmentBytes) {
      throw AttachmentTooLargeException(plain.length);
    }
    final (:bytes, :key) = await Isolate.run(() => _encrypt(plain));
    final hash = sha256.convert(bytes).toString();
    final target = fileFor(hash);
    if (!await target.exists()) {
      await directory.create(recursive: true);
      final temp = File('${target.path}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(target.path);
    }
    return StoredAttachmentFile(sha256: hash, key: base64Encode(key));
  }

  /// The decrypted content of the file stored under [hash], or `null` when it
  /// is missing (not synced to this device yet), damaged, or does not match
  /// [key].
  Future<Uint8List?> read({required String hash, required String key}) async {
    final file = fileFor(hash);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    if (sha256.convert(bytes).toString() != hash) return null;
    final List<int> keyBytes;
    try {
      keyBytes = base64Decode(key);
    } on FormatException {
      return null;
    }
    return Isolate.run(() => _decrypt(bytes, keyBytes));
  }

  static Future<({Uint8List bytes, List<int> key})> _encrypt(
    Uint8List plain,
  ) async {
    final random = Random.secure();
    final key = List<int>.generate(32, (_) => random.nextInt(256));
    final nonce = List<int>.generate(_nonceBytes, (_) => random.nextInt(256));
    final box = await AesGcm.with256bits().encrypt(
      plain,
      secretKey: SecretKey(key),
      nonce: nonce,
    );
    final out = BytesBuilder(copy: false)
      ..add(_magic)
      ..add(box.nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    return (bytes: out.takeBytes(), key: key);
  }

  static Future<Uint8List?> _decrypt(Uint8List bytes, List<int> key) async {
    const header = 4 + _nonceBytes;
    if (bytes.length < header + _macBytes) return null;
    for (var i = 0; i < _magic.length; i++) {
      if (bytes[i] != _magic[i]) return null;
    }
    final box = SecretBox(
      Uint8List.sublistView(bytes, header, bytes.length - _macBytes),
      nonce: Uint8List.sublistView(bytes, 4, header),
      mac: Mac(Uint8List.sublistView(bytes, bytes.length - _macBytes)),
    );
    try {
      final plain = await AesGcm.with256bits().decrypt(
        box,
        secretKey: SecretKey(key),
      );
      return Uint8List.fromList(plain);
    } on SecretBoxAuthenticationError {
      return null;
    }
  }
}

class AttachmentTooLargeException implements Exception {
  const AttachmentTooLargeException(this.sizeBytes);

  final int sizeBytes;

  @override
  String toString() =>
      'AttachmentTooLargeException: $sizeBytes bytes '
      '(limit $maxAttachmentBytes)';
}
