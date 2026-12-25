import SwiftUI

/// Hairline-separated 50/50 split OO / XX vote bar matching Jandan's card footer.
struct VoteBarView: View {
    let ooCount: Int
    let xxCount: Int
    let userVote: VoteChoice?
    let onVoteOO: () -> Void
    let onVoteXX: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(JandanTheme.hairline)
                .frame(height: 0.5)

            HStack(spacing: 0) {
                Button(action: onVoteOO) {
                    HStack(spacing: 4) {
                        Text("OO")
                            .font(.system(size: 13.5, weight: .bold))
                        Text("\(ooCount)")
                            .font(.system(size: 13.5, weight: userVote == .oo ? .semibold : .medium))
                            .contentTransition(.numericText())
                    }
                    .foregroundStyle(JandanTheme.ooRed)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(userVote == .oo ? JandanTheme.ooRed.opacity(0.08) : Color.clear)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .sensoryFeedback(.impact(weight: .light), trigger: ooCount)

                Rectangle()
                    .fill(JandanTheme.hairline)
                    .frame(width: 0.5, height: 36)

                Button(action: onVoteXX) {
                    HStack(spacing: 4) {
                        Text("XX")
                            .font(.system(size: 13.5, weight: .bold))
                        Text("\(xxCount)")
                            .font(.system(size: 13.5, weight: userVote == .xx ? .semibold : .medium))
                            .contentTransition(.numericText())
                    }
                    .foregroundStyle(JandanTheme.xxGray)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(userVote == .xx ? JandanTheme.xxGray.opacity(0.08) : Color.clear)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .sensoryFeedback(.impact(weight: .light), trigger: xxCount)
            }
        }
    }
}
