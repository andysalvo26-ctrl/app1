import SwiftUI

struct SegmentedPicker: View {
    @Binding var selection: String
    let options: [String]

    var body: some View {
        HStack(spacing: BaselineTheme.Spacing.s) {
            ForEach(options, id: \.self) { option in
                Button {
                    selection = option
                } label: {
                    Text(option)
                        .font(BaselineTheme.Font.small)
                        .foregroundColor(selection == option ? .white : BaselineTheme.Color.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, BaselineTheme.Spacing.s)
                        .background(selection == option ? BaselineTheme.Color.accent : BaselineTheme.Color.surface)
                        .cornerRadius(BaselineTheme.Radius.s)
                }
            }
        }
    }
}
