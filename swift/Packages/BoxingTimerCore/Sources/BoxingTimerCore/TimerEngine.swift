import Foundation

public struct TimerState: Equatable, Sendable {
  public var phase: TimerPhase = .idle
  public var currentRound = 0
  public var totalRounds = 12
  public var secondsRemaining = 0
  public var totalSecondsForPhase = 0
  public var isPaused = false

  public init(
    phase: TimerPhase = .idle, currentRound: Int = 0, totalRounds: Int = 12, secondsRemaining: Int = 0,
    totalSecondsForPhase: Int = 0, isPaused: Bool = false
  ) {
    self.phase = phase
    self.currentRound = currentRound
    self.totalRounds = totalRounds
    self.secondsRemaining = secondsRemaining
    self.totalSecondsForPhase = totalSecondsForPhase
    self.isPaused = isPaused
  }

  public var isActive: Bool { phase != .idle && phase != .finished }

  /// Fraction of the current phase still left, 0...1.
  public var progress: Double {
    totalSecondsForPhase == 0 ? 0 : min(1, max(0, Double(secondsRemaining) / Double(totalSecondsForPhase)))
  }
}

/// Sounds the UI should play after a transition.
public enum TimerCue: Equatable, Sendable {
  case roundBell
  case tenSecondsWarning
}

/// The warm-up, round and rest state machine. Drive it by calling ``tick()``
/// once per second; it never touches the clock, so it is fully testable.
public struct TimerEngine: Sendable {
  public private(set) var state: TimerState
  private var mode: TimerMode

  public init(mode: TimerMode = .boxing) {
    self.mode = mode
    state = TimerState(totalRounds: mode.totalRounds)
  }

  public mutating func start(mode: TimerMode) {
    guard state.phase == .idle else { return }
    self.mode = mode
    state = TimerState(
      phase: .warmup, currentRound: 0, totalRounds: mode.totalRounds,
      secondsRemaining: warmupSeconds, totalSecondsForPhase: warmupSeconds)
  }

  public mutating func togglePause() {
    guard state.isActive else { return }
    state.isPaused.toggle()
  }

  public mutating func stop() {
    state = TimerState(totalRounds: mode.totalRounds)
  }

  public mutating func tick() -> [TimerCue] {
    guard state.isActive, !state.isPaused else { return [] }

    let next = state.secondsRemaining - 1
    if next > 0 {
      state.secondsRemaining = next
      return state.phase == .round && next == clashWarningSeconds ? [.tenSecondsWarning] : []
    }
    return advance()
  }

  private mutating func advance() -> [TimerCue] {
    switch state.phase {
    case .warmup:
      return begin(.round, round: 1, seconds: mode.roundSeconds)
    case .round:
      if state.currentRound >= mode.totalRounds {
        state = TimerState(
          phase: .finished, currentRound: state.currentRound, totalRounds: mode.totalRounds)
        return []
      }
      return begin(.rest, round: state.currentRound, seconds: mode.restSeconds)
    case .rest:
      return begin(.round, round: state.currentRound + 1, seconds: mode.roundSeconds)
    case .idle, .finished:
      return []
    }
  }

  private mutating func begin(_ phase: TimerPhase, round: Int, seconds: Int) -> [TimerCue] {
    state = TimerState(
      phase: phase, currentRound: round, totalRounds: mode.totalRounds, secondsRemaining: seconds,
      totalSecondsForPhase: seconds)
    return [.roundBell]
  }
}
