import BoxingTimerCore
import SwiftUI

/// Progress ring with the phase name and the time left. Content, so it stays
/// flat: Liquid Glass is reserved for the controls floating above it.
struct CountdownRing: View {
  let state: TimerState
  @ScaledMetric(relativeTo: .largeTitle) private var timeSize = 64
  @ScaledMetric(relativeTo: .title3) private var lineWidth = 12

  var body: some View {
    let color = state.phase.color
    ZStack {
      Circle().stroke(.primary.opacity(0.1), lineWidth: lineWidth)
      Circle()
        .trim(from: 0, to: state.progress)
        .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        .rotationEffect(.degrees(-90))
        .animation(.linear(duration: 1), value: state.progress)
      VStack(spacing: 8) {
        Text(state.phase.title)
          .font(.title3.weight(.bold))
          .tracking(4)
          .foregroundStyle(color)
          .lineLimit(1)
          .minimumScaleFactor(0.6)
        Text(formatSeconds(state.secondsRemaining))
          .font(.system(size: timeSize, weight: .black, design: .rounded))
          .monospacedDigit()
          .contentTransition(.numericText(countsDown: true))
          .animation(.smooth, value: state.secondsRemaining)
          .lineLimit(1)
          .minimumScaleFactor(0.4)
      }
      .padding(lineWidth * 2)
    }
    .padding(lineWidth / 2)
    .aspectRatio(1, contentMode: .fit)
    .frame(maxWidth: 340, maxHeight: 340)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(state.phase.title)
    .accessibilityValue(
      Duration.seconds(state.secondsRemaining).formatted(.units(allowed: [.minutes, .seconds], width: .wide))
    )
    .accessibilityAddTraits(.updatesFrequently)
  }
}
