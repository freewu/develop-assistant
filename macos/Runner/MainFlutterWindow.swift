import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let externalLinkChannel = FlutterMethodChannel(
      name: "develop_assistant/external_link",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    externalLinkChannel.setMethodCallHandler { call, result in
      guard call.method == "open" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let uri = call.arguments as? String, let url = URL(string: uri) else {
        result(false)
        return
      }
      result(NSWorkspace.shared.open(url))
    }

    super.awakeFromNib()
  }
}
