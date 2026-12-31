import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// Computes and verifies SHA-256 hashes for evidence integrity checks.
class HashService {
  /// Computes the SHA-256 hex digest of raw image bytes combined with a
  /// small metadata salt (evidence id + timestamp) so that two visually
  /// identical images captured at different times never collide.
  String computeHash({
    required Uint8List bytes,
    required String salt,
  }) {
    final saltedBytes = Uint8List.fromList([...bytes, ...utf8.encode(salt)]);
    final digest = sha256.convert(saltedBytes);
    return digest.toString();
  }

  /// Re-derives the hash from the same bytes/salt and compares against the
  /// hash stored on the evidence record. Returns true if they still match.
  bool verify({
    required Uint8List bytes,
    required String salt,
    required String expectedHash,
  }) {
    final recomputed = computeHash(bytes: bytes, salt: salt);
    return recomputed == expectedHash;
  }
}
