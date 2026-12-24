import AVFoundation
import BoxingTimerCore

/// Plays the round bell and the ten-seconds-left warning on separate players
/// so one never cuts the other off.
final class SoundPlayer {
  private let bell = SoundPlayer.makePlayer("bell")
  private let warning = SoundPlayer.makePlayer("clash")

  init() {
    // Timer cues must be audible with the silent switch on, without stopping the user's music.
    try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
    try? AVAudioSession.sharedInstance().setActive(true)
  }

  private static func makePlayer(_ name: String) -> AVAudioPlayer? {
    guard let url = Bundle.main.url(forResource: name, withExtension: "mp3") else { return nil }
    let player = try? AVAudioPlayer(contentsOf: url)
    player?.prepareToPlay()
    return player
  }

  func play(_ cue: TimerCue) {
    let player = cue == .roundBell ? bell : warning
    player?.currentTime = 0
    player?.play()
  }
}
