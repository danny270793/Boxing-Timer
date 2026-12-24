import Foundation
import Testing

@testable import BoxingTimerCore

@Suite struct ModesTests {
  let custom = TimerMode(id: "c1", name: "Mine", totalRounds: 4, roundSeconds: 90, restSeconds: 30)

  @Test func presetsMatchTheFlutterApp() {
    #expect(TimerMode.presets.map(\.id) == ["preset_boxing", "preset_mma_normal", "preset_mma_championship"])
    #expect(TimerMode.boxing.totalRounds == 12)
    #expect(TimerMode.boxing.roundSeconds == 180)
    #expect(TimerMode.mmaChampionship.totalRounds == 5)
    #expect(TimerMode.mmaNormal.roundSeconds == 300)
  }

  @Test func upsertAddsReplacesAndSelects() {
    var state = ModesState()
    state.upsert(custom)
    #expect(state.selectedModeID == "c1")
    #expect(state.allModes.count == 4)
    var edited = custom
    edited.name = "Renamed"
    state.upsert(edited)
    #expect(state.customModes.count == 1)
    #expect(state.selectedMode.name == "Renamed")
  }

  @Test func deletingTheSelectedModeFallsBackToBoxing() {
    var state = ModesState(customModes: [custom], selectedModeID: "c1")
    state.delete("c1")
    #expect(state.customModes.isEmpty)
    #expect(state.selectedModeID == TimerMode.boxing.id)
  }

  @Test func deletingAnotherModeKeepsTheSelection() {
    var state = ModesState(customModes: [custom], selectedModeID: "preset_mma_normal")
    state.delete("c1")
    #expect(state.selectedModeID == "preset_mma_normal")
  }

  @Test func unknownSelectionFallsBackToBoxing() {
    #expect(ModesState(selectedModeID: "gone").selectedMode == .boxing)
  }

  @Test func storeRoundTripsAndUsesFlutterKeys() throws {
    let suite = "BoxingTimerCoreTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = ModesStore(defaults: defaults)
    #expect(store.load() == ModesState())
    store.save(ModesState(customModes: [custom], selectedModeID: "c1"))
    #expect(store.load() == ModesState(customModes: [custom], selectedModeID: "c1"))
    let raw = try #require(defaults.string(forKey: "custom_modes"))
    #expect(raw.contains("\"totalRounds\":4"))
    #expect(defaults.string(forKey: "selected_mode_id") == "c1")
  }

  @Test func storeReadsFlutterJSON() throws {
    let suite = "BoxingTimerCoreTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    defaults.set(
      #"[{"id":"x","name":"X","totalRounds":2,"roundSeconds":60,"restSeconds":10}]"#, forKey: "custom_modes")
    #expect(ModesStore(defaults: defaults).load().customModes.first?.name == "X")
  }

  @Test func formatsDurations() {
    #expect(formatSeconds(0) == "00:00")
    #expect(formatSeconds(65) == "01:05")
    #expect(formatSeconds(600) == "10:00")
    #expect(formatSeconds(-3) == "00:00")
  }

  @Test func draftValidates() {
    #expect(ModeDraft(name: "  ").build(id: "a") == .failure(.nameRequired))
    #expect(ModeDraft(name: "A", roundMinutes: 0, roundSeconds: 0).build(id: "a") == .failure(.roundDurationRequired))
    let built = ModeDraft(name: " A ", rounds: 5, roundMinutes: 2, roundSeconds: 30, restMinutes: 0, restSeconds: 45)
      .build(id: "a")
    #expect(built == .success(TimerMode(id: "a", name: "A", totalRounds: 5, roundSeconds: 150, restSeconds: 45)))
  }

  @Test func draftSplitsAModeIntoMinutesAndSeconds() {
    let draft = ModeDraft(name: "Copy", from: .boxing)
    #expect(draft.roundMinutes == 3 && draft.roundSeconds == 0)
    #expect(draft.restMinutes == 1 && draft.restSeconds == 0)
    #expect(draft.rounds == 12)
  }
}
