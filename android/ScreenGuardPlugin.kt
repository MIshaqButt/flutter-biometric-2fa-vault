package com.mishaqbutt.biometric_2fa_vault

import android.app.Activity
import android.view.WindowManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Reference Android Kotlin handler for `flutter_biometric_2fa_vault/screen_guard`.
 * Enables/disables FLAG_SECURE to block screenshots and OS recents previews.
 */
class ScreenGuardPlugin(private val activity: Activity) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "setSecureScreen") {
            val enabled = call.argument<Boolean>("enabled") ?: false
            if (enabled) {
                activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
            result.success(enabled)
        } else {
            result.notImplemented()
        }
    }
}
