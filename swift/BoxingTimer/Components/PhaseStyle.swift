import BoxingTimerCore
import SwiftUI

extension TimerPhase {
  var color: Color {
    switch self {
    case .warmup: .orange
    case .round: .red
    case .rest: .cyan
    case .finished: Color(red: 1, green: 0.7, blue: 0)
    case .idle: .secondary
    }
  }

  var title: String {
    switch self {
    case .warmup: L("phaseWarmup")
    case .round: L("phaseRound")
    case .rest: L("phaseRest")
    case .finished: L("phaseFinished")
    case .idle: L("phaseReady")
    }
  }
}
