import BoxingTimerCore
import SwiftUI

struct TimerScreen: View {
  @Environment(TimerModel.self) private var timer
  @Environment(ModesModel.self) private var modes
  @State private var confirmStop = false

  var body: some View {
    let state = timer.state
    let idle = state.phase == .idle
    let totalRounds = idle ? modes.selectedMode.totalRounds : state.totalRounds

    NavigationStack {
      VStack(spacing: 0) {
        Text(modes.selectedMode.name)
          .font(.subheadline)
          .foregroundStyle(.secondary)
          .opacity(idle ? 1 : 0)
          .accessibilityHidden(!idle)
          .padding(.top, 8)

        Spacer(minLength: 16)
        CountdownRing(state: state)
          .padding(.horizontal, 24)
        Spacer(minLength: 16)

        RoundDots(phase: state.phase, currentRound: state.currentRound, totalRounds: totalRounds)
        Text(roundLabel(state, totalRounds: totalRounds))
          .font(.headline)
          .foregroundStyle(.secondary)
          .padding(.top, 12)
          .contentTransition(.numericText())
          .animation(.smooth, value: state.currentRound)

        ControlButtons(
          state: state,
          onStart: { timer.start(mode: modes.selectedMode) },
          onTogglePause: { timer.togglePause() },
          onStop: { confirmStop = true }
        )
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .padding(.bottom, 16)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background { PhaseBackground(color: state.phase.color, active: state.phase != .idle) }
      .navigationTitle(L("appTitle"))
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          NavigationLink {
            SettingsScreen()
          } label: {
            Label(L("settings"), systemImage: "gearshape")
          }
        }
      }
      .confirmationDialog(L("stopDialogTitle"), isPresented: $confirmStop, titleVisibility: .visible) {
        Button(L("stopButton"), role: .destructive) { timer.stop() }
        Button(L("cancelButton"), role: .cancel) {}
      } message: {
        Text(L("stopDialogBody"))
      }
      .sensoryFeedback(.impact(weight: .heavy), trigger: state.phase)
    }
  }

  private func roundLabel(_ state: TimerState, totalRounds: Int) -> String {
    switch state.phase {
    case .idle: Lp("roundsAhead", totalRounds)
    case .warmup: L("getReady")
    case .finished: Lp("completedRounds", totalRounds)
    case .round, .rest: L("roundProgress", state.currentRound, totalRounds)
    }
  }
}

/// A soft wash of the phase color behind the content (never glass).
private struct PhaseBackground: View {
  let color: Color
  let active: Bool

  var body: some View {
    ZStack {
      Rectangle().fill(.background)
      RadialGradient(colors: [color.opacity(active ? 0.28 : 0), .clear], center: .center, startRadius: 0, endRadius: 420)
    }
    .ignoresSafeArea()
    .animation(.smooth(duration: 0.6), value: color)
    .animation(.smooth(duration: 0.6), value: active)
  }
}
