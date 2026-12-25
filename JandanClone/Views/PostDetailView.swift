import SwiftUI

/// Post detail & 吐槽 comment thread view.
/// Supports long-pressing a comment that replies to another user to inspect the referenced parent comment (v2.0.3 feature).
struct PostDetailView: View {
    @Environment(JandanStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let postID: String
    let onOpenLightbox: (JandanPost, MediaItem) -> Void

    @State private var draftComment = ""
    @State private var replyingTo: CommentItem?
    @State private var quotedParentPreview: CommentItem?

    private var post: JandanPost? {
        store.post(by: postID)
    }

    var body: some View {
        Group {
            if let post {
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 10) {
                            postCard(post)
                            commentsSection(post)
                        }
                        .padding(.vertical, 10)
                    }
                    .background(JandanTheme.canvasBackground)

                    commentInputBar(for: post)
                }
                .navigationTitle(post.channel.rawValue)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            store.toggleBookmark(postID: post.id)
                        } label: {
                            Image(systemName: post.isBookmarked ? "star.fill" : "star")
                                .foregroundStyle(post.isBookmarked ? JandanTheme.brandYellow : JandanTheme.primaryText)
                        }

                        Menu {
                            Button(role: .destructive) {
                                store.blockAuthor(post.author)
                                dismiss()
                            } label: {
                                Label("屏蔽作者 \(post.author)", systemImage: "person.slash")
                            }

                            Button(role: .destructive) {
                                store.reportPost(post.id)
                                dismiss()
                            } label: {
                                Label("举报并隐藏", systemImage: "exclamationmark.triangle")
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .foregroundStyle(JandanTheme.primaryText)
                        }
                    }
                }
                .sheet(item: $quotedParentPreview) { parent in
                    QuotedCommentSheet(parent: parent)
                        .presentationDetents([.fraction(0.28), .medium])
                        .presentationDragIndicator(.visible)
                }
            } else {
                ContentUnavailableView("内容已隐藏或不存在", systemImage: "eye.slash")
            }
        }
    }

    private func postCard(_ post: JandanPost) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(post.author)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(JandanTheme.primaryText)
                    Spacer()
                    Text(post.relativeTime)
                        .font(.system(size: 12.5))
                        .foregroundStyle(JandanTheme.secondaryText)
                }

                if !post.textContent.isEmpty {
                    Text(post.textContent)
                        .font(.system(size: 16))
                        .foregroundStyle(JandanTheme.primaryText)
                        .lineSpacing(4.5)
                        .textSelection(.enabled)
                }

                ForEach(post.mediaItems) { media in
                    Button {
                        onOpenLightbox(post, media)
                    } label: {
                        MediaRendererView(media: media, isFullScreen: false, showBadge: true)
                            .frame(maxWidth: .infinity)
                            .aspectRatio(media.cardDisplayAspectRatio, contentMode: .fit)
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(14)

            VoteBarView(
                ooCount: post.ooCount,
                xxCount: post.xxCount,
                userVote: post.userVote,
                onVoteOO: { store.vote(.oo, onPostID: post.id) },
                onVoteXX: { store.vote(.xx, onPostID: post.id) }
            )
        }
        .background(JandanTheme.cardBackground)
    }

    private func commentsSection(_ post: JandanPost) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("吐槽 (\(post.comments.count))")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(JandanTheme.primaryText)
                Spacer()
                Text("长按含 @ 回复可查看原吐槽")
                    .font(.system(size: 11.5))
                    .foregroundStyle(JandanTheme.secondaryText)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            Rectangle()
                .fill(JandanTheme.hairline)
                .frame(height: 0.5)

            if post.comments.isEmpty {
                Text("还没有吐槽，来抢沙发吧～")
                    .font(.system(size: 14))
                    .foregroundStyle(JandanTheme.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
            } else {
                ForEach(post.comments) { comment in
                    commentRow(comment, in: post)
                    Rectangle()
                        .fill(JandanTheme.hairline)
                        .frame(height: 0.5)
                }
            }
        }
        .background(JandanTheme.cardBackground)
    }

    private func commentRow(_ comment: CommentItem, in post: JandanPost) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(comment.author)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(JandanTheme.primaryText)

                Text(comment.relativeTime)
                    .font(.system(size: 11.5))
                    .foregroundStyle(JandanTheme.secondaryText)

                Spacer()

                Button {
                    replyingTo = comment
                } label: {
                    Text("回复")
                        .font(.system(size: 12))
                        .foregroundStyle(JandanTheme.secondaryText)
                }
                .buttonStyle(.plain)
            }

            Text(comment.content)
                .font(.system(size: 15))
                .foregroundStyle(JandanTheme.primaryText)
                .lineSpacing(3.5)

            HStack(spacing: 16) {
                if comment.replyToCommentId != nil {
                    Label("长按查看被回复内容", systemImage: "arrow.turn.up.left")
                        .font(.system(size: 11))
                        .foregroundStyle(JandanTheme.brandYellow)
                }

                Spacer()

                Button {
                    store.voteComment(.oo, commentID: comment.id, inPostID: post.id)
                } label: {
                    Text("OO \(comment.ooCount)")
                        .font(.system(size: 12, weight: comment.userVote == .oo ? .bold : .medium))
                        .foregroundStyle(JandanTheme.ooRed)
                }
                .buttonStyle(.plain)

                Button {
                    store.voteComment(.xx, commentID: comment.id, inPostID: post.id)
                } label: {
                    Text("XX \(comment.xxCount)")
                        .font(.system(size: 12, weight: comment.userVote == .xx ? .bold : .medium))
                        .foregroundStyle(JandanTheme.xxGray)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .onLongPressGesture {
            if let parentID = comment.replyToCommentId,
               let parent = post.comments.first(where: { $0.id == parentID }) {
                quotedParentPreview = parent
            } else if let replyAuthor = comment.replyToAuthor,
                      let parent = post.comments.first(where: { $0.author == replyAuthor }) {
                quotedParentPreview = parent
            }
        }
    }

    private func commentInputBar(for post: JandanPost) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(JandanTheme.hairline)
                .frame(height: 0.5)

            if let replyingTo {
                HStack {
                    Text("正在回复 @\(replyingTo.author)")
                        .font(.system(size: 12))
                        .foregroundStyle(JandanTheme.secondaryText)
                    Spacer()
                    Button {
                        self.replyingTo = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(JandanTheme.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.top, 8)
            }

            HStack(spacing: 10) {
                TextField(replyingTo.map { "回复 @\($0.author)..." } ?? "发表一条友善的吐槽...", text: $draftComment)
                    .font(.system(size: 15))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(JandanTheme.canvasBackground)
                    )

                Button {
                    store.addComment(toPostID: post.id, text: draftComment, replyTo: replyingTo)
                    draftComment = ""
                    replyingTo = nil
                } label: {
                    Text("发送")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(draftComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? JandanTheme.brandYellow.opacity(0.45) : JandanTheme.brandYellow)
                        )
                }
                .buttonStyle(.plain)
                .disabled(draftComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(JandanTheme.barBackground)
        }
    }
}

private struct QuotedCommentSheet: View {
    let parent: CommentItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("原吐槽内容", systemImage: "quote.opening")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(JandanTheme.brandYellow)
                Spacer()
                Text(parent.relativeTime)
                    .font(.system(size: 12))
                    .foregroundStyle(JandanTheme.secondaryText)
            }

            Text(parent.author)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(JandanTheme.primaryText)

            Text(parent.content)
                .font(.system(size: 15.5))
                .foregroundStyle(JandanTheme.primaryText)
                .lineSpacing(4)

            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(JandanTheme.cardBackground)
    }
}

// MARK: - 新鲜事 Article Reader

struct NewsDetailView: View {
    @Environment(JandanStore.self) private var store

    let newsID: String
    @State private var draftComment = ""

    private var article: NewsArticle? {
        store.newsArticles.first { $0.id == newsID }
    }

    var body: some View {
        Group {
            if let article {
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(article.title)
                                    .font(.system(size: 21, weight: .semibold))
                                    .foregroundStyle(JandanTheme.articleTitleText)
                                    .lineSpacing(4)

                                Text("\(article.author) · \(article.topic) · \(article.publishedTime)")
                                    .font(.system(size: 13))
                                    .foregroundStyle(JandanTheme.secondaryText)

                                if let cover = article.coverAsset {
                                    Image(cover)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 190)
                                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                }

                                Text(article.summary)
                                    .font(.system(size: 15))
                                    .foregroundStyle(JandanTheme.secondaryText)
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .fill(JandanTheme.canvasBackground)
                                    )

                                ForEach(Array(article.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                                    Text(paragraph)
                                        .font(.system(size: 16))
                                        .foregroundStyle(JandanTheme.primaryText)
                                        .lineSpacing(6)
                                }
                            }
                            .padding(16)
                            .background(JandanTheme.cardBackground)

                            VoteBarView(
                                ooCount: article.ooCount,
                                xxCount: article.xxCount,
                                userVote: article.userVote,
                                onVoteOO: { store.vote(.oo, onNewsID: article.id) },
                                onVoteXX: { store.vote(.xx, onNewsID: article.id) }
                            )
                            .background(JandanTheme.cardBackground)

                            VStack(alignment: .leading, spacing: 0) {
                                Text("评论 (\(article.totalCommentCount))")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(JandanTheme.primaryText)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)

                                Rectangle().fill(JandanTheme.hairline).frame(height: 0.5)

                                if article.comments.isEmpty {
                                    Text("欢迎写下你的看法")
                                        .font(.system(size: 14))
                                        .foregroundStyle(JandanTheme.secondaryText)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 28)
                                } else {
                                    ForEach(article.comments) { comment in
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                Text(comment.author)
                                                    .font(.system(size: 13.5, weight: .medium))
                                                    .foregroundStyle(JandanTheme.primaryText)
                                                Spacer()
                                                Text(comment.relativeTime)
                                                    .font(.system(size: 11.5))
                                                    .foregroundStyle(JandanTheme.secondaryText)
                                            }
                                            Text(comment.content)
                                                .font(.system(size: 15))
                                                .foregroundStyle(JandanTheme.primaryText)
                                                .lineSpacing(3.5)
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        Rectangle().fill(JandanTheme.hairline).frame(height: 0.5)
                                    }
                                }
                            }
                            .background(JandanTheme.cardBackground)
                        }
                        .padding(.bottom, 16)
                    }
                    .background(JandanTheme.canvasBackground)

                    HStack(spacing: 10) {
                        TextField("写一条评论...", text: $draftComment)
                            .font(.system(size: 15))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(JandanTheme.canvasBackground)
                            )

                        Button {
                            store.addComment(toNewsID: article.id, text: draftComment)
                            draftComment = ""
                        } label: {
                            Text("发送")
                                .font(.system(size: 14.5, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(JandanTheme.brandYellow))
                        }
                        .buttonStyle(.plain)
                        .disabled(draftComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(JandanTheme.barBackground)
                }
                .navigationTitle("新鲜事")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            store.toggleBookmark(newsID: article.id)
                        } label: {
                            Image(systemName: article.isBookmarked ? "star.fill" : "star")
                                .foregroundStyle(article.isBookmarked ? JandanTheme.brandYellow : JandanTheme.primaryText)
                        }
                    }
                }
            } else {
                ContentUnavailableView("文章不存在", systemImage: "doc.text")
            }
        }
    }
}
