import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';

class VoiceResult {
  final bool ok;
  final String message;
  final String text;
  final bool fallback;

  const VoiceResult({
    required this.ok,
    required this.message,
    this.text = '',
    this.fallback = false,
  });
}

class PlatformBridge {
  PlatformBridge._();

  static const MethodChannel _dbChannel = MethodChannel('com.notilingo.notilingo/db');
  static const MethodChannel _voiceChannel = MethodChannel('com.notilingo.notilingo/voice');
  static const MethodChannel _filesChannel = MethodChannel('com.notilingo.notilingo/files');
  static const MethodChannel _notifyChannel = MethodChannel('com.notilingo.notilingo/notifications');

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // --- SQLite bridge (Android native SQLiteOpenHelper) ---

  static Future<bool> dbInit() async {
    if (!_isAndroid) return false;
    try {
      final res = await _dbChannel.invokeMethod<bool>('init');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<List<Map<String, Object?>>> dbQuery(
    String sql, [
    List<Object?>? args,
  ]) async {
    final res = await _dbChannel.invokeMethod<List<Object?>>('query', {
      'sql': sql,
      'args': args,
    });
    if (res == null) return [];
    return res.map((e) {
      final m = (e as Map).cast<String, Object?>();
      return Map<String, Object?>.from(m);
    }).toList();
  }

  static Future<int> dbInsert(String table, Map<String, Object?> values) async {
    final res = await _dbChannel.invokeMethod<int>('insert', {
      'table': table,
      'values': values,
    });
    return res ?? 0;
  }

  static Future<int> dbUpdate(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final res = await _dbChannel.invokeMethod<int>('update', {
      'table': table,
      'values': values,
      'where': where,
      'whereArgs': whereArgs,
    });
    return res ?? 0;
  }

  static Future<int> dbDelete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final res = await _dbChannel.invokeMethod<int>('delete', {
      'table': table,
      'where': where,
      'whereArgs': whereArgs,
    });
    return res ?? 0;
  }

  // --- Voice (TTS & Speech Recognition) ---

  static Future<VoiceResult> speakText(String text, String localeTag) async {
    if (!_isAndroid) {
      return VoiceResult(
        ok: true,
        fallback: true,
        message: 'Read-aloud preview ready ($localeTag) — audio plays on Android device.',
      );
    }
    try {
      final res = await _voiceChannel.invokeMapMethod<String, Object?>('speak', {
        'text': text,
        'language': localeTag,
      });
      return VoiceResult(
        ok: res?['ok'] == true,
        fallback: res?['fallback'] == true,
        message: res?['message']?.toString() ?? 'Speaking',
      );
    } catch (e) {
      return VoiceResult(ok: false, message: 'Voice output unavailable: $e');
    }
  }

  static Future<void> stopSpeaking() async {
    if (!_isAndroid) return;
    try {
      await _voiceChannel.invokeMethod('stop');
    } catch (_) {}
  }

  static Future<VoiceResult> listenSpeech(String localeTag) async {
    if (!_isAndroid) {
      return const VoiceResult(
        ok: false,
        message: 'Microphone input requires an Android device. Use the text box below to translate.',
      );
    }
    try {
      final res = await _voiceChannel.invokeMapMethod<String, Object?>('listen', {
        'language': localeTag,
      });
      return VoiceResult(
        ok: res?['ok'] == true,
        text: res?['text']?.toString() ?? '',
        message: res?['message']?.toString() ?? '',
      );
    } catch (e) {
      return VoiceResult(ok: false, message: 'Voice input unavailable: $e');
    }
  }

  // --- Document & Image picker ---

  static Future<PickedAttachment?> pickAttachment(String type) async {
    if (!_isAndroid) return null;
    try {
      final res = await _filesChannel.invokeMapMethod<String, Object?>('pickFile', {
        'type': type,
      });
      if (res == null) return null;
      return PickedAttachment(
        name: res['name']?.toString() ?? 'attachment',
        path: res['path']?.toString() ?? '',
        mime: res['mime']?.toString() ?? 'application/octet-stream',
        size: (res['size'] is num) ? (res['size'] as num).toInt() : 0,
      );
    } catch (_) {
      return null;
    }
  }

  // --- Local system notification ---

  static Future<bool> showLocalNotification(String title, String body) async {
    if (!_isAndroid) return false;
    try {
      final res = await _notifyChannel.invokeMethod<bool>('show', {
        'title': title,
        'body': body,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
