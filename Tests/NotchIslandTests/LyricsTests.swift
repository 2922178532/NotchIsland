import AppKit
import XCTest
@testable import NotchIsland

final class LyricsTests: XCTestCase {
    func testLiveRequiresCorrectConcertAndDuration() {
        let track = Track(title: "示例 (Live)", artist: "歌手", album: "春季演唱会", duration: 120,
                          playing: true, elapsedTimeNow: 0, elapsedTime: 0, playbackRate: 1)
        var song: [String: Any] = ["songname": "示例 (Live)", "albumname": "春季演唱会",
                                   "singer": [["name": "歌手"]], "interval": 120]
        XCTAssertNotNil(QQ.match(song, track))
        song["albumname"] = "另一场演唱会"
        XCTAssertNil(QQ.match(song, track))
        song["albumname"] = "春季演唱会"
        song["interval"] = 123
        XCTAssertNil(QQ.match(song, track))
        song["interval"] = 120
        song["singer"] = [["name": "其他"]]
        XCTAssertNil(QQ.match(song, track))
    }

    func testQRCUsesAbsoluteTimestampsAndSeparatesLongBreaks() {
        let rows = Lyrics.qrc("[offset:50]\n[1000,1200]山(1000,150)川(1150,1050)\n[2300,1000]海(2300,900)")
        XCTAssertEqual(rows.map(\.text), ["山川", "海"])
        let notes = rows[0].notes
        XCTAssertEqual(notes[1].start, 1.1, accuracy: 0.0001)
        XCTAssertEqual(notes[1].rise, 1.05)
        let lyrics = Lyrics(lines: rows, source: "QRC")
        XCTAssertEqual(lyrics.withInstrumentalBreaks(duration: 30).last?.text, "")
        XCTAssertEqual(lyrics.withInstrumentalBreaks(duration: 4).count, 2)
    }

    func testTTMLIgnoresTranslationAndLRCStaysLineOnly() {
        let xml = """
        <tt xmlns="http://www.w3.org/ns/ttml" xmlns:ttm="http://www.w3.org/ns/ttml#metadata">
        <body><div><p begin="00:02.300"><span begin="2.3" end="2.4">山</span><span begin="2.4" end="3">川</span><span ttm:role="x-translation">其他</span></p></div></body></tt>
        """
        let words = Lyrics.ttml(Data(xml.utf8))
        XCTAssertEqual(words.first?.text, "山川")
        XCTAssertEqual(words.first?.notes.last?.start, 2.4)
        XCTAssertTrue(Lyrics.valid(words, duration: 30))
        let rows = Verse.parse("[offset:100]\n[00:01.2][00:05.30]甲\r\n[00:02.000]乙\n[00:03.5]\n[bad]")
        XCTAssertEqual(rows.map(\.text), ["甲", "乙", "", "甲"])
        XCTAssertFalse(Lyrics.valid(rows, duration: 30))
    }

    func testOffsetAndWordMotionKeepRealOnsets() {
        let clock = SongClock()
        let now = Date()
        clock.sync(time: 1, rate: 1, at: now, reset: true)
        clock.sync(time: 1.8, rate: 1, at: now.addingTimeInterval(1), reset: false)
        XCTAssertEqual(clock.at(now.addingTimeInterval(1)), 2)
        clock.sync(time: 50, rate: 1, at: now.addingTimeInterval(2), reset: false)
        clock.offset = 0.5
        XCTAssertEqual(clock.at(now.addingTimeInterval(2)), 50.5)
        let notes = Lyrics.qrc("[0,2400]风(0,700)吹(700,500)来(1200,1200)")[0].notes
        let motions = WordMotion.plan(notes)
        for (note, motion) in zip(notes, motions) {
            XCTAssertEqual(motion.highlight(at: note.start), 0.5)
        }
        XCTAssertLessThan(motions[0].lift(at: 0.35), 1)
        XCTAssertGreaterThan(motions[1].lift(at: 0.35), 0)
    }

    func testDragReservesShelfBeforePromptAndReleasesOnCancel() {
        var session = DragIntentSession(changeCount: 0)
        XCTAssertFalse(session.isTracking)
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, now: 0))
        XCTAssertTrue(session.isTracking)
        XCTAssertTrue(session.update(changeCount: 1, hasSupportedContent: true, now: 0.4))
        session.cancel()
        XCTAssertFalse(session.isTracking)
    }

    @MainActor
    func testColorAndGlowRoundTrip() {
        _ = NSApplication.shared
        let domain = "lyrics-test-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: domain)!
        defer { defaults.removePersistentDomain(forName: domain) }
        let palette = LyricPalette(defaults: defaults)
        XCTAssertEqual(palette.rgb, LyricPalette.orange)
        let menu = palette.menu()
        menu.performActionForItem(at: 3)
        menu.items.last?.submenu?.performActionForItem(at: 3)
        let restored = LyricPalette(defaults: defaults)
        XCTAssertEqual(restored.rgb, 0xC5A5FF)
        XCTAssertEqual(restored.level, 3)
    }
}
