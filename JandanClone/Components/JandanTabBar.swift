import SwiftUI

/// Adaptive 4-tab bottom bar matching Jandan's iPhone (vertical icon + label)
/// and iPad (horizontal icon beside label) layouts.
struct JandanTabBar: View {
    @Binding var selectedTab: MainTab
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(JandanTheme.hairline)
                .frame(height: 0.5)

            HStack(spacing: 0) {
                ForEach(MainTab.allCases) { tab in
                    let isActive = selectedTab == tab
                    Button {
                        selectedTab = tab
                    } label: {
                        tabLabel(for: tab, isActive: isActive)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, horizontalSizeClass == .regular ? 12 : 7)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(JandanTheme.barBackground.ignoresSafeArea(edges: .bottom))
        }
    }

    @ViewBuilder
    private func tabLabel(for tab: MainTab, isActive: Bool) -> some View {
        if horizontalSizeClass == .regular {
            // iPad layout: horizontal icon beside label
            HStack(spacing: 7) {
                tabIcon(for: tab, isActive: isActive)
                Text(tab.rawValue)
                    .font(.system(size: 13, weight: isActive ? .semibold : .regular))
                    .foregroundStyle(isActive ? JandanTheme.primaryText : JandanTheme.secondaryText)
            }
        } else {
            // iPhone layout: vertical icon above label
            VStack(spacing: 3) {
                tabIcon(for: tab, isActive: isActive)
                Text(tab.rawValue)
                    .font(.system(size: 10.5, weight: isActive ? .medium : .regular))
                    .foregroundStyle(isActive ? JandanTheme.primaryText : JandanTheme.secondaryText)
            }
        }
    }

    @ViewBuilder
    private func tabIcon(for tab: MainTab, isActive: Bool) -> some View {
        switch tab {
        case .boringPics:
            BoringPicsTabIcon(isActive: isActive)
        case .snap:
            Image(systemName: isActive ? "camera.fill" : "camera")
                .font(.system(size: 19, weight: isActive ? .semibold : .regular))
                .foregroundStyle(isActive ? JandanTheme.brandYellow : JandanTheme.inactiveTabIcon)
                .frame(width: 22, height: 22)
        case .channels:
            ChannelsTabIcon(isActive: isActive)
        case .profile:
            Image(systemName: isActive ? "person.fill" : "person")
                .font(.system(size: 19, weight: isActive ? .semibold : .regular))
                .foregroundStyle(isActive ? JandanTheme.brandYellow : JandanTheme.inactiveTabIcon)
                .frame(width: 22, height: 22)
        }
    }
}
