import Foundation

public let warmupSeconds = 10
public let clashWarningSeconds = 10

public enum TimerPhase: String, Sendable, Hashable {
  case idle, warmup, round, rest, finished
}

/// A round setup. The JSON shape matches the Flutter app's `TimerMode`.
public struct TimerMode: Codable, Hashable, Identifiable, Sendable {
  public var id: String
  public var name: String
  public var totalRounds: Int
  public var roundSeconds: Int
  public var restSeconds: Int

  public init(id: String, name: String, totalRounds: Int, roundSeconds: Int, restSeconds: Int) {
    self.id = id
    self.name = name
    self.totalRounds = totalRounds
    self.roundSeconds = roundSeconds
    self.restSeconds = restSeconds
  }

  public func seconds(for phase: TimerPhase) -> Int {
    switch phase {
    case .warmup: warmupSeconds
    case .round: roundSeconds
    case .rest: restSeconds
    case .idle, .finished: 0
    }
  }

  public static let boxing = TimerMode(
    id: "preset_boxing", name: "Boxing", totalRounds: 12, roundSeconds: 180, restSeconds: 60)
  public static let mmaNormal = TimerMode(
    id: "preset_mma_normal", name: "MMA — Normal", totalRounds: 3, roundSeconds: 300, restSeconds: 60)
  public static let mmaChampionship = TimerMode(
    id: "preset_mma_championship", name: "MMA — Championship", totalRounds: 5, roundSeconds: 300,
    restSeconds: 60)

  public static let presets: [TimerMode] = [.boxing, .mmaNormal, .mmaChampionship]
  public static let presetIDs = Set(presets.map(\.id))

  public var isPreset: Bool { Self.presetIDs.contains(id) }
}
