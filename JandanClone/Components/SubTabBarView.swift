import SwiftUI

/// Top navigation bar featuring left-aligned sub-tabs with Jandan's yellow underline pill
/// and a right-aligned circular golden-yellow `+` submission button.
struct SubTabBarView<Tab: Identifiable & Hashable>: View {
    let tabs: [Tab]
    @Binding var selection: Tab
    let title: (Tab) -> String
    var showColumnToggle: Bool = false
    var isDoubleColumn: Bool = false
    var onToggleColumn: (() -> Void)?
    var onCompose: () -> Void

    @Namespace private var underlineNamespace

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 20) {
                        ForEach(tabs) { tab in
                            let isSelected = tab == selection
                            Button {
                                withAnimation(.snappy(duration: 0.22)) {
                                    selection = tab
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    Text(title(tab))
                                        .font(.system(size: isSelected ? 17 : 16, weight: isSelected ? .semibold : .regular))
                                        .foregroundStyle(isSelected ? JandanTheme.primaryText : JandanTheme.secondaryText)
                                        .lineLimit(1)
                                        .fixedSize()

                                    ZStack {
                                        Capsule()
                                            .fill(Color.clear)
                                            .frame(width: 24, height: 3)

                                        if isSelected {
                                            Capsule()
                                                .fill(JandanTheme.brandYellow)
                                                .frame(width: 24, height: 3)
                                                .matchedGeometryEffect(id: "subTabUnderline", in: underlineNamespace)
                                        }
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.leading, 16)
                    .padding(.trailing, 8)
                }

                HStack(spacing: 10) {
                    if showColumnToggle, let onToggleColumn {
                        Button {
                            withAnimation(.snappy(duration: 0.2)) {
                                onToggleColumn()
                            }
                        } label: {
                            Image(systemName: isDoubleColumn ? "rectangle.grid.1x2" : "square.grid.2x2")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(JandanTheme.secondaryText)
                                .frame(width: 28, height: 28)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isDoubleColumn ? "切换为单列排版" : "切换为双列排版")
                    }

                    Button(action: onCompose) {
                        ZStack {
                            Circle()
                                .fill(JandanTheme.brandYellow)
                                .frame(width: 28, height: 28)

                            Image(systemName: "plus")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("投稿")
                }
                .padding(.trailing, 14)
                .padding(.bottom, 6)
            }
            .padding(.top, 8)
            .padding(.bottom, 2)
            .background(JandanTheme.barBackground)

            Rectangle()
                .fill(JandanTheme.hairline)
                .frame(height: 0.5)
        }
    }
}
