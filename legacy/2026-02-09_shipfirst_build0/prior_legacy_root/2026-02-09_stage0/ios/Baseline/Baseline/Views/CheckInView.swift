import SwiftUI

struct CheckInView: View {
    @EnvironmentObject private var appModel: AppViewModel
    @State private var currentIndex: Int = 0
    @State private var answers = CheckInAnswers()
    @State private var showNudge = false
    @State private var nudgeTask: DispatchWorkItem?
    @State private var noteText = ""

    private let questions: [CheckInQuestion] = [
        CheckInQuestion(prompt: "How is your energy right now?", options: [
            CheckInOption(label: "Low", value: "low"),
            CheckInOption(label: "Medium", value: "medium"),
            CheckInOption(label: "High", value: "high")
        ], keyPath: \.energy_level),
        CheckInQuestion(prompt: "How steady does your mood feel?", options: [
            CheckInOption(label: "Unsteady", value: "unsteady"),
            CheckInOption(label: "Somewhat steady", value: "somewhat"),
            CheckInOption(label: "Steady", value: "steady")
        ], keyPath: \.mood_stability),
        CheckInQuestion(prompt: "How tense or pressured do you feel?", options: [
            CheckInOption(label: "High pressure", value: "high"),
            CheckInOption(label: "Some pressure", value: "some"),
            CheckInOption(label: "Low pressure", value: "low")
        ], keyPath: \.pressure_level),
        CheckInQuestion(prompt: "How clear is your focus right now?", options: [
            CheckInOption(label: "Scattered", value: "scattered"),
            CheckInOption(label: "Mixed", value: "mixed"),
            CheckInOption(label: "Clear", value: "clear")
        ], keyPath: \.focus_clarity),
        CheckInQuestion(prompt: "How connected do you feel to people today?", options: [
            CheckInOption(label: "Disconnected", value: "disconnected"),
            CheckInOption(label: "Somewhat connected", value: "somewhat"),
            CheckInOption(label: "Connected", value: "connected")
        ], keyPath: \.social_connection),
        CheckInQuestion(prompt: "How well did you sleep last night?", options: [
            CheckInOption(label: "Poor", value: "poor"),
            CheckInOption(label: "Okay", value: "okay"),
            CheckInOption(label: "Good", value: "good")
        ], keyPath: \.sleep_quality)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
            Text("Question \(min(currentIndex + 1, questions.count)) of \(questions.count)")
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)

            if currentIndex < questions.count {
                questionView
            } else {
                noteView
            }

            Spacer()
        }
        .padding(BaselineTheme.Spacing.xl)
        .onAppear { scheduleNudge() }
        .onChange(of: currentIndex) { _ in scheduleNudge() }
    }

    private var questionView: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.m) {
            Text(questions[currentIndex].prompt)
                .font(BaselineTheme.Font.title)
                .foregroundColor(BaselineTheme.Color.textPrimary)

            if showNudge {
                Text("Take your time. There's no right answer.")
                    .font(BaselineTheme.Font.small)
                    .foregroundColor(BaselineTheme.Color.textSecondary)
                    .transition(.opacity)
            }

            ForEach(questions[currentIndex].options) { option in
                OptionRow(title: option.label) {
                    setAnswer(option.value)
                }
            }
        }
    }

    private var noteView: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.m) {
            Text("Anything you want to add? (optional)")
                .font(BaselineTheme.Font.title)
                .foregroundColor(BaselineTheme.Color.textPrimary)

            Text("Short notes are best.")
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: BaselineTheme.Radius.m)
                    .fill(BaselineTheme.Color.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: BaselineTheme.Radius.m)
                            .stroke(BaselineTheme.Color.border, lineWidth: 1)
                    )

            TextEditor(text: $noteText)
                .padding(BaselineTheme.Spacing.s)
                .frame(minHeight: 120)
                .background(Color.clear)
                .onChange(of: noteText) { newValue in
                    if newValue.count > 280 {
                        noteText = String(newValue.prefix(280))
                    }
                }
            }

            PrimaryButton(title: "See my next steps") {
                answers.user_note = noteText.trimmingCharacters(in: .whitespacesAndNewlines)
                Task { await appModel.submitCheckIn(answers) }
            }

            if case .loading = appModel.requestState {
                LoadingRow(text: "Just a moment")
            }

            if case .failed(let message) = appModel.requestState {
                Text(message)
                    .font(BaselineTheme.Font.small)
                    .foregroundColor(.red)
            }
        }
    }

    private func setAnswer(_ value: String) {
        let keyPath = questions[currentIndex].keyPath
        answers[keyPath: keyPath] = value

        withAnimation {
            currentIndex += 1
        }
    }

    private func scheduleNudge() {
        nudgeTask?.cancel()
        showNudge = false

        let task = DispatchWorkItem {
            withAnimation { showNudge = true }
        }
        nudgeTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: task)
    }
}
