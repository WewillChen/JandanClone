import SwiftUI

/// Shortest-column balanced waterfall/masonry container used by 无聊图, 随手拍, and 2-column 树洞/问答.
struct MasonryGridView<Item: Identifiable, Content: View>: View {
    let items: [Item]
    let columns: Int
    let spacing: CGFloat
    let weight: (Item) -> CGFloat
    @ViewBuilder let content: (Item) -> Content

    init(
        items: [Item],
        columns: Int = 2,
        spacing: CGFloat = 7,
        weight: @escaping (Item) -> CGFloat,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.columns = max(1, columns)
        self.spacing = spacing
        self.weight = weight
        self.content = content
    }

    private var distributedColumns: [[Item]] {
        var buckets = Array(repeating: [Item](), count: columns)
        var heights = Array(repeating: CGFloat(0), count: columns)

        for item in items {
            let shortestIndex = heights.enumerated().min(by: { $0.element < $1.element })?.offset ?? 0
            buckets[shortestIndex].append(item)
            heights[shortestIndex] += weight(item)
        }
        return buckets
    }

    var body: some View {
        let buckets = distributedColumns
        HStack(alignment: .top, spacing: spacing) {
            ForEach(0..<buckets.count, id: \.self) { columnIndex in
                LazyVStack(spacing: spacing) {
                    ForEach(buckets[columnIndex]) { item in
                        content(item)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, spacing)
        .padding(.vertical, spacing)
    }
}
