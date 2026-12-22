import AppKit
import SwiftUI

/// 保存 sRGB 色值，颜色选择面板和两个菜单共用同一个状态。
final class LyricPalette: NSObject, ObservableObject, NSMenuDelegate {
    static let orange = 0xFFAB48
    static let presets = [
        ("橙色（默认）", orange), ("薄荷绿", 0x68F3C1), ("冰蓝", 0x7CD9FF),
        ("薰衣草紫", 0xC5A5FF), ("玫瑰粉", 0xFF92B4), ("纯白", 0xFFFFFF)
    ]
    static let strengths = ["关闭", "轻柔", "标准", "浓郁"]
    private static let rgbKey = "lyrics.color.rgb"
    private static let glowKey = "lyrics.glow.level"
    @Published private(set) var rgb: Int {
        didSet { defaults.set(rgb, forKey: Self.rgbKey) }
    }
    @Published private(set) var level: Int {
        didSet { defaults.set(level, forKey: Self.glowKey) }
    }
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = defaults.object(forKey: Self.rgbKey) as? Int ?? Self.orange
        rgb = (0...0xFFFFFF).contains(saved) ? saved : Self.orange
        let glow = defaults.object(forKey: Self.glowKey) as? Int ?? 2
        level = Self.strengths.indices.contains(glow) ? glow : 2
        super.init()
    }

    static func color(_ value: Int) -> NSColor {
        NSColor(srgbRed: CGFloat(value >> 16) / 255, green: CGFloat((value >> 8) & 255) / 255,
                blue: CGFloat(value & 255) / 255, alpha: 1)
    }

    var ink: Color { Color(nsColor: Self.color(rgb)) }
    var glow: Double { [0, 0.5, 1, 1.55][level] }
    var darkInk: Bool {
        let color = Self.color(rgb)
        func linear(_ v: CGFloat) -> CGFloat {
            v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        let luminance = 0.2126 * linear(color.redComponent) + 0.7152 * linear(color.greenComponent)
            + 0.0722 * linear(color.blueComponent)
        return luminance < 0.18
    }

    func menu() -> NSMenu {
        let menu = NSMenu(title: "歌词颜色与散射")
        menu.delegate = self
        for (title, value) in Self.presets {
            let item = menu.addItem(withTitle: title, action: #selector(preset(_:)), keyEquivalent: "")
            item.target = self
            item.tag = value
            item.image = Self.swatch(value)
        }
        let custom = menu.addItem(withTitle: "自定义颜色…", action: #selector(choose), keyEquivalent: "")
        custom.target = self
        menu.addItem(.separator())
        let glow = NSMenu(title: "玻璃散射")
        glow.delegate = self
        for (i, title) in Self.strengths.enumerated() {
            let item = glow.addItem(withTitle: title, action: #selector(strength(_:)), keyEquivalent: "")
            item.target = self
            item.tag = i
        }
        menu.addItem(withTitle: glow.title, action: nil, keyEquivalent: "").submenu = glow
        return menu
    }

    private static func swatch(_ value: Int) -> NSImage {
        NSImage(size: NSSize(width: 16, height: 16), flipped: false) { rect in
            let circle = NSBezierPath(ovalIn: rect.insetBy(dx: 1, dy: 1))
            color(value).setFill()
            circle.fill()
            NSColor.gray.withAlphaComponent(0.35).setStroke()
            circle.stroke()
            return true
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        for item in menu.items {
            switch item.action {
            case #selector(preset(_:)): item.state = rgb == item.tag ? .on : .off
            case #selector(strength(_:)): item.state = level == item.tag ? .on : .off
            case #selector(choose):
                item.state = Self.presets.contains(where: { $0.1 == rgb }) ? .off : .on
                item.image = Self.swatch(rgb)
            default: break
            }
        }
    }

    @objc private func strength(_ sender: NSMenuItem) { level = sender.tag }
    @objc private func preset(_ sender: NSMenuItem) {
        rgb = sender.tag
        if NSColorPanel.sharedColorPanelExists { NSColorPanel.shared.color = Self.color(rgb) }
    }
    @objc private func choose() {
        let panel = NSColorPanel.shared
        panel.showsAlpha = false
        panel.isContinuous = true
        panel.color = Self.color(rgb)
        panel.setTarget(self)
        panel.setAction(#selector(changed(_:)))
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
    }
    @objc private func changed(_ panel: NSColorPanel) {
        guard let c = panel.color.usingColorSpace(.sRGB) else { return }
        func byte(_ v: CGFloat) -> Int { Int((min(1, max(0, v)) * 255).rounded()) }
        rgb = (byte(c.redComponent) << 16) | (byte(c.greenComponent) << 8) | byte(c.blueComponent)
    }
}
