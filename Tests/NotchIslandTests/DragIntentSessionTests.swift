import AppKit
import XCTest
@testable import NotchIsland

final class DragIntentSessionTests: XCTestCase {
    func testDragPromptStyleRawValuesRemainStable() {
        XCTAssertEqual(DragPromptStyle.notch.rawValue, "notch")
        XCTAssertEqual(DragPromptStyle.cursor.rawValue, "cursor")
        XCTAssertEqual(DragPromptStyle.allCases.map(\.title), ["刘海下拉色卡", "光标旁悬浮卡"])
    }

    @MainActor
    func testCursorCardAppearsBesidePointerAndStaysOnScreen() {
        let screen = CGRect(x: -1512, y: 200, width: 1512, height: 982)
        let middle = CGPoint(x: -700, y: 700)
        let normal = CursorDropPromptController.cardFrame(near: middle, in: screen)
        XCTAssertGreaterThan(normal.minX, middle.x)
        XCTAssertLessThan(normal.maxY, middle.y)
        XCTAssertFalse(normal.contains(middle), "悬浮卡不能盖住拖拽中的光标")
        XCTAssertTrue(screen.contains(normal))

        for pointer in [
            CGPoint(x: screen.minX, y: screen.minY),
            CGPoint(x: screen.maxX, y: screen.minY),
            CGPoint(x: screen.minX, y: screen.maxY),
            CGPoint(x: screen.maxX, y: screen.maxY),
        ] {
            XCTAssertTrue(screen.contains(CursorDropPromptController.cardFrame(near: pointer, in: screen)))
        }
    }

    @MainActor
    func testCursorCardStaysFixedThroughEntryExitAndRepeatedPolling() throws {
        var session = DragIntentSession(changeCount: 0)
        let screen = CGRect(x: 0, y: 0, width: 1440, height: 900)
        let start = CGPoint(x: 720, y: 740)
        session.update(changeCount: 1, hasSupportedContent: true, now: 0)
        XCTAssertNil(session.cursorAnchor(at: .zero))
        session.update(changeCount: 1, hasSupportedContent: true, now: 0.4)
        let anchor = try XCTUnwrap(session.cursorAnchor(at: start))
        XCTAssertEqual(anchor, start)
        let card = CursorDropPromptController.cardFrame(near: anchor, in: screen)
        let inside = CGPoint(x: card.midX, y: card.midY)
        for (i, point) in [inside, start, inside, inside].enumerated() {
            session.update(changeCount: 2, hasSupportedContent: true, now: 0.5 + Double(i) / 10)
            let current = try XCTUnwrap(session.cursorAnchor(at: point))
            XCTAssertEqual(CursorDropPromptController.cardFrame(near: current, in: screen), card)
        }
        session.cancel()
        XCTAssertNil(session.cursorAnchor(at: inside))
        session.update(changeCount: 3, hasSupportedContent: true, now: 1)
        session.update(changeCount: 3, hasSupportedContent: true, now: 1.4)
        XCTAssertEqual(session.cursorAnchor(at: inside), inside)
    }

    @MainActor
    private func visibleCard() -> NSWindow? {
        NSApplication.shared.windows.first { $0.isVisible && $0.contentView is CursorDropTargetView }
    }

    @MainActor
    func testCursorWindowIsStableWithinDragAndIgnoresStaleCallbacks() throws {
        _ = NSApplication.shared
        let card = CursorDropPromptController()
        defer { card.hide() }
        var ends = 0
        card.onEnded = { ends += 1 }
        card.onDrop = { _ in true }
        card.show(near: CGPoint(x: 200, y: 300))
        let first = try XCTUnwrap(visibleCard())
        let target = try XCTUnwrap(first.contentView as? CursorDropTargetView)
        let frame = first.frame
        card.show(near: CGPoint(x: 400, y: 400))
        XCTAssertTrue(first === visibleCard())
        XCTAssertEqual(first.frame, frame)
        card.hide()
        card.show(near: CGPoint(x: 400, y: 400))
        let second = try XCTUnwrap(visibleCard())
        XCTAssertFalse(first === second)
        target.onEnded?()
        XCTAssertEqual(ends, 0)
        XCTAssertEqual(target.onDrop?(.init(name: .drag)), false)
        XCTAssertTrue(second === visibleCard())
    }

    @MainActor
    func testMouseUpKeepsTargetAliveUntilDropAndOnlyAcceptsOnce() throws {
        _ = NSApplication.shared
        let card = CursorDropPromptController()
        let pasteboard = NSPasteboard.withUniqueName()
        defer { card.hide(); pasteboard.releaseGlobally() }
        let url = URL(fileURLWithPath: #filePath)
        XCTAssertTrue(pasteboard.writeObjects([url as NSURL]))
        var received = 0
        card.onDrop = { board in
            guard PasteboardImporter.canImport(from: board) else { return false }
            received += 1
            return true
        }
        card.onEnded = { [weak card] in card?.hide() }
        card.show(near: .zero)
        let target = try XCTUnwrap(visibleCard()?.contentView as? CursorDropTargetView)
        target.state.isTargeted = true
        // 系统先通知全局 mouseUp，之后才向命中视图投递文件。
        card.finishTracking()
        XCTAssertTrue(card.isVisible)
        XCTAssertEqual(target.onDrop?(pasteboard), true)
        target.onEnded?()
        XCTAssertFalse(card.isVisible)
        XCTAssertEqual(target.onDrop?(pasteboard), false)
        XCTAssertEqual(received, 1)
    }

    @MainActor
    func testMissingDropCallbackTimesOutWithoutImporting() async throws {
        _ = NSApplication.shared
        let card = CursorDropPromptController()
        defer { card.hide() }
        card.onDrop = { _ in XCTFail("超时不能自行导入文件"); return false }
        card.show(near: .zero)
        let target = try XCTUnwrap(visibleCard()?.contentView as? CursorDropTargetView)
        target.state.isTargeted = true
        card.finishTracking()
        XCTAssertTrue(card.isVisible)
        try await Task.sleep(for: .milliseconds(800))
        XCTAssertFalse(card.isVisible)
    }

    @MainActor
    func testMissingCursorWindowRecoversOnceAtItsOriginalPosition() async throws {
        _ = NSApplication.shared
        let card = CursorDropPromptController()
        defer { card.hide() }
        card.show(near: CGPoint(x: 300, y: 350))
        let first = try XCTUnwrap(visibleCard())
        let frame = first.frame
        first.orderOut(nil)
        try await Task.sleep(for: .milliseconds(300))
        let repaired = try XCTUnwrap(visibleCard())
        XCTAssertFalse(first === repaired)
        XCTAssertEqual(repaired.frame, frame)
        repaired.orderOut(nil)
        card.show(near: CGPoint(x: 500, y: 500))
        try await Task.sleep(for: .milliseconds(300))
        XCTAssertNil(visibleCard(), "同一次拖拽只能重试一次，不能不停弹窗")
    }

    @MainActor
    func testCancelledDragCannotReshowCardFromDelayedCheck() async throws {
        _ = NSApplication.shared
        let card = CursorDropPromptController()
        card.show(near: CGPoint(x: 400, y: 450))
        let first = try XCTUnwrap(visibleCard())
        card.hide()
        try await Task.sleep(for: .milliseconds(300))
        XCTAssertFalse(first.isVisible)
        XCTAssertNil(visibleCard())
    }

    func testHoldingFreshDragShowsPromptEvenWithoutFurtherMovement() {
        var session = DragIntentSession(changeCount: 10)
        XCTAssertFalse(session.update(changeCount: 11, hasSupportedContent: true, now: 1))
        XCTAssertFalse(session.update(changeCount: 11, hasSupportedContent: true, now: 1.2))
        XCTAssertTrue(session.update(changeCount: 11, hasSupportedContent: true, now: 1.36))
        XCTAssertTrue(session.update(changeCount: 11, hasSupportedContent: true, now: 60))
    }

    func testSelectionOrLongPressCannotReusePreviousDragContents() {
        var session = DragIntentSession(changeCount: 10)
        XCTAssertFalse(session.update(changeCount: 10, hasSupportedContent: true, now: 0))
        XCTAssertFalse(session.update(changeCount: 10, hasSupportedContent: true, now: 10))
    }

    func testReleaseDismissesAndNextPressNeedsFreshContents() {
        var session = DragIntentSession(changeCount: 0)
        _ = session.update(changeCount: 1, hasSupportedContent: true, now: 0)
        XCTAssertTrue(session.update(changeCount: 1, hasSupportedContent: true, now: 1))
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, didEndDragging: true, now: 2))
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, now: 3))
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, now: 4))
        XCTAssertFalse(session.update(changeCount: 2, hasSupportedContent: true, now: 5))
        XCTAssertTrue(session.update(changeCount: 2, hasSupportedContent: true, now: 6))
    }

    func testQuickDragDoesNotFlashPromptAfterRelease() {
        var session = DragIntentSession(changeCount: 0)
        _ = session.update(changeCount: 1, hasSupportedContent: true, now: 0)
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, didEndDragging: true, now: 0.1))
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, now: 1))
    }

    func testUnsupportedDragsNeverShowPrompt() {
        var session = DragIntentSession(changeCount: 0)
        _ = session.update(changeCount: 1, hasSupportedContent: false, now: 0)
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: false, now: 1))
    }

    func testHiddenIslandAndOutgoingDragConsumeChangesWithoutArming() {
        var session = DragIntentSession(changeCount: 0)
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, suppressed: true, now: 0))
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, now: 1))
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, now: 2))
    }

    func testEscapeOrManualCollapseCannotRearmTheSameDrag() {
        var session = DragIntentSession(changeCount: 0)
        _ = session.update(changeCount: 1, hasSupportedContent: true, now: 0)
        XCTAssertTrue(session.update(changeCount: 1, hasSupportedContent: true, now: 1))
        session.cancel()
        XCTAssertFalse(session.update(changeCount: 1, hasSupportedContent: true, now: 2))
    }

    func testIncrementalTypeDeclarationsDoNotRestartDelay() {
        var session = DragIntentSession(changeCount: 0)
        _ = session.update(changeCount: 1, hasSupportedContent: false, now: 0)
        _ = session.update(changeCount: 2, hasSupportedContent: true, now: 0.1)
        XCTAssertTrue(session.update(changeCount: 3, hasSupportedContent: true, now: 0.5))
    }

    func testSupportedDragPasteboardDoesNotRequirePressedMouseButton() {
        var session = DragIntentSession(changeCount: 0)
        _ = session.update(changeCount: 1, hasSupportedContent: true, now: 0)
        XCTAssertTrue(session.update(changeCount: 1, hasSupportedContent: true, now: 1))
    }

    @MainActor
    func testPromptExtendsBelowNotchAndExpandedTargetKeepsTheDropPoint() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let shelf = ShelfStore(rootDirectory: directory)
        // 覆盖内屏、负坐标副屏、无刘海模拟屏。
        for origin in [CGPoint.zero, CGPoint(x: -1512, y: 300)] {
            for physical in [true, false] {
                let screen = CGRect(origin: origin, size: CGSize(width: 1512, height: 982))
                let notch = CGRect(x: screen.midX - 125, y: screen.maxY - 37, width: 250, height: 37)
                let model = NotchModel(metrics: NotchMetrics(
                    notchRect: notch, screenFrame: screen, hasPhysicalNotch: physical
                ), shelf: shelf)
                model.setMode(.dragPrompt)
                let frame = model.windowFrame(for: .dragPrompt)
                let dropPoint = CGPoint(x: notch.midX, y: notch.minY - 35)
                XCTAssertEqual(frame.maxY, notch.maxY)
                XCTAssertEqual(frame.midX, notch.midX)
                XCTAssertTrue(frame.contains(model.activeHitRect))
                XCTAssertTrue(model.activeHitRect.contains(dropPoint), "无需顶到屏幕上沿即可命中")
                XCTAssertFalse(model.activeHitRect.contains(CGPoint(x: notch.minX + 5, y: dropPoint.y)),
                               "色块两侧的透明区域不应触发接收")
                model.setMode(.expanded)
                XCTAssertTrue(model.activeHitRect.contains(dropPoint), "展开后仍应接住原来的拖入位置")
                model.setMode(.collapsed)
                let edge = CGPoint(x: notch.midX, y: notch.minY - 3)
                XCTAssertTrue(model.activeHitRect.contains(edge))
                XCTAssertFalse(model.hoverRect(lyricsActive: true).contains(edge))
                XCTAssertTrue(model.hoverRect(lyricsActive: false).contains(edge))
                XCTAssertTrue(model.hoverRect(lyricsActive: true).contains(CGPoint(x: notch.midX, y: notch.midY)))
                XCTAssertFalse(model.windowFrame(for: .collapsed).contains(dropPoint), "收起后释放屏幕区域")
            }
        }
    }
}
