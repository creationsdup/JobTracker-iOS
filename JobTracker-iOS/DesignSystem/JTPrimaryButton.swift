import SwiftUI

struct JTPrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(JTTypography.cardTitle)
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, minHeight: 52)
        }
        .background(JTColors.primaryGradient, in: RoundedRectangle(cornerRadius: JTRadius.lg, style: .continuous))
        .jtShadow(.floating)
        .buttonStyle(.jtPressable)
    }
}

#Preview {
    JTPrimaryButton(title: "Ajouter une candidature") {}
        .padding()
}
