
import SwiftUI
import WebKit

struct ThreeJSWebView: UIViewRepresentable {
    let currentNumber: Int
    let isRolling: Bool
    let diceSides: Int
    let theme: DiceCustomization
    let onRollComplete: (Int) -> Void
    var onSceneLoaded: () -> Void = {}
    
    func makeUIView(context: Context) -> WKWebView {
        print("🎲 ThreeJSWebView: makeUIView - sides=\(diceSides), texture=\(theme.diceTexture.rawValue)")
        let configuration = Self.configuration(handler: context.coordinator)
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.backgroundColor = UIColor.clear
        webView.isOpaque = false
        webView.scrollView.isScrollEnabled = false
        webView.navigationDelegate = context.coordinator
        
        context.coordinator.theme = theme
        context.coordinator.onSceneLoaded = onSceneLoaded
        loadThreeJSScene(webView: webView, coordinator: context.coordinator)
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.theme = theme
        
        // 1. Check if dice type changed
        if context.coordinator.currentDiceSides != diceSides {
            context.coordinator.currentDiceSides = diceSides
            context.coordinator.isSceneLoaded = false
            context.coordinator.pendingAction = isRolling ? .roll(currentNumber) : .show(currentNumber)
            loadThreeJSScene(webView: webView, coordinator: context.coordinator)
            return
        }
        
        // 2. Wait for scene to be ready
        guard context.coordinator.isSceneLoaded else {
            context.coordinator.pendingAction = isRolling ? .roll(currentNumber) : .show(currentNumber)
            return
        }
        
        // 3. Update Theme (Colors/Textures)
        context.coordinator.applyTheme(to: webView)
        
        // 4. Handle Rolling/Showing
        if isRolling {
            webView.evaluateJavaScript("if (typeof startDiceRoll === 'function') { startDiceRoll(\(currentNumber)); }")
        } else {
            webView.evaluateJavaScript("if (typeof showNumber === 'function') { showNumber(\(currentNumber)); }")
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onRollComplete: onRollComplete, diceSides: diceSides)
    }
    
    class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        enum PendingAction {
            case roll(Int)
            case show(Int)
        }
        
        let onRollComplete: (Int) -> Void
        var currentDiceSides: Int
        var isSceneLoaded = false
        var pendingAction: PendingAction?
        var theme: DiceCustomization?
        var loadedFont: String?
        var onSceneLoaded: () -> Void = {}
        
        init(onRollComplete: @escaping (Int) -> Void, diceSides: Int) {
            self.onRollComplete = onRollComplete
            self.currentDiceSides = diceSides
        }
        
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            if message.name == "diceRollComplete", let result = message.body as? Int {
                DispatchQueue.main.async {
                    self.onRollComplete(result)
                }
            }
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            print("✅ WebView scene loaded successfully")
            isSceneLoaded = true
            // A fresh page starts with the default colours, so the theme goes in again
            applyTheme(to: webView)
            onSceneLoaded()
            
            if let action = pendingAction {
                print("🔄 Executing pending action: \(action)")
                pendingAction = nil
                switch action {
                case .roll(let number):
                    webView.evaluateJavaScript("if (typeof startDiceRoll === 'function') { startDiceRoll(\(number)); }") { _, error in
                        if let error = error {
                            print("❌ Error executing pending roll: \(error.localizedDescription)")
                        } else {
                            print("✅ Pending roll executed")
                        }
                    }
                case .show(let number):
                    webView.evaluateJavaScript("if (typeof showNumber === 'function') { showNumber(\(number)); }") { _, error in
                        if let error = error {
                            print("❌ Error executing pending show: \(error.localizedDescription)")
                        } else {
                            print("✅ Pending show executed")
                        }
                    }
                }
            }
        }
        
        func applyTheme(to webView: WKWebView) {
            guard let theme else { return }
            if theme.fontName != loadedFont {
                loadedFont = theme.fontName
                if let script = ThreeJSWebView.fontScript(name: theme.fontName) {
                    webView.callAsyncJavaScript(script, in: nil, in: .page)
                }
            }
            let values: [String: Any] = [
                "faceColor": hex(theme.diceFaceColor.color),
                "borderColor": hex(theme.diceBorderColor.color),
                "numberColor": hex(theme.diceNumberColor.color),
                "fontName": theme.fontName,
                "texture": theme.diceTexture.rawValue,
                "opacity": theme.diceFaceColor.opacity
            ]
            if let data = try? JSONSerialization.data(withJSONObject: values),
               let json = String(data: data, encoding: .utf8) {
                webView.evaluateJavaScript("if (typeof updateDiceTheme === 'function') { updateDiceTheme(\(json)); }")
            }
        }
        
        private func hex(_ color: Color) -> String { ThreeJSWebView.hex(color) }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("❌ WebView navigation failed: \(error.localizedDescription)")
            isSceneLoaded = false
        }
        
        // iOS can kill the web process under memory pressure, which would leave the dice area blank
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            isSceneLoaded = false
            currentDiceSides = 0 // the next updateUIView loads the scene again
        }
    }
    
    /// Wide-gamut (Display P3) colors can have components outside 0...1; clamp so the string stays a valid #RRGGBB
    static func hex(_ color: Color) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        let byte = { (v: CGFloat) in Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X", byte(r), byte(g), byte(b))
    }

    static func configuration(handler: WKScriptMessageHandler) -> WKWebViewConfiguration {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(handler, name: "diceRollComplete")
        // Injected instead of <script src>: HTML loaded as a string may be refused file access
        if let url = Bundle.main.url(forResource: "three.min", withExtension: "js"),
           let three = try? String(contentsOf: url, encoding: .utf8) {
            configuration.userContentController.addUserScript(
                WKUserScript(source: three, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        return configuration
    }
    
    static func sceneHTML(sides: Int) -> String? {
        guard let url = Bundle.main.url(forResource: "ThreeJSScene", withExtension: "html"),
              let html = try? String(contentsOf: url, encoding: .utf8) else { return nil }
        return html.replacingOccurrences(of: "{{DICE_SIDES}}", with: String(sides))
    }
    
    /// Script that registers a bundled font in the web page, which can't see the app's own fonts
    static func fontScript(name: String) -> String? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "ttf"),
              let data = try? Data(contentsOf: url) else { return nil }
        return """
        const face = new FontFace('\(name)', 'url(data:font/ttf;base64,\(data.base64EncodedString()))');
        document.fonts.add(await face.load());
        """
    }
    
    func loadThreeJSScene(webView: WKWebView, coordinator: Coordinator) {
        coordinator.loadedFont = nil
        if let html = Self.sceneHTML(sides: diceSides) {
            webView.loadHTMLString(html, baseURL: Bundle.main.bundleURL)
            return
        }
        
        print("❌ ThreeJSScene.html not found, showing only the number")
        let fallbackHTML = """
        <!DOCTYPE html>
        <html>
        <body style="margin:0;background:transparent;display:flex;align-items:center;justify-content:center;">
            <div style="color:white;font-size:96px;font-weight:bold;text-shadow:0 0 20px rgba(255,255,255,0.5);" id="result">\(diceSides)</div>
            <script>
            function startDiceRoll(num) { 
                document.getElementById('result').innerText = num;
                window.webkit.messageHandlers.diceRollComplete.postMessage(num);
            }
            function showNumber(num) { document.getElementById('result').innerText = num; }
            </script>
        </body>
        </html>
        """
        webView.loadHTMLString(fallbackHTML, baseURL: nil)
    }
}
