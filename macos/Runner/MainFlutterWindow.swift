import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    // Set up permissions method channel
    let channel = FlutterMethodChannel(
      name: "com.screenshot.app/permissions",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )

    channel.setMethodCallHandler { (call, result) in
      switch call.method {
      case "requestScreenCapturePermission":
        self.requestScreenCapturePermission(result: result)
      case "checkScreenCapturePermission":
        self.checkScreenCapturePermission(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
  }

  private func requestScreenCapturePermission(result: @escaping FlutterResult) {
    if #available(macOS 10.15, *) {
      let hasPermission = CGRequestScreenCaptureAccess()
      result(hasPermission)
    } else {
      result(true)
    }
  }

  private func checkScreenCapturePermission(result: @escaping FlutterResult) {
    if #available(macOS 10.15, *) {
      let hasPermission = CGPreflightScreenCaptureAccess()
      result(hasPermission)
    } else {
      result(true)
    }
  }
}
