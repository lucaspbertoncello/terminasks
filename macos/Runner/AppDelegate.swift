import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  // The selectors of the system, such as paste:, reach a text field that
  // Flutter keeps hidden, and not the one that the person sees.
  @IBAction func editText(_ item: NSMenuItem) {
    guard let name = item.identifier?.rawValue,
      let controller = mainFlutterWindow?.contentViewController as? FlutterViewController
    else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "terminasks/menu",
      binaryMessenger: controller.engine.binaryMessenger)
    channel.invokeMethod(name, arguments: nil)
  }
}
