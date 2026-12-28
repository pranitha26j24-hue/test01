import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class SecurityService {
  SecurityService._();

  static final Random _random = Random.secure();

  static String generateSalt({int length = 16}) {
    final bytes = List<int>.generate(length, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Stretched salted SHA-256 hash so raw passwords are never persisted.
  static String hashPassword(String password, String salt) {
    List<int> bytes = utf8.encode('$salt::$password::notilingo-v1');
    for (int i = 0; i < 64; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64UrlEncode(bytes);
  }

  /// Constant-time string comparison to reduce timing leaks.
  static bool verifyPassword(String password, String salt, String expectedHash) {
    final candidate = hashPassword(password, salt);
    if (candidate.length != expectedHash.length) return false;
    var diff = 0;
    for (int i = 0; i < candidate.length; i++) {
      diff |= candidate.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String generateResetCode() {
    final code = 100000 + _random.nextInt(900000);
    return code.toString();
  }

  static String generateId(String prefix) {
    final ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final rand = _random.nextInt(0xFFFFF).toRadixString(36);
    return '${prefix}_${ts}_$rand';
  }

  static String? validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your email address';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10 || digits.length > 13) {
      return 'Enter a valid 10–13 digit mobile number';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final v = value ?? '';
    if (v.length < 6) return 'Password must be at least 6 characters';
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(v);
    final hasDigit = RegExp(r'[0-9]').hasMatch(v);
    if (!hasLetter || !hasDigit) {
      return 'Use both letters and numbers for stronger security';
    }
    return null;
  }

  static int passwordStrengthScore(String password) {
    var score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return score.clamp(0, 4);
  }
}
