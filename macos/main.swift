import Cocoa
import WebKit
import Network

final class LocalServer {
    private var listener: NWListener?
    private let htmlData: Data
    private let queue = DispatchQueue(label: "xiaoxiao.local-server")
    private(set) var port: UInt16 = 0

    init(htmlData: Data) { self.htmlData = htmlData }

    func start() -> UInt16? {
        for candidate in UInt16(47821)...UInt16(47840) {
            if let p = tryListen(port: candidate) {
                port = p
                return p
            }
        }
        return nil
    }

    private final class Flag { var ready = false }

    private func tryListen(port: UInt16) -> UInt16? {
        guard let nwPort = NWEndpoint.Port(rawValue: port) else { return nil }
        let params = NWParameters.tcp
        params.allowLocalEndpointReuse = true
        params.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: nwPort)
        do {
            let l = try NWListener(using: params)
            l.newConnectionHandler = { [weak self] conn in self?.handle(conn) }
            let sem = DispatchSemaphore(value: 0)
            let flag = Flag()
            l.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    flag.ready = true
                    sem.signal()
                case .failed, .cancelled:
                    sem.signal()
                default:
                    break
                }
            }
            l.start(queue: queue)
            _ = sem.wait(timeout: .now() + 1.5)
            if flag.ready {
                self.listener = l
                return port
            }
            l.cancel()
        } catch {}
        return nil
    }

    private func handle(_ conn: NWConnection) {
        conn.start(queue: queue)
        conn.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] data, _, _, _ in
            guard let self = self else { conn.cancel(); return }
            let req = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
            if req.hasPrefix("GET /favicon") {
                let resp = "HTTP/1.1 204 No Content\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
                conn.send(content: Data(resp.utf8), completion: .contentProcessed { _ in conn.cancel() })
                return
            }
            let header = "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: \(self.htmlData.count)\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n"
            var payload = Data(header.utf8)
            payload.append(self.htmlData)
            conn.send(content: payload, completion: .contentProcessed { _ in conn.cancel() })
        }
    }
}

final class DragView: NSView {
    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKUIDelegate, WKNavigationDelegate {
    var window: NSWindow!
    var webView: WKWebView!
    var server: LocalServer?
    var pinMenuItem: NSMenuItem?
    var isPinned = false
    let defaults = UserDefaults.standard

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        setupWebView()
        setupWindow()
        loadContent()
        applyPin(defaults.bool(forKey: "pinned"), notifyJS: false)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func setupWebView() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.mediaTypesRequiringUserActionForPlayback = []
        let ucc = WKUserContentController()
        ucc.add(self, name: "pin")
        ucc.add(self, name: "saveFile")
        ucc.add(self, name: "aiRequest")
        config.userContentController = ucc
        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.autoresizingMask = [.width, .height]
    }

    func setupWindow() {
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: 840),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "周了个报"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.minSize = NSSize(width: 380, height: 560)
        window.backgroundColor = NSColor(name: nil) { appearance in
            if appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua {
                return NSColor(calibratedRed: 0.067, green: 0.067, blue: 0.063, alpha: 1)
            }
            return NSColor(calibratedRed: 0.953, green: 0.945, blue: 0.925, alpha: 1)
        }
        window.isReleasedWhenClosed = false
        webView.frame = window.contentView!.bounds
        window.contentView!.addSubview(webView)
        // 拖动区域：顶部标题栏高度及左侧页头文字区域（避开右侧铃铛/图钉按钮）
        let dragH: CGFloat = 108
        let dragRightInset: CGFloat = 118
        let dragView = DragView(frame: NSRect(
            x: 0,
            y: window.contentView!.bounds.height - dragH,
            width: window.contentView!.bounds.width - dragRightInset,
            height: dragH
        ))
        dragView.autoresizingMask = [.width, .minYMargin]
        window.contentView!.addSubview(dragView, positioned: .above, relativeTo: webView)
        if !window.setFrameUsingName("XiaoxiaoMainWindow") {
            window.center()
        }
        window.setFrameAutosaveName("XiaoxiaoMainWindow")
        window.makeKeyAndOrderFront(nil)
    }

    func loadContent() {
        guard let resourceURL = Bundle.main.url(forResource: "index", withExtension: "html"),
              let data = try? Data(contentsOf: resourceURL) else { return }
        let srv = LocalServer(htmlData: data)
        if let port = srv.start(), let pageURL = URL(string: "http://127.0.0.1:\(port)/") {
            self.server = srv
            webView.load(URLRequest(url: pageURL))
        } else {
            webView.loadFileURL(resourceURL, allowingReadAccessTo: resourceURL.deletingLastPathComponent())
        }
    }

    func applyPin(_ on: Bool, notifyJS: Bool) {
        isPinned = on
        if on {
            window.level = .floating
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        } else {
            window.level = .normal
            window.collectionBehavior = [.managed, .fullScreenAuxiliary]
        }
        defaults.set(on, forKey: "pinned")
        pinMenuItem?.state = on ? .on : .off
        if notifyJS {
            webView.evaluateJavaScript("window.__setPinState && window.__setPinState(\(on ? "true" : "false"));", completionHandler: nil)
        }
    }

    @objc func togglePin() {
        applyPin(!isPinned, notifyJS: true)
    }

    @objc func reloadPage() {
        webView.reload()
    }

    func buildMenu() {
        let mainMenu = NSMenu()

        let appItem = NSMenuItem()
        mainMenu.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "关于周了个报", action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "隐藏周了个报", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "退出周了个报", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu

        let editItem = NSMenuItem()
        mainMenu.addItem(editItem)
        let editMenu = NSMenu(title: "编辑")
        editMenu.addItem(withTitle: "撤销", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "重做", action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "剪切", action: Selector(("cut:")), keyEquivalent: "x")
        editMenu.addItem(withTitle: "拷贝", action: Selector(("copy:")), keyEquivalent: "c")
        editMenu.addItem(withTitle: "粘贴", action: Selector(("paste:")), keyEquivalent: "v")
        editMenu.addItem(withTitle: "全选", action: Selector(("selectAll:")), keyEquivalent: "a")
        editItem.submenu = editMenu

        let winItem = NSMenuItem()
        mainMenu.addItem(winItem)
        let winMenu = NSMenu(title: "窗口")
        winMenu.addItem(withTitle: "关闭窗口", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        winMenu.addItem(withTitle: "最小化", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        winMenu.addItem(withTitle: "缩放", action: #selector(NSWindow.performZoom(_:)), keyEquivalent: "")
        winMenu.addItem(.separator())
        let pin = NSMenuItem(title: "钉在桌面", action: #selector(togglePin), keyEquivalent: "p")
        pin.target = self
        winMenu.addItem(pin)
        pinMenuItem = pin
        let reload = NSMenuItem(title: "重新载入", action: #selector(reloadPage), keyEquivalent: "r")
        reload.target = self
        winMenu.addItem(reload)
        winItem.submenu = winMenu

        NSApp.mainMenu = mainMenu
    }

    // MARK: - WKScriptMessageHandler

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "pin", let on = message.body as? Bool {
            applyPin(on, notifyJS: true)
        } else if message.name == "saveFile", let dict = message.body as? [String: Any] {
            saveAttachment(dict)
        } else if message.name == "aiRequest", let dict = message.body as? [String: Any] {
            handleAIRequest(dict)
        }
    }

    // MARK: - Model API bridge

    func jsString(_ s: String) -> String {
        if let data = try? JSONSerialization.data(withJSONObject: [s], options: []),
           let str = String(data: data, encoding: .utf8), str.count >= 2 {
            return String(str.dropFirst().dropLast())
        }
        return "\"\""
    }

    func sendAIResponse(id: String, ok: Bool, text: String) {
        let js = "window.__aiResponse && window.__aiResponse(\(jsString(id)), \(ok ? "true" : "false"), \(jsString(text)));"
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    func handleAIRequest(_ dict: [String: Any]) {
        guard let id = dict["id"] as? String,
              let urlStr = dict["url"] as? String,
              let url = URL(string: urlStr),
              let body = dict["body"] as? String else { return }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 60
        if let headers = dict["headers"] as? [String: Any] {
            for (k, v) in headers {
                if let vs = v as? String { req.setValue(vs, forHTTPHeaderField: k) }
            }
        }
        req.httpBody = body.data(using: .utf8)
        URLSession.shared.dataTask(with: req) { [weak self] data, resp, err in
            guard let self = self else { return }
            if let err = err {
                DispatchQueue.main.async { self.sendAIResponse(id: id, ok: false, text: err.localizedDescription) }
                return
            }
            let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let raw = String(data: data ?? Data(), encoding: .utf8) ?? ""
            if status >= 200 && status < 300 {
                if let d = raw.data(using: .utf8),
                   let json = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                   let choices = json["choices"] as? [[String: Any]],
                   let msg = choices.first?["message"] as? [String: Any],
                   let content = msg["content"] as? String {
                    let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
                    DispatchQueue.main.async { self.sendAIResponse(id: id, ok: true, text: trimmed) }
                    return
                }
                DispatchQueue.main.async { self.sendAIResponse(id: id, ok: false, text: "模型返回格式无法解析") }
            } else {
                var msg = "HTTP \(status)"
                if let d = raw.data(using: .utf8),
                   let json = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                   let errObj = json["error"] as? [String: Any],
                   let m = errObj["message"] as? String {
                    msg = m
                }
                DispatchQueue.main.async { self.sendAIResponse(id: id, ok: false, text: msg) }
            }
        }.resume()
    }

    func saveAttachment(_ dict: [String: Any]) {
        let name = dict["name"] as? String ?? "附件"
        let dataUrl = dict["data"] as? String ?? ""
        guard let comma = dataUrl.firstIndex(of: ",") else { return }
        let b64 = String(dataUrl[dataUrl.index(after: comma)...])
        guard let data = Data(base64Encoded: b64) else { return }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = name
        panel.beginSheetModal(for: window) { response in
            if response == .OK, let url = panel.url {
                try? data.write(to: url)
            }
        }
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        webView.evaluateJavaScript("window.__setPinState && window.__setPinState(\(isPinned ? "true" : "false"));", completionHandler: nil)
    }

    // MARK: - WKUIDelegate

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url, url.scheme == "http" || url.scheme == "https" {
            NSWorkspace.shared.open(url)
        }
        return nil
    }

    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = parameters.allowsMultipleSelection
        panel.canChooseDirectories = parameters.allowsDirectories
        panel.canChooseFiles = true
        panel.beginSheetModal(for: window) { response in
            if response == .OK {
                completionHandler(panel.urls)
            } else {
                completionHandler(nil)
            }
        }
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        alert.addButton(withTitle: "好")
        alert.runModal()
        completionHandler()
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        alert.addButton(withTitle: "确定")
        alert.addButton(withTitle: "取消")
        completionHandler(alert.runModal() == .alertFirstButtonReturn)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
