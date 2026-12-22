import Cocoa
import SwiftUI

/// 顶部衔接物理刘海，侧边仅在菜单栏下方延伸。
struct LyricsEdge: Shape {
    let neck: CGFloat
    var width: CGFloat
    var animatableData: CGFloat {
        get { width }
        set { width = newValue }
    }

    func path(in r: CGRect) -> Path {
        let left = r.midX - neck / 2, right = r.midX + neck / 2
        let inset = (r.width - width) / 2
        let x = r.width - inset
        let flare = min(12, max(0, left - inset))
        var p = Path()
        p.move(to: CGPoint(x: left, y: 0))
        p.addLine(to: CGPoint(x: right, y: 0))
        p.addLine(to: CGPoint(x: right, y: 6))
        p.addCurve(to: CGPoint(x: x, y: 18),
                   control1: CGPoint(x: right, y: 15),
                   control2: CGPoint(x: x, y: 15 - flare))
        p.addCurve(to: CGPoint(x: x - 19, y: r.height),
                   control1: CGPoint(x: x, y: r.height - 5),
                   control2: CGPoint(x: x - 5, y: r.height))
        p.addLine(to: CGPoint(x: inset + 19, y: r.height))
        p.addCurve(to: CGPoint(x: inset, y: 18),
                   control1: CGPoint(x: inset + 5, y: r.height),
                   control2: CGPoint(x: inset, y: r.height - 5))
        p.addCurve(to: CGPoint(x: left, y: 6),
                   control1: CGPoint(x: inset, y: 15 - flare),
                   control2: CGPoint(x: left, y: 15))
        p.addLine(to: CGPoint(x: left, y: 0))
        p.closeSubpath()
        return p
    }
}

/// 玻璃保留均匀底色，随演唱移动的柔光单独绘制在内侧。
private struct RibbonGlass: View {
    let edge: LyricsEdge
    let ink: Color
    let darkInk: Bool
    let glow: Double
    let row: Ribbon.Row?
    let clock: SongClock
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let base = Color(white: darkInk ? 0.96 : 0.045)
        ZStack {
            if reduceTransparency {
                edge.fill(base)
            } else {
                edge.fill(.regularMaterial)
                edge.fill(base.opacity(darkInk ? 0.86 : 0.78))
                if glow > 0 {
                    TimelineView(.animation(minimumInterval: 1.0 / 30,
                                             paused: reduceMotion || row?.motions.isEmpty != false)) { frame in
                        let x = reduceMotion ? 0.5 : row?.front(at: clock.at(frame.date)) ?? 0.5
                        let center = UnitPoint(x: 0.5 + (x - 0.5) * (edge.width - 40) / 308, y: 0.84)
                        edge.fill(RadialGradient(colors: [ink.opacity(0.29 * glow), ink.opacity(0.09 * glow), .clear],
                                                 center: center, startRadius: 0, endRadius: edge.width * 0.47))
                    }
                }
                edge.stroke(LinearGradient(colors: [.clear, .white.opacity(0.12), ink.opacity(0.42 * glow)],
                                           startPoint: .top, endPoint: .bottom), lineWidth: 1.6)
                    .clipShape(edge)
            }
        }
        .overlay(alignment: .top) { Color.black.frame(width: edge.neck, height: 8) }
        .environment(\.colorScheme, darkInk ? .light : .dark)
        .allowsHitTesting(false)
    }
}

/// 只移动文字的渲染层，避免在小幅位移时重新对齐到整像素。
private struct SingingGlyph: View {
    let glyph: String
    let width: CGFloat
    let lift: Double
    let light: Double
    let reduceMotion: Bool

    var body: some View {
        Text(glyph)
            .font(.system(size: 14, weight: .semibold))
            .fixedSize()
            .frame(width: width)
            .mask {
                if light <= 0 || light >= 1 || reduceMotion {
                    Color.white.opacity(0.5 + 0.5 * light)
                } else {
                    // 整个渐变的中点经过字心时，正好是这个字的起唱点。
                    let edge = 2 * light - 0.5
                    LinearGradient(colors: [.white, .white.opacity(0.5)],
                                   startPoint: UnitPoint(x: edge - 0.5, y: 0.5),
                                   endPoint: UnitPoint(x: edge + 0.5, y: 0.5))
                }
            }
            .projectionEffect(ProjectionTransform(CGAffineTransform(
                translationX: 0, y: reduceMotion ? 0 : 1.85 - 3.25 * lift
            )))
    }
}

struct SingingLine: View {
    let row: Ribbon.Row
    let position: Int
    let clock: SongClock
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if row.notes.isEmpty {
            Text(row.text).font(.system(size: 14, weight: .medium))
                .lineLimit(1).minimumScaleFactor(0.76)
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 60, paused: position != 0 || clock.rate == 0)) { frame in
                let time = clock.at(frame.date)
                let width = row.advances.reduce(0,+)
                GeometryReader { geo in
                    let factor = min(1, geo.size.width / max(1, width))
                    HStack(spacing: 0) {
                        ForEach(row.notes.indices, id: \.self) { i in
                            let motion = row.motions[i]
                            SingingGlyph(glyph: row.notes[i].glyph, width: row.advances[i],
                                         lift: motion.lift(at: time), light: motion.highlight(at: time),
                                         reduceMotion: reduceMotion)
                        }
                    }
                    .fixedSize()
                    .scaleEffect(factor)
                    .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .accessibilityElement().accessibilityLabel(row.text)
        }
    }
}

struct Ribbon: View {
    struct Row: Identifiable, Equatable {
        let id: Int
        let text: String
        let notes: [Syllable]
        let advances: [CGFloat]
        let motions: [WordMotion]

        /// 用与字形相同的上浮曲线及排版宽度计算光心，避免在相邻字之间跳动。
        func front(at time: Double) -> Double {
            guard !motions.isEmpty else { return 0.5 }
            let distance = zip(motions, advances).reduce(0.0) { $0 + $1.0.lift(at: time) * $1.1 }
            return distance / max(1, advances.reduce(0, +))
        }

        init(id: Int, text: String, notes: [Syllable]) {
            self.id = id
            self.text = text
            self.notes = notes
            motions = WordMotion.plan(notes)
            let font = NSFont.systemFont(ofSize: 14, weight: .semibold)
            advances = notes.map { ($0.glyph as NSString).size(withAttributes: [.font: font]).width }
        }
    }
    @ObservedObject var palette: LyricPalette
    let rows: [Row]
    let index: Int
    let neck: CGFloat
    let width: CGFloat
    let clock: SongClock
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var animateLine = false
    var controls = false
    var playing = false
    var notice: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let ink = palette.ink
        let glow = reduceTransparency ? 0.0 : palette.glow
        let dark = palette.darkInk
        let motion: Animation? = reduceMotion ? nil : .timingCurve(0.3, 0.75, 0.18, 1, duration: 0.5)
        ZStack {
            RibbonGlass(edge: LyricsEdge(neck: neck, width: width), ink: ink, darkInk: dark,
                        glow: glow, row: controls || notice != nil ? nil : rows.first { $0.id == index }, clock: clock)
                .animation(motion, value: width)
            ZStack {
                if let notice {
                    Text(notice).font(.system(size: 12))
                } else if controls {
                    HStack(spacing: 0) {
                        ForEach(Transport.allCases, id: \.self) { action in
                            Image(systemName: action.symbol(playing: playing))
                                .font(.system(size: action == .toggle ? 14 : 12, weight: .semibold))
                                .foregroundStyle(action == .toggle ? ink : ink.opacity(0.8))
                                .frame(width: 48, height: 24)
                                .accessibilityLabel(action.label(playing: playing))
                        }
                    }
                } else {
                    ForEach(rows) { row in
                        let position = row.id - index
                        SingingLine(row: row, position: position, clock: clock)
                            .scaleEffect(position == 0 ? 1 : 0.94)
                            .opacity(position == 0 ? 1 : 0)
                            .blur(radius: position == 0 || reduceMotion ? 0 : 2)
                            .offset(y: reduceMotion ? 0 : CGFloat(position) * 23)
                            .accessibilityHidden(position != 0)
                            .transition(.opacity)
                    }
                }
            }
            .frame(width: width - 34, height: 26)
            .mask(LinearGradient(colors: [.clear, .black, .black, .black, .black, .clear],
                                 startPoint: .top, endPoint: .bottom))
            .foregroundStyle(ink)
            .compositingGroup()
            .shadow(color: (dark ? Color.white : Color.black).opacity(0.65), radius: 0.8, y: 0.5)
            .shadow(color: ink.opacity(0.42 * glow), radius: 5)
            .offset(y: 4)
            .animation(animateLine ? motion : nil, value: index)
            .animation(.easeOut(duration: 0.16), value: controls)
        }
    }
}
