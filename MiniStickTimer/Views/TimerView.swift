import SwiftUI
import UIKit

// MARK: - Scoreboard palette (pulled from app icon)
private enum Scoreboard {
    static let orangeOuter = Color(red: 0.92, green: 0.28, blue: 0.20)
    static let orangeHighlight = Color(red: 1.00, green: 0.50, blue: 0.28)
    static let blueFrame = Color(red: 0.68, green: 0.85, blue: 0.95)
    static let blueFrameEdge = Color(red: 0.32, green: 0.52, blue: 0.72)
    static let displayDark = Color(red: 0.06, green: 0.10, blue: 0.20)
    static let displayDarker = Color(red: 0.02, green: 0.04, blue: 0.10)
    static let digitYellow = Color(red: 0.93, green: 1.00, blue: 0.30)
    static let digitGlow = Color(red: 0.80, green: 1.00, blue: 0.20)
    static let labelBarDark = Color(red: 0.18, green: 0.25, blue: 0.42)
}

struct TimerView: View {
    @EnvironmentObject var audioService: AudioService
    @StateObject private var viewModel: TimerViewModel
    @State private var showingSettings = false
    @AppStorage("timerSound") private var timerSoundRaw: String = TimerSound.foghorn.rawValue

    init(totalSeconds: Int = 600) {
        _viewModel = StateObject(wrappedValue: TimerViewModel(totalSeconds: totalSeconds))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 60) {
                Spacer()
                scoreboard
                controlButtons
                Spacer()
            }
        }
        .onPlayPauseCommand {
            viewModel.toggleStartPause()
        }
        .onAppear {
            viewModel.reset()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onChange(of: viewModel.timerState) { _, newState in
            UIApplication.shared.isIdleTimerDisabled =
                (newState == .running || newState == .finished)
            if newState == .finished {
                let sound = TimerSound(rawValue: timerSoundRaw) ?? .foghorn
                audioService.playTimerEnd(sound: sound)
            }
        }
    }

    // MARK: - Scoreboard

    private var scoreboard: some View {
        ZStack {
            // Outer orange shell
            RoundedRectangle(cornerRadius: 48, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Scoreboard.orangeHighlight, Scoreboard.orangeOuter],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 48, style: .continuous)
                        .stroke(Color.black.opacity(0.25), lineWidth: 4)
                )
                .shadow(color: .black.opacity(0.6), radius: 30, x: 0, y: 20)

            // Inner light-blue frame
            RoundedRectangle(cornerRadius: 36, style: .continuous)
                .fill(Scoreboard.blueFrame)
                .overlay(
                    RoundedRectangle(cornerRadius: 36, style: .continuous)
                        .stroke(Scoreboard.blueFrameEdge, lineWidth: 6)
                )
                .padding(20)

            VStack(spacing: 20) {
                periodLabel
                digitalDisplay
            }
            .padding(44)
        }
        .frame(width: 1280, height: 540)
    }

    private var periodLabel: some View {
        Text("MINI STICK TIMER")
            .font(.system(size: 28, weight: .heavy, design: .rounded))
            .tracking(3)
            .foregroundColor(.white)
            .padding(.horizontal, 36)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(Scoreboard.labelBarDark)
            )
            .overlay(
                Capsule().stroke(Scoreboard.blueFrameEdge, lineWidth: 3)
            )
    }

    private var digitalDisplay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Scoreboard.displayDark, Scoreboard.displayDarker],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.black.opacity(0.8), lineWidth: 4)
                )

            Text(viewModel.displayTime)
                .font(.system(size: 260, weight: .black, design: .monospaced))
                .monospacedDigit()
                .foregroundColor(digitColor)
                .shadow(color: digitColor.opacity(0.9), radius: 20)
                .shadow(color: digitColor.opacity(0.5), radius: 40)
                .contentTransition(.numericText())
        }
    }

    private var digitColor: Color {
        viewModel.timerState == .finished ? .red : Scoreboard.digitYellow
    }

    // MARK: - Buttons

    private var controlButtons: some View {
        HStack(spacing: 60) {
            Button(startButtonLabel) {
                viewModel.toggleStartPause()
            }
            .buttonStyle(TimerButtonStyle())

            Button("Reset") {
                audioService.stopAll()
                viewModel.reset()
            }
            .buttonStyle(TimerButtonStyle())
            .disabled(viewModel.timerState == .idle)
            .opacity(viewModel.timerState == .idle ? 0.4 : 1.0)

            Button("Settings") {
                audioService.stopAll()
                viewModel.reset()
                showingSettings = true
            }
            .buttonStyle(TimerButtonStyle())
        }
        .fullScreenCover(isPresented: $showingSettings) {
            SettingsView()
        }
    }

    private var startButtonLabel: String {
        switch viewModel.timerState {
        case .idle, .finished: return "Start"
        case .running: return "Pause"
        case .paused: return "Resume"
        }
    }
}

#Preview {
    TimerView(totalSeconds: 600)
        .environmentObject(AudioService())
}
