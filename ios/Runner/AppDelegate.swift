import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var systemUiChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SystemUiSyncPlugin") {
      let channel = FlutterMethodChannel(
        name: "com.zero21.trading_app/system_ui",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { call, result in
        guard call.method == "applySystemUi" else {
          result(FlutterMethodNotImplemented)
          return
        }

        let args = call.arguments as? [String: Any]
        let themeMode = args?["themeMode"] as? String ?? "system"
        let isDark = args?["isDark"] as? Bool ?? false
        let navColorRaw = args?["navColor"] as? NSNumber
        let style: UIUserInterfaceStyle
        switch themeMode {
        case "dark":
          style = .dark
        case "light":
          style = .light
        default:
          style = .unspecified
        }

        let bgColor: UIColor
        if let argb = navColorRaw?.uint32Value {
          let a = CGFloat((argb >> 24) & 0xFF) / 255.0
          let r = CGFloat((argb >> 16) & 0xFF) / 255.0
          let g = CGFloat((argb >> 8) & 0xFF) / 255.0
          let b = CGFloat(argb & 0xFF) / 255.0
          bgColor = UIColor(red: r, green: g, blue: b, alpha: a)
        } else {
          bgColor = isDark
            ? UIColor(red: 9.0 / 255.0, green: 9.0 / 255.0, blue: 11.0 / 255.0, alpha: 1.0)
            : .white
        }

        DispatchQueue.main.async {
          for scene in UIApplication.shared.connectedScenes {
            if let windowScene = scene as? UIWindowScene {
              for window in windowScene.windows {
                window.overrideUserInterfaceStyle = style
                window.backgroundColor = bgColor
                window.rootViewController?.view.backgroundColor = bgColor
                window.rootViewController?.setNeedsStatusBarAppearanceUpdate()
              }
            }
          }
          result(nil)
        }
      }
      systemUiChannel = channel
    }
  }
}
