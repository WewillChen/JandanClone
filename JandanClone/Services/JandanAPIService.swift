import Foundation

/// Optional live client for Jandan's public hot-list JSON API, with graceful fallback to bundled sample data.
actor JandanAPIService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    struct RemoteTopResponse: Decodable, Sendable {
        let data: [RemoteTopEntry]?
    }

    struct RemoteTopEntry: Decodable, Sendable {
        let id: Int?
        let author: String?
        let content: String?
        let vote_positive: Int?
        let vote_negative: Int?
        let sub_comment_count: Int?
        let date: String?
        let images: [String]?
    }

    /// Attempts to fetch live Jandan top posts for the selected image CDN line.
    func fetchLiveTopPosts(cdnLine: ImageCDNLine) async throws -> [JandanPost] {
        var components = URLComponents(string: "https://jandan.net/api/top/post/26402")
        components?.queryItems = [URLQueryItem(name: "cdn_line", value: cdnLine.queryValue)]
        guard let url = components?.url else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url, timeoutInterval: 8.0)
        request.setValue("JandanClone-iOS/2.6.2", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(RemoteTopResponse.self, from: data)
        guard let entries = decoded.data, !entries.isEmpty else {
            return []
        }

        return entries.prefix(16).enumerated().map { idx, entry in
            let mediaItems: [MediaItem] = (entry.images ?? []).enumerated().map { mediaIdx, rawURL in
                let isGIF = rawURL.lowercased().hasSuffix(".gif")
                return MediaItem(
                    id: "remote-\(entry.id ?? idx)-\(mediaIdx)",
                    remoteURL: rawURL,
                    kind: isGIF ? .gif : .photo,
                    aspectRatio: isGIF ? 1.0 : 0.82
                )
            }
            let cleanedText = stripHTML(entry.content ?? "")
            return JandanPost(
                id: "live-\(entry.id ?? idx)",
                channel: .boringPics,
                author: entry.author?.isEmpty == false ? entry.author! : "蛋友",
                relativeTime: entry.date.map { "@\($0)" } ?? "@刚刚",
                textContent: cleanedText,
                mediaItems: mediaItems,
                ooCount: entry.vote_positive ?? 0,
                xxCount: entry.vote_negative ?? 0,
                comments: [],
                isHot24H: true,
                isWeeklyTop: true
            )
        }
    }

    private func stripHTML(_ html: String) -> String {
        html.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
