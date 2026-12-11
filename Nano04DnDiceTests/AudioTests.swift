import XCTest
import AVFoundation
@testable import Nano04DnDice

@MainActor
final class AudioTests: XCTestCase {

    func testListedSoundsArePlayableFiles() throws {
        XCTAssertEqual(SoundType.listed.map(\.displayName), ["Dice Roll", "Critical Hit", "Fumble"])
        for type in SoundType.listed {
            let url = ["wav", "mp3"].lazy
                .compactMap { Bundle.main.url(forResource: type.defaultFileName, withExtension: $0) }
                .first
            let player = try AVAudioPlayer(contentsOf: try XCTUnwrap(url, type.rawValue))
            XCTAssertGreaterThan(player.duration, 0, type.rawValue)
        }
    }
}
