import Foundation

/// `mm:ss`, clamped at zero.
public func formatSeconds(_ totalSeconds: Int) -> String {
  let seconds = max(0, totalSeconds)
  return String(format: "%02d:%02d", seconds / 60, seconds % 60)
}
