import Testing

@testable import BoxingTimerCore

private func run(_ engine: inout TimerEngine, seconds: Int) -> [TimerCue] {
  (0..<seconds).flatMap { _ in engine.tick() }
}

@Suite struct TimerEngineTests {
  let mode = TimerMode(id: "t", name: "T", totalRounds: 2, roundSeconds: 30, restSeconds: 5)

  @Test func startsInWarmup() {
    var engine = TimerEngine(mode: mode)
    #expect(engine.state.phase == .idle)
    engine.start(mode: mode)
    #expect(engine.state.phase == .warmup)
    #expect(engine.state.secondsRemaining == warmupSeconds)
    #expect(engine.state.currentRound == 0)
  }

  @Test func warmupRingsBellAndStartsRoundOne() {
    var engine = TimerEngine(mode: mode)
    engine.start(mode: mode)
    #expect(run(&engine, seconds: warmupSeconds - 1).isEmpty)
    #expect(engine.tick() == [.roundBell])
    #expect(engine.state.phase == .round)
    #expect(engine.state.currentRound == 1)
    #expect(engine.state.secondsRemaining == 30)
  }

  @Test func fullFightRunsRoundsAndRestsThenFinishes() {
    var engine = TimerEngine(mode: mode)
    engine.start(mode: mode)
    _ = run(&engine, seconds: warmupSeconds)
    _ = run(&engine, seconds: 30)
    #expect(engine.state.phase == .rest)
    #expect(engine.state.currentRound == 1)
    #expect(engine.state.secondsRemaining == 5)
    _ = run(&engine, seconds: 5)
    #expect(engine.state.phase == .round)
    #expect(engine.state.currentRound == 2)
    let cues = run(&engine, seconds: 30)
    #expect(engine.state.phase == .finished)
    #expect(cues.contains(.roundBell) == false)
    #expect(!engine.state.isActive)
  }

  @Test func warnsWhenTenSecondsAreLeftInARoundOnly() {
    var engine = TimerEngine(mode: mode)
    engine.start(mode: mode)
    let warmup = run(&engine, seconds: warmupSeconds)
    #expect(!warmup.contains(.tenSecondsWarning))
    let round = run(&engine, seconds: 20)
    #expect(round == [.tenSecondsWarning])
    #expect(engine.state.secondsRemaining == clashWarningSeconds)
  }

  @Test func pauseFreezesTheClock() {
    var engine = TimerEngine(mode: mode)
    engine.start(mode: mode)
    _ = engine.tick()
    engine.togglePause()
    let frozen = engine.state.secondsRemaining
    _ = run(&engine, seconds: 5)
    #expect(engine.state.secondsRemaining == frozen)
    engine.togglePause()
    _ = engine.tick()
    #expect(engine.state.secondsRemaining == frozen - 1)
  }

  @Test func pauseIsIgnoredWhenIdle() {
    var engine = TimerEngine(mode: mode)
    engine.togglePause()
    #expect(!engine.state.isPaused)
  }

  @Test func stopResetsToIdle() {
    var engine = TimerEngine(mode: mode)
    engine.start(mode: mode)
    _ = run(&engine, seconds: 3)
    engine.stop()
    #expect(engine.state == TimerState(totalRounds: 2))
  }

  @Test func startIsIgnoredWhileRunning() {
    var engine = TimerEngine(mode: mode)
    engine.start(mode: mode)
    _ = run(&engine, seconds: 3)
    engine.start(mode: .boxing)
    #expect(engine.state.totalRounds == 2)
    #expect(engine.state.secondsRemaining == warmupSeconds - 3)
  }

  @Test func finishedCanStartAgain() {
    var engine = TimerEngine(mode: mode)
    engine.start(mode: mode)
    _ = run(&engine, seconds: warmupSeconds + 30 + 5 + 30)
    #expect(engine.state.phase == .finished)
    engine.stop()
    engine.start(mode: mode)
    #expect(engine.state.phase == .warmup)
  }

  @Test func zeroRestStillAdvancesAfterOneTick() {
    let noRest = TimerMode(id: "n", name: "N", totalRounds: 2, roundSeconds: 12, restSeconds: 0)
    var engine = TimerEngine(mode: noRest)
    engine.start(mode: noRest)
    _ = run(&engine, seconds: warmupSeconds + 12)
    #expect(engine.state.phase == .rest)
    #expect(engine.state.secondsRemaining == 0)
    #expect(engine.tick() == [.roundBell])
    #expect(engine.state.phase == .round)
    #expect(engine.state.currentRound == 2)
  }

  @Test func progressIsFractionLeft() {
    #expect(TimerState().progress == 0)
    #expect(TimerState(secondsRemaining: 45, totalSecondsForPhase: 180).progress == 0.25)
  }
}
