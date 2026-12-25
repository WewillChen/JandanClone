import SwiftUI

/// Channels tab containing 新鲜事 (single-column compact list), 树洞, 问答, 树洞周榜, and 问答周榜
/// with independent per-channel 1-column / 2-column masonry toggle.
struct ChannelsView: View {
    @Environment(JandanStore.self) private var store

    @Binding var subTab: ChannelSubTab
    let onOpenCompose: (PostChannel) -> Void
    let onOpenPost: (JandanPost) -> Void
    let onOpenNews: (NewsArticle) -> Void

    var body: some View {
        VStack(spacing: 0) {
            SubTabBarView(
                tabs: ChannelSubTab.allCases,
                selection: $subTab,
                title: \.rawValue,
                showColumnToggle: subTab.isTextFeed,
                isDoubleColumn: store.isDoubleColumn(for: subTab),
                onToggleColumn: {
                    store.toggleDoubleColumn(for: subTab)
                },
                onCompose: {
                    onOpenCompose(subTab.composeTarget)
                }
            )

            if subTab == .news {
                newsList
            } else {
                textChannelFeed
            }
        }
        .background(JandanTheme.canvasBackground)
    }

    // MARK: - 新鲜事 Single-Column Feed (matching iPhone Screenshot 3 & iPad Screenshot 2)

    private var newsList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(store.newsArticles) { article in
                    Button {
                        onOpenNews(article)
                    } label: {
                        NewsRowCard(article: article)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            store.toggleBookmark(newsID: article.id)
                        } label: {
                            Label(article.isBookmarked ? "取消收藏" : "收藏文章", systemImage: article.isBookmarked ? "star.slash" : "star")
                        }
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
        }
        .background(JandanTheme.canvasBackground)
        .refreshable {
            await store.refreshCurrentFeed()
        }
    }

    // MARK: - 树洞 / 问答 / 周榜 Feed (supports 1-col & 2-col masonry, matching iPad Screenshot 3)

    private var textChannelFeed: some View {
        let items = store.textPosts(for: subTab)
        let doubleColumn = store.isDoubleColumn(for: subTab)

        return ScrollView {
            if items.isEmpty {
                ContentUnavailableView(
                    "暂无内容",
                    systemImage: "text.bubble",
                    description: Text("点击右上角 + 发布第一条内容")
                )
                .padding(.top, 80)
            } else if doubleColumn {
                MasonryGridView(
                    items: items,
                    columns: 2,
                    spacing: 8,
                    weight: \.estimatedMasonryWeight
                ) { post in
                    TextPostCard(post: post, onTap: { onOpenPost(post) })
                }
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(items) { post in
                        TextPostCard(post: post, onTap: { onOpenPost(post) })
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
            }
        }
        .background(JandanTheme.canvasBackground)
        .refreshable {
            await store.refreshCurrentFeed()
        }
    }
}

/// Compact 2-line article row matching 新鲜事 screenshots.
struct NewsRowCard: View {
    let article: NewsArticle

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(article.title)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(JandanTheme.articleTitleText)
                .multilineTextAlignment(.leading)
                .lineSpacing(3)

            Text("\(article.author) · \(article.topic) · \(article.totalCommentCount)评论")
                .font(.system(size: 13))
                .foregroundStyle(JandanTheme.secondaryText)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JandanTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
    }
}

/// Text post card matching 树洞 / 问答 screenshots (body text, author + @time, comment count, OO/XX bar).
struct TextPostCard: View {
    @Environment(JandanStore.self) private var store

    let post: JandanPost
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onTap) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(post.textContent)
                        .font(.system(size: 15.5, weight: .regular))
                        .foregroundStyle(JandanTheme.primaryText)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(4)

                    HStack(alignment: .bottom, spacing: 6) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(post.author)
                                .font(.system(size: 13.5, weight: .regular))
                                .foregroundStyle(JandanTheme.primaryText)
                                .lineLimit(1)

                            Text(post.relativeTime)
                                .font(.system(size: 11.5))
                                .foregroundStyle(JandanTheme.secondaryText)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 4)

                        HStack(spacing: 4) {
                            CommentBubbleIcon()
                            Text("\(post.commentCount)")
                                .font(.system(size: 12))
                                .foregroundStyle(JandanTheme.secondaryText)
                        }
                        .padding(.bottom, 1)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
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
        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        .contextMenu {
            Button {
                store.toggleBookmark(postID: post.id)
            } label: {
                Label(post.isBookmarked ? "取消收藏" : "收藏", systemImage: post.isBookmarked ? "star.slash" : "star")
            }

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
