import SwiftUI

struct FirstRunView: View {
    @AppStorage("periodMinutes") private var periodMinutes: Int = 10
    @AppStorage("hasCompletedSetup") private var hasCompletedSetup: Bool = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 80) {
                Text("SELECT PERIOD LENGTH")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                    .tracking(4)
                    .foregroundColor(.white)

                Text("You can change this later in Settings.")
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))

                PeriodPickerButtons(selected: periodMinutes) { minutes in
                    periodMinutes = minutes
                    hasCompletedSetup = true
                }
            }
        }
    }
}

#Preview {
    FirstRunView()
}
