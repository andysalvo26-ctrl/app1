import SwiftUI

struct SimpleTimerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var remaining: Int = 120
    @State private var isRunning = false
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: BaselineTheme.Spacing.l) {
            Text("A small pause")
                .font(BaselineTheme.Font.title)
                .foregroundColor(BaselineTheme.Color.textPrimary)

            Text(timeString)
                .font(BaselineTheme.Font.title)
                .foregroundColor(BaselineTheme.Color.textPrimary)

            HStack(spacing: BaselineTheme.Spacing.m) {
                Button(isRunning ? "Stop" : "Start") {
                    toggleTimer()
                }
                .font(BaselineTheme.Font.bodyEmphasis)
                .foregroundColor(BaselineTheme.Color.accent)

                Button("Close") {
                    stopTimer()
                    dismiss()
                }
                .font(BaselineTheme.Font.body)
                .foregroundColor(BaselineTheme.Color.textSecondary)
            }
        }
        .padding(BaselineTheme.Spacing.xl)
        .onDisappear { stopTimer() }
    }

    private var timeString: String {
        String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }

    private func toggleTimer() {
        if isRunning {
            stopTimer()
        } else {
            isRunning = true
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                if remaining > 0 {
                    remaining -= 1
                } else {
                    stopTimer()
                }
            }
        }
    }

    private func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
}
