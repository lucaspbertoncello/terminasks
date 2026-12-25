import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    // Where it was last closed; the first time, the whole usable screen.
    if !self.setFrameUsingName("terminasks"), let screen = NSScreen.main {
      self.setFrame(screen.visibleFrame, display: true)
    }
    self.setFrameAutosaveName("terminasks")

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
