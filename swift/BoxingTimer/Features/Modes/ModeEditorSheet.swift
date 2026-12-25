import BoxingTimerCore
import SwiftUI

struct ModeEditorSheet: View {
  /// Existing custom mode being edited; nil when creating.
  let mode: TimerMode?
  /// Prefilled values when duplicating another mode.
  let template: TimerMode?

  @Environment(ModesModel.self) private var modes
  @Environment(\.dismiss) private var dismiss
  @State private var draft = ModeDraft()
  @State private var error: ModeDraftError?
  @State private var loaded = false
  @FocusState private var nameFocused: Bool

  var body: some View {
    NavigationStack {
      Form {
        Section {
          TextField(L("nameFieldLabel"), text: $draft.name)
            .textInputAutocapitalization(.words)
            .submitLabel(.done)
            .focused($nameFocused)
        }
        Section(L("roundsSectionTitle").sentenceCased) {
          Stepper(value: $draft.rounds, in: ModeDraft.roundsRange) {
            LabeledContent(L("roundsLabel"), value: "\(draft.rounds)")
          }
        }
        Section(L("roundDurationSectionTitle").sentenceCased) {
          minutes($draft.roundMinutes)
          seconds($draft.roundSeconds)
        }
        Section(L("restDurationSectionTitle").sentenceCased) {
          minutes($draft.restMinutes)
          seconds($draft.restSeconds)
        }
      }
      .navigationTitle(mode == nil ? L("newModeTitle") : L("editModeTitle"))
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button(L("cancelButton")) { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button(L("saveModeButton"), action: save)
        }
      }
      .alert(
        message(for: error), isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })
      ) {
        Button(L("okButton"), role: .cancel) {}
      }
      .onAppear(perform: load)
    }
  }

  private func minutes(_ value: Binding<Int>) -> some View {
    Stepper(value: value, in: ModeDraft.minutesRange) {
      LabeledContent(L("minutesLabel"), value: "\(value.wrappedValue)")
    }
  }

  private func seconds(_ value: Binding<Int>) -> some View {
    Stepper(value: value, in: ModeDraft.secondsRange, step: ModeDraft.secondsStep) {
      LabeledContent(L("secondsLabel"), value: "\(value.wrappedValue)")
    }
  }

  private func load() {
    guard !loaded else { return }
    loaded = true
    if let mode {
      draft = ModeDraft(name: mode.name, from: mode)
    } else if let template {
      draft = ModeDraft(name: L("copyOfMode", template.name), from: template)
    } else {
      nameFocused = true
    }
  }

  private func save() {
    let id = mode?.id ?? String(Int(Date.now.timeIntervalSince1970 * 1_000_000))
    switch draft.build(id: id) {
    case .success(let built):
      modes.upsert(built)
      dismiss()
    case .failure(let failure):
      error = failure
    }
  }

  private func message(for error: ModeDraftError?) -> String {
    switch error {
    case .nameRequired: L("nameRequiredError")
    case .roundDurationRequired: L("roundDurationRequiredError")
    case nil: ""
    }
  }
}
