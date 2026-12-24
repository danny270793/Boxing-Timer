import Foundation

/// Keeps custom modes and the selected mode id on this device.
public struct ModesStore: @unchecked Sendable {
  static let customModesKey = "custom_modes"
  static let selectedModeIDKey = "selected_mode_id"

  private let defaults: UserDefaults

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  public func load() -> ModesState {
    var custom: [TimerMode] = []
    if let raw = defaults.string(forKey: Self.customModesKey),
      let decoded = try? JSONDecoder().decode([TimerMode].self, from: Data(raw.utf8))
    {
      custom = decoded
    }
    let selected = defaults.string(forKey: Self.selectedModeIDKey) ?? TimerMode.boxing.id
    return ModesState(customModes: custom, selectedModeID: selected)
  }

  public func save(_ state: ModesState) {
    if let data = try? JSONEncoder().encode(state.customModes), let raw = String(data: data, encoding: .utf8) {
      defaults.set(raw, forKey: Self.customModesKey)
    }
    defaults.set(state.selectedModeID, forKey: Self.selectedModeIDKey)
  }
}
