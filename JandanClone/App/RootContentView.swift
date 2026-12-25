import SwiftUI

enum AppRoute: Hashable {
    case postDetail(String)
    case newsDetail(String)
}

/// Main app shell combining the NavigationStack, 4 primary tabs, custom JandanTabBar,
/// submission modal sheet, full-screen media lightbox, and status toast banner.
struct RootContentView: View {
    @Environment(JandanStore.self) private var store

    @State private var navigationPath: [AppRoute] = []
    @State private var composeTarget: PostChannel?
    @State private var lightboxSelection: LightboxSelection?

    var body: some View {
        @Bindable var bindableStore = store

        NavigationStack(path: $navigationPath) {
            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {
                    activeTabView
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    JandanTabBar(selectedTab: $bindableStore.selectedTab)
                }

                if let banner = store.statusBanner {
                    Text(banner)
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Color.black.opacity(0.82)))
                        .padding(.bottom, 74)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(10)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: store.statusBanner)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .postDetail(let postID):
                    PostDetailView(postID: postID) { post, media in
                        lightboxSelection = LightboxSelection(post: post, media: media)
                    }
                case .newsDetail(let newsID):
                    NewsDetailView(newsID: newsID)
                }
            }
        }
        .sheet(item: $composeTarget) { channel in
            ComposePostSheet(channel: channel)
                .presentationDetents([.large])
                .presentationCornerRadius(16)
        }
        .fullScreenCover(item: $lightboxSelection) { selection in
            MediaLightboxView(selection: selection)
        }
    }

    @ViewBuilder
    private var activeTabView: some View {
        @Bindable var bindableStore = store

        switch store.selectedTab {
        case .boringPics:
            PhotoFeedView(
                channel: .boringPics,
                subTab: $bindableStore.boringSubTab,
                onOpenCompose: { composeTarget = $0 },
                onOpenPost: { navigationPath.append(.postDetail($0.id)) },
                onOpenLightbox: { post, media in
                    lightboxSelection = LightboxSelection(post: post, media: media)
                }
            )
        case .snap:
            PhotoFeedView(
                channel: .snap,
                subTab: $bindableStore.snapSubTab,
                onOpenCompose: { composeTarget = $0 },
                onOpenPost: { navigationPath.append(.postDetail($0.id)) },
                onOpenLightbox: { post, media in
                    lightboxSelection = LightboxSelection(post: post, media: media)
                }
            )
        case .channels:
            ChannelsView(
                subTab: $bindableStore.channelSubTab,
                onOpenCompose: { composeTarget = $0 },
                onOpenPost: { navigationPath.append(.postDetail($0.id)) },
                onOpenNews: { navigationPath.append(.newsDetail($0.id)) }
            )
        case .profile:
            ProfileView(
                onOpenPost: { navigationPath.append(.postDetail($0.id)) },
                onOpenNews: { navigationPath.append(.newsDetail($0.id)) }
            )
        }
    }
}

#Preview("无聊图 · 浅色模式") {
    RootContentView()
        .environment(JandanStore())
        .preferredColorScheme(.light)
}

#Preview("无聊图 · 深色模式") {
    RootContentView()
        .environment(JandanStore())
        .preferredColorScheme(.dark)
}

#Preview("频道 · 新鲜事") {
    let store = JandanStore()
    store.selectedTab = .channels
    store.channelSubTab = .news
    return RootContentView()
        .environment(store)
}

#Preview("投稿弹窗") {
    ComposePostSheet(channel: .boringPics)
        .environment(JandanStore())
}
