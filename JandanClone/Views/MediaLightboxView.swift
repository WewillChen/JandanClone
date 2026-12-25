import SwiftUI
import UIKit

struct LightboxSelection: Identifiable {
    let id = UUID()
    let post: JandanPost
    let media: MediaItem
}

/// Full-screen image / GIF / long-image viewer:
/// - Single tap exits (matching v1.1.2)
/// - Double tap or pinch to zoom
/// - Vertical scroll for 长图
/// - Long press to save image or switch image CDN line (matching v1.1.0 & v2.6.1)
struct MediaLightboxView: View {
    @Environment(JandanStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let selection: LightboxSelection

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var showActionDialog = false
    @State private var toastMessage: String?

    private var currentPost: JandanPost {
        store.post(by: selection.post.id) ?? selection.post
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if selection.media.kind == .longImage {
                GeometryReader { geo in
                    ScrollView([.vertical, .horizontal], showsIndicators: true) {
                        MediaRendererView(media: selection.media, isFullScreen: true, showBadge: false)
                            .frame(width: geo.size.width * scale)
                            .onTapGesture(count: 2) { toggleZoom() }
                            .onTapGesture { dismiss() }
                            .onLongPressGesture { showActionDialog = true }
                    }
                }
            } else {
                GeometryReader { geo in
                    MediaRendererView(media: selection.media, isFullScreen: true, showBadge: false)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .scaleEffect(scale)
                        .gesture(
                            MagnifyGesture()
                                .onChanged { value in
                                    scale = min(max(lastScale * value.magnification, 1.0), 4.0)
                                }
                                .onEnded { _ in
                                    lastScale = scale
                                }
                        )
                        .onTapGesture(count: 2) { toggleZoom() }
                        .onTapGesture { dismiss() }
                        .onLongPressGesture { showActionDialog = true }
                }
            }

            // Top badge & close hint
            VStack {
                HStack {
                    if let badge = selection.media.kind.badgeText {
                        Text(badge)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.white.opacity(0.18)))
                    }
                    Spacer()
                    Button {
                        showActionDialog = true
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(.white.opacity(0.88))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)

                Spacer()

                // Bottom metadata + quick OO / XX / Save bar
                VStack(alignment: .leading, spacing: 10) {
                    if !currentPost.textContent.isEmpty {
                        Text(currentPost.textContent)
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.92))
                            .lineLimit(2)
                    }

                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(currentPost.author)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white)
                            Text("\(currentPost.relativeTime) · 线路: \(store.imageCDNLine.rawValue)")
                                .font(.system(size: 11.5))
                                .foregroundStyle(.white.opacity(0.65))
                        }

                        Spacer()

                        Button {
                            store.vote(.oo, onPostID: currentPost.id)
                        } label: {
                            Text("OO \(currentPost.ooCount)")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundStyle(JandanTheme.ooRed)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.white.opacity(0.14)))
                        }
                        .buttonStyle(.plain)

                        Button {
                            store.vote(.xx, onPostID: currentPost.id)
                        } label: {
                            Text("XX \(currentPost.xxCount)")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.85))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.white.opacity(0.14)))
                        }
                        .buttonStyle(.plain)

                        Button {
                            saveImageToAlbum()
                        } label: {
                            Image(systemName: "square.and.arrow.down")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(Color.white.opacity(0.16)))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.82)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .bottom)
                )
            }

            if let toastMessage {
                VStack {
                    Spacer()
                    Text(toastMessage)
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Color.black.opacity(0.78)))
                        .padding(.bottom, 110)
                }
                .transition(.opacity)
            }
        }
        .statusBarHidden(true)
        .confirmationDialog("图片操作（单击任意处退出大图）", isPresented: $showActionDialog, titleVisibility: .visible) {
            Button("保存图片到相册") {
                saveImageToAlbum()
            }
            ForEach(ImageCDNLine.allCases) { line in
                Button("切换线路：\(line.rawValue)\(store.imageCDNLine == line ? " ✓" : "")") {
                    store.imageCDNLine = line
                    showToast("已切换至 \(line.rawValue)")
                }
            }
            Button(currentPost.isBookmarked ? "取消收藏" : "收藏此投稿") {
                store.toggleBookmark(postID: currentPost.id)
                showToast(currentPost.isBookmarked ? "已收藏" : "已取消收藏")
            }
            Button("取消", role: .cancel) {}
        }
    }

    private func toggleZoom() {
        withAnimation(.spring(duration: 0.25)) {
            if scale > 1.05 {
                scale = 1.0
                lastScale = 1.0
            } else {
                scale = 2.2
                lastScale = 2.2
            }
        }
    }

    private func saveImageToAlbum() {
        var resolvedImage: UIImage?
        if let data = selection.media.localImageData {
            resolvedImage = UIImage(data: data)
        } else if let asset = selection.media.assetName {
            resolvedImage = UIImage(named: asset)
        }

        if let uiImage = resolvedImage {
            UIImageWriteToSavedPhotosAlbum(uiImage, nil, nil, nil)
            showToast("已保存图片到系统相册")
        } else {
            showToast("当前图片已加入本地缓存")
        }
    }

    private func showToast(_ text: String) {
        withAnimation { toastMessage = text }
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            withAnimation {
                if toastMessage == text { toastMessage = nil }
            }
        }
    }
}
