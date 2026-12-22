import Foundation

struct Track: Decodable {
    let title: String
    let artist: String
    let album: String?
    let duration: Double?
    let playing: Bool
    let elapsedTimeNow: Double?
    let elapsedTime: Double?
    let playbackRate: Double?
    var id: [String] { [title, artist, album ?? "", String(Int(duration ?? 0))] }

    static func current(process: Process) -> Track? {
        guard let script = Bundle.main.url(forResource: "mediaremote-adapter", withExtension: "pl"),
              let framework = Bundle.main.privateFrameworksURL?.appendingPathComponent("MediaRemoteAdapter.framework")
        else { return nil }
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/perl")
        process.arguments = [script.path, framework.path, "get", "--bundle-id=com.tencent.QQMusicMac",
                             "--now", "--no-artwork", "--micros"]
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            // 默认时间戳舍入到秒，改用同一单位的高精度时间。
            let raw = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
            let seconds = raw.map { item in
                var copy = item
                for key in ["duration", "elapsedTime", "elapsedTimeNow"] {
                    if let us = item[key + "Micros"] as? Double { copy[key] = us / 1_000_000 }
                }
                return copy
            }
            let items = try JSONDecoder().decode([Track].self, from: JSONSerialization.data(withJSONObject: seconds))
            return items.first(where: { $0.playing }) ?? items.first
        } catch { return nil }
    }
}

struct Verse: Equatable {
    let time: Double
    let text: String
    var notes: [Syllable] = []
    static func parse(_ lrc: String) -> [Verse] {
        let offset = lrc.firstMatch(of: #/\[offset:([+-]?\d+)\]/#).flatMap { Double($0.1) } ?? 0
        var entries = [Verse]()
        for row in lrc.split(whereSeparator: \.isNewline) {
            let stamps = row.matches(of: #/\[(\d+):(\d{1,2}(?:\.\d+)?)\]/#)
            guard let last = stamps.last else { continue }
            let text = row[last.range.upperBound...].trimmingCharacters(in: .whitespaces)
            for stamp in stamps {
                guard let m = Double(stamp.1), let s = Double(stamp.2), s < 60 else { continue }
                entries.append(Verse(time: m * 60 + s - offset / 1000, text: text))
            }
        }
        return entries.sorted { $0.time < $1.time }
    }
}

enum QQ {
    static func request(_ path: String, _ args: [String: String]) async throws -> [String: Any] {
        var parts = URLComponents(string: "https://c.y.qq.com/" + path)!
        parts.queryItems = args.map { URLQueryItem(name: $0.key, value: $0.value) }
        parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        var req = URLRequest(url: parts.url!, timeoutInterval: 6)
        req.setValue("https://y.qq.com/", forHTTPHeaderField: "Referer")
        req.httpShouldHandleCookies = false
        let (data, _) = try await session.data(for: req)
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              obj["code"] as? Int == 0 else { throw URLError(.badServerResponse) }
        return obj
    }
    static let session = URLSession(configuration: .ephemeral)

    static func normalize(_ text: String) -> String {
        text.lowercased().filter { $0.isLetter || $0.isNumber }
    }

    static func live(_ value: String) -> Bool {
        value.lowercased().contains(#/\blive\b|演唱会|演唱會|巡演|现场|現場|concert|音乐节|音樂節/#)
    }

    static func match(_ song: [String: Any], _ track: Track) -> Int? {
        guard let name = song["songname"] as? String, let artists = song["singer"] as? [[String: Any]],
              artists.compactMap({ $0["name"] as? String }).contains(where: {
                  !normalize($0).isEmpty && normalize(track.artist).contains(normalize($0))
              }) else { return nil }
        let album = song["albumname"] as? String ?? ""
        let expected = track.album ?? ""
        let sameAlbum = !expected.isEmpty && normalize(album) == normalize(expected)
        let isLive = live(track.title) || live(expected)
        guard isLive == (live(name) || live(album)) else { return nil }
        let exact = normalize(name) == normalize(track.title)
        guard exact || (sameAlbum && normalize(base(name)) == normalize(base(track.title))) else { return nil }
        let interval = (song["interval"] as? NSNumber)?.doubleValue
        let difference = abs((interval ?? 0) - (track.duration ?? 0))
        if isLive {
            guard expected.isEmpty ? (exact && track.duration != nil) : sameAlbum else { return nil }
        }
        if track.duration != nil && (interval == nil || difference > (isLive ? 2 : 5)) { return nil }
        return (sameAlbum ? 50 : 0) + (exact ? 20 : 0) - (track.duration == nil ? 0 : Int(difference * 3))
    }
    static func base(_ name: String) -> String {
        String(name.prefix { $0 != "(" && $0 != "（" }).trimmingCharacters(in: .whitespaces)
    }
    static func lyrics(_ track: Track) async throws -> Lyrics {
        var queries = [base(track.title) + " " + track.artist]
        if let album = track.album, !album.isEmpty {
            queries.insert(base(track.title) + " " + album, at: 0)
        }
        for query in queries {
            try Task.checkCancellation()
            let response = try await request("soso/fcgi-bin/client_search_cp",
                ["format":"json","n":"30","p":"1","w":query])
            let data = response["data"] as? [String: Any]
            let songs = data?["song"] as? [String: Any]
            let list = songs?["list"] as? [[String: Any]] ?? []
            let matches = list.compactMap { song -> (score: Int, mid: String, id: String?)? in
                guard let score = match(song,track), let mid = song["songmid"] as? String else { return nil }
                return (score, mid, (song["songid"] as? NSNumber)?.stringValue)
            }.sorted { $0.score > $1.score }
            guard let best = matches.first else { continue }
            if (track.album ?? "").isEmpty, live(track.title),
               matches.contains(where: { $0.score == best.score && $0.mid != best.mid }) { continue }
            let mid = best.mid
            if let precise = try await Lyrics.precise(mid: mid, id: best.id, track: track) { return precise }
            try Task.checkCancellation()
            let result = try await request("lyric/fcgi-bin/fcg_query_lyric_new.fcg",
                ["format":"json","nobase64":"1","songmid":mid])
            let lines = Verse.parse(result["lyric"] as? String ?? "")
            if !lines.isEmpty { return Lyrics(lines: lines, source: "逐行 LRC · QQ 音乐") }
        }
        return .empty
    }
}

/// 歌词文件的原始时间只用来定位，不随视觉缓动而改变。
struct Syllable: Equatable {
    let glyph: String
    let start: Double
    let rise: Double
}

/// 同一字的位移和高光各用一条时间曲线，均以标注起唱时刻为中心。
struct WordMotion: Equatable {
    let onset: Double
    let radius: Double
    let sweep: Double

    static func plan(_ notes: [Syllable]) -> [Self] {
        notes.indices.map { i in
            let note = notes[i]
            let left = i > 0 ? note.start - notes[i - 1].start : 0
            let right = i + 1 < notes.count ? notes[i + 1].start - note.start : 0
            // 计算邻字间距，长间奏不提前唤起下一句。慢句的相邻字有足够长的重叠。
            let spacing = max(left, right, min(note.rise, 0.48))
            let radius = min(0.82, max(0.35, spacing * 1.32))
            let sweep = min(0.34, max(0.16, note.rise * 0.68))
            return Self(onset: note.start, radius: radius, sweep: sweep)
        }
    }

    func lift(at time: Double) -> Double {
        let u = min(1, max(0, 0.5 + (time - onset) / (2 * radius)))
        return u * u * (3 - 2 * u)
    }

    func highlight(at time: Double) -> Double {
        min(1, max(0, 0.5 + (time - onset) / sweep))
    }
}

/// 小误差在下一次采样前逐渐消化，切歌、重新播放和拖动进度时直接对齐。
final class SongClock {
    private var base = 0.0
    private var date = Date()
    private var correction = 0.0
    private(set) var rate = 0.0
    var offset = 0.0

    func sync(time: Double, rate: Double, at now: Date, reset: Bool) {
        let predicted = at(now) - offset
        let delta = time - predicted
        let smooth = !reset && rate > 0 && rate == self.rate && abs(delta) < 0.75
        base = smooth ? predicted : time
        correction = smooth ? min(0.1, max(-0.1, delta * 0.35)) : 0
        date = now
        self.rate = rate
    }

    func at(_ now: Date) -> Double {
        let elapsed = now.timeIntervalSince(date)
        let k = min(1, max(0, elapsed / 1.2))
        return base + elapsed * rate + correction * k * k * (3 - 2 * k) + offset
    }
}
