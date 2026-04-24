import Foundation

enum TimerSound: String, CaseIterable, Identifiable {
    case foghorn
    case buzzer
    case goalHorn = "goalhorn"
    case random

    var id: String { rawValue }

    var label: String {
        switch self {
        case .foghorn: return "Foghorn"
        case .buzzer: return "Buzzer"
        case .goalHorn: return "Goal Horn"
        case .random: return "Random"
        }
    }

    static let playable: [TimerSound] = [.foghorn, .buzzer, .goalHorn]

    func resolvedResourceName() -> String {
        switch self {
        case .foghorn: return "foghorn"
        case .buzzer: return "buzzer"
        case .goalHorn: return "goalhorn"
        case .random:
            return TimerSound.playable.randomElement()!.resolvedResourceName()
        }
    }
}
