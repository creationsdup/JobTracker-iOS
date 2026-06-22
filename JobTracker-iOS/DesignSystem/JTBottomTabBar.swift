import SwiftUI

struct JTBottomTabBar: View {
    @Binding var selection: Int

    private let items: [(tag: Int, title: String, icon: String)] = [
        (0, "Accueil", "house.fill"),
        (1, "Candidatures", "list.bullet.rectangle.fill"),
        (3, "Bibliothèque", "books.vertical.fill"),
        (4, "Profil", "person.crop.circle.fill"),
    ]

    var body: some View {
        HStack(spacing: 0) {
            tabLabel(items[0], slot: 0)
            tabLabel(items[1], slot: 1)
            addCircle
            tabLabel(items[2], slot: 3)
            tabLabel(items[3], slot: 4)
        }
        .padding(.horizontal, JTSpacing.s)
        .frame(height: 64)
        .background(Color.white, in: Capsule())
        .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
        .padding(.horizontal, JTSpacing.l)
    }

    private func tabLabel(_ item: (tag: Int, title: String, icon: String), slot: Int) -> some View {
        VStack(spacing: 2) {
            Image(systemName: item.icon)
                .font(.system(size: 18))
            Text(item.title)
                .font(.system(size: 10, weight: .medium))
        }
        .foregroundStyle(selection == item.tag ? JTColors.accentCyanDark : JTColors.textSecondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, JTSpacing.s)
        .contentShape(Rectangle())
        .onTapGesture { selection = item.tag }
    }

    private var addCircle: some View {
        Image(systemName: "plus")
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(Color.white)
            .frame(width: 52, height: 52)
            .background(JTColors.primaryNavy, in: Circle())
            .shadow(color: JTColors.primaryNavy.opacity(0.35), radius: 10, x: 0, y: 4)
            .offset(y: -10)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture { selection = 2 }
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        JTColors.appBackground.ignoresSafeArea()
        JTBottomTabBar(selection: .constant(0))
            .padding(.bottom, JTSpacing.m)
    }
}
