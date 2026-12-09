import Foundation

/// The library as PodCraft on the Mac serves it (GET /api/<code>/library.json).
struct RemoteLibrary: Codable, Hashable {
    var name: String
    var shows: [RemoteShow]
    /// Channels: feeds built on the Mac, each a group of shows (older Macs don't send them).
    var feeds: [RemoteFeed]?
}

struct RemoteFeed: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var author: String
    var summary: String
    var artwork: URL?
    var showIDs: [String]
}

struct RemoteShow: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var author: String
    var summary: String
    var artwork: URL?
    var episodes: [RemoteEpisode]
    /// The feed's language ("en-us"), for transcribing on the phone. Not sent by the Mac.
    var language: String?
    /// The feed's Apple Podcasts categories (<itunes:category>), main ones before their subcategories. Not sent by the Mac.
    var categories: [String]? = nil
}

struct RemoteChapter: Codable, Hashable, Identifiable {
    var start: Double
    var title: String
    var id: Double { start }
}

struct RemoteEpisode: Codable, Identifiable, Hashable {
    var id: String
    var showID: String
    var title: String
    var summary: String
    var published: Date
    var duration: Double
    var position: Double
    var played: Bool
    var isVideo: Bool
    var media: URL
    var artwork: URL?
    var hasTranscript: Bool
    var chapters: [RemoteChapter]
    /// Downloaded and cleaned on the Mac (sponsors cut, chapters); otherwise it streams as the show published it.
    var onMac: Bool?
    /// The same episode on the show's official YouTube channel (a video id), when the Mac verified one.
    var youtube: String? = nil
    /// A transcript the show publishes (<podcast:transcript>), and its type ("text/vtt", "application/json", …).
    var transcriptURL: URL?
    var transcriptType: String?

    var isOnMac: Bool { onMac ?? true }
}

// Text as feeds and the Mac send it can still hold HTML escapes ("&#039;") or misread UTF-8 ("Ã³").
extension RemoteLibrary {
    var readable: RemoteLibrary {
        var lib = self
        lib.shows = shows.map(\.readable)
        lib.feeds = feeds?.map { f in
            var f = f
            f.title = f.title.readable; f.author = f.author.readable
            return f
        }
        return lib
    }
}

extension RemoteShow {
    var readable: RemoteShow {
        var s = self
        s.title = title.readable; s.author = author.readable
        s.episodes = episodes.map(\.readable)
        return s
    }
}

extension RemoteEpisode {
    var readable: RemoteEpisode {
        var e = self
        e.title = title.readable
        e.chapters = chapters.map { RemoteChapter(start: $0.start, title: $0.title.readable) }
        return e
    }
}

struct TranscriptLine: Codable, Hashable, Identifiable {
    var start: Double
    var end: Double
    var text: String
    /// Who is speaking, when the transcript says.
    var speaker: String? = nil
    var id: Double { start }
}

/// One episode with its transcript (GET /api/<code>/episodes/<id>.json).
struct EpisodeDetail: Codable {
    var transcript: [TranscriptLine]
}

enum Fmt {
    static func clock(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let s = Int(seconds.rounded(.down))
        return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
                         : String(format: "%d:%02d", s / 60, s % 60)
    }

    static func remaining(_ seconds: Double) -> String {
        let minutes = Int((max(0, seconds) / 60).rounded(.up))
        if minutes >= 60 { return "\(minutes / 60) hr \(minutes % 60) min" }
        return "\(max(1, minutes)) min"
    }

    static let day: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        f.doesRelativeDateFormatting = true
        return f
    }()

    static func date(_ d: Date) -> String { day.string(from: d).uppercased() }

    /// Plain text from a show's HTML summary.
    static func plain(_ html: String) -> String {
        html.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .readable
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// Feeds often carry text that was escaped once too often ("El &#039;boquete&#039;"), or UTF-8 that a server
// read as Latin-1 ("canción" shown as "canciÃ³n"). `readable` turns both back into the text the show meant.
// (The same code as the Mac's Core/HTMLText.swift.)

extension String {
    /// The text with HTML character references (&amp; &#039; &#x2019; &eacute; …) decoded and
    /// UTF-8 that was misread as Latin-1 repaired. Text without either comes back unchanged.
    var readable: String { HTMLText.repairMojibake(htmlDecoded) }

    /// The text with HTML character references decoded. Twice-escaped text (&amp;#039;) is decoded fully.
    var htmlDecoded: String {
        guard contains("&") else { return self }
        var s = self
        for _ in 0..<3 {
            let next = HTMLText.decodeOnce(s)
            if next == s { break }
            s = next
        }
        return s
    }
}

enum HTMLText {
    private static let latin1 = """
    nbsp iexcl cent pound curren yen brvbar sect uml copy ordf laquo not shy reg macr deg plusmn sup2 sup3 \
    acute micro para middot cedil sup1 ordm raquo frac14 frac12 frac34 iquest Agrave Aacute Acirc Atilde Auml \
    Aring AElig Ccedil Egrave Eacute Ecirc Euml Igrave Iacute Icirc Iuml ETH Ntilde Ograve Oacute Ocirc Otilde \
    Ouml times Oslash Ugrave Uacute Ucirc Uuml Yacute THORN szlig agrave aacute acirc atilde auml aring aelig \
    ccedil egrave eacute ecirc euml igrave iacute icirc iuml eth ntilde ograve oacute ocirc otilde ouml divide \
    oslash ugrave uacute ucirc uuml yacute thorn yuml
    """

    static let named: [String: String] = {
        var map: [String: UInt32] = [
            "amp": 38, "lt": 60, "gt": 62, "quot": 34, "apos": 39,
            "OElig": 338, "oelig": 339, "Scaron": 352, "scaron": 353, "Yuml": 376, "fnof": 402,
            "circ": 710, "tilde": 732, "ensp": 8194, "emsp": 8195, "thinsp": 8201,
            "ndash": 8211, "mdash": 8212, "lsquo": 8216, "rsquo": 8217, "sbquo": 8218,
            "ldquo": 8220, "rdquo": 8221, "bdquo": 8222, "dagger": 8224, "Dagger": 8225,
            "bull": 8226, "hellip": 8230, "permil": 8240, "prime": 8242, "Prime": 8243,
            "lsaquo": 8249, "rsaquo": 8250, "euro": 8364, "trade": 8482,
        ]
        for (i, name) in latin1.split(separator: " ").enumerated() { map[String(name)] = 160 + UInt32(i) }
        return map.compactMapValues { Unicode.Scalar($0).map { String(Character($0)) } }
    }()

    static func decodeOnce(_ s: String) -> String {
        var out = ""
        out.reserveCapacity(s.utf8.count)
        var i = s.startIndex
        while let amp = s[i...].firstIndex(of: "&") {
            out += s[i..<amp]
            let after = s.index(after: amp)
            if let semi = s[after...].prefix(10).firstIndex(of: ";"),
               let decoded = character(for: s[after..<semi]) {
                out += decoded
                i = s.index(after: semi)
            } else {
                out += "&"
                i = after
            }
        }
        out += s[i...]
        return out
    }

    private static func character(for name: Substring) -> String? {
        guard name.first == "#" else { return named[String(name)] }
        let digits = name.dropFirst()
        let value: UInt32?
        if digits.first == "x" || digits.first == "X" { value = UInt32(digits.dropFirst(), radix: 16) }
        else { value = UInt32(digits) }
        guard let value, value != 0, let scalar = Unicode.Scalar(value) else { return nil }
        return String(Character(scalar))
    }

    /// "canciÃ³n" → "canción": UTF-8 bytes that were read as Windows-1252. Only text that is
    /// entirely such characters and turns back into valid UTF-8 is changed, so real text is left alone.
    static func repairMojibake(_ s: String) -> String {
        guard s.contains(where: { $0 == "Ã" || $0 == "Â" || $0 == "â" }),
              let bytes = s.data(using: .windowsCP1252),
              let fixed = String(data: bytes, encoding: .utf8),
              fixed != s else { return s }
        return fixed
    }
}
