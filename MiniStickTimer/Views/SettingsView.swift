import SwiftUI

struct SettingsView: View {
    @AppStorage("periodMinutes") private var periodMinutes: Int = 10
    @AppStorage("timerSound") private var timerSoundRaw: String = TimerSound.foghorn.rawValue
    @EnvironmentObject private var audioService: AudioService
    @Environment(\.dismiss) private var dismiss

    private var selectedSound: TimerSound {
        TimerSound(rawValue: timerSoundRaw) ?? .foghorn
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 60) {
                Text("SETTINGS")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                    .tracking(4)
                    .foregroundColor(.white)

                VStack(spacing: 24) {
                    Text("Period Length")
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))

                    PeriodPickerButtons(selected: periodMinutes) { minutes in
                        periodMinutes = minutes
                    }
                }

                VStack(spacing: 24) {
                    Text("End-of-Period Sound")
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))

                    SoundPickerButtons(
                        selected: selectedSound,
                        onSelect: { sound in
                            timerSoundRaw = sound.rawValue
                            if sound != .random {
                                audioService.preview(sound: sound)
                            }
                        }
                    )
                }

                Button("Done") {
                    audioService.stopAll()
                    dismiss()
                }
                .buttonStyle(TimerButtonStyle())
                .padding(.top, 20)
            }
            .padding(40)
        }
    }
}

struct SoundPickerButtons: View {
    let selected: TimerSound
    let onSelect: (TimerSound) -> Void

    var body: some View {
        HStack(spacing: 40) {
            ForEach(TimerSound.allCases) { sound in
                Button(sound.label) {
                    onSelect(sound)
                }
                .buttonStyle(TimerButtonStyle())
                .overlay(selectionRing(for: sound))
            }
        }
    }

    @ViewBuilder
    private func selectionRing(for sound: TimerSound) -> some View {
        if sound == selected {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.yellow, lineWidth: 6)
                .padding(-6)
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AudioService())
}
