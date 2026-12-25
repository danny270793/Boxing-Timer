import BoxingTimerCore
import SwiftUI

private enum ModeEditorTarget: Identifiable {
  case new
  case duplicate(TimerMode)
  case edit(TimerMode)

  var id: String {
    switch self {
    case .new: "new"
    case .duplicate(let mode): "duplicate-\(mode.id)"
    case .edit(let mode): "edit-\(mode.id)"
    }
  }
}

struct ModesScreen: View {
  @Environment(ModesModel.self) private var modes
  @Environment(TimerModel.self) private var timer
  @State private var editor: ModeEditorTarget?
  @State private var pendingDelete: TimerMode?
  @State private var showBlocked = false

  var body: some View {
    List {
      ForEach(modes.allModes) { mode in
        row(mode)
      }
    }
    .navigationTitle(L("modesTitle"))
    .navigationBarTitleDisplayMode(.large)
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        Button { editor = .new } label: { Label(L("newModeButton"), systemImage: "plus") }
      }
    }
    .sheet(item: $editor) { target in
      ModeEditorSheet(
        mode: { if case .edit(let m) = target { m } else { nil } }(),
        template: {
          switch target {
          case .duplicate(let m): m
          default: nil
          }
        }())
    }
    .alert(L("switchModeBlockedSnackbar"), isPresented: $showBlocked) {
      Button(L("okButton"), role: .cancel) {}
    }
    .confirmationDialog(
      L("deleteModeDialogTitle"), isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
      titleVisibility: .visible, presenting: pendingDelete
    ) { mode in
      Button(L("deleteButton"), role: .destructive) { modes.delete(mode.id) }
      Button(L("cancelButton"), role: .cancel) {}
    } message: { mode in
      Text(L("deleteModeDialogBody", mode.name))
    }
  }

  private func row(_ mode: TimerMode) -> some View {
    let selected = mode.id == modes.state.selectedModeID
    return HStack(spacing: 12) {
      Button {
        if timer.state.isActive { showBlocked = true } else { modes.select(mode.id) }
      } label: {
        HStack(spacing: 12) {
          Image(systemName: selected ? "checkmark.circle.fill" : "circle")
            .font(.title3)
            .foregroundStyle(selected ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
          VStack(alignment: .leading, spacing: 2) {
            Text(mode.name).font(.headline)
            Text(subtitle(mode)).font(.subheadline).foregroundStyle(.secondary)
          }
          Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)

      Menu {
        actions(mode)
      } label: {
        Image(systemName: "ellipsis.circle").font(.title3).frame(minWidth: 44, minHeight: 44)
      }
      .accessibilityLabel(mode.name)
    }
    .accessibilityElement(children: .contain)
    .accessibilityAddTraits(selected ? .isSelected : [])
    .swipeActions(edge: .trailing) {
      if !mode.isPreset {
        Button(role: .destructive) { pendingDelete = mode } label: {
          Label(L("deleteTooltip"), systemImage: "trash")
        }
        Button { editor = .edit(mode) } label: { Label(L("editTooltip"), systemImage: "pencil") }
          .tint(.orange)
      }
      Button { editor = .duplicate(mode) } label: { Label(L("duplicateTooltip"), systemImage: "plus.square.on.square") }
        .tint(.indigo)
    }
    .contextMenu { actions(mode) }
  }

  @ViewBuilder private func actions(_ mode: TimerMode) -> some View {
    Button { editor = .duplicate(mode) } label: { Label(L("duplicateTooltip"), systemImage: "plus.square.on.square") }
    if !mode.isPreset {
      Button { editor = .edit(mode) } label: { Label(L("editTooltip"), systemImage: "pencil") }
      Button(role: .destructive) { pendingDelete = mode } label: { Label(L("deleteTooltip"), systemImage: "trash") }
    }
  }

  private func subtitle(_ mode: TimerMode) -> String {
    var parts = [Lp("modeRoundsCount", mode.totalRounds), L("workDuration", formatSeconds(mode.roundSeconds))]
    if mode.restSeconds > 0 { parts.append(L("restDuration", formatSeconds(mode.restSeconds))) }
    return parts.joined(separator: " • ")
  }
}
