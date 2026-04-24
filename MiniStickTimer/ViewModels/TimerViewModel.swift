import Foundation
import Combine

enum TimerState {
    case idle
    case running
    case paused
    case finished
}

class TimerViewModel: ObservableObject {
    @Published var remainingSeconds: Int
    @Published var timerState: TimerState = .idle

    let totalSeconds: Int
    private var timerCancellable: AnyCancellable?
    private let onComplete: () -> Void

    var displayTime: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(totalSeconds - remainingSeconds) / Double(totalSeconds)
    }

    init(totalSeconds: Int = 600, onComplete: @escaping () -> Void = {}) {
        self.totalSeconds = totalSeconds
        self.remainingSeconds = totalSeconds
        self.onComplete = onComplete
    }

    func toggleStartPause() {
        switch timerState {
        case .idle, .paused:
            start()
        case .running:
            pause()
        case .finished:
            reset()
            start()
        }
    }

    func start() {
        timerState = .running
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    func pause() {
        timerState = .paused
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    func reset() {
        timerCancellable?.cancel()
        timerCancellable = nil
        remainingSeconds = totalSeconds
        timerState = .idle
    }

    private func tick() {
        guard remainingSeconds > 0 else { return }
        remainingSeconds -= 1
        if remainingSeconds == 0 {
            timerCancellable?.cancel()
            timerCancellable = nil
            timerState = .finished
            onComplete()
        }
    }
}
