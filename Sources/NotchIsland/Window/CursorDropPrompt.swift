import AppKit
import SwiftUI

@MainActor
final class CursorDropPromptState: ObservableObject {
    @Published var isTargeted = false
}

private struct CursorDropPromptView: View {
    @ObservedObject var state: CursorDropPromptState

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: state.isTargeted ? "arrow.down.circle.fill" : "arrow.down.to.line.compact")
                .font(.system(size: 16, weight: .semibold))
            VStack(alignment: .leading, spacing: 1) {
                Text(state.isTargeted ? "松开即可存入" : "拖到这里")
                    .font(.system(size: 12, weight: .semibold))
                Text("存入刘海岛")
                    .font(.system(size: 9, weight: .medium))
                    .opacity(0.9)
            }
        }
        .foregroundStyle(.white)
        .glassLegible()
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background { cardBackground }
        // 保持卡片边界固定，命中时只更新内容和描边。
        .padding(3)
        .accessibilityLabel(state.isTargeted ? "松开即可存入刘海岛" : "拖到这里存入刘海岛")
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
    }

    @ViewBuilder
    private var cardBackground: some View {
        if #available(macOS 26.0, *) {
            Color.clear
                .glassEffect(IslandStyle.floatingGlass, in: cardShape)
                .overlay {
                    cardShape.strokeBorder(.white.opacity(state.isTargeted ? 0.6 : 0), lineWidth: 1)
                }
        } else {
            cardShape
                .fill(IslandStyle.brandGradient(startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay {
                    cardShape.stroke(.white.opacity(state.isTargeted ? 0.75 : 0.22), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.3), radius: 12, y: 5)
        }
    }
}

/// 仅在外部拖拽期间出现的接收视图。卡片固定在拖拽被识别时的光标旁边，
/// 用户只需移动很短距离即可进入；若持续跟着光标移动，反而永远无法命中它。
@MainActor
final class CursorDropTargetView: NSView {
    let state: CursorDropPromptState
    var onEnded: (() -> Void)?
    var onDrop: ((NSPasteboard) -> Bool)?

    init(frame frameRect: NSRect, state: CursorDropPromptState) {
        self.state = state
        super.init(frame: frameRect)
        registerForDraggedTypes(PasteboardImporter.acceptedTypes)

        let hosting = InteractiveHostingView(rootView: CursorDropPromptView(state: state))
        hosting.frame = bounds
        hosting.autoresizingMask = [.width, .height]
        if #available(macOS 13.0, *) { hosting.sizingOptions = [] }
        addSubview(hosting)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        updateDragging(sender)
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        updateDragging(sender)
    }

    override func draggingExited(_ sender: NSDraggingInfo?) {
        state.isTargeted = false
    }

    override func draggingEnded(_ sender: NSDraggingInfo) {
        state.isTargeted = false
        onEnded?()
    }

    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool {
        canAccept(sender)
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        guard canAccept(sender) else { return false }
        let accepted = onDrop?(sender.draggingPasteboard) ?? false
        state.isTargeted = false
        onEnded?()
        return accepted
    }

    private func updateDragging(_ sender: NSDraggingInfo) -> NSDragOperation {
        guard canAccept(sender) else {
            state.isTargeted = false
            return []
        }
        if !state.isTargeted {
            state.isTargeted = true
        }
        return .copy
    }

    private func canAccept(_ sender: NSDraggingInfo) -> Bool {
        sender.draggingSourceOperationMask.contains(.copy)
            && PasteboardImporter.canImport(from: sender.draggingPasteboard)
    }
}

private final class CursorDropPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class CursorDropPromptController {
    static let cardSize = CGSize(width: 138, height: 54)
    static let cursorGap: CGFloat = 18

    // 每次拖拽独占一个窗口，不复用上次已退出屏幕的面板。
    private var panel: CursorDropPanel?
    var onEnded: (() -> Void)?
    var onDrop: ((NSPasteboard) -> Bool)?
    var isVisible: Bool { panel?.isVisible == true }

    func show(near cursor: CGPoint) {
        guard panel == nil else { return }
        let screen = NSScreen.screens.first { $0.frame.contains(cursor) }
            ?? NSScreen.main
            ?? NSScreen.screens.first
        guard let screen else { return }
        let frame = Self.cardFrame(near: cursor, in: screen.visibleFrame)
        let shown = present(at: frame)

        // orderFrontRegardless 返回后，AppKit 的 isVisible 不能保证窗口已在当前桌面上。
        // 等待窗口服务器完成排序，只在本轮首次失败时原位重建一次。
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self, weak shown] in
            guard let self, let shown, self.panel === shown,
                  (shown.contentView as? CursorDropTargetView)?.state.isTargeted != true,
                  !Self.isOnScreen(shown) else { return }
            self.hide()
            self.present(at: frame)
        }
    }

    private static func isOnScreen(_ window: NSWindow) -> Bool {
        guard window.isVisible, window.windowNumber > 0 else { return false }
        let id = CGWindowID(window.windowNumber)
        guard let rows = CGWindowListCopyWindowInfo(.optionIncludingWindow, id) as? [[String: Any]]
        else { return window.isOnActiveSpace }
        return rows.first?[kCGWindowIsOnscreen as String] as? Bool == true
    }

    @discardableResult
    private func present(at frame: CGRect) -> CursorDropPanel {
        let window = CursorDropPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        let view = CursorDropTargetView(frame: CGRect(origin: .zero, size: frame.size),
                                        state: CursorDropPromptState())
        // 上一轮迟到的拖放回调不能收掉新窗口或重复导入。
        view.onEnded = { [weak self, weak window] in
            guard let self, let window, self.panel === window else { return }
            self.onEnded?()
        }
        view.onDrop = { [weak self, weak window] pasteboard in
            guard let self, let window, self.panel === window else { return false }
            return self.onDrop?(pasteboard) ?? false
        }
        window.contentView = view
        window.isFloatingPanel = true
        window.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 2)
        window.collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications, .stationary,
                                     .fullScreenAuxiliary, .ignoresCycle]
        window.backgroundColor = .clear
        window.isOpaque = false
        window.isMovable = false
        window.hasShadow = false
        window.hidesOnDeactivate = false
        window.animationBehavior = .none
        window.isReleasedWhenClosed = false
        window.isExcludedFromWindowsMenu = true
        panel = window
        window.orderFrontRegardless()
        return window
    }

    /// 全局 mouseUp 可能早于 AppKit 的 prepare/performDragOperation。
    /// 拖入已命中时保留接收窗口，正常由 onEnded 收尾。系统丢失回调时才超时回收。
    func finishTracking() {
        guard let window = panel else { return }
        guard let view = window.contentView as? CursorDropTargetView,
              view.state.isTargeted || window.frame.contains(NSEvent.mouseLocation) else {
            hide()
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self, weak window] in
            guard let self, let window, self.panel === window else { return }
            self.hide()
        }
    }

    func hide() {
        guard let window = panel else { return }
        panel = nil
        window.orderOut(nil)
    }

    static func cardFrame(near cursor: CGPoint, in availableFrame: CGRect) -> CGRect {
        var x = cursor.x + cursorGap
        if x + cardSize.width > availableFrame.maxX {
            x = cursor.x - cursorGap - cardSize.width
        }
        var y = cursor.y - cursorGap - cardSize.height
        if y < availableFrame.minY {
            y = cursor.y + cursorGap
        }
        x = min(max(x, availableFrame.minX), availableFrame.maxX - cardSize.width)
        y = min(max(y, availableFrame.minY), availableFrame.maxY - cardSize.height)
        return CGRect(origin: CGPoint(x: x, y: y), size: cardSize)
    }
}
