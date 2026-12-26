import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController

    // The app draws the bar of the window. The library takes the one of the Mac
    // off too, but later, when the window has its size: each time, the window
    // would lose the height of that bar, and be kept without it.
    self.titleVisibility = .hidden
    self.titlebarAppearsTransparent = true
    self.styleMask.insert(.fullSizeContentView)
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
