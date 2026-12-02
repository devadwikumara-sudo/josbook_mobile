import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "JosBookDownloads")
    let channel = FlutterMethodChannel(
      name: "josbook_mobile/downloads",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "savePdf",
            let arguments = call.arguments as? [String: Any],
            let fileName = arguments["fileName"] as? String,
            URL(fileURLWithPath: fileName).lastPathComponent == fileName,
            let typedData = arguments["bytes"] as? FlutterStandardTypedData else {
        result(FlutterError(code: "invalid_file", message: "Data PDF tidak valid.", details: nil))
        return
      }

      do {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let file = documents.appendingPathComponent(fileName)
        try typedData.data.write(to: file, options: .atomic)
        result(nil)
      } catch {
        result(FlutterError(code: "save_failed", message: "PDF gagal disimpan.", details: error.localizedDescription))
      }
    }
  }
}
