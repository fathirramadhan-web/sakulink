import 'package:flutter/services.dart';

class PlatformService {
  static const MethodChannel _channel =
      MethodChannel('com.fathir.sakulink/platform');

  Future<bool> openUrl(String url) async {
    try {
      final ok = await _channel.invokeMethod<bool>('openUrl', {'url': url});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  void listenForSharedIntent(void Function() onAvailable) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'sharedTextAvailable') {
        onAvailable();
      }
    });
  }

  Future<String?> consumeSharedText() async {
    try {
      return await _channel.invokeMethod<String>('consumeSharedText');
    } catch (_) {
      return null;
    }
  }

  Future<bool> createBackupFile(String fileName, String content) async {
    try {
      final ok = await _channel.invokeMethod<bool>('createBackupFile', {
        'fileName': fileName,
        'content': content,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<String?> openBackupFile() async {
    try {
      return await _channel.invokeMethod<String>('openBackupFile');
    } catch (_) {
      return null;
    }
  }

  Future<void> playTone(String kind, {required bool enabled}) async {
    if (!enabled) return;
    try {
      await _channel.invokeMethod('playCompanionTone', {'kind': kind});
    } catch (_) {}
  }

  Future<void> hapticLight({required bool enabled}) async {
    if (!enabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> hapticSelect({required bool enabled}) async {
    if (!enabled) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }
}
