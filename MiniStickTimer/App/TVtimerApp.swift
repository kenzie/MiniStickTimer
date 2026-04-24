import SwiftUI

@main
struct MiniStickTimerApp: App {
    @StateObject private var audioService = AudioService()
    @AppStorage("periodMinutes") private var periodMinutes: Int = 10
    @AppStorage("hasCompletedSetup") private var hasCompletedSetup: Bool = false

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedSetup {
                    TimerView(totalSeconds: periodMinutes * 60)
                        .id(periodMinutes)
                } else {
                    FirstRunView()
                }
            }
            .environmentObject(audioService)
        }
    }
}
