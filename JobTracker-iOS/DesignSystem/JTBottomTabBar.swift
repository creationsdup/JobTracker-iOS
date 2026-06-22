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
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: JTSpacing.s) {
                barRow
            }
            .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
            .padding(.horizontal, JTSpacing.l)
        } else {
            barRow
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1))
                .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
                .padding(.horizontal, JTSpacing.l)
        }
    }

    @ViewBuilder
    private var barRow: some View {
        if #available(iOS 26.0, *) {
            HStack(spacing: 0) {
                tabButton(items[0])
                tabButton(items[1])
                addButton
                tabButton(items[2])
                tabButton(items[3])
            }
            .padding(.horizontal, JTSpacing.s)
            .frame(height: 64)
            .glassEffect(.regular, in: Capsule())
        } else {
            HStack(spacing: 0) {
                tabButton(items[0])
                tabButton(items[1])
                addButton
                tabButton(items[2])
                tabButton(items[3])
            }
            .padding(.horizontal, JTSpacing.s)
            .frame(height: 64)
        }
    }

    private func tabButton(_ item: (tag: Int, title: String, icon: String)) -> some View {
        Button {
            selection = item.tag
        } label: {
            VStack(spacing: 2) {
                Image(systemName: item.icon)
                    .font(.system(size: 18))
                Text(item.title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(selection == item.tag ? JTColors.accentCyanDark : JTColors.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, JTSpacing.s)
            .background(
                selection == item.tag ? JTColors.accentCyan.opacity(0.12) : Color.clear,
                in: Capsule()
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var addButton: some View {
        if #available(iOS 26.0, *) {
            Button {
                selection = 2
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .semibold))
            }
            .buttonStyle(.glassProminent)
            .tint(JTColors.primaryNavy)
            .frame(width: 52, height: 52)
            .offset(y: -10)
            .frame(maxWidth: .infinity)
        } else {
            Button {
                selection = 2
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 52, height: 52)
                    .background(JTColors.primaryNavy, in: Circle())
                    .shadow(color: JTColors.primaryNavy.opacity(0.35), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .offset(y: -10)
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        JTColors.appBackground.ignoresSafeArea()
        JTBottomTabBar(selection: .constant(0))
            .padding(.bottom, JTSpacing.m)
    }
}
