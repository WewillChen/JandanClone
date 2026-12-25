import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class JandanStore {
    // MARK: - Feed State
    var posts: [JandanPost] = SampleDataProvider.initialPosts()
    var newsArticles: [NewsArticle] = SampleDataProvider.initialNewsArticles()
    var footprints: [FootprintRecord] = []

    // MARK: - Navigation & UI State
    var selectedTab: MainTab = .boringPics
    var boringSubTab: PhotoSubTab = .latest
    var snapSubTab: PhotoSubTab = .latest
    var channelSubTab: ChannelSubTab = .news
    var isRefreshing: Bool = false
    var statusBanner: String?

    // MARK: - Per-Channel Text Layout (1-column vs 2-column, v2.0.2/v2.0.3 feature)
    var textDoubleColumnMap: [ChannelSubTab: Bool] = [
        .treehole: false,
        .qa: true,
        .treeholeWeekly: false,
        .qaWeekly: true
    ]

    // MARK: - Moderation (Block / Report)
    var blockedAuthors: Set<String> = []
    var blockedPostIDs: Set<String> = []

    // MARK: - User Identity & Settings (persisted via UserDefaults)
    var nickname: String {
        didSet { UserDefaults.standard.set(nickname, forKey: Keys.nickname) }
    }
    var email: String {
        didSet { UserDefaults.standard.set(email, forKey: Keys.email) }
    }
    var appearance: AppearancePreference {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: Keys.appearance) }
    }
    var imageCDNLine: ImageCDNLine {
        didSet { UserDefaults.standard.set(imageCDNLine.rawValue, forKey: Keys.cdnLine) }
    }
    var useLiveAPI: Bool {
        didSet { UserDefaults.standard.set(useLiveAPI, forKey: Keys.useLiveAPI) }
    }
    var simulatedCacheMB: Double = 28.4

    private let apiService = JandanAPIService()
    private var loadMoreCounter = 0

    private enum Keys {
        static let nickname = "jandan.user.nickname"
        static let email = "jandan.user.email"
        static let appearance = "jandan.pref.appearance"
        static let cdnLine = "jandan.pref.cdnLine"
        static let useLiveAPI = "jandan.pref.useLiveAPI"
    }

    init() {
        let defaults = UserDefaults.standard
        self.nickname = defaults.string(forKey: Keys.nickname) ?? "Joiningss"
        self.email = defaults.string(forKey: Keys.email) ?? "Joiningss@gmail.com"
        if let rawAppearance = defaults.string(forKey: Keys.appearance),
           let parsed = AppearancePreference(rawValue: rawAppearance) {
            self.appearance = parsed
        } else {
            self.appearance = .system
        }
        if let rawCDN = defaults.string(forKey: Keys.cdnLine),
           let parsedCDN = ImageCDNLine(rawValue: rawCDN) {
            self.imageCDNLine = parsedCDN
        } else {
            self.imageCDNLine = .defaultLine
        }
        self.useLiveAPI = defaults.bool(forKey: Keys.useLiveAPI)

        // Seed initial footprint so the 足迹 list demonstrates real interactions immediately.
        if let first = posts.first {
            footprints.append(FootprintRecord(postId: first.id, action: .oo, timestamp: Date().addingTimeInterval(-1800)))
        }
    }

    var preferredColorScheme: ColorScheme? {
        switch appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    // MARK: - Filtered Feeds

    func photoPosts(for channel: PostChannel, subTab: PhotoSubTab) -> [JandanPost] {
        let visible = posts.filter { post in
            post.channel == channel
                && !blockedPostIDs.contains(post.id)
                && !blockedAuthors.contains(post.author)
        }
        switch subTab {
        case .latest:
            return visible.sorted { $0.createdAt > $1.createdAt }
        case .hot24H:
            let hot = visible.filter(\.isHot24H)
            return (hot.isEmpty ? visible : hot).sorted { $0.ooCount > $1.ooCount }
        case .weekly:
            let weekly = visible.filter(\.isWeeklyTop)
            return (weekly.isEmpty ? visible : weekly).sorted { $0.ooCount > $1.ooCount }
        }
    }

    func textPosts(for subTab: ChannelSubTab) -> [JandanPost] {
        let targetChannel: PostChannel = (subTab == .qa || subTab == .qaWeekly) ? .qa : .treehole
        let visible = posts.filter { post in
            post.channel == targetChannel
                && !blockedPostIDs.contains(post.id)
                && !blockedAuthors.contains(post.author)
        }
        switch subTab {
        case .treehole, .qa:
            return visible.sorted { $0.createdAt > $1.createdAt }
        case .treeholeWeekly, .qaWeekly:
            let top = visible.filter(\.isWeeklyTop)
            return (top.isEmpty ? visible : top).sorted { $0.ooCount > $1.ooCount }
        case .news:
            return []
        }
    }

    var bookmarkedPosts: [JandanPost] {
        posts.filter { $0.isBookmarked && !blockedPostIDs.contains($0.id) }
    }

    var bookmarkedNews: [NewsArticle] {
        newsArticles.filter(\.isBookmarked)
    }

    func post(by id: String) -> JandanPost? {
        posts.first { $0.id == id }
    }

    func isDoubleColumn(for subTab: ChannelSubTab) -> Bool {
        textDoubleColumnMap[subTab] ?? false
    }

    func toggleDoubleColumn(for subTab: ChannelSubTab) {
        let current = isDoubleColumn(for: subTab)
        textDoubleColumnMap[subTab] = !current
    }

    // MARK: - Voting (OO / XX)

    func vote(_ choice: VoteChoice, onPostID id: String) {
        guard let idx = posts.firstIndex(where: { $0.id == id }) else { return }
        if posts[idx].userVote == choice {
            return
        }
        if let previous = posts[idx].userVote {
            if previous == .oo { posts[idx].ooCount = max(0, posts[idx].ooCount - 1) }
            if previous == .xx { posts[idx].xxCount = max(0, posts[idx].xxCount - 1) }
        }
        posts[idx].userVote = choice
        switch choice {
        case .oo:
            posts[idx].ooCount += 1
            recordFootprint(postId: id, action: .oo)
        case .xx:
            posts[idx].xxCount += 1
        }
    }

    func vote(_ choice: VoteChoice, onNewsID id: String) {
        guard let idx = newsArticles.firstIndex(where: { $0.id == id }) else { return }
        if newsArticles[idx].userVote == choice { return }
        if let previous = newsArticles[idx].userVote {
            if previous == .oo { newsArticles[idx].ooCount = max(0, newsArticles[idx].ooCount - 1) }
            if previous == .xx { newsArticles[idx].xxCount = max(0, newsArticles[idx].xxCount - 1) }
        }
        newsArticles[idx].userVote = choice
        if choice == .oo {
            newsArticles[idx].ooCount += 1
        } else {
            newsArticles[idx].xxCount += 1
        }
    }

    func voteComment(_ choice: VoteChoice, commentID: String, inPostID postID: String) {
        guard let pIdx = posts.firstIndex(where: { $0.id == postID }),
              let cIdx = posts[pIdx].comments.firstIndex(where: { $0.id == commentID }) else { return }
        if posts[pIdx].comments[cIdx].userVote == choice { return }
        if let previous = posts[pIdx].comments[cIdx].userVote {
            if previous == .oo { posts[pIdx].comments[cIdx].ooCount = max(0, posts[pIdx].comments[cIdx].ooCount - 1) }
            if previous == .xx { posts[pIdx].comments[cIdx].xxCount = max(0, posts[pIdx].comments[cIdx].xxCount - 1) }
        }
        posts[pIdx].comments[cIdx].userVote = choice
        if choice == .oo {
            posts[pIdx].comments[cIdx].ooCount += 1
        } else {
            posts[pIdx].comments[cIdx].xxCount += 1
        }
    }

    // MARK: - Bookmarks & Comments

    func toggleBookmark(postID: String) {
        guard let idx = posts.firstIndex(where: { $0.id == postID }) else { return }
        posts[idx].isBookmarked.toggle()
        showBanner(posts[idx].isBookmarked ? "已添加到收藏" : "已取消收藏")
    }

    func toggleBookmark(newsID: String) {
        guard let idx = newsArticles.firstIndex(where: { $0.id == newsID }) else { return }
        newsArticles[idx].isBookmarked.toggle()
        showBanner(newsArticles[idx].isBookmarked ? "已收藏该新鲜事" : "已取消收藏")
    }

    func addComment(toPostID postID: String, text: String, replyTo: CommentItem? = nil) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let idx = posts.firstIndex(where: { $0.id == postID }) else { return }

        let finalText: String
        if let replyTo, !trimmed.hasPrefix("@\(replyTo.author)") {
            finalText = "@\(replyTo.author) \(trimmed)"
        } else {
            finalText = trimmed
        }

        let item = CommentItem(
            author: nickname.isEmpty ? "匿名蛋友" : nickname,
            content: finalText,
            relativeTime: "刚刚",
            replyToCommentId: replyTo?.id,
            replyToAuthor: replyTo?.author
        )
        posts[idx].comments.append(item)
        recordFootprint(postId: postID, action: .commented)
    }

    func addComment(toNewsID newsID: String, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let idx = newsArticles.firstIndex(where: { $0.id == newsID }) else { return }
        let item = CommentItem(
            author: nickname.isEmpty ? "匿名蛋友" : nickname,
            content: trimmed,
            relativeTime: "刚刚"
        )
        newsArticles[idx].comments.append(item)
    }

    // MARK: - Post Submission (投稿)

    func submitPost(
        channel: PostChannel,
        authorName: String,
        authorEmail: String,
        text: String,
        attachments: [MediaItem]
    ) {
        let cleanAuthor = authorName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = authorEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanAuthor.isEmpty { nickname = cleanAuthor }
        if !cleanEmail.isEmpty { email = cleanEmail }

        let newPost = JandanPost(
            channel: channel,
            author: nickname.isEmpty ? "匿名蛋友" : nickname,
            relativeTime: "@刚刚",
            createdAt: Date(),
            textContent: text.trimmingCharacters(in: .whitespacesAndNewlines),
            mediaItems: attachments,
            ooCount: 1,
            xxCount: 0,
            comments: [],
            userVote: .oo,
            isBookmarked: false,
            isHot24H: true,
            isWeeklyTop: false
        )
        posts.insert(newPost, at: 0)
        recordFootprint(postId: newPost.id, action: .posted)
        showBanner("已成功投稿到 \(channel.rawValue)")
    }

    // MARK: - Moderation & Maintenance

    func blockAuthor(_ author: String) {
        blockedAuthors.insert(author)
        showBanner("已屏蔽作者 \(author)")
    }

    func blockPost(_ postID: String) {
        blockedPostIDs.insert(postID)
        showBanner("已屏蔽该内容")
    }

    func reportPost(_ postID: String) {
        blockedPostIDs.insert(postID)
        showBanner("已收到举报并为您隐藏该内容")
    }

    func clearBlockedList() {
        blockedAuthors.removeAll()
        blockedPostIDs.removeAll()
        showBanner("已清空屏蔽列表")
    }

    func clearCache() {
        URLCache.shared.removeAllCachedResponses()
        simulatedCacheMB = 0.0
        showBanner("已清除缓存")
    }

    // MARK: - Refresh & Load More

    func refreshCurrentFeed() async {
        isRefreshing = true
        defer { isRefreshing = false }

        if useLiveAPI {
            do {
                let remotePosts = try await apiService.fetchLiveTopPosts(cdnLine: imageCDNLine)
                if !remotePosts.isEmpty {
                    let existingIDs = Set(posts.map(\.id))
                    let fresh = remotePosts.filter { !existingIDs.contains($0.id) }
                    posts.insert(contentsOf: fresh, at: 0)
                    showBanner("已从 \(imageCDNLine.rawValue) 同步 \(fresh.count) 条内容")
                    return
                }
            } catch {
                showBanner("在线接口不可达，已展示离线精选内容")
                return
            }
        }

        try? await Task.sleep(for: .milliseconds(350))
        simulatedCacheMB = min(simulatedCacheMB + 1.2, 64.0)
    }

    func loadMore(for channel: PostChannel) {
        loadMoreCounter += 1
        let templates = SampleDataProvider.initialPosts().filter { $0.channel == channel }
        guard !templates.isEmpty else { return }
        let suffix = loadMoreCounter
        let extras = templates.prefix(4).enumerated().map { idx, base in
            JandanPost(
                id: "\(base.id)-more-\(suffix)-\(idx)",
                channel: base.channel,
                author: base.author,
                relativeTime: "@\(suffix + 2)天前",
                createdAt: Date().addingTimeInterval(-Double((suffix + 2) * 86400 + idx * 1200)),
                textContent: base.textContent,
                mediaItems: base.mediaItems,
                ooCount: max(12, base.ooCount - suffix * 17),
                xxCount: base.xxCount,
                comments: base.comments,
                isHot24H: false,
                isWeeklyTop: false
            )
        }
        posts.append(contentsOf: extras)
    }

    // MARK: - Helpers

    private func recordFootprint(postId: String, action: FootprintAction) {
        footprints.removeAll { $0.postId == postId }
        footprints.insert(FootprintRecord(postId: postId, action: action), at: 0)
    }

    func showBanner(_ message: String) {
        statusBanner = message
        Task {
            try? await Task.sleep(for: .seconds(2.0))
            if statusBanner == message {
                statusBanner = nil
            }
        }
    }
}
