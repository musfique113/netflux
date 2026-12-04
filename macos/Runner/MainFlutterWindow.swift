import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var activeUrls: [String: URL] = [:]

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    registerMediaSourceChannel(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }

  private func registerMediaSourceChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "netflux/media_source", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "createBookmark":
        guard let args = call.arguments as? [String: Any],
              let path = args["path"] as? String else {
          result(FlutterError(code: "INVALID_ARGS", message: "Missing path", details: nil))
          return
        }
        let url = URL(fileURLWithPath: path)
        do {
          let data = try url.bookmarkData(
            options: [.withSecurityScope],
            includingResourceValuesForKeys: nil,
            relativeTo: nil
          )
          self?.activeUrls[url.path] = url
          result(data.base64EncodedString())
        } catch {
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
            options: [.withSecurityScope],
            relativeTo: nil,
            bookmarkDataIsStale: &isStale
          )
          let granted = url.startAccessingSecurityScopedResource()
          if granted {
            self?.activeUrls[url.path] = url
          }
          var refreshed: String? = nil
          if isStale, let newData = try? url.bookmarkData(
            options: [.withSecurityScope],
            includingResourceValuesForKeys: nil,
            relativeTo: nil
          ) {
            refreshed = newData.base64EncodedString()
          }
          result([
            "path": url.path,
            "granted": granted,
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
