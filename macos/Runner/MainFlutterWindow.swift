import Cocoa
import FlutterMacOS
import ServiceManagement

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    FolderAccess.register(messenger: flutterViewController.engine.binaryMessenger)
    SystemIntegration.register(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

/// Native side of lib/core/platform/folder_access.dart: keeps the sandbox access to the watch
/// folder across app starts with a security-scoped bookmark.
enum FolderAccess {
  private static let bookmarkKey = "watch_folder_bookmark"
  private static var activeURL: URL?

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "eventpics/folder_access", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard let path = call.arguments as? String else {
        result(FlutterError(code: "bad_arguments", message: "Path expected", details: nil))
        return
      }
      switch call.method {
      case "remember": result(remember(path))
      case "restore": result(restore(path))
      default: result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func remember(_ path: String) -> Bool {
    let url = URL(fileURLWithPath: path, isDirectory: true)
    // Fails without current access to the folder. The stored bookmark then stays as it is.
    guard let data = try? url.bookmarkData(options: .withSecurityScope) else { return false }
    UserDefaults.standard.set(data, forKey: bookmarkKey)
    return true
  }

  private static func restore(_ path: String) -> Bool {
    guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return false }
    var isStale = false
    // Bookmarks follow a moved folder, even into the trash. Only the chosen path counts.
    guard
      let url = try? URL(
        resolvingBookmarkData: data, options: .withSecurityScope, bookmarkDataIsStale: &isStale),
      url.standardizedFileURL.path == URL(fileURLWithPath: path).standardizedFileURL.path,
      url.startAccessingSecurityScopedResource()
    else { return false }
    activeURL?.stopAccessingSecurityScopedResource()
    activeURL = url
    return isStale ? remember(path) : true
  }
}

/// Native side of lib/core/platform/system_integration.dart.
enum SystemIntegration {
  private static var activity: NSObjectProtocol?

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "eventpics/system", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "setKeepAwake": result(setKeepAwake(call.arguments as? Bool ?? false))
      case "isAutostartEnabled": result(isAutostartEnabled())
      case "setAutostart": result(setAutostart(call.arguments as? Bool ?? false))
      default: result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Also keeps macOS from slowing down the app while its window is hidden (App Nap).
  private static func setKeepAwake(_ value: Bool) -> Bool {
    if value, activity == nil {
      activity = ProcessInfo.processInfo.beginActivity(
        options: [.userInitiated, .idleSystemSleepDisabled], reason: "Watching a folder for uploads")
    } else if !value, let current = activity {
      ProcessInfo.processInfo.endActivity(current)
      activity = nil
    }
    return value
  }

  private static func isAutostartEnabled() -> Bool? {
    guard #available(macOS 13.0, *) else { return nil }
    return SMAppService.mainApp.status == .enabled
  }

  private static func setAutostart(_ value: Bool) -> Bool? {
    guard #available(macOS 13.0, *) else { return nil }
    if value {
      try? SMAppService.mainApp.register()
      if SMAppService.mainApp.status == .requiresApproval {
        // Switched off in the system settings before. Only the user can allow it again there.
        SMAppService.openSystemSettingsLoginItems()
      }
    } else {
      try? SMAppService.mainApp.unregister()
    }
    return isAutostartEnabled()
  }
}
