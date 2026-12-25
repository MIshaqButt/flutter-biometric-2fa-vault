import UIKit
import Flutter

/// Reference iOS Swift handler for `flutter_biometric_2fa_vault/screen_guard`.
/// Attaches a secure text-layer shield / blur overlay during app-switcher transitions.
final class ScreenGuardPlugin: NSObject {
    private var secureField: UITextField?

    func register(with messenger: FlutterBinaryMessenger, window: UIWindow) {
        let channel = FlutterMethodChannel(
            name: "flutter_biometric_2fa_vault/screen_guard",
            binaryMessenger: messenger
        )
        channel.setMethodCallHandler { [weak self] call, result in
            guard call.method == "setSecureScreen",
                  let args = call.arguments as? [String: Any],
                  let enabled = args["enabled"] as? Bool else {
                result(FlutterMethodNotImplemented)
                return
            }
            self?.setSecureScreen(enabled: enabled, window: window)
            result(enabled)
        }
    }

    private func setSecureScreen(enabled: Bool, window: UIWindow) {
        if enabled {
            if secureField == nil {
                let field = UITextField()
                field.isSecureTextEntry = true
                field.isUserInteractionEnabled = false
                window.addSubview(field)
                window.layer.superlayer?.addSublayer(field.layer)
                field.layer.sublayers?.last?.addSublayer(window.layer)
                secureField = field
            }
        } else {
            secureField?.isSecureTextEntry = false
        }
    }
}
