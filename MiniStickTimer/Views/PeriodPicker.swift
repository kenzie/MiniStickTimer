import SwiftUI

enum PeriodOption: Int, CaseIterable, Identifiable {
    case five = 5
    case ten = 10

    var id: Int { rawValue }
    var label: String { "\(rawValue) Minutes" }
}

struct PeriodPickerButtons: View {
    let selected: Int
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: 60) {
            ForEach(PeriodOption.allCases) { option in
                Button(option.label) {
                    onSelect(option.rawValue)
                }
                .buttonStyle(TimerButtonStyle())
                .overlay(selectionRing(for: option))
            }
        }
    }

    @ViewBuilder
    private func selectionRing(for option: PeriodOption) -> some View {
        if option.rawValue == selected {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.yellow, lineWidth: 6)
                .padding(-6)
        }
    }
}
