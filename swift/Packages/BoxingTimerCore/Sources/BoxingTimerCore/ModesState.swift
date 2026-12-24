import Foundation

/// Preset and custom modes plus which one is selected.
public struct ModesState: Equatable, Sendable {
  public var customModes: [TimerMode]
  public var selectedModeID: String

  public init(customModes: [TimerMode] = [], selectedModeID: String = TimerMode.boxing.id) {
    self.customModes = customModes
    self.selectedModeID = selectedModeID
  }

  public var allModes: [TimerMode] { TimerMode.presets + customModes }

  public var selectedMode: TimerMode {
    allModes.first { $0.id == selectedModeID } ?? .boxing
  }

  public mutating func select(_ id: String) {
    selectedModeID = id
  }

  /// Adds or replaces a custom mode and selects it.
  public mutating func upsert(_ mode: TimerMode) {
    customModes = customModes.filter { $0.id != mode.id } + [mode]
    selectedModeID = mode.id
  }

  public mutating func delete(_ id: String) {
    customModes.removeAll { $0.id == id }
    if selectedModeID == id { selectedModeID = TimerMode.boxing.id }
  }
}
