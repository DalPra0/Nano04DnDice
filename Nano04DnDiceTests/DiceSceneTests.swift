import XCTest
import WebKit
import SwiftUI
@testable import Nano04DnDice

@MainActor
final class DiceSceneTests: XCTestCase {

    func testDiceSceneNeedsNoNetwork() throws {
        let html = try XCTUnwrap(Bundle.main.url(forResource: "ThreeJSScene", withExtension: "html"))

        XCTAssertFalse(try String(contentsOf: html, encoding: .utf8).contains("https://"))
        XCTAssertNotNil(Bundle.main.url(forResource: "three.min", withExtension: "js"))
    }

    func testSceneShowsTheNumberAndAppliesTheTheme() async throws {
        let web = try await loadScene(sides: 20)

        _ = try await web.evaluateJavaScript("updateDiceTheme({faceColor:'#112233',borderColor:'#FF0000',numberColor:'#00FF00',texture:'standard',opacity:1}); showNumber(17); 0")

        let number = try await web.evaluateJavaScript("document.getElementById('numberDisplay').textContent") as? String
        let face = try await web.evaluateJavaScript("dice.material.color.getHexString()") as? String
        let edges = try await web.evaluateJavaScript("dice.children[0].material.color.getHexString()") as? String
        let ink = try await web.evaluateJavaScript("document.getElementById('numberDisplay').style.color") as? String
        XCTAssertEqual(number, "17")
        XCTAssertEqual(face, "112233")
        XCTAssertEqual(edges, "ff0000")
        XCTAssertEqual(ink, "rgb(0, 255, 0)")
    }

    func testThemeFontReachesTheScene() async throws {
        let web = try await loadScene(sides: 6)
        let script = try XCTUnwrap(ThreeJSWebView.fontScript(name: "MetalMania-Regular"))

        _ = try await web.callAsyncJavaScript(script, contentWorld: .page)
        let faces = try await web.evaluateJavaScript("[...document.fonts].map(f => f.family + ':' + f.status).join()") as? String

        XCTAssertEqual(faces?.contains("MetalMania-Regular:loaded"), true, faces ?? "no fonts")
    }

    private func loadScene(sides: Int) async throws -> WKWebView {
        let handler = SceneProbe()
        let web = WKWebView(frame: CGRect(x: 0, y: 0, width: 300, height: 300),
                            configuration: ThreeJSWebView.configuration(handler: handler))
        web.navigationDelegate = handler
        let html = try XCTUnwrap(ThreeJSWebView.sceneHTML(sides: sides))
        web.loadHTMLString(html, baseURL: Bundle.main.bundleURL)
        await fulfillment(of: [handler.loaded], timeout: 15)
        return web
    }
}

private final class SceneProbe: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
    let loaded = XCTestExpectation(description: "scene loaded")

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {}
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { loaded.fulfill() }
}

final class HexColorTests: XCTestCase {
    func testWideGamutColorStaysAValidHex() {
        XCTAssertEqual(ThreeJSWebView.hex(Color(red: 1.4, green: -0.2, blue: 0.5)), "#FF0080")
        XCTAssertEqual(ThreeJSWebView.hex(Color(red: 1, green: 0.5, blue: 0)), "#FF8000")
    }
}
