import XCTest
import SwiftUI
@testable import Nano04DnDice

@MainActor
final class ShakeTests: XCTestCase {

    /// Opening and closing screens re-runs onAppear; one shake must still roll once.
    func testOneShakeRunsTheActionOnceAfterReappearing() async throws {
        var shakes = 0
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        let host = UIHostingController(rootView: Color.clear.onShake { shakes += 1 })

        for _ in 0..<3 {
            window.rootViewController = host
            window.isHidden = false
            try await Task.sleep(for: .milliseconds(200))
            window.rootViewController = UIViewController()
            try await Task.sleep(for: .milliseconds(200))
        }
        window.rootViewController = host
        try await Task.sleep(for: .milliseconds(200))

        NotificationCenter.default.post(name: UIDevice.deviceDidShakeNotification, object: nil)
        try await Task.sleep(for: .milliseconds(200))

        XCTAssertEqual(shakes, 1)
        window.isHidden = true
    }
}
