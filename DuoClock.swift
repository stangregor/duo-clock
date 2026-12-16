// DuoClock: shows ~/Library/Application Support/DuoClock/web/index.html as the desktop
// background on every screen, below the desktop icons, click-through.
// Set DUOCLOCK_DIR to use another folder.
import AppKit
import WebKit

let clockDir: URL = {
    if let dir = ProcessInfo.processInfo.environment["DUOCLOCK_DIR"], !dir.isEmpty {
        return URL(fileURLWithPath: (dir as NSString).expandingTildeInPath, isDirectory: true)
    }
    return URL(fileURLWithPath: NSHomeDirectory())
        .appendingPathComponent("Library/Application Support/DuoClock/web", isDirectory: true)
}()
let clockPage = clockDir.appendingPathComponent("index.html")

func log(_ s: String) {
    FileHandle.standardError.write("DuoClock: \(s)\n".data(using: .utf8)!)
}

final class ClockView: NSObject, WKNavigationDelegate {
    let window: NSWindow
    let web: WKWebView

    init(screen: NSScreen) {
        window = NSWindow(contentRect: screen.frame, styleMask: [.borderless],
                          backing: .buffered, defer: false)
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)))
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.ignoresMouseEvents = true
        window.isOpaque = true
        window.hasShadow = false
        window.backgroundColor = .black
        window.isReleasedWhenClosed = false
        window.title = "DuoClock"

        let cfg = WKWebViewConfiguration()
        cfg.suppressesIncrementalRendering = true
        web = WKWebView(frame: NSRect(origin: .zero, size: screen.frame.size), configuration: cfg)
        web.autoresizingMask = [.width, .height]
        web.setValue(false, forKey: "drawsBackground")
        super.init()
        web.navigationDelegate = self
        window.contentView = web
        window.setFrame(screen.frame, display: true)
        window.orderFront(nil)
        load()
    }

    func load() { web.loadFileURL(clockPage, allowingReadAccessTo: clockDir) }
    func tick() { web.evaluateJavaScript("typeof render === 'function' && render()", completionHandler: nil) }
    func close() { web.navigationDelegate = nil; window.orderOut(nil); window.close() }

    func webView(_ w: WKWebView, didFinish n: WKNavigation!) { log("loaded on \(window.frame)") }
    func webView(_ w: WKWebView, didFail n: WKNavigation!, withError e: Error) { log("fail \(e)") }
    func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { log("fail \(e)") }
    func webViewWebContentProcessDidTerminate(_ w: WKWebView) { log("web process ended, reloading"); load() }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var views: [ClockView] = []
    var timer: Timer?

    func applicationDidFinishLaunching(_ n: Notification) {
        NSApp.appearance = nil  // follow the system Light/Dark setting
        build()
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(woke),
            name: NSWorkspace.didWakeNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(woke),
            name: NSWorkspace.screensDidWakeNotification, object: nil)
        // Backstop in case WebKit throttles timers in a window it thinks is hidden.
        timer = Timer.scheduledTimer(withTimeInterval: 20, repeats: true) { [weak self] _ in
            self?.views.forEach { $0.tick() }
        }
    }

    func build() {
        views.forEach { $0.close() }
        views = NSScreen.screens.map { ClockView(screen: $0) }
        log("windows: \(views.count)")
    }

    @objc func screensChanged() {
        // Coalesce bursts of screen-change notifications.
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(rebuild), object: nil)
        perform(#selector(rebuild), with: nil, afterDelay: 1.0)
    }
    @objc func rebuild() { build() }
    @objc func woke() { views.forEach { $0.load() } }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
