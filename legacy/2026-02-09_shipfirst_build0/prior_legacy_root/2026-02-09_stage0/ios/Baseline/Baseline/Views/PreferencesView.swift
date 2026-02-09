import SwiftUI

struct PreferencesView: View {
    @EnvironmentObject private var appModel: AppViewModel
    @State private var timeOfDay: String = "Any"
    @State private var constraint: String = "low effort"
    @State private var reminders: Bool = false

    private let timeOptions = ["AM", "PM", "Any"]
    private let constraintOptions = ["low effort", "no exercise", "quiet only"]

    var body: some View {
        VStack(alignment: .leading, spacing: BaselineTheme.Spacing.l) {
            HStack {
                Text("Preferences")
                    .font(BaselineTheme.Font.title)
                    .foregroundColor(BaselineTheme.Color.textPrimary)
                Spacer()
                Button("Done") {
                    withAnimation { appModel.screen = .guidance }
                }
                .font(BaselineTheme.Font.small)
                .foregroundColor(BaselineTheme.Color.textSecondary)
            }

            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.m) {
                Text("Time of day")
                    .font(BaselineTheme.Font.bodyEmphasis)
                SegmentedPicker(selection: $timeOfDay, options: timeOptions)
            }

            VStack(alignment: .leading, spacing: BaselineTheme.Spacing.m) {
                Text("Activity constraints")
                    .font(BaselineTheme.Font.bodyEmphasis)
                SegmentedPicker(selection: $constraint, options: constraintOptions)
            }

            Toggle("Reminders", isOn: $reminders)
                .toggleStyle(SwitchToggleStyle(tint: BaselineTheme.Color.accent))

            Spacer()

            PrimaryButton(title: "Save") {
                let updated = Preferences(time_of_day: timeOfDay, constraint: constraint, reminders: reminders)
                Task { await appModel.savePreferences(updated) }
                withAnimation { appModel.screen = .guidance }
            }
        }
        .padding(BaselineTheme.Spacing.xl)
        .onAppear {
            timeOfDay = appModel.preferences.time_of_day
            constraint = appModel.preferences.constraint
            reminders = appModel.preferences.reminders
        }
    }
}
