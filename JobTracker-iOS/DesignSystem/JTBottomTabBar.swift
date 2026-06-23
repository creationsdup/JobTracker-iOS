import SwiftUI

struct JTBottomTabBar: View {
    struct Item: Identifiable {
        let id: Int
        let title: String
        let iconName: String
        var isAddAction = false
    }

    let items: [Item]
    @Binding var selection: Int

    var body: some View {
        HStack(spacing: JTSpacing.s) {
            ForEach(items) { item in
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        selection = item.id
                    }
                } label: {
                    if item.isAddAction {
                        addItem(item)
                    } else {
                        regularItem(item)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(selection == item.id ? .isSelected : [])
            }
        }
        .padding(.horizontal, JTSpacing.s)
        .padding(.vertical, JTSpacing.s)
        .background(.ultraThinMaterial, in: Capsule())
        .background(JTColors.glassFill, in: Capsule())
        .overlay(Capsule().strokeBorder(JTColors.glassBorder, lineWidth: 1))
        .jtShadow(.floating)
        .padding(.horizontal, JTSpacing.m)
    }

    private func regularItem(_ item: Item) -> some View {
        VStack(spacing: 4) {
            Image(systemName: item.iconName)
                .font(.system(size: 18, weight: .semibold))
            Text(item.title)
                .font(.system(size: 10, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .foregroundStyle(selection == item.id ? JTColors.accentCyanDark : JTColors.textSecondary)
        .frame(maxWidth: .infinity, minHeight: 54)
    }

    private func addItem(_ item: Item) -> some View {
        VStack(spacing: 3) {
            Image(systemName: item.iconName)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(JTColors.textPrimary)
                .frame(width: 50, height: 50)
                .background(JTColors.primaryGradient, in: Circle())
                .jtShadow(.floating)

            Text(item.title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(selection == item.id ? JTColors.accentCyanDark : JTColors.textSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 62)
    }
}

#Preview {
    JTBottomTabBar(
        items: [
            .init(id: 0, title: "Accueil", iconName: "house.fill"),
            .init(id: 1, title: "Candid.", iconName: "briefcase.fill"),
            .init(id: 2, title: "Ajouter", iconName: "plus", isAddAction: true),
            .init(id: 3, title: "Biblio.", iconName: "books.vertical.fill"),
            .init(id: 4, title: "Profil", iconName: "person.crop.circle.fill")
        ],
        selection: .constant(0)
    )
    .padding()
    .background(JTColors.appBackground)
}
