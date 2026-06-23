import SwiftUI

/// One slice of a `JTDonutChart`: a label, its value, and the tint used for both
/// the ring segment and its legend dot.
struct JTDonutSegment: Identifiable {
    let label: String
    let value: Int
    let color: Color

    var id: String { label }
}

/// A donut/ring chart with a total in the center and a legend (dot + label + value)
/// to the side. The ring animates in with a fluid sweep the first time it appears.
struct JTDonutChart: View {
    let segments: [JTDonutSegment]
    var centerLabel: String = "Total"
    var diameter: CGFloat = 132
    var lineWidth: CGFloat = 18

    @State private var progress: CGFloat = 0

    private var total: Int { segments.reduce(0) { $0 + $1.value } }

    var body: some View {
        HStack(spacing: JTSpacing.l) {
            ring
                .frame(width: diameter, height: diameter)
            legend
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.1)) { progress = 1 }
        }
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(JTColors.borderSoft, lineWidth: lineWidth)

            ForEach(Array(segments.enumerated()), id: \.element.id) { index, segment in
                let start = cumulativeFraction(before: index)
                let end = start + fraction(of: segment)
                Circle()
                    .trim(from: start * progress, to: end * progress)
                    .stroke(segment.color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }

            VStack(spacing: 2) {
                if total > 0 {
                    Text("\(total)")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(JTColors.textPrimary)
                    Text(centerLabel)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                } else {
                    Image(systemName: "tray")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(JTColors.textSecondary.opacity(0.5))
                }
            }
        }
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: JTSpacing.s) {
            ForEach(segments) { segment in
                HStack(spacing: JTSpacing.s) {
                    Circle()
                        .fill(segment.color)
                        .frame(width: 8, height: 8)
                    Text(segment.label)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                    Spacer(minLength: JTSpacing.xs)
                    Text("\(segment.value)")
                        .font(JTTypography.caption.weight(.semibold))
                        .foregroundStyle(JTColors.textPrimary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func fraction(of segment: JTDonutSegment) -> CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(segment.value) / CGFloat(total)
    }

    private func cumulativeFraction(before index: Int) -> CGFloat {
        guard index > 0 else { return 0 }
        return segments[..<index].reduce(0) { $0 + fraction(of: $1) }
    }
}

#Preview {
    JTGlassCard {
        JTDonutChart(segments: [
            JTDonutSegment(label: "En cours", value: 4, color: JTColors.softBlue),
            JTDonutSegment(label: "Entretiens", value: 3, color: JTColors.softPeach),
            JTDonutSegment(label: "Offres", value: 2, color: JTColors.mint),
            JTDonutSegment(label: "Refusées", value: 3, color: JTColors.lavender)
        ])
    }
    .padding()
    .background(JTColors.appBackground)
}
