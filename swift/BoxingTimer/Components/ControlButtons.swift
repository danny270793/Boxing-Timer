import BoxingTimerCore
import SwiftUI

/// Start, or pause and stop. Built-in glass button styles keep the system's
/// interactive Liquid Glass behavior, and the container lets neighbors blend.
struct ControlButtons: View {
  let state: TimerState
  let onStart: () -> Void
  let onTogglePause: () -> Void
  let onStop: () -> Void

  var body: some View {
    GlassEffectContainer(spacing: 16) {
      if state.isActive {
        HStack(spacing: 16) {
          Button(action: onTogglePause) {
            Label(
              state.isPaused ? L("resumeButton") : L("pauseButton"),
              systemImage: state.isPaused ? "play.fill" : "pause.fill"
            )
            .frame(maxWidth: .infinity, minHeight: 36)
          }
          .buttonStyle(.glass)

          Button(role: .destructive, action: onStop) {
            Label(L("stopButton"), systemImage: "stop.fill")
              .frame(maxWidth: .infinity, minHeight: 36)
          }
          .buttonStyle(.glassProminent)
          .tint(.red)
        }
        .transition(.opacity.combined(with: .scale(0.9)))
      } else {
        Button(action: onStart) {
          Label(
            state.phase == .finished ? L("startNewFightButton") : L("startButton"),
            systemImage: "play.fill"
          )
          .frame(minWidth: 180, minHeight: 36)
        }
        .buttonStyle(.glassProminent)
        .tint(.green)
        .transition(.opacity.combined(with: .scale(0.9)))
      }
    }
    .font(.headline)
    .controlSize(.extraLarge)
    .buttonBorderShape(.capsule)
    .animation(.smooth, value: state.isActive)
    .animation(.smooth, value: state.isPaused)
  }
}
