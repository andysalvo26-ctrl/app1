import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(BaselineTheme.Font.bodyEmphasis)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, BaselineTheme.Spacing.m)
                .background(BaselineTheme.Color.accent)
                .cornerRadius(BaselineTheme.Radius.m)
        }
    }
}
