import ImageIO
import SwiftUI
import UIKit

/// Renders a MediaItem (bundled PNG, bundled animated GIF, user-picked Data, or remote URL)
/// with Jandan's signature top-left dark translucent `GIF` / `长图` badge.
struct MediaRendererView: View {
    let media: MediaItem
    var isFullScreen: Bool = false
    var showBadge: Bool = true

    var body: some View {
        ZStack(alignment: .topLeading) {
            mediaBody

            if showBadge, let badgeText = media.kind.badgeText {
                Text(badgeText)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2.5)
                    .background(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color.black.opacity(0.55))
                    )
                    .padding(6)
            }
        }
    }

    @ViewBuilder
    private var mediaBody: some View {
        if media.kind == .gif, let gifName = media.gifResourceName,
           let gifURL = Bundle.main.url(forResource: gifName, withExtension: "gif") {
            AnimatedGIFView(url: gifURL, contentMode: isFullScreen ? .scaleAspectFit : .scaleAspectFill)
        } else if let data = media.localImageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: isFullScreen ? .fit : .fill)
        } else if let assetName = media.assetName {
            Image(assetName)
                .resizable()
                .aspectRatio(contentMode: isFullScreen ? .fit : .fill)
        } else if let remoteURLString = media.remoteURL, let url = URL(string: remoteURLString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: isFullScreen ? .fit : .fill)
                case .failure:
                    placeholderView(systemImage: "photo.badge.exclamationmark")
                case .empty:
                    ZStack {
                        JandanTheme.canvasBackground
                        ProgressView()
                            .tint(JandanTheme.brandYellow)
                    }
                @unknown default:
                    placeholderView(systemImage: "photo")
                }
            }
        } else {
            placeholderView(systemImage: "photo")
        }
    }

    private func placeholderView(systemImage: String) -> some View {
        ZStack {
            JandanTheme.canvasBackground
            Image(systemName: systemImage)
                .font(.system(size: 24))
                .foregroundStyle(JandanTheme.secondaryText)
        }
    }
}

/// Smooth UIImageView-backed GIF decoder honoring per-frame GIF timing (compatible with 120Hz ProMotion).
struct AnimatedGIFView: UIViewRepresentable {
    let url: URL
    let contentMode: UIView.ContentMode

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = contentMode
        imageView.clipsToBounds = true
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        imageView.image = Self.decodeAnimatedImage(from: url)
        return imageView
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {
        uiView.contentMode = contentMode
    }

    static func decodeAnimatedImage(from url: URL) -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let frameCount = CGImageSourceGetCount(source)
        guard frameCount > 0 else { return nil }

        var frames: [UIImage] = []
        var totalDuration: Double = 0

        for index in 0..<frameCount {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            frames.append(UIImage(cgImage: cgImage))
            totalDuration += frameDuration(at: index, source: source)
        }

        if frames.count == 1 {
            return frames.first
        }
        return UIImage.animatedImage(with: frames, duration: max(totalDuration, 0.4))
    }

    private static func frameDuration(at index: Int, source: CGImageSource) -> Double {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
              let gifProps = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any] else {
            return 0.1
        }
        let unclamped = gifProps[kCGImagePropertyGIFUnclampedDelayTime] as? Double
        let clamped = gifProps[kCGImagePropertyGIFDelayTime] as? Double
        let value = unclamped ?? clamped ?? 0.1
        return value < 0.02 ? 0.1 : value
    }
}
