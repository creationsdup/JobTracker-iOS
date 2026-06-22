import SwiftUI

struct JTBottomTabBar: View {
    @Binding var selection: Int
    @Namespace private var selectionNamespace

    private let items: [(tag: Int, title: String, icon: String)] = [
        (0, "Accueil", "house.fill"),
        (1, "Candidatures", "list.bullet.rectangle.fill"),
        (3, "Bibliothèque", "books.vertical.fill"),
        (4, "Profil", "person.crop.circle.fill"),
    ]

    var body: some View {
        bar
            .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
            .padding(.horizontal, JTSpacing.l)
    }

    @ViewBuilder
    private var bar: some View {
        let row = HStack(spacing: 0) {
            tabLabel(items[0], slot: 0)
            tabLabel(items[1], slot: 1)
            addCircle
            tabLabel(items[2], slot: 3)
            tabLabel(items[3], slot: 4)
        }
        .padding(.horizontal, JTSpacing.s)
        .frame(height: 64)

        if #available(iOS 26.0, *) {
            row.glassEffect(.regular, in: Capsule())
        } else {
            row
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1))
        }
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
        .background {
            if selection == item.tag {
                indicator
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.bouncy(duration: 0.4)) {
                selection = item.tag
            }
        }
    }

    @ViewBuilder
    private var indicator: some View {
        if #available(iOS 26.0, *) {
            Color.clear
                .glassEffect(.regular.interactive(), in: Capsule())
                .matchedGeometryEffect(id: "selectedTab", in: selectionNamespace)
        } else {
            Capsule()
                .fill(JTColors.accentCyan.opacity(0.12))
                .matchedGeometryEffect(id: "selectedTab", in: selectionNamespace)
        }
    }

    @ViewBuilder
    private var addCircle: some View {
        Group {
            if #available(iOS 26.0, *) {
                Color.clear
                    .glassEffect(.regular.tint(JTColors.primaryNavy).interactive(), in: Circle())
            } else {
                JTColors.primaryNavy
                    .clipShape(Circle())
                    .shadow(color: JTColors.primaryNavy.opacity(0.35), radius: 10, x: 0, y: 4)
            }
        }
        .frame(width: 52, height: 52)
        .overlay(
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.white)
        )
        .offset(y: -10)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.bouncy(duration: 0.4)) {
                selection = 2
            }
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
