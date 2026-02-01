import 'package:crypto/crypto.dart';
import 'dart:convert';

class PinService {
  // Convert PIN to SHA256 hash
  static String hash(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Verify PIN
  static bool verify(String pin, String storedHash) {
    return hash(pin) == storedHash;
  }
}
