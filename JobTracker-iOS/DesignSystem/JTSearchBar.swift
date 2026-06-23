import SwiftUI

struct JTSearchBar: View {
    @Binding var text: String
    var prompt: String = "Rechercher"

    var body: some View {
        HStack(spacing: JTSpacing.s) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(JTColors.textSecondary)
            TextField(prompt, text: $text)
                .foregroundStyle(JTColors.textPrimary)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(JTColors.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Effacer la recherche")
            }
        }
        .padding(.horizontal, JTSpacing.m)
        .frame(height: 48)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: JTRadius.lg, style: .continuous))
        .background(JTColors.glassFill, in: RoundedRectangle(cornerRadius: JTRadius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: JTRadius.lg, style: .continuous)
                .strokeBorder(JTColors.glassBorder, lineWidth: 1)
        )
        .jtShadow(.card)
    }
}

#Preview {
    JTSearchBar(text: .constant(""), prompt: "Rechercher une entreprise, un poste")
        .padding()
        .background(JTColors.appBackground)
}
