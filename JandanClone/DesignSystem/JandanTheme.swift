import SwiftUI
import UIKit

enum JandanTheme {
    // Brand Accent
    static let brandYellow = Color(hex: 0xF4C414)
    static let composeButtonYellow = Color(hex: 0xF7CB15)

    // Vote Colors
    static let ooRed = Color.dynamic(light: 0xE66A5A, dark: 0xC95D4E)
    static let xxGray = Color.dynamic(light: 0x666666, dark: 0x999999)

    // Surface Hierarchy
    static let barBackground = Color.dynamic(light: 0xFFFFFF, dark: 0x141414)
    static let canvasBackground = Color.dynamic(light: 0xF2F2F2, dark: 0x000000)
    static let cardBackground = Color.dynamic(light: 0xFFFFFF, dark: 0x1C1C1E)
    static let sheetBackground = Color.dynamic(light: 0xFAFAFA, dark: 0x1C1C1E)
    static let hairline = Color.dynamic(light: 0xEEEEEE, dark: 0x2C2C2E)
    static let dashedBorder = Color.dynamic(light: 0xDCDCDC, dark: 0x3A3A3C)

    // Text Hierarchy
    static let primaryText = Color.dynamic(light: 0x1A1A1A, dark: 0xE5E5E5)
    static let articleTitleText = Color.dynamic(light: 0x222222, dark: 0xE8E8EA)
    static let secondaryText = Color.dynamic(light: 0x888888, dark: 0x777777)
    static let placeholderText = Color.dynamic(light: 0xBDBDBD, dark: 0x5E5E62)
    static let inactiveTabIcon = Color.dynamic(light: 0x7A7A7A, dark: 0x8E8E93)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }

    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(
            UIColor { traits in
                let hex = traits.userInterfaceStyle == .dark ? dark : light
                return UIColor(
                    red: CGFloat((hex >> 16) & 0xFF) / 255.0,
                    green: CGFloat((hex >> 8) & 0xFF) / 255.0,
                    blue: CGFloat(hex & 0xFF) / 255.0,
                    alpha: 1.0
                )
            }
        )
    }
}

// MARK: - Authentic Custom Tab & Card Icons

/// Custom 4-tile grid icon matching Jandan's 频道 tab (3 squares + 1 tilted top-right diamond).
struct ChannelsTabIcon: View {
    let isActive: Bool

    var body: some View {
        let strokeColor = isActive ? JandanTheme.brandYellow : JandanTheme.inactiveTabIcon
        ZStack {
            // Top-left square
            RoundedRectangle(cornerRadius: 1.8)
                .stroke(strokeColor, lineWidth: 1.7)
                .background(
                    RoundedRectangle(cornerRadius: 1.8)
                        .fill(isActive ? JandanTheme.brandYellow.opacity(0.22) : .clear)
                )
                .frame(width: 8, height: 8)
                .offset(x: -5.5, y: -5.5)

            // Bottom-left square
            RoundedRectangle(cornerRadius: 1.8)
                .stroke(strokeColor, lineWidth: 1.7)
                .background(
                    RoundedRectangle(cornerRadius: 1.8)
                        .fill(isActive ? JandanTheme.brandYellow.opacity(0.22) : .clear)
                )
                .frame(width: 8, height: 8)
                .offset(x: -5.5, y: 5.5)

            // Bottom-right square
            RoundedRectangle(cornerRadius: 1.8)
                .stroke(strokeColor, lineWidth: 1.7)
                .background(
                    RoundedRectangle(cornerRadius: 1.8)
                        .fill(isActive ? JandanTheme.brandYellow.opacity(0.22) : .clear)
                )
                .frame(width: 8, height: 8)
                .offset(x: 5.5, y: 5.5)

            // Top-right tilted diamond
            RoundedRectangle(cornerRadius: 1.6)
                .stroke(strokeColor, lineWidth: 1.7)
                .background(
                    RoundedRectangle(cornerRadius: 1.6)
                        .fill(isActive ? JandanTheme.brandYellow : .clear)
                )
                .frame(width: 7.4, height: 7.4)
                .rotationEffect(.degrees(45))
                .offset(x: 5.5, y: -5.5)
        }
        .frame(width: 22, height: 22)
    }
}

/// Custom landscape photo icon matching Jandan's active yellow 无聊图 tab icon.
struct BoringPicsTabIcon: View {
    let isActive: Bool

    var body: some View {
        Image(systemName: isActive ? "photo.fill" : "photo")
            .font(.system(size: 19, weight: isActive ? .semibold : .regular))
            .foregroundStyle(isActive ? JandanTheme.brandYellow : JandanTheme.inactiveTabIcon)
            .frame(width: 22, height: 22)
    }
}

/// Compact speech bubble with 3 dots matching Jandan's card comment count icon.
struct CommentBubbleIcon: View {
    var body: some View {
        Image(systemName: "ellipsis.bubble")
            .font(.system(size: 11.5, weight: .regular))
            .foregroundStyle(JandanTheme.secondaryText)
    }
}

/// Iconic Jandan yellow chick badge used in Profile & Easter egg.
struct JandanChickBadge: View {
    var size: CGFloat = 52

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.08), radius: 4, y: 2)

            Canvas { context, canvasSize in
                let w = canvasSize.width
                let h = canvasSize.height
                let outline = Color(hex: 0x1A1A1A)
                let combColor = Color(hex: 0xEE5C2A)
                let chickYellow = Color(hex: 0xFAD022)
                let strokeWidth = max(1.8, w * 0.042)

                // Comb
                let combLeft = Path(ellipseIn: CGRect(x: w * 0.38, y: h * 0.16, width: w * 0.16, height: h * 0.20))
                let combRight = Path(ellipseIn: CGRect(x: w * 0.47, y: h * 0.12, width: w * 0.18, height: h * 0.22))
                context.fill(combLeft, with: .color(combColor))
                context.stroke(combLeft, with: .color(outline), lineWidth: strokeWidth)
                context.fill(combRight, with: .color(combColor))
                context.stroke(combRight, with: .color(outline), lineWidth: strokeWidth)

                // Peeking yellow head dome
                let head = Path(ellipseIn: CGRect(x: w * 0.12, y: h * 0.29, width: w * 0.76, height: h * 0.88))
                context.fill(head, with: .color(chickYellow))
                context.stroke(head, with: .color(outline), lineWidth: strokeWidth)

                // Eyes
                let leftEye = Path(ellipseIn: CGRect(x: w * 0.32, y: h * 0.51, width: w * 0.075, height: h * 0.105))
                let rightEye = Path(ellipseIn: CGRect(x: w * 0.605, y: h * 0.51, width: w * 0.075, height: h * 0.105))
                context.fill(leftEye, with: .color(outline))
                context.fill(rightEye, with: .color(outline))

                // Beak
                var beak = Path()
                beak.move(to: CGPoint(x: w * 0.42, y: h * 0.64))
                beak.addLine(to: CGPoint(x: w * 0.58, y: h * 0.64))
                beak.addLine(to: CGPoint(x: w * 0.50, y: h * 0.77))
                beak.closeSubpath()
                context.fill(beak, with: .color(combColor))
                context.stroke(beak, with: .color(outline), style: StrokeStyle(lineWidth: strokeWidth * 0.85, lineJoin: .round))
            }
            .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
        }
        .frame(width: size, height: size)
    }
}
