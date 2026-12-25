import SwiftUI

/// Profile (`我`) tab featuring Favorites, Footprints (足迹), Block list,
/// Dark/Light mode selector, Image CDN line switcher (v2.6.1), cache clear, and Easter egg.
struct ProfileView: View {
    @Environment(JandanStore.self) private var store

    let onOpenPost: (JandanPost) -> Void
    let onOpenNews: (NewsArticle) -> Void

    @State private var showEditProfileSheet = false
    @State private var easterEggTaps = 0
    @State private var showEasterEggAlert = false

    var body: some View {
        @Bindable var bindableStore = store

        VStack(spacing: 0) {
            // Simple top header matching Jandan's clean bar aesthetic
            VStack(spacing: 0) {
                HStack {
                    Text("我")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(JandanTheme.primaryText)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(JandanTheme.barBackground)

                Rectangle()
                    .fill(JandanTheme.hairline)
                    .frame(height: 0.5)
            }

            List {
                // Identity Card
                Section {
                    Button {
                        showEditProfileSheet = true
                    } label: {
                        HStack(spacing: 14) {
                            JandanChickBadge(size: 54)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(store.nickname.isEmpty ? "匿名蛋友" : store.nickname)
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(JandanTheme.primaryText)
                                Text(store.email.isEmpty ? "点击设置邮箱（用于投稿与吐槽）" : store.email)
                                    .font(.system(size: 13))
                                    .foregroundStyle(JandanTheme.secondaryText)
                                Text("坚持更新 · 专注摸鱼")
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(JandanTheme.brandYellow)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(JandanTheme.secondaryText)
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                }

                // My Content: Favorites, Footprints, Blocked List
                Section("我的互动") {
                    NavigationLink {
                        FavoritesListView(onOpenPost: onOpenPost, onOpenNews: onOpenNews)
                    } label: {
                        Label {
                            HStack {
                                Text("我的收藏")
                                Spacer()
                                Text("\(store.bookmarkedPosts.count + store.bookmarkedNews.count)")
                                    .foregroundStyle(JandanTheme.secondaryText)
                            }
                        } icon: {
                            Image(systemName: "star.fill")
                                .foregroundStyle(JandanTheme.brandYellow)
                        }
                    }

                    NavigationLink {
                        FootprintsListView(onOpenPost: onOpenPost)
                    } label: {
                        Label {
                            HStack {
                                Text("我的足迹")
                                Spacer()
                                Text("\(store.footprints.count)")
                                    .foregroundStyle(JandanTheme.secondaryText)
                            }
                        } icon: {
                            Image(systemName: "clock.arrow.circlepath")
                                .foregroundStyle(JandanTheme.ooRed)
                        }
                    }

                    NavigationLink {
                        BlockedListView()
                    } label: {
                        Label {
                            HStack {
                                Text("屏蔽列表")
                                Spacer()
                                Text("\(store.blockedAuthors.count + store.blockedPostIDs.count)")
                                    .foregroundStyle(JandanTheme.secondaryText)
                            }
                        } icon: {
                            Image(systemName: "hand.raised.fill")
                                .foregroundStyle(JandanTheme.secondaryText)
                        }
                    }
                }

                // Display & Network Settings
                Section("浏览与网络") {
                    Picker(selection: $bindableStore.appearance) {
                        ForEach(AppearancePreference.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    } label: {
                        Label("外观模式", systemImage: "circle.lefthalf.filled")
                    }

                    Picker(selection: $bindableStore.imageCDNLine) {
                        ForEach(ImageCDNLine.allCases) { line in
                            Text(line.rawValue).tag(line)
                        }
                    } label: {
                        Label("图片加载线路", systemImage: "network")
                    }

                    Toggle(isOn: $bindableStore.useLiveAPI) {
                        Label("下拉刷新时尝试拉取在线热榜", systemImage: "arrow.triangle.2.circlepath")
                    }
                    .tint(JandanTheme.brandYellow)

                    Button {
                        store.clearCache()
                    } label: {
                        Label {
                            HStack {
                                Text("清除图片缓存")
                                    .foregroundStyle(JandanTheme.primaryText)
                                Spacer()
                                Text(String(format: "%.1f MB", store.simulatedCacheMB))
                                    .foregroundStyle(JandanTheme.secondaryText)
                            }
                        } icon: {
                            Image(systemName: "trash")
                                .foregroundStyle(JandanTheme.secondaryText)
                        }
                    }
                }

                // About & Easter Egg
                Section("关于") {
                    Button {
                        easterEggTaps += 1
                        if easterEggTaps >= 5 {
                            easterEggTaps = 0
                            showEasterEggAlert = true
                        }
                    } label: {
                        HStack {
                            Text("当前版本")
                                .foregroundStyle(JandanTheme.primaryText)
                            Spacer()
                            Text("v2.6.2 (Xcode 27.3 复刻版)")
                                .font(.system(size: 13.5))
                                .foregroundStyle(JandanTheme.secondaryText)
                        }
                    }
                    .buttonStyle(.plain)

                    HStack {
                        Text("隐私说明")
                            .foregroundStyle(JandanTheme.primaryText)
                        Spacer()
                        Text("不收集任何用户数据")
                            .font(.system(size: 13.5))
                            .foregroundStyle(JandanTheme.secondaryText)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(JandanTheme.canvasBackground)
        }
        .sheet(isPresented: $showEditProfileSheet) {
            EditProfileSheet()
                .presentationDetents([.medium])
        }
        .alert("煎蛋小彩蛋", isPresented: $showEasterEggAlert) {
            Button("继续摸鱼", role: .cancel) {}
        } message: {
            Text("地球上没有新鲜事，祝你今天摸鱼愉快！\n—— 致敬煎蛋 iOS 客户端")
        }
    }
}

// MARK: - Subpages

private struct EditProfileSheet: View {
    @Environment(JandanStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("投稿与吐槽身份") {
                    TextField("昵称", text: $name)
                        .textInputAutocapitalization(.never)
                    TextField("邮箱", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        store.nickname = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        store.email = email.trimmingCharacters(in: .whitespacesAndNewlines)
                        dismiss()
                    }
                    .foregroundStyle(JandanTheme.brandYellow)
                }
            }
            .onAppear {
                name = store.nickname
                email = store.email
            }
        }
    }
}

private struct FavoritesListView: View {
    @Environment(JandanStore.self) private var store
    let onOpenPost: (JandanPost) -> Void
    let onOpenNews: (NewsArticle) -> Void

    var body: some View {
        Group {
            if store.bookmarkedPosts.isEmpty && store.bookmarkedNews.isEmpty {
                ContentUnavailableView(
                    "暂无收藏",
                    systemImage: "star",
                    description: Text("在任意卡片上长按或在详情页点击星标即可收藏")
                )
            } else {
                List {
                    if !store.bookmarkedPosts.isEmpty {
                        Section("投稿收藏") {
                            ForEach(store.bookmarkedPosts) { post in
                                Button {
                                    onOpenPost(post)
                                } label: {
                                    VStack(alignment: .leading, spacing: 5) {
                                        HStack {
                                            Text(post.channel.rawValue)
                                                .font(.system(size: 11, weight: .semibold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Capsule().fill(JandanTheme.brandYellow.opacity(0.22)))
                                                .foregroundStyle(JandanTheme.primaryText)
                                            Text(post.author)
                                                .font(.system(size: 13.5, weight: .medium))
                                                .foregroundStyle(JandanTheme.primaryText)
                                            Spacer()
                                            Text("OO \(post.ooCount)")
                                                .font(.system(size: 12))
                                                .foregroundStyle(JandanTheme.ooRed)
                                        }
                                        Text(post.textContent.isEmpty ? "[图片投稿]" : post.textContent)
                                            .font(.system(size: 14.5))
                                            .foregroundStyle(JandanTheme.secondaryText)
                                            .lineLimit(2)
                                    }
                                    .padding(.vertical, 4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if !store.bookmarkedNews.isEmpty {
                        Section("新鲜事收藏") {
                            ForEach(store.bookmarkedNews) { article in
                                Button {
                                    onOpenNews(article)
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(article.title)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundStyle(JandanTheme.primaryText)
                                        Text("\(article.author) · \(article.topic)")
                                            .font(.system(size: 12.5))
                                            .foregroundStyle(JandanTheme.secondaryText)
                                    }
                                    .padding(.vertical, 4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("我的收藏")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct FootprintsListView: View {
    @Environment(JandanStore.self) private var store
    let onOpenPost: (JandanPost) -> Void

    var body: some View {
        Group {
            if store.footprints.isEmpty {
                ContentUnavailableView(
                    "暂无足迹",
                    systemImage: "clock",
                    description: Text("你 OO 过、吐槽过或投稿过的内容都会记录在这里")
                )
            } else {
                List(store.footprints) { record in
                    if let post = store.post(by: record.postId) {
                        Button {
                            onOpenPost(post)
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(record.action.rawValue)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(record.action == .oo ? JandanTheme.ooRed : JandanTheme.brandYellow))

                                    Text("\(post.channel.rawValue) · \(post.author)")
                                        .font(.system(size: 13))
                                        .foregroundStyle(JandanTheme.secondaryText)

                                    Spacer()

                                    Text(record.timestamp, style: .relative)
                                        .font(.system(size: 11.5))
                                        .foregroundStyle(JandanTheme.secondaryText)
                                }

                                Text(post.textContent.isEmpty ? "[图片投稿]" : post.textContent)
                                    .font(.system(size: 14.5))
                                    .foregroundStyle(JandanTheme.primaryText)
                                    .lineLimit(2)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .navigationTitle("我的足迹")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct BlockedListView: View {
    @Environment(JandanStore.self) private var store

    var body: some View {
        Group {
            if store.blockedAuthors.isEmpty && store.blockedPostIDs.isEmpty {
                ContentUnavailableView(
                    "屏蔽列表为空",
                    systemImage: "checkmark.shield",
                    description: Text("长按任意投稿可选择屏蔽作者或举报隐藏")
                )
            } else {
                List {
                    if !store.blockedAuthors.isEmpty {
                        Section("已屏蔽作者") {
                            ForEach(Array(store.blockedAuthors).sorted(), id: \.self) { author in
                                HStack {
                                    Text(author)
                                    Spacer()
                                    Button("恢复") {
                                        store.blockedAuthors.remove(author)
                                    }
                                    .font(.system(size: 13))
                                }
                            }
                        }
                    }

                    if !store.blockedPostIDs.isEmpty {
                        Section("已隐藏内容") {
                            Text("共隐藏 \(store.blockedPostIDs.count) 条投稿")
                                .foregroundStyle(JandanTheme.secondaryText)
                        }
                    }

                    Section {
                        Button("清空全部屏蔽记录", role: .destructive) {
                            store.clearBlockedList()
                        }
                    }
                }
            }
        }
        .navigationTitle("屏蔽列表")
        .navigationBarTitleDisplayMode(.inline)
    }
}
