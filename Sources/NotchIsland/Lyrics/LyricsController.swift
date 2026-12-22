import AppKit
import SwiftUI

/// 由主窗口持有。文件交互优先，歌词不读取暂存内容或剪贴板。
@MainActor
final class LyricsController: NSObject {
    weak var island: NotchWindowController?
    let menu = NSMenu()
    private var timer: Timer?
    private var reader: Process?
    private(set) var enabled = false
    let panel = NSPanel(contentRect: .zero, styleMask: [.nonactivatingPanel, .borderless], backing: .buffered, defer: false)
    let clock = SongClock()
    let palette = LyricPalette()
    lazy var view = NSHostingView(rootView: Ribbon(palette: palette, rows: [], index: -1, neck: 0, width: 180, clock: clock))
    let hitPanel = NSPanel(contentRect: .zero, styleMask: [.nonactivatingPanel, .borderless], backing: .buffered, defer: false)
    let hitView = LyricsClickView()
    var controlsUntil = Date.distantPast
    var feedback: String?
    var feedbackUntil = Date.distantPast
    var commanding = false
    let info = NSMenuItem()
    let delay = NSMenuItem()
    var offset = 0.0
    var track: Track?
    var lines = [Verse]()
    var task: Task<Void,Never>?
    var message = ""
    var retryAfter = Date.distantFuture
    var misses = 0
    var nextPoll = Date.distantPast
    var lastRows = [Ribbon.Row]()
    var lastIndex = -2
    var hoverWidth: CGFloat?
    var pendingHover: DispatchWorkItem?
    var hoverIntent = false

    override init() {
        super.init()
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 2)
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.animationBehavior = .none
        panel.collectionBehavior = [.canJoinAllSpaces,.stationary,.fullScreenAuxiliary,.ignoresCycle]
        view.sizingOptions = []
        panel.contentView = view
        hitPanel.contentView = hitView
        hitPanel.isOpaque = false
        hitPanel.backgroundColor = NSColor.black.withAlphaComponent(0.012)
        hitPanel.hasShadow = false
        hitPanel.hidesOnDeactivate = false
        hitPanel.isMovable = false
        hitPanel.animationBehavior = .none
        hitPanel.level = panel.level
        hitPanel.collectionBehavior = panel.collectionBehavior
        hitView.hoverChanged = { [weak self] inside in self?.hover(inside) }
        hitView.clicked = { [weak self] x in self?.clicked(x) }
        info.title = "等待 QQ 音乐播放"
        menu.addItem(info)
        menu.addItem(.separator())
        func add(_ text: String, _ action: Selector) {
            menu.addItem(withTitle: text, action: action, keyEquivalent: "").target = self
        }
        let appearance = palette.menu()
        menu.addItem(withTitle: appearance.title, action: nil, keyEquivalent: "").submenu = appearance
        hitView.menu = palette.menu()
        add("显示播放控制", #selector(showControls))
        add("重新匹配歌词", #selector(reload))
        menu.addItem(.separator())
        delay.title = "歌词偏移 0.0 秒"
        menu.addItem(delay)
        add("提前 0.5 秒", #selector(earlier))
        add("延后 0.5 秒", #selector(later))
        add("重置偏移", #selector(reset))
        adjust(UserDefaults.standard.double(forKey: "lyrics.offset"))
    }

    func setEnabled(_ value: Bool) {
        guard enabled != value else { return }
        enabled = value
        if value {
            nextPoll = .distantPast
            let refresh = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.tick() }
            }
            timer = refresh
            RunLoop.main.add(refresh, forMode: .common)
            tick()
        } else {
            timer?.invalidate()
            timer = nil
            task?.cancel()
            task = nil
            if let reader, reader.isRunning { reader.terminate() }
            reader = nil
            hideRibbon()
            track = nil
            lines = []
            lastRows = []
            lastIndex = -2
            misses = 0
            message = ""
            feedback = nil
            feedbackUntil = .distantPast
            retryAfter = .distantFuture
            info.title = "等待 QQ 音乐播放"
            view.rootView = Ribbon(palette: palette, rows: [], index: -1, neck: 0, width: 180, clock: clock)
            island?.setLyricsActive(false)
        }
    }

    func hideRibbon() {
        pendingHover?.cancel()
        pendingHover = nil
        hoverIntent = false
        hoverWidth = nil
        controlsUntil = .distantPast
        if hitPanel.isVisible { hitPanel.orderOut(nil) }
        if panel.isVisible { panel.orderOut(nil) }
    }

    // 短暂路过时不切换。保持进入时的宽度，避免长歌词两端触发反复进出。
    func hover(_ inside: Bool) {
        guard hitPanel.isVisible, inside != hoverIntent else { return }
        hoverIntent = inside
        pendingHover?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.hitPanel.isVisible else { return }
            let within = self.hitPanel.frame.contains(NSEvent.mouseLocation)
            guard within == inside else { self.hover(within); return }
            self.hoverWidth = inside ? self.view.rootView.width : nil
            self.controlsUntil = .distantPast
            self.tick()
        }
        pendingHover = work
        DispatchQueue.main.asyncAfter(deadline: .now() + (inside ? 0.10 : 0.16), execute: work)
    }

    func clicked(_ x: CGFloat) {
        guard view.rootView.controls, !commanding, feedbackUntil < Date(), abs(x) <= 72 else { return }
        let command: Transport = x < -24 ? .previous : (x > 24 ? .next : .toggle)
        commanding = true
        DispatchQueue.global(qos: .userInitiated).async {
            let error = command.perform()
            DispatchQueue.main.async {
                self.commanding = false
                guard self.enabled else { return }
                self.feedback = error
                self.feedbackUntil = error == nil ? .distantPast : Date().addingTimeInterval(3)
                self.nextPoll = Date().addingTimeInterval(0.16)
                self.tick()
            }
        }
    }

    @objc func showControls() {
        controlsUntil = Date().addingTimeInterval(6)
        tick()
    }
    @objc func earlier() { adjust(offset + 0.5) }
    @objc func later() { adjust(offset - 0.5) }
    @objc func reset() { adjust(0) }
    func adjust(_ value: Double) {
        offset = min(15,max(-15,value))
        UserDefaults.standard.set(offset, forKey: "lyrics.offset")
        delay.title = String(format: "歌词偏移 %+.1f 秒", offset)
    }

    @objc func reload() {
        guard enabled, let current = track, current.playing else { return }
        task?.cancel()
        lines = []
        message = "正在匹配歌词"
        retryAfter = .distantFuture
        task = Task { @MainActor in
            do {
                let result = try await QQ.lyrics(current)
                guard !Task.isCancelled else { return }
                lastRows = []
                lines = result.withInstrumentalBreaks(duration: current.duration)
                message = result.source
            } catch {
                guard !Task.isCancelled else { return }
                message = "歌词请求失败"
                retryAfter = Date().addingTimeInterval(30)
            }
        }
    }

    func receive(_ new: Track?, at date: Date) {
        guard enabled else { return }
        if new == nil && misses < 1 { misses += 1; return }
        misses = 0
        let changed = track?.id != new?.id
        let resumed = track?.playing != true && new?.playing == true
        track = new
        if let new {
            let time = new.playing ? new.elapsedTimeNow ?? new.elapsedTime ?? 0 : new.elapsedTime ?? 0
            clock.sync(time: time, rate: new.playing ? new.playbackRate ?? 1 : 0,
                       at: date, reset: changed || resumed)
        }
        if changed { task?.cancel(); lines = []; lastRows = []; message = "" }
        if changed || (resumed && lines.isEmpty) || Date() > retryAfter { reload() }
    }

    func tick() {
        guard enabled else { return }
        if reader == nil && Date() >= nextPoll {
            nextPoll = Date().addingTimeInterval(track?.playing == true ? 1.2 : 2)
            if NSRunningApplication.runningApplications(withBundleIdentifier: "com.tencent.QQMusicMac").isEmpty {
                misses = 1
                receive(nil, at: Date())
            } else {
                let process = Process()
                reader = process
                DispatchQueue.global(qos: .utility).async { [weak self] in
                    let value = Track.current(process: process)
                    let now = Date()
                    DispatchQueue.main.async { [weak self] in
                        guard let self, self.reader === process, self.enabled else { return }
                        self.reader = nil
                        self.receive(value, at: now)
                    }
                }
            }
        }
        guard let track else {
            island?.setLyricsActive(false)
            info.title = "等待 QQ 音乐播放"
            if panel.isVisible { hideRibbon() }
            return
        }
        island?.setLyricsActive(true)
        info.title = "\(track.title)  ·  \(track.playing ? message : "已暂停")"
        guard let metrics = island?.lyricsMetrics else {
            if panel.isVisible { hideRibbon() }
            return
        }
        let notch = metrics.notchRect
        clock.offset = offset
        let t = clock.at(Date())
        let index = track.playing ? (lines.lastIndex(where: { $0.time <= t }) ?? -1) : -1
        let controls = hoverWidth != nil || controlsUntil > Date()
        let notice = feedbackUntil > Date() ? feedback : nil
        let title = (track.playing ? "" : "Ⅱ  ") + track.title + " · " + track.artist
        let rows: [Ribbon.Row] = ((index - 1)...(index + 1)).compactMap { i -> Ribbon.Row? in
            guard i >= -1, i < lines.count || i == -1 else { return nil }
            let text = i == -1 ? "" : lines[i].text
            let display = text.isEmpty ? title : text
            if let cached = lastRows.first(where: { $0.id == i && $0.text == display }) { return cached }
            let notes = text.isEmpty ? [] : lines[i].notes
            return Ribbon.Row(id: i, text: display, notes: notes)
        }
        let limit = min(metrics.screenFrame.width - 20, 308)
        let frame = CGRect(x: notch.midX - limit / 2, y: notch.minY - 29,
                           width: limit, height: 37).integral
        if panel.frame != frame { panel.setFrame(frame, display: true) }
        let neck = min(limit, notch.width)
        if rows != lastRows || index != lastIndex || view.rootView.neck != neck ||
            view.rootView.controls != controls || view.rootView.playing != track.playing || view.rootView.notice != notice {
            let text = rows.first { $0.id == index }?.text ?? title
            let measured = (text as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 14, weight: .medium)]).width
            let width = min(limit, max(neck, notice != nil ? 240 : controls ? max(184, hoverWidth ?? 0) : ceil(measured) + 40))
            view.rootView = Ribbon(palette: palette, rows: rows, index: index, neck: neck, width: width, clock: clock,
                                   animateLine: index == lastIndex + 1 && !lastRows.isEmpty,
                                   controls: controls, playing: track.playing, notice: notice)
            lastRows = rows
            lastIndex = index
        }
        if !panel.isVisible { panel.orderFrontRegardless() }
        let hitWidth = view.rootView.width - 18
        let hit = CGRect(x: frame.midX - hitWidth / 2, y: frame.minY + 1, width: hitWidth, height: 27)
        if hitPanel.frame != hit { hitPanel.setFrame(hit, display: false) }
        if !hitPanel.isVisible { hitPanel.orderFrontRegardless() }
        // 窗口在静止的鼠标下重新出现时，AppKit 不一定补发进入事件。
        hover(hitPanel.frame.contains(NSEvent.mouseLocation))
    }
}
