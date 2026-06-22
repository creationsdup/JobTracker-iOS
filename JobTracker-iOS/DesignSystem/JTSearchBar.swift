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
                }
            }
        }
        .padding(.horizontal, JTSpacing.m)
        .frame(height: 44)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1)
        )
    }
}

#Preview {
    JTSearchBar(text: .constant(""), prompt: "Rechercher une entreprise, un poste")
        .padding()
        .background(JTColors.appBackground)
}
