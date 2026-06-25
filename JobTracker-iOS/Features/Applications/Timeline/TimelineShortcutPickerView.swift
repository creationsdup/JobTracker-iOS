import SwiftUI

/// A grid of one-tap preset timeline steps, presented as a full-screen cover.
struct TimelineShortcutPickerView: View {
    @Environment(\.dismiss) private var dismiss
    let onSelect: (TimelineShortcut) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: JTSpacing.s),
        GridItem(.flexible(), spacing: JTSpacing.s)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: JTSpacing.s) {
                    ForEach(TimelineShortcut.allCases) { shortcut in
                        Button {
                            onSelect(shortcut)
                        } label: {
                            VStack(alignment: .leading, spacing: JTSpacing.s) {
                                Text(shortcut.emoji)
                                    .font(.title)

                                Spacer(minLength: 0)

                                Text(shortcut.title)
                                    .font(JTTypography.cardTitle)
                                    .foregroundStyle(JTColors.textPrimary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)

                                Text(shortcut.subtitle)
                                    .font(JTTypography.caption)
                                    .foregroundStyle(JTColors.textSecondary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 132, alignment: .topLeading)
                            .padding(JTSpacing.m)
                            .background(Color.clear, in: RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: JTRadius.md, style: .continuous)
                                    .strokeBorder(JTColors.borderSoft, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(JTSpacing.m)
            }
            .background(JTAppBackground())
            .navigationTitle("Ajouter une étape")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}
