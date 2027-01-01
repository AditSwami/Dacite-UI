// The finish button attached above the grouped Goals section on Today.

import SwiftUI

struct GoalFinishTab: View {
    let title: String
    let position: Int
    let action: () -> Void

    /// R, the native inset-grouped card's corner radius as measured on screen. The tab's inset and corners come from it.
    private let cardRadius: CGFloat = 26
    private var tabRadius: CGFloat { cardRadius / 2 }
    /// How much farther in than the card the list puts a section header, and the gap it leaves under one.
    private let headerInset: CGFloat = 20
    private let headerGap: CGFloat = 10

    var body: some View {
        Button(action: action) {
            Text("Goal \(position) complete. Tap to finish")
                .font(.footnote.weight(.semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(Theme.textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 5)
                .frame(maxWidth: .infinity)
                .background {
                    UnevenRoundedRectangle(topLeadingRadius: tabRadius, topTrailingRadius: tabRadius, style: .continuous)
                        .fill(Theme.surface)
                        .padding(.bottom, -1)   // the card's corner is still curving here: overlap it, or a dark sliver shows
                }
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color(uiColor: .separator)).frame(height: 1)
                        .padding(.horizontal, tabRadius)   // stops where the top corners' curves do
                }
                .contentShape(.rect)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel("Goal \(position) complete: \(title). Tap to finish")
        .padding(.horizontal, cardRadius - headerInset)   // leaves the tab R in from the card's edges
        .padding(.bottom, -headerGap)
    }
}
