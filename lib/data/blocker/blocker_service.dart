import 'package:flutter/services.dart';

class BlockerService {

  static const _channel = MethodChannel('quiethours/blocker');

  static Future<void> enableDnd() async {
    try {
      await _channel.invokeMethod('enableDnd');

    } catch (e) {

    }
  }

  static Future<void> disableDnd() async {
    try {
      await _channel.invokeMethod('disableDnd');

    } catch (e) {

    }
  }

  static Future<bool> isDndPermissionGranted() async {
    try {
      final result = await _channel.invokeMethod<bool>('isDndPermissionGranted',
      );

      return result ?? false;

    } catch (e) {
      return false;
    }
  }

  static Future<void> openDndSettings() async {
    try {
      await _channel.invokeMethod('openDndSettings');

    } catch (e) {
      
    }

  }
}