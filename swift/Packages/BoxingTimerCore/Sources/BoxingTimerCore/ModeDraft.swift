import Foundation

public enum ModeDraftError: Error, Equatable, Sendable {
  case nameRequired
  case roundDurationRequired
}

/// Editable values of the mode editor, with the same limits as the Flutter app.
public struct ModeDraft: Equatable, Sendable {
  public static let roundsRange = 1...50
  public static let minutesRange = 0...30
  public static let secondsRange = 0...55
  public static let secondsStep = 5

  public var name: String
  public var rounds: Int
  public var roundMinutes: Int
  public var roundSeconds: Int
  public var restMinutes: Int
  public var restSeconds: Int

  public init(
    name: String = "", rounds: Int = 3, roundMinutes: Int = 3, roundSeconds: Int = 0, restMinutes: Int = 1,
    restSeconds: Int = 0
  ) {
    self.name = name
    self.rounds = rounds
    self.roundMinutes = roundMinutes
    self.roundSeconds = roundSeconds
    self.restMinutes = restMinutes
    self.restSeconds = restSeconds
  }

  public init(name: String, from mode: TimerMode) {
    self.init(
      name: name, rounds: mode.totalRounds, roundMinutes: mode.roundSeconds / 60,
      roundSeconds: mode.roundSeconds % 60, restMinutes: mode.restSeconds / 60,
      restSeconds: mode.restSeconds % 60)
  }

  public func build(id: String) -> Result<TimerMode, ModeDraftError> {
    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return .failure(.nameRequired) }
    let round = roundMinutes * 60 + roundSeconds
    guard round > 0 else { return .failure(.roundDurationRequired) }
    return .success(
      TimerMode(
        id: id, name: trimmed, totalRounds: rounds, roundSeconds: round,
        restSeconds: restMinutes * 60 + restSeconds))
  }
}
