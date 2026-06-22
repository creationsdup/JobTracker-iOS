import SwiftUI

struct JTBottomTabBar: View {
    @Binding var selection: Int
    @Namespace private var selectionNamespace
    @GestureState private var dragLocationX: CGFloat?

    private let items: [(tag: Int, title: String, icon: String)] = [
        (0, "Accueil", "house.fill"),
        (1, "Candidatures", "list.bullet.rectangle.fill"),
        (3, "Bibliothèque", "books.vertical.fill"),
        (4, "Profil", "person.crop.circle.fill"),
    ]

    var body: some View {
        GeometryReader { geo in
            let slotWidth = geo.size.width / 5
            let activeSlot = liveSlot(slotWidth: slotWidth, totalWidth: geo.size.width) ?? selection

            Group {
                if #available(iOS 26.0, *) {
                    GlassEffectContainer(spacing: JTSpacing.s) {
                        bar(slotWidth: slotWidth, totalWidth: geo.size.width, activeSlot: activeSlot)
                    }
                } else {
                    bar(slotWidth: slotWidth, totalWidth: geo.size.width, activeSlot: activeSlot)
                }
            }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .updating($dragLocationX) { value, state, _ in
                            state = value.location.x
                        }
                        .onEnded { value in
                            let slot = slotIndex(for: value.location.x, slotWidth: slotWidth, totalWidth: geo.size.width)
                            withAnimation(.bouncy(duration: 0.4)) {
                                selection = slot
                            }
                        }
                )
        }
        .frame(height: 64)
        .shadow(color: JTColors.primaryNavy.opacity(0.12), radius: 20, x: 0, y: 8)
        .padding(.horizontal, JTSpacing.l)
    }

    private func liveSlot(slotWidth: CGFloat, totalWidth: CGFloat) -> Int? {
        guard let x = dragLocationX else { return nil }
        return slotIndex(for: x, slotWidth: slotWidth, totalWidth: totalWidth)
    }

    private func slotIndex(for x: CGFloat, slotWidth: CGFloat, totalWidth: CGFloat) -> Int {
        let clamped = min(max(x, 0), totalWidth - 1)
        return min(max(Int(clamped / slotWidth), 0), 4)
    }

    @ViewBuilder
    private func bar(slotWidth: CGFloat, totalWidth: CGFloat, activeSlot: Int) -> some View {
        let row = HStack(spacing: 0) {
            tabLabel(items[0], slot: 0, activeSlot: activeSlot)
            tabLabel(items[1], slot: 1, activeSlot: activeSlot)
            addCircle(isActive: activeSlot == 2)
            tabLabel(items[2], slot: 3, activeSlot: activeSlot)
            tabLabel(items[3], slot: 4, activeSlot: activeSlot)
        }
        .padding(.horizontal, JTSpacing.s)
        .frame(height: 64)
        .background(alignment: .leading) {
            if activeSlot != 2 {
                let indicatorWidth = slotWidth - JTSpacing.s * 2
                indicator
                    .frame(width: indicatorWidth, height: 48)
                    .offset(x: indicatorOffsetX(
                        slotWidth: slotWidth,
                        totalWidth: totalWidth,
                        indicatorWidth: indicatorWidth,
                        activeSlot: activeSlot
                    ))
            }
        }

        if #available(iOS 26.0, *) {
            row.glassEffect(.regular, in: Capsule())
        } else {
            row
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1))
        }
    }

    /// While dragging, the indicator tracks the raw touch X continuously (no slot-snapping)
    /// so it visually follows the finger; it only settles to a slot's center once the drag ends.
    private func indicatorOffsetX(slotWidth: CGFloat, totalWidth: CGFloat, indicatorWidth: CGFloat, activeSlot: Int) -> CGFloat {
        guard let x = dragLocationX else {
            return CGFloat(activeSlot) * slotWidth + JTSpacing.s
        }
        let center = min(max(x, indicatorWidth / 2), totalWidth - indicatorWidth / 2)
        return center - indicatorWidth / 2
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

    private func tabLabel(_ item: (tag: Int, title: String, icon: String), slot: Int, activeSlot: Int) -> some View {
        VStack(spacing: 2) {
            Image(systemName: item.icon)
                .font(.system(size: 18))
            Text(item.title)
                .font(.system(size: 10, weight: .medium))
        }
        .foregroundStyle(activeSlot == slot ? JTColors.accentCyanDark : JTColors.textSecondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, JTSpacing.s)
    }

    @ViewBuilder
    private func addCircle(isActive: Bool) -> some View {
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
        .scaleEffect(isActive ? 1.08 : 1.0)
        .offset(y: -10)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        JTColors.appBackground.ignoresSafeArea()
        JTBottomTabBar(selection: .constant(0))
            .padding(.bottom, JTSpacing.m)
    }
}
