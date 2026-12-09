import SwiftUI

// Discover: the Search tab with nothing typed. Charts for a chosen country, trending episodes,
// picks from the genres of the shows you follow, people and the shows they appear on, and every genre.
// Everything comes from Apple's public podcast directory (no key) and the shows' own feeds,
// with photos of people from Wikipedia.

// MARK: - Catalogue

struct DiscoverGenre: Hashable, Identifiable {
    let id: String
    let title: String
    let icon: String
    let colors: [Color]
    /// Apple's genre, for its charts. Nil for themes Apple has no genre for (built from searches).
    var appleID: Int? = nil
    /// Searches that make up a theme without an Apple genre.
    var terms: [String] = []

    static func == (a: Self, b: Self) -> Bool { a.id == b.id }
    func hash(into h: inout Hasher) { h.combine(id) }

    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private static func g(_ id: String, _ title: String, _ icon: String, _ a: Color, _ b: Color, _ apple: Int) -> DiscoverGenre {
        DiscoverGenre(id: id, title: title, icon: icon, colors: [a, b], appleID: apple)
    }

    private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> Color { Color(red: r / 255, green: g / 255, blue: b / 255) }

    static let all: [DiscoverGenre] = [
        g("crime", "True Crime", "magnifyingglass", rgb(150, 30, 45), rgb(60, 12, 30), 1488),
        g("news", "News", "newspaper.fill", rgb(40, 90, 170), rgb(20, 40, 95), 1489),
        g("politics", "Politics", "building.columns.fill", rgb(70, 70, 150), rgb(30, 30, 80), 1527),
        g("comedy", "Comedy", "theatermasks.fill", rgb(245, 160, 20), rgb(220, 80, 30), 1303),
        DiscoverGenre(id: "lgbtq", title: "LGBTQ+", icon: "heart.fill",
                      colors: [rgb(228, 3, 3), rgb(255, 140, 0), rgb(255, 205, 0), rgb(0, 160, 70), rgb(0, 77, 255), rgb(117, 7, 135)],
                      terms: ["LGBTQ", "queer", "gay", "trans"]),
        g("society", "Society & Culture", "person.3.fill", rgb(190, 90, 120), rgb(110, 40, 80), 1324),
        g("history", "History", "scroll.fill", rgb(160, 110, 60), rgb(90, 55, 25), 1487),
        g("science", "Science", "atom", rgb(20, 150, 160), rgb(10, 70, 100), 1533),
        g("technology", "Technology", "cpu.fill", rgb(60, 70, 90), rgb(20, 25, 40), 1318),
        g("business", "Business", "chart.line.uptrend.xyaxis", rgb(30, 130, 90), rgb(10, 70, 55), 1321),
        g("sports", "Sports", "sportscourt.fill", rgb(230, 90, 40), rgb(150, 40, 20), 1545),
        g("health", "Health & Fitness", "heart.text.square.fill", rgb(230, 70, 110), rgb(160, 30, 80), 1512),
        g("tv", "TV & Film", "film.fill", rgb(120, 50, 170), rgb(55, 20, 95), 1309),
        g("music", "Music", "music.note", rgb(240, 60, 90), rgb(130, 20, 90), 1310),
        g("arts", "Arts", "paintpalette.fill", rgb(220, 120, 160), rgb(140, 60, 140), 1301),
        g("fiction", "Fiction", "book.fill", rgb(90, 60, 140), rgb(40, 25, 80), 1483),
        g("documentary", "Documentary", "video.fill", rgb(80, 100, 110), rgb(30, 45, 55), 1543),
        g("education", "Education", "graduationcap.fill", rgb(40, 120, 200), rgb(20, 60, 130), 1304),
        g("kids", "Kids & Family", "figure.2.and.child.holdinghands", rgb(255, 170, 60), rgb(240, 110, 70), 1305),
        g("religion", "Religion & Spirituality", "sparkles", rgb(150, 130, 200), rgb(80, 60, 140), 1314),
        g("leisure", "Leisure", "gamecontroller.fill", rgb(0, 169, 157), rgb(0, 95, 100), 1502),
    ]

    static func with(id: String) -> DiscoverGenre? { all.first { $0.id == id } }

    /// The word a Spanish-speaking country's directory knows the genre by, to search with.
    private static let spanish = ["crime": "true crime", "news": "noticias", "politics": "política", "comedy": "comedia",
                                  "society": "sociedad", "history": "historia", "science": "ciencia", "technology": "tecnología",
                                  "business": "negocios", "sports": "deportes", "health": "salud", "tv": "cine y series",
                                  "music": "música", "arts": "arte", "fiction": "ficción", "documentary": "documental",
                                  "education": "educación", "kids": "niños", "religion": "espiritualidad", "leisure": "ocio"]

    func searchTerm(for region: String) -> String {
        DiscoverRegion.isSpanish(region) ? (Self.spanish[id] ?? title) : title
    }

    /// The genre of a feed's categories (Apple's English names), the most specific one.
    static func matching(feedCategories categories: [String]) -> DiscoverGenre? {
        categories.reversed().lazy.compactMap { c in all.first { $0.appleID != nil && $0.title.caseInsensitiveCompare(c) == .orderedSame } }.first
    }

    /// The genre a show belongs to, from Apple's ids (the show's own genre comes first).
    static func matching(_ appleIDs: [String]) -> DiscoverGenre? {
        for raw in appleIDs {
            if let n = Int(raw), let g = all.first(where: { $0.appleID == n }) { return g }
        }
        return nil
    }
}

enum DiscoverRegion {
    static let codes = ["es", "us", "gb", "mx", "ar", "co", "cl", "pe", "ca", "au", "ie", "fr", "de", "it", "pt", "br", "nl", "se", "jp", "in"]

    static var device: String { Locale.current.region?.identifier.lowercased() ?? "us" }

    static func name(_ code: String) -> String {
        Locale.current.localizedString(forRegionCode: code.uppercased()) ?? code.uppercased()
    }

    static var choices: [String] {
        let here = device
        return codes.contains(here) ? codes : [here] + codes
    }

    static func isSpanish(_ code: String) -> Bool { ["es", "mx", "ar", "co", "cl", "pe"].contains(code) }
}

/// Someone to find on podcasts: their own shows, and the episodes of other shows they appear on.
struct DiscoverPerson: Hashable, Identifiable {
    var name: String
    /// A picture to show when Wikipedia has none: the artwork of their show, or of the episode they're on.
    var artwork: URL? = nil
    var id: String { name }

    static func == (a: Self, b: Self) -> Bool { a.name == b.name }
    func hash(into h: inout Hasher) { h.combine(name) }

    private static let global = ["Barack Obama", "Michelle Obama", "Taylor Swift", "Malcolm Gladwell", "Brené Brown",
                                 "Neil deGrasse Tyson", "Yuval Noah Harari", "Conan O'Brien", "Pedro Pascal", "Mel Robbins",
                                 "Billie Eilish", "Tom Hanks", "LeBron James", "Esther Perel"]
    private static let spain = ["Ibai Llanos", "David Broncano", "Jordi Évole", "Jordi Wild", "Rosalía", "Rafa Nadal",
                                "Andreu Buenafuente", "Ignatius Farray", "Henar Álvarez", "Carolina Iglesias", "Quequé",
                                "Iñaki Gabilondo", "Pedro Almodóvar", "Penélope Cruz", "Javier Bardem", "Ana Morgade",
                                "Javier Sardá", "Marc Giró", "Lola Índigo", "Aitana"]
    private static let latam = ["Bad Bunny", "Shakira", "Lionel Messi", "Guillermo del Toro", "Karol G", "Ricardo Darín",
                                "Gael García Bernal", "Residente"]
    private static let britain = ["David Attenborough", "Stephen Fry", "Louis Theroux", "Dua Lipa", "Gary Lineker", "Adele",
                                  "Richard Osman"]

    /// Well-known people for a country, then the same few everywhere.
    static func featured(for region: String) -> [DiscoverPerson] {
        let local: [String] = switch region {
        case "es": spain + latam.prefix(3)
        case "mx", "ar", "co", "cl", "pe": latam + spain.prefix(4)
        case "gb", "ie": britain
        default: []
        }
        var seen = Set<String>()
        return (local + global).filter { seen.insert($0).inserted }.map { DiscoverPerson(name: $0) }
    }

    private static let notAPerson = ["media", "podcast", "network", "studio", "radio", "news", "times", "production",
                                     "wondery", "npr", "bbc", "iheart", "audio", "group", "inc", "llc", "cadena", "ser",
                                     "cope", "onda", "public", "the ", "spotify", "ted", "magazine", "channel", "tv",
                                     "press", "company", "show", "sounds", "original", "universidad", "university", "cannon",
                                     "club", "project", "pod", "team", "crew", "collective", "house", "records", "films"]
    /// Words a title can start with that aren't the start of a name.
    private static let notAName: Set<String> = ["el", "la", "los", "las", "lo", "un", "una", "the", "a", "an", "de", "del",
                                                "por", "qué", "que", "cómo", "como", "por qué", "with", "con", "en", "y",
                                                "and", "my", "our", "your", "mi", "tu", "su", "this", "este", "esta", "episode",
                                                "episodio", "capítulo", "parte", "part", "especial", "special", "bonus",
                                                "live", "directo", "season", "temporada", "nuevo", "new", "best", "top",
                                                "feat", "ft", "vs", "entrevista", "interview", "q", "ep", "ask", "dear", "mr",
                                                "mrs", "dr", "san", "santa", "real", "gran", "big", "little", "black", "white",
                                                "trailer", "extra", "hoy", "today", "happy", "feliz", "all", "todo", "todos"]

    /// Whether a short run of words looks like someone's name: two to four capitalised words, not a phrase.
    static func looksLikeName(_ words: [Substring]) -> Bool {
        guard (2...4).contains(words.count) else { return false }
        let joined = words.joined(separator: " ").lowercased()
        guard let first = words.first?.lowercased(), !notAName.contains(first),
              !notAPerson.contains(where: { joined.contains($0) }) else { return false }
        return words.allSatisfy { w in
            guard let c = w.first, c.isUppercase, w.count >= 2, !w.contains(where: \.isNumber) else { return false }
            // SHOUTED words are titles, not names.
            return w.dropFirst().contains(where: \.isLowercase)
        }
    }

    /// Names in an episode title, like "Bruno Sol & Dani Quesada" in "#395 - Bruno Sol & Dani Quesada | …".
    static func names(in title: String) -> [String] {
        var text = title
        for sep in [" y ", " and ", " with ", " con ", " ft. ", " feat. ", " x ", " vs. ", " vs "] {
            text = text.replacingOccurrences(of: sep, with: "|")
        }
        let parts = text.components(separatedBy: CharacterSet(charactersIn: "|-–—:,&()[]#/+¿?¡!\"“”«».;"))
        var found: [String] = []
        for part in parts {
            let words = part.split(separator: " ")
            // The longest run of capitalised words in the part.
            var run: [Substring] = []
            func flush() { if looksLikeName(run) { found.append(run.joined(separator: " ")) }; run = [] }
            for w in words {
                if w.first?.isUppercase == true { run.append(w) } else { flush() }
            }
            flush()
        }
        return found
    }

    /// The hosts and authors of shows in the library: names that look like a person's.
    static func hosts(of shows: [RemoteShow]) -> [DiscoverPerson] {
        hostCandidates(of: shows)
    }

    private static func hostCandidates(of shows: [RemoteShow]) -> [DiscoverPerson] {
        var seen = Set<String>()
        var people: [DiscoverPerson] = []
        for show in shows {
            let names = show.author
                .replacingOccurrences(of: " and ", with: ",").replacingOccurrences(of: " y ", with: ",")
                .replacingOccurrences(of: "&", with: ",").replacingOccurrences(of: " with ", with: ",")
                .split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            for name in names {
                let words = name.split(separator: " ")
                guard looksLikeName(words), name.caseInsensitiveCompare(show.title) != .orderedSame,
                      seen.insert(name.lowercased()).inserted else { continue }
                people.append(DiscoverPerson(name: name, artwork: show.artwork))
            }
        }
        return people
    }
}

/// An episode found through the directory or a chart show's feed, with the show to open.
struct DiscoverEpisode: Hashable, Identifiable {
    var episode: RemoteEpisode
    var show: PodcastLink
    var id: String { episode.id }
}

extension PodcastLink {
    /// Without repeats: the same feed, or the same show listed twice in the directory under one name.
    static func unique(_ links: [PodcastLink]) -> [PodcastLink] {
        var ids = Set<String>(), titles = Set<String>()
        return links.filter { link in
            let title = link.title.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
                + "|" + link.author.lowercased()
            return ids.insert(link.id).inserted && titles.insert(title).inserted
        }
    }
}

/// The "See All" pages of Discover's rows.
enum DiscoverList: Hashable {
    case topShows, trending, forYou, newFromYourShows
}

// MARK: - Directory

/// An episode as Apple's directory returns it (search with entity=podcastEpisode, or lookup).
struct DirectoryEpisode: Decodable {
    var kind: String?
    var wrapperType: String?
    var trackId: Int?
    var trackName: String?
    var collectionId: Int?
    var collectionName: String?
    var artistName: String?
    var feedUrl: String?
    var artworkUrl600: String?
    var artworkUrl160: String?
    var episodeUrl: String?
    var episodeGuid: String?
    var releaseDate: String?
    var trackTimeMillis: Double?
    var description: String?
    var shortDescription: String?
    var episodeContentType: String?
}

struct WikiPerson: Decodable {
    var type: String?
    var description: String?
    var extract: String?
    var thumbnail: Thumb?
    struct Thumb: Decodable { var source: String }
    var photo: URL? { type == "disambiguation" ? nil : thumbnail.flatMap { URL(string: $0.source) } }
}

/// Decodes what it can: one odd entry doesn't empty the whole list.
private struct Lenient<T: Decodable>: Decodable {
    var value: T?
    init(from decoder: Decoder) throws { value = try? T(from: decoder) }
}

extension Directory {
    private struct Page<T: Decodable>: Decodable {
        var results: [T]
        private enum Keys: String, CodingKey { case results }
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: Keys.self)
            results = try c.decode([Lenient<T>].self, forKey: .results).compactMap(\.value)
        }
    }

    private static func get(_ url: URL?) async -> Data? {
        guard let url else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? true else { return nil }
        return data
    }

    /// Apple's chart of top shows for a country, optionally in one genre, in chart order.
    static func chart(region: String, genre: Int?, limit: Int = 50) async -> [DirectoryResult] {
        let g = genre.map { "/genre=\($0)" } ?? ""
        guard let data = await get(URL(string: "https://itunes.apple.com/\(region)/rss/toppodcasts/limit=\(limit)\(g)/json")),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let feed = json["feed"] as? [String: Any] else { return [] }
        // A chart with a single show sends it on its own instead of in a list.
        let entries = (feed["entry"] as? [[String: Any]]) ?? ((feed["entry"] as? [String: Any]).map { [$0] } ?? [])
        let ids = entries.compactMap { (($0["id"] as? [String: Any])?["attributes"] as? [String: Any])?["im:id"] as? String }
        return await lookup(ids, country: region)
    }

    /// Shows by their directory ids, in the order asked.
    static func lookup(_ ids: [String], country: String) async -> [DirectoryResult] {
        guard !ids.isEmpty else { return [] }
        var c = URLComponents(string: "https://itunes.apple.com/lookup")!
        c.queryItems = [.init(name: "id", value: ids.joined(separator: ",")), .init(name: "country", value: country)]
        guard let data = await get(c.url),
              let found = (try? JSONDecoder().decode(Page<DirectoryResult>.self, from: data))?.results else { return [] }
        let order = Dictionary(ids.enumerated().map { ($1, $0) }, uniquingKeysWith: { a, _ in a })
        return found.filter { $0.feedUrl != nil }
            .sorted { (order[String($0.collectionId)] ?? .max) < (order[String($1.collectionId)] ?? .max) }
    }

    /// Shows matching a search, in one country's directory.
    static func searchShows(_ term: String, country: String, limit: Int = 30, genre: Int? = nil) async -> [DirectoryResult] {
        var c = URLComponents(string: "https://itunes.apple.com/search")!
        c.queryItems = [.init(name: "media", value: "podcast"), .init(name: "entity", value: "podcast"),
                        .init(name: "country", value: country), .init(name: "limit", value: String(limit)),
                        .init(name: "term", value: term)]
        if let genre { c.queryItems?.append(.init(name: "genreId", value: String(genre))) }
        guard let data = await get(c.url) else { return [] }
        return ((try? JSONDecoder().decode(Page<DirectoryResult>.self, from: data))?.results ?? []).filter { $0.feedUrl != nil }
    }

    /// Episodes of any show whose title or description match, newest first.
    static func searchEpisodes(_ term: String, country: String, limit: Int = 100) async -> [DiscoverEpisode] {
        var c = URLComponents(string: "https://itunes.apple.com/search")!
        c.queryItems = [.init(name: "media", value: "podcast"), .init(name: "entity", value: "podcastEpisode"),
                        .init(name: "country", value: country), .init(name: "limit", value: String(limit)),
                        .init(name: "term", value: term)]
        guard let data = await get(c.url),
              var found = (try? JSONDecoder().decode(Page<DirectoryEpisode>.self, from: data))?.results else { return [] }
        found.removeAll { $0.episodeUrl == nil }
        // Episodes that come without their show's feed get it from the show.
        let missing = Set(found.filter { $0.feedUrl == nil }.compactMap(\.collectionId)).map(String.init)
        if !missing.isEmpty {
            let shows = await lookup(Array(missing.prefix(150)), country: country)
            let feeds = Dictionary(shows.map { ($0.collectionId, $0) }, uniquingKeysWith: { a, _ in a })
            for i in found.indices where found[i].feedUrl == nil {
                if let show = found[i].collectionId.flatMap({ feeds[$0] }) {
                    found[i].feedUrl = show.feedUrl
                    if found[i].artworkUrl600 == nil { found[i].artworkUrl600 = show.artworkUrl600 }
                }
            }
        }
        return found.compactMap(DiscoverEpisode.init).sorted { $0.episode.published > $1.episode.published }
    }

    /// The newest episodes of some shows, read from their own feeds (so they play and sync like any other).
    @MainActor
    static func newest(of links: [PodcastLink], perShow: Int, store: Store) async -> [DiscoverEpisode] {
        var shows: [(PodcastLink, RemoteShow)] = []
        await withTaskGroup(of: (PodcastLink, RemoteShow?).self) { group in
            for link in links {
                group.addTask { (link, try? await FeedReader.fetch(link.feed, id: link.id)) }
            }
            for await (link, show) in group { if let show { shows.append((link, show)) } }
        }
        var items: [DiscoverEpisode] = []
        for (link, show) in shows {
            store.remember(show, feed: link.feed)
            var shown = link
            if shown.artwork == nil { shown.artwork = show.artwork }
            items += show.episodes.prefix(perShow).map { DiscoverEpisode(episode: $0, show: shown) }
        }
        return items.sorted { $0.episode.published > $1.episode.published }
    }
}

extension DiscoverEpisode {
    private static let iso: ISO8601DateFormatter = ISO8601DateFormatter()

    init?(_ d: DirectoryEpisode) {
        guard let raw = d.episodeUrl, let media = URL(string: raw),
              let feed = d.feedUrl.flatMap(URL.init(string:)) else { return nil }
        let showID = Subscription.id(for: feed)
        guard let id = SyncIDs.episode(showID: showID, guid: d.episodeGuid, media: raw) else { return nil }
        let art = (d.artworkUrl600 ?? d.artworkUrl160).flatMap(URL.init(string:))
        episode = RemoteEpisode(id: id, showID: showID, title: (d.trackName ?? "").readable, summary: d.description ?? d.shortDescription ?? "",
                                published: d.releaseDate.flatMap { Self.iso.date(from: $0) } ?? .distantPast,
                                duration: (d.trackTimeMillis ?? 0) / 1000, position: 0, played: false,
                                isVideo: d.episodeContentType == "video", media: media, artwork: art,
                                hasTranscript: false, chapters: [], onMac: false)
        show = PodcastLink(feed: feed, title: (d.collectionName ?? "").readable, author: (d.artistName ?? "").readable, artwork: art)
    }
}

enum Wiki {
    static func person(_ name: String, spanish: Bool) async -> WikiPerson? {
        for lang in spanish ? ["es", "en"] : ["en", "es"] {
            let title = name.replacingOccurrences(of: " ", with: "_")
            guard let path = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(["/"])),
                  let url = URL(string: "https://\(lang).wikipedia.org/api/rest_v1/page/summary/\(path)") else { continue }
            var request = URLRequest(url: url)
            request.setValue("PodCraft/2 (iPhone podcast app)", forHTTPHeaderField: "User-Agent")
            request.timeoutInterval = 15
            guard let (data, response) = try? await URLSession.shared.data(for: request),
                  (response as? HTTPURLResponse)?.statusCode == 200,
                  let found = try? JSONDecoder().decode(WikiPerson.self, from: data),
                  found.type != "disambiguation" else { continue }
            return found
        }
        return nil
    }
}

// MARK: - Feed

@MainActor
@Observable
final class DiscoverFeed {
    static let shared = DiscoverFeed()

    /// The country whose charts Discover shows.
    var region: String { didSet { UserDefaults.standard.set(region, forKey: "discoverRegion") } }
    /// Chart shows by "<country>|<genre>", in chart order. Empty when the chart had nothing (or couldn't load).
    private(set) var charts: [String: [PodcastLink]] = [:]
    /// Newest episodes of a chart's top shows, by the same key.
    private(set) var episodes: [String: [DiscoverEpisode]] = [:]
    /// Wikipedia's photo and line about a person, by name (nil once looked up and not found).
    private(set) var people: [String: WikiPerson?] = [:]
    /// Each library show's Apple genres, by show id (kept between launches; empty when not found).
    private(set) var showGenres: [String: [String]]
    /// Charts that came back empty this time (tried again on the next visit or pull to refresh).
    private(set) var failedCharts: Set<String> = []
    /// People found in the titles of recent episodes of your shows, who Wikipedia knows.
    private(set) var guests: [DiscoverPerson]?
    /// Hosts of your shows who Wikipedia knows.
    private(set) var hosts: [DiscoverPerson]?

    @ObservationIgnored private var inFlight: Set<String> = []

    init() {
        let saved = UserDefaults.standard.string(forKey: "discoverRegion")
        region = saved ?? DiscoverRegion.device
        showGenres = (UserDefaults.standard.dictionary(forKey: "discoverShowGenres2") as? [String: [String]]) ?? [:]
    }

    private func key(_ genre: DiscoverGenre?) -> String { region + "|" + (genre?.id ?? "all") }

    func chart(_ genre: DiscoverGenre?) -> [PodcastLink]? { charts[key(genre)] }
    func chartFailed(_ genre: DiscoverGenre?) -> Bool { failedCharts.contains(key(genre)) && charts[key(genre)] == nil }
    func newest(_ genre: DiscoverGenre?) -> [DiscoverEpisode]? { episodes[key(genre)] }

    func loadChart(_ genre: DiscoverGenre?, force: Bool = false) async {
        let region = region, key = key(genre)
        guard force || charts[key] == nil, inFlight.insert("chart" + key).inserted else { return }
        defer { inFlight.remove("chart" + key) }
        failedCharts.remove(key)
        var found: [DirectoryResult]
        if let genre, let appleID = genre.appleID {
            // Apple's chart for the genre; where a country has none, the directory's shows in that genre.
            found = await Directory.chart(region: region, genre: appleID)
            if found.isEmpty {
                found = await Directory.searchShows(genre.searchTerm(for: region), country: region, limit: 50, genre: appleID)
            }
            if found.isEmpty {
                found = await Directory.searchShows(genre.searchTerm(for: region), country: region, limit: 50)
            }
        } else if let genre {
            // A theme without an Apple genre: the shows its searches find, the first of each search first.
            var lists: [[DirectoryResult]] = []
            for term in genre.terms { lists.append(await Directory.searchShows(term, country: region, limit: 25)) }
            found = []
            var seen = Set<Int>()
            for i in 0..<(lists.map(\.count).max() ?? 0) {
                for list in lists where i < list.count && seen.insert(list[i].collectionId).inserted { found.append(list[i]) }
            }
        } else {
            found = await Directory.chart(region: region, genre: nil)
        }
        let links = PodcastLink.unique(found.compactMap(PodcastLink.init))
        if links.isEmpty { failedCharts.insert(key) } else { charts[key] = links }
    }

    /// The newest episodes from a chart's top shows (the chart loads first).
    func loadNewest(_ genre: DiscoverGenre?, store: Store, force: Bool = false) async {
        await loadChart(genre)
        let key = key(genre)
        guard force || episodes[key] == nil, let shows = charts[key], inFlight.insert("eps" + key).inserted else { return }
        defer { inFlight.remove("eps" + key) }
        let items = await Directory.newest(of: Array(shows.prefix(genre == nil ? 14 : 10)), perShow: 2, store: store)
        // Only the last few weeks: a chart show that stopped publishing isn't trending.
        let recent = items.filter { $0.episode.published > Date().addingTimeInterval(-21 * 86_400) }
        episodes[key] = recent.isEmpty ? items : recent
    }

    func loadPerson(_ name: String) async {
        guard people[name] == nil, inFlight.insert("person" + name).inserted else { return }
        defer { inFlight.remove("person" + name) }
        people[name] = .some(await Wiki.person(name, spanish: DiscoverRegion.isSpanish(region)))
    }

    func person(_ name: String) -> WikiPerson? { people[name] ?? nil }

    /// Finds the genres of library shows not looked up yet (a few each time, to go easy on the directory).
    func loadLibraryGenres(_ store: Store) async {
        // Shows read from their feeds say their own categories: no directory search needed.
        for show in store.shows where showGenres[show.id]?.isEmpty != false {
            if let g = show.categories.flatMap { DiscoverGenre.matching(feedCategories: $0) }, let id = g.appleID {
                showGenres[show.id] = [String(id)]
            }
        }
        let todo = store.shows.filter { showGenres[$0.id] == nil }.prefix(6)
        guard inFlight.insert("genres").inserted else { return }
        defer {
            inFlight.remove("genres")
            UserDefaults.standard.set(showGenres, forKey: "discoverShowGenres2")
        }
        for show in todo {
            let found = await Directory.searchShows(show.title, country: region, limit: 5)
            let match = found.first { $0.feedUrl.flatMap(URL.init(string:)).map(Subscription.id(for:)) == show.id }
                ?? found.first { $0.collectionName.caseInsensitiveCompare(show.title) == .orderedSame }
                ?? found.first { show.author.isEmpty || ($0.artistName ?? "").localizedCaseInsensitiveContains(show.author) }
            showGenres[show.id] = match?.genreIds ?? []
        }
        UserDefaults.standard.set(showGenres, forKey: "discoverShowGenres2")
    }

    func genre(of show: RemoteShow) -> DiscoverGenre? { showGenres[show.id].flatMap { DiscoverGenre.matching($0) } }

    /// The genres of the shows you follow, the most followed first.
    func yourGenres(_ store: Store) -> [DiscoverGenre] {
        var counts: [String: Int] = [:]
        for show in store.shows { if let g = genre(of: show) { counts[g.id, default: 0] += 1 } }
        return DiscoverGenre.all.filter { counts[$0.id] != nil }
            .sorted { (counts[$0.id] ?? 0) > (counts[$1.id] ?? 0) }
    }

    /// Chart shows in your top genres that aren't in your library, taking turns between the genres.
    func forYou(_ store: Store) -> [PodcastLink]? {
        let genres = Array(yourGenres(store).prefix(3))
        guard !genres.isEmpty else { return [] }
        let lists = genres.map { chart($0) }
        guard lists.contains(where: { $0 != nil }) else { return nil }
        let pools = lists.map { ($0 ?? []).filter { !store.isInLibrary(showID: $0.id) } }
        var seen = Set<String>(), picks: [PodcastLink] = []
        for i in 0..<(pools.map(\.count).max() ?? 0) {
            for pool in pools where i < pool.count && seen.insert(pool[i].id).inserted { picks.append(pool[i]) }
        }
        return picks
    }

    /// Shows you listen to most recently, with a known genre: each gets a "Because You Listen To" row.
    func anchors(_ store: Store) -> [(show: RemoteShow, genre: DiscoverGenre)] {
        var order: [String] = [], seen = Set<String>()
        for e in store.continueListening + store.latest where seen.insert(e.showID).inserted { order.append(e.showID) }
        var seenGenres = Set<String>(), result: [(show: RemoteShow, genre: DiscoverGenre)] = []
        for id in order {
            guard let show = store.shows.first(where: { $0.id == id }), let g = genre(of: show),
                  seenGenres.insert(g.id).inserted else { continue }
            result.append((show: show, genre: g))
            if result.count == 2 { break }
        }
        return result
    }

    /// Everything the first screen needs, the charts first.
    func loadHome(_ store: Store, force: Bool = false) async {
        await loadChart(nil, force: force)
        async let trending: Void = loadNewest(nil, store: store, force: force)
        await loadLibraryGenres(store)
        for g in yourGenres(store).prefix(3) { await loadChart(g, force: force) }
        for a in anchors(store) { await loadChart(a.genre) }
        await loadPeople(store)
        await trending
    }

    /// Hosts of your shows and guests named in their recent episodes, kept only when Wikipedia knows them
    /// (which also brings their photo), so show names and phrases don't pass for people.
    func loadPeople(_ store: Store, force: Bool = false) async {
        guard force || hosts == nil || guests == nil, inFlight.insert("people").inserted else { return }
        defer { inFlight.remove("people") }
        let hostCandidates = Array(DiscoverPerson.hosts(of: store.shows).prefix(24))
        let hostNames = Set(hostCandidates.map { $0.name.lowercased() })
        var counts: [String: Int] = [:], art: [String: URL] = [:], order: [String] = []
        for e in store.latest.prefix(150) {
            for name in DiscoverPerson.names(in: e.title) where !hostNames.contains(name.lowercased()) {
                if counts[name] == nil { order.append(name) }
                counts[name, default: 0] += 1
                if art[name] == nil { art[name] = e.artwork ?? store.show(e.showID)?.artwork }
            }
        }
        let guestCandidates = order.sorted { (counts[$0] ?? 0) > (counts[$1] ?? 0) }.prefix(30)
            .map { DiscoverPerson(name: $0, artwork: art[$0]) }
        let all = hostCandidates + guestCandidates
        let spanish = DiscoverRegion.isSpanish(region)
        let todo = all.map(\.name).filter { people[$0] == nil }
        var found: [String: WikiPerson?] = [:]
        await withTaskGroup(of: (String, WikiPerson?).self) { group in
            for name in todo { group.addTask { (name, await Wiki.person(name, spanish: spanish)) } }
            for await (name, wiki) in group { found[name] = wiki }
        }
        for (name, wiki) in found { people[name] = .some(wiki) }
        // A host needs Wikipedia to know them; a guest also needs a photo (titles are noisier than author fields).
        hosts = hostCandidates.filter { person($0.name) != nil }
        guests = guestCandidates.filter { person($0.name)?.photo != nil }
    }
}

// MARK: - Home

/// What the Search tab shows before anything is typed.
struct DiscoverHome: View {
    @Environment(Store.self) private var store
    @State private var feed = DiscoverFeed.shared
    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 10)]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 32) {
                TabHeader(title: "Discover") { EmptyView() }
                    .padding(.bottom, -14)
                let country = DiscoverRegion.name(feed.region)
                let fresh = freshFromYourShows
                if !fresh.isEmpty {
                    DiscoverSection(title: "New From Your Shows", note: "Unplayed, from the last week.", value: DiscoverList.newFromYourShows) {
                        ShelfRow { ForEach(fresh.prefix(10)) { DiscoverEpisodeCard(episode: $0) } }
                    }
                }
                if feed.chartFailed(nil) {
                    offline
                } else {
                    episodeRow(title: "Trending in \(country)", note: "New from the country’s top shows.",
                               items: feed.newest(nil), value: DiscoverList.trending)
                    showRow(title: "Top Shows in \(country)", note: nil, links: feed.chart(nil), ranked: true, value: DiscoverList.topShows)
                }
                let yours = feed.yourGenres(store)
                if !yours.isEmpty {
                    showRow(title: "For You", note: "From the genres you follow: " + yours.prefix(3).map(\.title).formatted(.list(type: .and)) + ".",
                            links: feed.forYou(store), ranked: false, value: DiscoverList.forYou)
                }
                ForEach(feed.anchors(store), id: \.show.id) { anchor in
                    showRow(title: "Because You Listen To \(anchor.show.title)", note: "Popular in \(anchor.genre.title).",
                            links: feed.chart(anchor.genre).map { $0.filter { !store.isInLibrary(showID: $0.id) } },
                            ranked: false, value: anchor.genre)
                }
                DiscoverSection(title: "People", note: "Their shows, and the episodes they’re on.") {
                    ShelfRow { ForEach(DiscoverPerson.featured(for: feed.region)) { DiscoverPersonBubble(person: $0) } }
                }
                peopleRow(title: "Hosts You Listen To", note: "Find them on other shows.", people: feed.hosts)
                peopleRow(title: "Guests on Your Shows", note: "From your shows’ recent episodes.", people: feed.guests)
                if !yours.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Your Genres").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        LazyVGrid(columns: columns, spacing: 10) { ForEach(yours) { DiscoverGenreTile(genre: $0, height: 64) } }
                    }
                    .padding(16)
                    .background(Color.podTeal.opacity(0.12), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal)
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("Browse by Genre").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    LazyVGrid(columns: columns, spacing: 10) { ForEach(DiscoverGenre.all) { DiscoverGenreTile(genre: $0) } }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .task(id: feed.region) { await feed.loadHome(store) }
        .refreshable { await feed.loadHome(store, force: true); await feed.loadPeople(store, force: true) }
    }

    @ViewBuilder
    private func peopleRow(title: String, note: String, people: [DiscoverPerson]?) -> some View {
        if people?.isEmpty != true {
            DiscoverSection(title: title, note: note) {
                ShelfRow {
                    if let people {
                        ForEach(people.prefix(24)) { DiscoverPersonBubble(person: $0) }
                    } else {
                        ForEach(0..<4, id: \.self) { _ in
                            Circle().fill(Color.primary.opacity(0.07)).frame(width: 88, height: 88).frame(width: 96)
                        }
                    }
                }
                .scrollDisabled(people == nil)
            }
        }
    }

    private var freshFromYourShows: [RemoteEpisode] {
        let since = Date().addingTimeInterval(-7 * 86_400)
        return store.latest.filter { $0.published > since && !store.isPlayed($0) && store.position(of: $0) < 15 }
    }

    private var offline: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Couldn’t reach the podcast charts.", systemImage: "wifi.exclamationmark")
                .font(.subheadline).foregroundStyle(.secondary)
            Button("Try Again") { Task { await feed.loadHome(store, force: true) } }
                .buttonStyle(.glassProminent)
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private func episodeRow<V: Hashable>(title: String, note: String?, items: [DiscoverEpisode]?, value: V) -> some View {
        if items?.isEmpty != true {
            DiscoverSection(title: title, note: note, value: value) {
                ShelfRow {
                    if let items {
                        ForEach(items.prefix(12)) { DiscoverEpisodeCard(episode: $0.episode, link: $0.show) }
                    } else {
                        ForEach(0..<3, id: \.self) { _ in DiscoverSkeleton.card }
                    }
                }
                .scrollDisabled(items == nil)
            }
        }
    }

    @ViewBuilder
    private func showRow<V: Hashable>(title: String, note: String?, links: [PodcastLink]?, ranked: Bool, value: V) -> some View {
        if links?.isEmpty != true {
            DiscoverSection(title: title, note: note, value: value) {
                ShelfRow {
                    if let links {
                        ForEach(Array(links.prefix(15).enumerated()), id: \.element.id) { i, link in
                            DiscoverShowTile(link: link, rank: ranked ? i + 1 : nil, size: 140)
                        }
                    } else {
                        ForEach(0..<5, id: \.self) { _ in DiscoverSkeleton.tile(140) }
                    }
                }
                .scrollDisabled(links == nil)
            }
        }
    }
}

/// A row's heading (opening its full list when it has one), a line under it, then the row.
struct DiscoverSection<Value: Hashable, Content: View>: View {
    let title: String
    var note: String? = nil
    var value: Value? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Group {
                if let value {
                    NavigationLink(value: value) { heading(chevron: true) }
                        .buttonStyle(.plain)
                        .accessibilityHint("See all")
                } else {
                    heading(chevron: false)
                }
            }
            .padding(.horizontal)
            if let note {
                Text(note).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
                    .padding(.horizontal).padding(.top, -8)
            }
            content()
        }
    }

    private func heading(chevron: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(title).font(.title2.bold()).foregroundStyle(.primary).lineLimit(2)
            if chevron {
                Image(systemName: "chevron.right").font(.headline.weight(.semibold)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .accessibilityAddTraits(.isHeader)
    }
}

enum DiscoverSkeleton {
    private static var fill: Color { Color.primary.opacity(0.07) }

    static func tile(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            RoundedRectangle(cornerRadius: 14, style: .continuous).fill(fill).frame(width: size, height: size)
            RoundedRectangle(cornerRadius: 4).fill(fill).frame(width: size * 0.8, height: 12)
            RoundedRectangle(cornerRadius: 4).fill(fill.opacity(0.7)).frame(width: size * 0.5, height: 10)
        }
        .accessibilityHidden(true)
    }

    static var card: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous).fill(fill)
            .frame(width: 300, height: 112)
            .accessibilityHidden(true)
    }
}

// MARK: - Tiles

/// A show from a chart or search, opening its page to explore, play and add.
struct DiscoverShowTile: View {
    @Environment(Store.self) private var store
    let link: PodcastLink
    var rank: Int? = nil
    var size: CGFloat? = nil

    var body: some View {
        NavigationLink(value: link) {
            VStack(alignment: .leading, spacing: 6) {
                Artwork(url: link.artwork, size: size, radius: 14)
                    .overlay(alignment: .topTrailing) {
                        if store.isInLibrary(showID: link.id) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3).symbolRenderingMode(.palette)
                                .foregroundStyle(.white, Color.podTeal)
                                .shadow(color: .black.opacity(0.3), radius: 3)
                                .padding(6)
                                .accessibilityLabel("In your library")
                        }
                    }
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    if let rank {
                        Text("\(rank)").font(.subheadline.weight(.heavy)).foregroundStyle(Color.podTeal).monospacedDigit()
                    }
                    Text(link.title).font(.subheadline.weight(.semibold)).lineLimit(1)
                }
                if !link.author.isEmpty {
                    Text(link.author).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            .frame(width: size, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            if !store.isInLibrary(showID: link.id), store.canAddShows {
                Button("Add to Library", systemImage: "plus") { Task { try? await store.subscribe(to: link.feed) } }
            }
        }
    }
}

/// An episode to play right here: artwork, the show, its title, when and how long.
struct DiscoverEpisodeCard: View {
    @Environment(Store.self) private var store
    @Environment(AudioPlayer.self) private var player
    @Environment(Router.self) private var router
    let episode: RemoteEpisode
    /// The show's page, for episodes of shows not in the library.
    var link: PodcastLink? = nil
    var width: CGFloat? = 300

    private var isCurrent: Bool { player.episode?.id == episode.id }
    private var showTitle: String { store.show(episode.showID)?.title ?? link?.title ?? "" }

    var body: some View {
        Button(action: play) {
            HStack(spacing: 12) {
                Artwork(url: episode.artwork ?? store.show(episode.showID)?.artwork ?? link?.artwork, size: 88, radius: 12)
                VStack(alignment: .leading, spacing: 4) {
                    Text(showTitle.uppercased()).font(.caption2.weight(.semibold)).foregroundStyle(.secondary).lineLimit(1)
                    Text(episode.title).font(.subheadline.weight(.semibold)).lineLimit(2).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    HStack(spacing: 5) {
                        Image(systemName: isCurrent && player.isPlaying ? "pause.fill" : "play.fill")
                        Text(meta)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(store.isPlayed(episode) ? Color.secondary : Color.podTeal)
                }
                .padding(.vertical, 2)
                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(width: width, height: 108, alignment: .leading)
            .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(episode.title), \(showTitle)")
        .accessibilityHint(isCurrent && player.isPlaying ? "Pauses" : "Plays")
        .contextMenu {
            Button("Play", systemImage: "play") { play() }
            if store.show(episode.showID) != nil {
                Button("Add to Up Next", systemImage: "text.badge.plus") { store.enqueue(episode) }
            }
            if let show = store.show(episode.showID), store.isInLibrary(showID: show.id) {
                Button("Go to Show", systemImage: "square.stack") { router.search.append(show) }
            } else if let link {
                Button("Go to Show", systemImage: "square.stack") { router.search.append(link) }
                if store.canAddShows {
                    Button("Add Show to Library", systemImage: "plus") { Task { try? await store.subscribe(to: link.feed) } }
                }
            }
        }
    }

    private var meta: String {
        let when = episode.published == .distantPast ? "" : episode.published.formatted(.relative(presentation: .named))
        let length = episode.duration > 0 ? Fmt.remaining(episode.duration) : ""
        return [when, length].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func play() {
        if isCurrent { player.togglePlay(); return }
        player.play(episode)
        // Read the show too, so the player has its name and artwork, and "Go to Show" works.
        if store.show(episode.showID) == nil, let feed = link?.feed {
            Task { try? await store.preview(feed) }
        }
    }
}

/// A coloured genre tile with its symbol.
struct DiscoverGenreTile: View {
    let genre: DiscoverGenre
    var height: CGFloat = 84

    var body: some View {
        NavigationLink(value: genre) {
            ZStack(alignment: .bottomLeading) {
                genre.gradient
                Image(systemName: genre.icon)
                    .font(.system(size: height * 0.55, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.22))
                    .rotationEffect(.degrees(-12))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .offset(x: 6, y: -2)
                Text(genre.title)
                    .font(.headline).foregroundStyle(.white)
                    .lineLimit(2).minimumScaleFactor(0.8)
                    .shadow(color: .black.opacity(0.25), radius: 2)
                    .padding(12)
            }
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(genre.title)
    }
}

/// A person's photo, or their initials.
struct PersonAvatar: View {
    let name: String
    let photo: URL?
    var size: CGFloat = 88

    var body: some View {
        if let photo {
            Artwork(url: photo, size: size, radius: size / 2)
        } else {
            let initials = name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
            Circle()
                .fill(LinearGradient(colors: [Color.podTeal, Color.podTeal.opacity(0.55)], startPoint: .top, endPoint: .bottom))
                .frame(width: size, height: size)
                .overlay { Text(initials).font(.system(size: size * 0.34, weight: .bold, design: .rounded)).foregroundStyle(.white) }
        }
    }
}

struct DiscoverPersonBubble: View {
    let person: DiscoverPerson
    @State private var feed = DiscoverFeed.shared

    var body: some View {
        NavigationLink(value: person) {
            VStack(spacing: 8) {
                PersonAvatar(name: person.name, photo: feed.person(person.name)?.photo ?? person.artwork)
                Text(person.name).font(.caption.weight(.semibold)).lineLimit(2).multilineTextAlignment(.center)
            }
            .frame(width: 96)
        }
        .buttonStyle(.plain)
        .task { await feed.loadPerson(person.name) }
    }
}

// MARK: - Pages

/// The full list behind one of Discover's rows.
struct DiscoverListPage: View {
    @Environment(Store.self) private var store
    let list: DiscoverList
    @State private var feed = DiscoverFeed.shared
    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16, alignment: .top)]

    var body: some View {
        ScrollView {
            switch list {
            case .topShows:
                grid(feed.chart(nil) ?? [], ranked: true)
            case .forYou:
                grid(feed.forYou(store) ?? [], ranked: false)
            case .trending:
                LazyVStack(spacing: 10) {
                    ForEach(feed.newest(nil) ?? []) { DiscoverEpisodeCard(episode: $0.episode, link: $0.show, width: nil) }
                }
                .padding()
            case .newFromYourShows:
                let since = Date().addingTimeInterval(-7 * 86_400)
                EpisodeStack(episodes: store.latest.filter { $0.published > since && !store.isPlayed($0) })
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func grid(_ links: [PodcastLink], ranked: Bool) -> some View {
        LazyVGrid(columns: columns, spacing: 22) {
            ForEach(Array(links.enumerated()), id: \.element.id) { i, link in
                DiscoverShowTile(link: link, rank: ranked ? i + 1 : nil)
            }
        }
        .padding()
    }

    private var title: String {
        switch list {
        case .topShows: "Top Shows in \(DiscoverRegion.name(feed.region))"
        case .trending: "Trending in \(DiscoverRegion.name(feed.region))"
        case .forYou: "For You"
        case .newFromYourShows: "New From Your Shows"
        }
    }
}

/// One genre: a banner, its newest episodes, then its top shows in the chosen country.
struct DiscoverGenrePage: View {
    @Environment(Store.self) private var store
    let genre: DiscoverGenre
    @State private var feed = DiscoverFeed.shared
    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16, alignment: .top)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ZStack(alignment: .bottomLeading) {
                    genre.gradient
                    Image(systemName: genre.icon)
                        .font(.system(size: 110, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.18))
                        .rotationEffect(.degrees(-12))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                        .offset(x: 18)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(genre.title).font(.largeTitle.bold())
                        Text("Popular in \(DiscoverRegion.name(feed.region))")
                            .font(.subheadline.weight(.medium)).opacity(0.85)
                    }
                    .foregroundStyle(.white)
                    .padding(18)
                }
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal)

                let items = feed.newest(genre)
                if items?.isEmpty != true {
                    DiscoverSection(title: "Latest Episodes") {
                        ShelfRow {
                            if let items {
                                ForEach(items.prefix(15)) { DiscoverEpisodeCard(episode: $0.episode, link: $0.show) }
                            } else {
                                ForEach(0..<3, id: \.self) { _ in DiscoverSkeleton.card }
                            }
                        }
                    }
                }

                DiscoverSection(title: "Top Shows") {
                    if feed.chartFailed(genre) {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Couldn’t load this genre’s shows.", systemImage: "wifi.exclamationmark")
                                .font(.subheadline).foregroundStyle(.secondary)
                            Button("Try Again") { Task { await feed.loadNewest(genre, store: store, force: true) } }
                                .buttonStyle(.glassProminent)
                        }
                        .padding(.horizontal)
                    } else if let links = feed.chart(genre) {
                        LazyVGrid(columns: columns, spacing: 22) {
                            ForEach(Array(links.enumerated()), id: \.element.id) { i, link in
                                DiscoverShowTile(link: link, rank: genre.appleID == nil ? nil : i + 1)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        ProgressView().frame(maxWidth: .infinity, minHeight: 120)
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(genre.title)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: feed.region) { await feed.loadNewest(genre, store: store) }
        .refreshable { await feed.loadChart(genre, force: true); await feed.loadNewest(genre, store: store, force: true) }
    }
}

/// A person: who they are, the episodes of other shows they're on, and their own shows.
struct DiscoverPersonPage: View {
    @Environment(Store.self) private var store
    let person: DiscoverPerson
    @State private var feed = DiscoverFeed.shared
    @State private var appearances: [DiscoverEpisode]?
    @State private var theirShows: [PodcastLink] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                let wiki = feed.person(person.name)
                VStack(spacing: 10) {
                    PersonAvatar(name: person.name, photo: wiki?.photo ?? person.artwork, size: 132)
                        .shadow(color: .black.opacity(0.2), radius: 14, y: 8)
                    Text(person.name).font(.title.bold()).multilineTextAlignment(.center)
                    if let line = wiki?.description, !line.isEmpty {
                        Text(line.prefix(1).uppercased() + line.dropFirst()).font(.subheadline).foregroundStyle(.secondary)
                    }
                    if let extract = wiki?.extract, !extract.isEmpty {
                        Text(extract).font(.callout).foregroundStyle(.secondary).lineLimit(4)
                            .multilineTextAlignment(.center).padding(.horizontal)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

                if !theirShows.isEmpty {
                    DiscoverSection(title: "Their Shows") {
                        ShelfRow { ForEach(theirShows, id: \.id) { DiscoverShowTile(link: $0, size: 130) } }
                    }
                }

                DiscoverSection(title: "Appears On", note: "Episodes from different podcasts featuring \(person.name).") {
                    if let appearances {
                        if appearances.isEmpty {
                            Text("No episodes found.").foregroundStyle(.secondary).padding(.horizontal)
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(appearances) { DiscoverEpisodeCard(episode: $0.episode, link: $0.show, width: nil) }
                            }
                            .padding(.horizontal)
                        }
                    } else {
                        ProgressView().frame(maxWidth: .infinity, minHeight: 120)
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(person.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await feed.loadPerson(person.name)
            guard appearances == nil else { return }
            await load()
        }
        .refreshable { await load() }
    }

    private func load() async {
        let region = feed.region
        async let shows = Directory.searchShows(person.name, country: region, limit: 15)
        async let episodes = Directory.searchEpisodes(person.name, country: region)
        let name = fold(person.name)
        let own = await shows.filter { fold($0.artistName ?? "").contains(name) || fold($0.collectionName).contains(name) }
        theirShows = PodcastLink.unique(own.compactMap(PodcastLink.init))
        let ownIDs = Set(theirShows.map(\.id))
        let found = await episodes
        // Episodes that name them, from other people's shows first; at most two from any one show.
        let naming = found.filter { fold($0.episode.title + " " + $0.episode.summary).contains(name) }
        let pool = naming.isEmpty ? found : naming
        let guestSpots = pool.filter { !ownIDs.contains($0.show.id) }
        var perShow: [String: Int] = [:]
        appearances = (guestSpots.count >= 5 ? guestSpots : pool).filter {
            perShow[$0.show.id, default: 0] += 1
            return perShow[$0.show.id]! <= 2
        }
    }

    private func fold(_ s: String) -> String { s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil) }
}

/// The country Discover's charts come from, in Settings.
struct DiscoverRegionSection: View {
    @State private var feed = DiscoverFeed.shared

    var body: some View {
        Section {
            Picker("Country", selection: $feed.region) {
                ForEach(DiscoverRegion.choices.sorted { DiscoverRegion.name($0) < DiscoverRegion.name($1) }, id: \.self) {
                    Text(DiscoverRegion.name($0)).tag($0)
                }
            }
        } header: {
            Text("Discover")
        } footer: {
            Text("Charts, trending episodes and genres come from this country’s podcast directory.")
        }
    }
}

extension DiscoverSection where Value == String {
    /// A heading that opens nothing.
    init(title: String, note: String? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.init(title: title, note: note, value: nil, content: content)
    }
}
