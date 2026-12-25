import SwiftUI

/// Shared 2-column masonry photo feed used by both 无聊图 and 随手拍 tabs.
struct PhotoFeedView: View {
    @Environment(JandanStore.self) private var store
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let channel: PostChannel
    @Binding var subTab: PhotoSubTab
    let onOpenCompose: (PostChannel) -> Void
    let onOpenPost: (JandanPost) -> Void
    let onOpenLightbox: (JandanPost, MediaItem) -> Void

    private var filteredPosts: [JandanPost] {
        store.photoPosts(for: channel, subTab: subTab)
    }

    private var columnCount: Int {
        // Both iPhone and iPad screenshots use a crisp 2-column masonry layout.
        2
    }

    var body: some View {
        VStack(spacing: 0) {
            SubTabBarView(
                tabs: PhotoSubTab.allCases,
                selection: $subTab,
                title: \.rawValue,
                onCompose: { onOpenCompose(channel) }
            )

            ScrollView {
                if filteredPosts.isEmpty {
                    ContentUnavailableView(
                        "暂无内容",
                        systemImage: "photo.on.rectangle.angled",
                        description: Text("下拉刷新或点击右上角 + 投稿分享")
                    )
                    .padding(.top, 80)
                } else {
                    MasonryGridView(
                        items: filteredPosts,
                        columns: columnCount,
                        spacing: horizontalSizeClass == .regular ? 10 : 7,
                        weight: \.estimatedMasonryWeight
                    ) { post in
                        PhotoPostCard(
                            post: post,
                            onTapImage: { media in
                                onOpenLightbox(post, media)
                            },
                            onTapCard: {
                                onOpenPost(post)
                            }
                        )
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            store.loadMore(for: channel)
                        }
                    } label: {
                        Text("加载更多\(channel.rawValue)")
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundStyle(JandanTheme.secondaryText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(JandanTheme.canvasBackground)
            .refreshable {
                await store.refreshCurrentFeed()
            }
        }
    }
}

/// Individual masonry card matching Jandan's App Store screenshots (Light & Dark Mode).
struct PhotoPostCard: View {
    @Environment(JandanStore.self) private var store

    let post: JandanPost
    let onTapImage: (MediaItem) -> Void
    let onTapCard: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let media = post.primaryMedia {
                Button {
                    onTapImage(media)
                } label: {
                    GeometryReader { geo in
                        MediaRendererView(media: media, isFullScreen: false, showBadge: true)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                    }
                    .aspectRatio(media.cardDisplayAspectRatio, contentMode: .fit)
                }
                .buttonStyle(.plain)
            }

            // Metadata block: author on line 1; @relativeTime + comment count on line 2
            Button(action: onTapCard) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(post.author)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(JandanTheme.primaryText)
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        Text(post.relativeTime)
                            .font(.system(size: 11.5))
                            .foregroundStyle(JandanTheme.secondaryText)
                            .lineLimit(1)

                        Spacer(minLength: 4)

                        CommentBubbleIcon()
                        Text("\(post.commentCount)")
                            .font(.system(size: 11.5))
                            .foregroundStyle(JandanTheme.secondaryText)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            VoteBarView(
                ooCount: post.ooCount,
                xxCount: post.xxCount,
                userVote: post.userVote,
                onVoteOO: { store.vote(.oo, onPostID: post.id) },
                onVoteXX: { store.vote(.xx, onPostID: post.id) }
            )
        }
        .background(JandanTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
        .contextMenu {
            Button {
                store.toggleBookmark(postID: post.id)
            } label: {
                Label(post.isBookmarked ? "取消收藏" : "收藏", systemImage: post.isBookmarked ? "star.slash" : "star")
            }

            Button(action: onTapCard) {
                Label("查看吐槽 (\(post.commentCount))", systemImage: "ellipsis.bubble")
            }

            Divider()

            Button(role: .destructive) {
                store.blockAuthor(post.author)
            } label: {
                Label("屏蔽作者 \(post.author)", systemImage: "person.slash")
            }

            Button(role: .destructive) {
                store.reportPost(post.id)
            } label: {
                Label("举报并隐藏", systemImage: "exclamationmark.triangle")
            }
        }
    }
}
