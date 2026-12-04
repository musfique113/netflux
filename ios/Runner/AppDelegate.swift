import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var activeUrls: [String: URL] = [:]

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NetfluxMediaSource") {
      let channel = FlutterMethodChannel(
        name: "netflux/media_source",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "createBookmark":
          guard let args = call.arguments as? [String: Any],
                let path = args["path"] as? String else {
            result(nil)
            return
          }
          let url = URL(fileURLWithPath: path)
          let started = url.startAccessingSecurityScopedResource()
          if started {
            self?.activeUrls[url.path] = url
          }
          if let data = try? url.bookmarkData(
            options: [.minimalBookmark],
            includingResourceValuesForKeys: nil,
            relativeTo: nil
          ) {
            result(data.base64EncodedString())
          } else {
            result(nil)
          }
        case "resolveBookmark":
          guard let args = call.arguments as? [String: Any],
                let encoded = args["bookmark"] as? String,
                let data = Data(base64Encoded: encoded) else {
            result(nil)
            return
          }
          do {
            var isStale = false
            let url = try URL(
              resolvingBookmarkData: data,
              options: [],
              relativeTo: nil,
              bookmarkDataIsStale: &isStale
            )
            let granted = url.startAccessingSecurityScopedResource()
            if granted {
              self?.activeUrls[url.path] = url
            }
            var refreshed: String? = nil
            if isStale, let newData = try? url.bookmarkData(
              options: [.minimalBookmark],
              includingResourceValuesForKeys: nil,
              relativeTo: nil
            ) {
              refreshed = newData.base64EncodedString()
            }
            result([
              "path": url.path,
              "granted": granted || FileManager.default.isReadableFile(atPath: url.path),
              "stale": isStale,
              "bookmark": refreshed as Any
            ])
          } catch {
            result(["granted": false, "stale": false])
          }
        case "stopAccessing":
          if let args = call.arguments as? [String: Any],
             let path = args["path"] as? String,
             let url = self?.activeUrls.removeValue(forKey: path) {
            url.stopAccessingSecurityScopedResource()
          }
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }
}
