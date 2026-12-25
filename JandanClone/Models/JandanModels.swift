import Foundation
import CoreGraphics

// MARK: - Navigation Enums

enum MainTab: String, CaseIterable, Identifiable, Sendable {
    case boringPics = "无聊图"
    case snap = "随手拍"
    case channels = "频道"
    case profile = "我"

    var id: String { rawValue }
}

enum PhotoSubTab: String, CaseIterable, Identifiable, Sendable {
    case latest = "最新"
    case hot24H = "24H"
    case weekly = "周榜"

    var id: String { rawValue }
}

enum ChannelSubTab: String, CaseIterable, Identifiable, Sendable {
    case news = "新鲜事"
    case treehole = "树洞"
    case qa = "问答"
    case treeholeWeekly = "树洞周榜"
    case qaWeekly = "问答周榜"

    var id: String { rawValue }

    var isTextFeed: Bool {
        self != .news
    }

    var composeTarget: PostChannel {
        switch self {
        case .news, .treehole, .treeholeWeekly:
            return .treehole
        case .qa, .qaWeekly:
            return .qa
        }
    }
}

enum PostChannel: String, Codable, CaseIterable, Identifiable, Sendable {
    case boringPics = "无聊图"
    case snap = "随手拍"
    case treehole = "树洞"
    case qa = "问答"

    var id: String { rawValue }

    var allowsImages: Bool {
        self == .boringPics || self == .snap
    }
}

// MARK: - Media & Vote Types

enum MediaKind: String, Codable, Sendable {
    case photo
    case gif
    case longImage

    var badgeText: String? {
        switch self {
        case .photo: return nil
        case .gif: return "GIF"
        case .longImage: return "长图"
        }
    }
}

struct MediaItem: Identifiable, Hashable, Sendable {
    let id: String
    let assetName: String?
    let gifResourceName: String?
    let remoteURL: String?
    let localImageData: Data?
    let kind: MediaKind
    /// Width / Height ratio used for balanced masonry card sizing.
    let aspectRatio: CGFloat

    init(
        id: String = UUID().uuidString,
        assetName: String? = nil,
        gifResourceName: String? = nil,
        remoteURL: String? = nil,
        localImageData: Data? = nil,
        kind: MediaKind = .photo,
        aspectRatio: CGFloat = 1.0
    ) {
        self.id = id
        self.assetName = assetName
        self.gifResourceName = gifResourceName
        self.remoteURL = remoteURL
        self.localImageData = localImageData
        self.kind = kind
        self.aspectRatio = aspectRatio
    }

    /// Card preview aspect ratio capped so tall long-images don't dominate the entire column.
    var cardDisplayAspectRatio: CGFloat {
        switch kind {
        case .longImage:
            return 0.56
        case .photo, .gif:
            return min(max(aspectRatio, 0.62), 1.45)
        }
    }
}

enum VoteChoice: String, Codable, Sendable {
    case oo
    case xx
}

// MARK: - Comment (吐槽)

struct CommentItem: Identifiable, Hashable, Sendable {
    let id: String
    let author: String
    let content: String
    let relativeTime: String
    var ooCount: Int
    var xxCount: Int
    var userVote: VoteChoice?
    let replyToCommentId: String?
    let replyToAuthor: String?

    init(
        id: String = UUID().uuidString,
        author: String,
        content: String,
        relativeTime: String,
        ooCount: Int = 0,
        xxCount: Int = 0,
        userVote: VoteChoice? = nil,
        replyToCommentId: String? = nil,
        replyToAuthor: String? = nil
    ) {
        self.id = id
        self.author = author
        self.content = content
        self.relativeTime = relativeTime
        self.ooCount = ooCount
        self.xxCount = xxCount
        self.userVote = userVote
        self.replyToCommentId = replyToCommentId
        self.replyToAuthor = replyToAuthor
    }
}

// MARK: - Feed Post

struct JandanPost: Identifiable, Hashable, Sendable {
    let id: String
    let channel: PostChannel
    let author: String
    let relativeTime: String
    let createdAt: Date
    let textContent: String
    let mediaItems: [MediaItem]
    var ooCount: Int
    var xxCount: Int
    var comments: [CommentItem]
    var userVote: VoteChoice?
    var isBookmarked: Bool
    let isHot24H: Bool
    let isWeeklyTop: Bool

    init(
        id: String = UUID().uuidString,
        channel: PostChannel,
        author: String,
        relativeTime: String,
        createdAt: Date = .now,
        textContent: String = "",
        mediaItems: [MediaItem] = [],
        ooCount: Int = 0,
        xxCount: Int = 0,
        comments: [CommentItem] = [],
        userVote: VoteChoice? = nil,
        isBookmarked: Bool = false,
        isHot24H: Bool = false,
        isWeeklyTop: Bool = false
    ) {
        self.id = id
        self.channel = channel
        self.author = author
        self.relativeTime = relativeTime
        self.createdAt = createdAt
        self.textContent = textContent
        self.mediaItems = mediaItems
        self.ooCount = ooCount
        self.xxCount = xxCount
        self.comments = comments
        self.userVote = userVote
        self.isBookmarked = isBookmarked
        self.isHot24H = isHot24H
        self.isWeeklyTop = isWeeklyTop
    }

    var primaryMedia: MediaItem? {
        mediaItems.first
    }

    var commentCount: Int {
        comments.count
    }

    /// Approximate height weight for shortest-column masonry balancing.
    var estimatedMasonryWeight: CGFloat {
        var weight: CGFloat = 0.45
        if let media = primaryMedia {
            weight += 1.0 / media.cardDisplayAspectRatio
        }
        if !textContent.isEmpty {
            let lineEstimate = ceil(CGFloat(textContent.count) / 14.0)
            weight += min(lineEstimate * 0.14, 1.8)
        }
        return weight
    }
}

// MARK: - News Article (新鲜事)

struct NewsArticle: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let author: String
    let topic: String
    let publishedTime: String
    let summary: String
    let paragraphs: [String]
    let coverAsset: String?
    var ooCount: Int
    var xxCount: Int
    var comments: [CommentItem]
    var userVote: VoteChoice?
    var isBookmarked: Bool
    let displayCommentCount: Int

    var totalCommentCount: Int {
        max(displayCommentCount, comments.count)
    }
}

// MARK: - Footprint & Settings

enum FootprintAction: String, Codable, Sendable {
    case oo = "OO 过"
    case commented = "吐槽过"
    case posted = "投稿过"
}

struct FootprintRecord: Identifiable, Hashable, Sendable {
    let id: String
    let postId: String
    let action: FootprintAction
    let timestamp: Date

    init(id: String = UUID().uuidString, postId: String, action: FootprintAction, timestamp: Date = .now) {
        self.id = id
        self.postId = postId
        self.action = action
        self.timestamp = timestamp
    }
}

enum ImageCDNLine: String, CaseIterable, Identifiable, Codable, Sendable {
    case defaultLine = "默认线路"
    case domestic = "国内加速线路"
    case overseas = "海外 CDN 线路"
    case backup = "备用线路"

    var id: String { rawValue }

    var queryValue: String {
        switch self {
        case .defaultLine: return "default"
        case .domestic: return "cn"
        case .overseas: return "global"
        case .backup: return "backup"
        }
    }
}

enum AppearancePreference: String, CaseIterable, Identifiable, Codable, Sendable {
    case system = "跟随系统"
    case light = "浅色模式"
    case dark = "深色模式"

    var id: String { rawValue }
}
