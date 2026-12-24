import BoxingTimerCore
import SwiftUI

/// Preset and custom modes, persisted on every change.
@Observable
final class ModesModel {
  private(set) var state: ModesState
  private let store = ModesStore()

  init() {
    state = store.load()
  }

  var allModes: [TimerMode] { state.allModes }
  var selectedMode: TimerMode { state.selectedMode }

  func select(_ id: String) { update { $0.select(id) } }
  func upsert(_ mode: TimerMode) { update { $0.upsert(mode) } }
  func delete(_ id: String) { update { $0.delete(id) } }
  func mode(id: String) -> TimerMode? { state.allModes.first { $0.id == id } }

  private func update(_ change: (inout ModesState) -> Void) {
    change(&state)
    store.save(state)
  }
}

/// Runs a ``TimerEngine`` once per second and plays its cues.
@Observable
final class TimerModel {
  private(set) var state = TimerState()
  private var engine = TimerEngine()
  private var ticker: Task<Void, Never>?
  @ObservationIgnored private let sounds = SoundPlayer()

  func start(mode: TimerMode) {
    guard state.phase == .idle else { return }
    engine.start(mode: mode)
    publish()
    runTicker()
  }

  func togglePause() {
    engine.togglePause()
    publish()
  }

  func stop() {
    ticker?.cancel()
    engine.stop()
    publish()
  }

  private func publish() {
    state = engine.state
    // A timer on a bench or a wall must not dim mid-round.
    UIApplication.shared.isIdleTimerDisabled = state.isActive
  }

  private func runTicker() {
    ticker?.cancel()
    ticker = Task { [weak self] in
      let clock = ContinuousClock()
      var deadline = clock.now + .seconds(1)
      while !Task.isCancelled {
        try? await clock.sleep(until: deadline)
        guard !Task.isCancelled, let self else { return }
        deadline += .seconds(1)
        for cue in engine.tick() { sounds.play(cue) }
        publish()
        if !state.isActive { return }
      }
    }
  }
}
