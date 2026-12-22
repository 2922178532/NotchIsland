import AppKit

enum Transport: Int, CaseIterable {
    case previous, toggle, next

    func label(playing: Bool) -> String {
        switch self {
        case .previous: return "上一首"
        case .toggle: return playing ? "暂停" : "播放"
        case .next: return "下一首"
        }
    }

    func symbol(playing: Bool) -> String {
        switch self {
        case .previous: return "backward.end.fill"
        case .toggle: return playing ? "pause.fill" : "play.fill"
        case .next: return "forward.end.fill"
        }
    }

    // 仅操作 QQ 音乐的“播放控制”菜单，不发送系统媒体键。
    func perform() -> String? {
        guard let player = NSRunningApplication.runningApplications(withBundleIdentifier: "com.tencent.QQMusicMac").first
        else { return "请先打开 QQ 音乐" }
        guard AXIsProcessTrusted() else {
            let prompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
            _ = AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary)
            return "请在辅助功能中允许刘海岛"
        }
        let app = AXUIElementCreateApplication(player.processIdentifier)
        AXUIElementSetMessagingTimeout(app, 0.4)
        func attr(_ node: AXUIElement, _ key: String) -> CFTypeRef? {
            var value: CFTypeRef?
            AXUIElementCopyAttributeValue(node, key as CFString, &value)
            return value
        }
        func children(_ node: AXUIElement) -> [AXUIElement] {
            attr(node, kAXChildrenAttribute) as? [AXUIElement] ?? []
        }
        let fail = "未找到 QQ 音乐播放菜单"
        guard let bar = attr(app, kAXMenuBarAttribute),
              let control = children(bar as! AXUIElement).first(where: {
                  attr($0, kAXTitleAttribute) as? String == "播放控制"
              }), let menu = children(control).first else { return fail }
        for item in children(menu) {
            guard let title = attr(item, kAXTitleAttribute) as? String,
                  title == label(playing: true) || title == label(playing: false) else { continue }
            return AXUIElementPerformAction(item, kAXPressAction as CFString) == .success
                ? nil : "QQ 音乐暂时无法执行"
        }
        return fail
    }
}

/// 只有歌词下方的可见区域接受点击。透明窗口和刘海岛原有的热区保持穿透。
final class LyricsClickView: NSView {
    var clicked: ((CGFloat) -> Void)?
    var hoverChanged: ((Bool) -> Void)?
    private var area: NSTrackingArea?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let area { removeTrackingArea(area) }
        let next = NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                  owner: self, userInfo: nil)
        addTrackingArea(next)
        area = next
    }

    override func mouseEntered(with event: NSEvent) { hoverChanged?(true) }
    override func mouseExited(with event: NSEvent) { hoverChanged?(false) }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseUp(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        guard bounds.contains(p) else { return }
        clicked?(p.x - bounds.midX)
    }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .pointingHand) }
}
