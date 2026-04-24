import XCTest
@testable import MiniStickTimer

final class TimerViewModelTests: XCTestCase {

    func testInitialState() {
        let vm = TimerViewModel()
        XCTAssertEqual(vm.remainingSeconds, 600)
        XCTAssertEqual(vm.timerState, .idle)
        XCTAssertEqual(vm.displayTime, "10:00")
    }

    func testCustomDuration() {
        let vm = TimerViewModel(totalSeconds: 120)
        XCTAssertEqual(vm.remainingSeconds, 120)
        XCTAssertEqual(vm.displayTime, "02:00")
    }

    func testStartChangesState() {
        let vm = TimerViewModel()
        vm.start()
        XCTAssertEqual(vm.timerState, .running)
        vm.pause() // cleanup
    }

    func testPauseChangesState() {
        let vm = TimerViewModel()
        vm.start()
        vm.pause()
        XCTAssertEqual(vm.timerState, .paused)
    }

    func testResetRestoresDefaults() {
        let vm = TimerViewModel()
        vm.start()
        vm.reset()
        XCTAssertEqual(vm.timerState, .idle)
        XCTAssertEqual(vm.remainingSeconds, 600)
    }

    func testToggleStartPauseFromIdle() {
        let vm = TimerViewModel()
        vm.toggleStartPause()
        XCTAssertEqual(vm.timerState, .running)
        vm.pause() // cleanup
    }

    func testToggleStartPauseFromRunning() {
        let vm = TimerViewModel()
        vm.start()
        vm.toggleStartPause()
        XCTAssertEqual(vm.timerState, .paused)
    }

    func testToggleStartPauseFromPaused() {
        let vm = TimerViewModel()
        vm.start()
        vm.pause()
        vm.toggleStartPause()
        XCTAssertEqual(vm.timerState, .running)
        vm.pause() // cleanup
    }

    func testDisplayTimeFormats() {
        let vm = TimerViewModel(totalSeconds: 605)
        XCTAssertEqual(vm.displayTime, "10:05")

        let vm2 = TimerViewModel(totalSeconds: 0)
        XCTAssertEqual(vm2.displayTime, "00:00")

        let vm3 = TimerViewModel(totalSeconds: 59)
        XCTAssertEqual(vm3.displayTime, "00:59")
    }

    func testProgress() {
        let vm = TimerViewModel(totalSeconds: 100)
        XCTAssertEqual(vm.progress, 0.0, accuracy: 0.001)
    }

    func testCompletionCallbackFires() {
        let expectation = expectation(description: "Timer completes")
        let vm = TimerViewModel(totalSeconds: 2) {
            expectation.fulfill()
        }
        vm.start()
        waitForExpectations(timeout: 5)
        XCTAssertEqual(vm.timerState, .finished)
        XCTAssertEqual(vm.remainingSeconds, 0)
    }
}
