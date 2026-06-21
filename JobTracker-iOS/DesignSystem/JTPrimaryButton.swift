import SwiftUI

struct JTPrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.cardTitle)
                .foregroundStyle(JTColors.white)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .background(JTColors.accentBlue, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .buttonStyle(.plain)
    }
}

#Preview {
    JTPrimaryButton(title: "Ajouter une candidature") {}
        .padding()
}
