import 'dart:convert';
import 'package:crypto/crypto.dart';

class HashService {
  // Convert PIN to SHA-256 hash
  static String hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Verify PIN against stored hash
  static bool verifyPin(String pin, String hash) {
    return hashPin(pin) == hash;
  }
}
