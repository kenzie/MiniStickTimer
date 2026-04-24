import AVFoundation

class AudioService: ObservableObject {
    private var player: AVAudioPlayer?

    init() {
        configureAudioSession()
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    func playTimerEnd(sound: TimerSound) {
        let name = sound.resolvedResourceName()
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else {
            print("\(name).wav not found in bundle")
            return
        }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            print("Failed to play \(name): \(error)")
        }
    }

    func preview(sound: TimerSound) {
        playTimerEnd(sound: sound)
    }

    func stopAll() {
        player?.stop()
        player = nil
    }
}
