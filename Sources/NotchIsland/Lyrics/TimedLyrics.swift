import Foundation

struct Lyrics {
    let lines: [Verse]
    let source: String
    static let empty = Lyrics(lines: [], source: "未找到匹配版本")

    // 现场版的返场、掌声和间奏可能很长，唱完后不一直停留在最后一个字。
    func withInstrumentalBreaks(duration: Double?) -> [Verse] {
        var result = [Verse]()
        for (i, row) in lines.enumerated() {
            result.append(row)
            guard let last = row.notes.last else { continue }
            let end = last.start + last.rise
            let next = i + 1 < lines.count ? lines[i + 1].time : duration ?? end
            if end > row.time && next - end > 5 {
                result.append(Verse(time: end + 0.8, text: ""))
            }
        }
        return result
    }

    static func qrc(_ raw: String) -> [Verse] {
        let offset = (raw.firstMatch(of: #/\[offset:([+-]?\d+)\]/#).flatMap { Double($0.1) } ?? 0) / 1000
        var rows = [Verse]()
        for line in raw.split(whereSeparator: \.isNewline) {
            guard let header = line.prefixMatch(of: #/\[(\d+),(\d+)\]/#),
                  let ms = Double(header.1) else { continue }
            var cursor = header.range.upperBound
            var notes = [Syllable]()
            for stamp in line.matches(of: #/\((\d+),(\d+)\)/#) {
                let word = String(line[cursor..<stamp.range.lowerBound])
                cursor = stamp.range.upperBound
                guard !word.isEmpty, let start = Double(stamp.1), let duration = Double(stamp.2) else { continue }
                notes.append(Syllable(glyph: word, start: start / 1000 - offset, rise: duration / 1000))
            }
            if !notes.isEmpty {
                rows.append(Verse(time: ms / 1000 - offset, text: notes.map(\.glyph).joined(), notes: notes))
            }
        }
        return rows.sorted { $0.time < $1.time }
    }

    static func seconds(_ raw: String?) -> Double? {
        guard let raw else { return nil }
        var result = 0.0
        for part in raw.split(separator: ":") {
            guard let n = Double(part), n >= 0, n.isFinite else { return nil }
            result = result * 60 + n
        }
        return result
    }

    static func ttml(_ data: Data) -> [Verse] {
        guard let xml = String(data: data, encoding: .utf8), !xml.contains("<!DOCTYPE"),
              let doc = try? XMLDocument(data: data, options: [.nodeLoadExternalEntitiesNever, .nodePreserveWhitespace]),
              let lines = try? doc.nodes(forXPath: "//*[local-name()='p']") else { return [] }
        var rows = [Verse]()
        for case let p as XMLElement in lines {
            guard let begin = seconds(p.attribute(forName: "begin")?.stringValue) else { continue }
            var notes = [Syllable]()
            for child in p.children ?? [] {
                if child.kind == .text, let gap = child.stringValue, !gap.isEmpty,
                   gap.allSatisfy(\.isWhitespace), let prev = notes.last {
                    notes.append(Syllable(glyph: " ", start: prev.start, rise: prev.rise))
                    continue
                }
                guard let span = child as? XMLElement, span.localName == "span",
                      span.attribute(forName: "ttm:role") == nil,
                      let text = span.stringValue, !text.isEmpty,
                      let from = seconds(span.attribute(forName: "begin")?.stringValue),
                      let to = seconds(span.attribute(forName: "end")?.stringValue), to >= from else { continue }
                notes.append(Syllable(glyph: text, start: from, rise: to - from))
            }
            if !notes.isEmpty {
                rows.append(Verse(time: begin, text: notes.map(\.glyph).joined(), notes: notes))
            }
        }
        return rows.sorted { $0.time < $1.time }
    }

    static func valid(_ rows: [Verse], duration: Double?) -> Bool {
        guard rows.contains(where: { $0.notes.count > 1 }) else { return false }
        let limit = (duration ?? 86400) + 4
        return rows.allSatisfy { row in
            row.time < limit && row.notes.allSatisfy { $0.start >= -5 && $0.start < limit && $0.rise >= 0 }
        }
    }

    static func fetch(_ url: URL) async throws -> Data {
        try Task.checkCancellation()
        let (data, response) = try await QQ.session.data(for: URLRequest(url: url, timeoutInterval: 5))
        guard (response as? HTTPURLResponse)?.statusCode == 200, data.count < 2_000_000 else {
            throw URLError(.badServerResponse)
        }
        return data
    }

    static func precise(mid: String, id: String?, track: Track) async throws -> Lyrics? {
        // 只按已核对的歌曲 ID 请求，不使用同名录音室版代替现场版。
        if let id, let url = URL(string: "https://itapi.top/api/QQMusicLyric?id=\(id)&format=qrc&type=json"),
           let data = try? await fetch(url),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let content = obj["data"] as? [String: Any], let raw = content["content"] as? String {
            let rows = qrc(raw)
            if valid(rows, duration: track.duration) {
                return Lyrics(lines: rows, source: "逐字 QRC · ITAPI")
            }
        }
        for key in [mid, id].compactMap({ $0 }) {
            try Task.checkCancellation()
            guard key.allSatisfy({ $0.isLetter || $0.isNumber }),
                  let url = URL(string: "https://raw.githubusercontent.com/amll-dev/amll-ttml-db/main/qq-lyrics/\(key).ttml"),
                  let data = try? await fetch(url) else { continue }
            let rows = ttml(data)
            if valid(rows, duration: track.duration) {
                return Lyrics(lines: rows, source: "逐词 TTML · AMLL")
            }
        }
        return nil
    }
}
