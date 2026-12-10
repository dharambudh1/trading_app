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
        let style: UIUserInterfaceStyle
        switch themeMode {
        case "dark":
          style = .dark
        case "light":
          style = .light
        default:
          style = .unspecified
        }

        DispatchQueue.main.async {
          for scene in UIApplication.shared.connectedScenes {
            if let windowScene = scene as? UIWindowScene {
              for window in windowScene.windows {
                window.overrideUserInterfaceStyle = style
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
