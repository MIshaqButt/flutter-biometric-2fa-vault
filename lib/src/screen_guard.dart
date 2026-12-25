import 'package:flutter/services.dart';

/// Native MethodChannel bridge for OS-level screenshot & screen-recording protection.
///
/// Android: toggles `WindowManager.LayoutParams.FLAG_SECURE`.
/// iOS: toggles a secure text-layer shield & privacy overlay.
class NativeScreenGuard {
  const NativeScreenGuard({
    MethodChannel channel =
        const MethodChannel('flutter_biometric_2fa_vault/screen_guard'),
  }) : _channel = channel;

  final MethodChannel _channel;

  Future<bool> setSecureScreen(bool enabled) async {
    final result = await _channel.invokeMethod<bool>(
      'setSecureScreen',
      <String, Object>{'enabled': enabled},
    );
    return result ?? false;
  }
}
