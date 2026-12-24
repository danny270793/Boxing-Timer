import BoxingTimerCore
import SwiftUI

struct RoundDots: View {
  let phase: TimerPhase
  let currentRound: Int
  let totalRounds: Int

  var body: some View {
    FlowLayout(spacing: 8) {
      ForEach(1...max(1, totalRounds), id: \.self) { round in
        dot(round)
      }
    }
    .padding(.horizontal)
    .animation(.smooth, value: currentRound)
    .accessibilityHidden(true)
  }

  private func dot(_ round: Int) -> some View {
    let finished = phase == .finished
    let done = finished || round < currentRound
    let current = !finished && round == currentRound && (phase == .round || phase == .rest)
    let color: Color = current ? phase.color : done ? .primary.opacity(0.55) : .primary.opacity(0.25)
    return Circle()
      .fill(done || current ? color : .clear)
      .overlay(Circle().strokeBorder(color, lineWidth: 1.5))
      .frame(width: current ? 12 : 9, height: current ? 12 : 9)
  }
}

/// Wraps children onto centered rows, like a line of text.
struct FlowLayout: Layout {
  var spacing: CGFloat = 8

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let rows = rows(in: proposal.width ?? .infinity, subviews: subviews)
    let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(0, rows.count - 1))
    return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0, height: height)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    var y = bounds.minY
    for row in rows(in: bounds.width, subviews: subviews) {
      var x = bounds.minX + (bounds.width - row.width) / 2
      for index in row.indices {
        let size = subviews[index].sizeThatFits(.unspecified)
        subviews[index].place(
          at: CGPoint(x: x, y: y + (row.height - size.height) / 2), proposal: ProposedViewSize(size))
        x += size.width + spacing
      }
      y += row.height + spacing
    }
  }

  private struct Row {
    var indices: [Int] = []
    var width: CGFloat = 0
    var height: CGFloat = 0
  }

  private func rows(in maxWidth: CGFloat, subviews: Subviews) -> [Row] {
    var rows = [Row()]
    for index in subviews.indices {
      let size = subviews[index].sizeThatFits(.unspecified)
      let extra = rows[rows.count - 1].indices.isEmpty ? 0 : spacing
      if rows[rows.count - 1].width + extra + size.width > maxWidth, !rows[rows.count - 1].indices.isEmpty {
        rows.append(Row())
      }
      let gap = rows[rows.count - 1].indices.isEmpty ? 0 : spacing
      rows[rows.count - 1].indices.append(index)
      rows[rows.count - 1].width += gap + size.width
      rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
    }
    return rows
  }
}
