import PhotosUI
import SwiftUI
import UIKit

/// Native iOS sheet submission modal matching iPhone Screenshot 4 (`投稿到 无聊图`):
/// - Top 2-column Nickname / Email header separated by a hairline
/// - Multi-line text editor with `请输入文字内容(可选)` placeholder
/// - Horizontal 76×76pt photo attachment row with translucent `×` delete badge & dashed `+` picker tile
/// - Full-width golden-yellow capsule submit button (`投稿到 <频道>`)
struct ComposePostSheet: View {
    @Environment(JandanStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let channel: PostChannel

    @State private var authorName: String = ""
    @State private var authorEmail: String = ""
    @State private var bodyText: String = ""
    @State private var attachments: [MediaItem] = []
    @State private var pickerItems: [PhotosPickerItem] = []

    private let sampleAssetPool = [
        "pic_cat_egg",
        "pic_shiba_dog",
        "pic_sunset_coast",
        "pic_ramen_bowl",
        "pic_coffee_latte",
        "pic_desk_cat"
    ]

    private var canSubmit: Bool {
        let hasText = !bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return hasText || !attachments.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top 2-column identity header (昵称 / 邮箱)
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("昵称")
                        .font(.system(size: 12))
                        .foregroundStyle(JandanTheme.secondaryText)

                    TextField("输入昵称", text: $authorName)
                        .font(.system(size: 15))
                        .foregroundStyle(JandanTheme.primaryText)
                        .textInputAutocapitalization(.never)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 5) {
                    Text("邮箱")
                        .font(.system(size: 12))
                        .foregroundStyle(JandanTheme.secondaryText)

                    TextField("name@example.com", text: $authorEmail)
                        .font(.system(size: 15))
                        .foregroundStyle(JandanTheme.primaryText)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 18)
            .padding(.top, 20)
            .padding(.bottom, 14)

            Rectangle()
                .fill(JandanTheme.hairline)
                .frame(height: 0.5)

            // Multi-line text editor with exact placeholder
            ZStack(alignment: .topLeading) {
                if bodyText.isEmpty {
                    Text(channel.allowsImages ? "请输入文字内容(可选)" : "请输入\(channel.rawValue)内容...")
                        .font(.system(size: 15.5))
                        .foregroundStyle(JandanTheme.placeholderText)
                        .padding(.horizontal, 18)
                        .padding(.top, 16)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $bodyText)
                    .font(.system(size: 15.5))
                    .foregroundStyle(JandanTheme.primaryText)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 13)
                    .padding(.top, 8)
                    .frame(minHeight: 140, maxHeight: 220)
            }

            // Attachment picker row (76×76pt squares + dashed + square)
            if channel.allowsImages {
                VStack(alignment: .leading, spacing: 10) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(attachments) { item in
                                ZStack(alignment: .topTrailing) {
                                    MediaRendererView(media: item, isFullScreen: false, showBadge: false)
                                        .frame(width: 76, height: 76)
                                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))

                                    Button {
                                        withAnimation(.snappy(duration: 0.18)) {
                                            attachments.removeAll { $0.id == item.id }
                                        }
                                    } label: {
                                        ZStack {
                                            Circle()
                                                .fill(Color.black.opacity(0.62))
                                                .frame(width: 20, height: 20)
                                            Image(systemName: "xmark")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                    .offset(x: 4, y: -4)
                                }
                                .padding(.top, 4)
                                .padding(.trailing, 4)
                            }

                            PhotosPicker(
                                selection: $pickerItems,
                                maxSelectionCount: max(1, 9 - attachments.count),
                                matching: .images
                            ) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                                        .foregroundStyle(JandanTheme.dashedBorder)
                                        .frame(width: 76, height: 76)

                                    Image(systemName: "plus")
                                        .font(.system(size: 24, weight: .ultraLight))
                                        .foregroundStyle(JandanTheme.secondaryText)
                                }
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 4)
                        }
                        .padding(.horizontal, 18)
                    }

                    // Convenient simulator sample photo insertion helper
                    Button {
                        addRandomSamplePhoto()
                    } label: {
                        Label("快速插入一张示例配图", systemImage: "sparkles")
                            .font(.system(size: 12))
                            .foregroundStyle(JandanTheme.secondaryText)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 18)
                }
                .padding(.vertical, 12)

                Rectangle()
                    .fill(JandanTheme.hairline)
                    .frame(height: 0.5)
            }

            // Full-width golden-yellow pill CTA button (`投稿到 无聊图`)
            Button {
                store.submitPost(
                    channel: channel,
                    authorName: authorName,
                    authorEmail: authorEmail,
                    text: bodyText,
                    attachments: attachments
                )
                dismiss()
            } label: {
                Text("投稿到 \(channel.rawValue)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(
                        Capsule()
                            .fill(canSubmit ? JandanTheme.composeButtonYellow : JandanTheme.composeButtonYellow.opacity(0.5))
                    )
            }
            .buttonStyle(.plain)
            .disabled(!canSubmit)
            .padding(.horizontal, 24)
            .padding(.top, 24)

            Spacer()
        }
        .background(JandanTheme.sheetBackground.ignoresSafeArea())
        .onAppear {
            authorName = store.nickname
            authorEmail = store.email
            // Pre-populate a preview attachment for 无聊图 only when user adds one, keeping sheet clean.
        }
        .onChange(of: pickerItems) { _, newItems in
            guard !newItems.isEmpty else { return }
            Task {
                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        let ratio: CGFloat
                        if let uiImg = UIImage(data: data), uiImg.size.height > 0 {
                            ratio = uiImg.size.width / uiImg.size.height
                        } else {
                            ratio = 1.0
                        }
                        attachments.append(
                            MediaItem(localImageData: data, kind: .photo, aspectRatio: ratio)
                        )
                    }
                }
                pickerItems = []
            }
        }
    }

    private func addRandomSamplePhoto() {
        let unused = sampleAssetPool.filter { asset in
            !attachments.contains(where: { $0.assetName == asset })
        }
        let chosen = unused.first ?? sampleAssetPool[attachments.count % sampleAssetPool.count]
        withAnimation(.snappy(duration: 0.2)) {
            attachments.append(MediaItem(assetName: chosen, kind: .photo, aspectRatio: 0.85))
        }
    }
}
