import SwiftUI

/// One slice of a `JTDonutChart`: a label, its value, and the tint used for both
/// the ring segment and its legend dot.
struct JTDonutSegment: Identifiable {
    let label: String
    let value: Int
    let color: Color

    var id: String { label }
}

/// Where `JTDonutChart` places its legend relative to the ring.
enum JTDonutChartLayout {
    /// Ring on the left, a vertical dot+label+value legend on the right. The
    /// original/default layout (Profile's stats card).
    case sideLegend
    /// Ring centered, a horizontal dot+label legend (no values) below it. Used
    /// by the Dashboard's "Vue d'ensemble" card in Graph mode, where the ring's
    /// center label already shows the total.
    case belowLegend
}

/// A donut/ring chart with a total in the center and a legend. The ring animates
/// in with a fluid sweep the first time it appears.
struct JTDonutChart: View {
    let segments: [JTDonutSegment]
    var centerLabel: String = "Total"
    var diameter: CGFloat = 132
    var lineWidth: CGFloat = 18
    var layout: JTDonutChartLayout = .sideLegend

    @State private var progress: CGFloat = 0

    private var total: Int { segments.reduce(0) { $0 + $1.value } }

    var body: some View {
        Group {
            switch layout {
            case .sideLegend:
                HStack(spacing: JTSpacing.l) {
                    ring
                        .frame(width: diameter, height: diameter)
                    sideLegend
                }
            case .belowLegend:
                VStack(spacing: JTSpacing.m) {
                    ring
                        .frame(width: diameter, height: diameter)
                    belowLegendView
                }
                .frame(maxWidth: .infinity)
            }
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

            // Inset so the center text can never visually collide with the ring,
            // regardless of how many digits the total has.
            VStack(spacing: 2) {
                if total > 0 {
                    Text("\(total)")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(JTColors.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(centerLabel)
                        .font(JTTypography.caption)
                        .foregroundStyle(JTColors.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    Image(systemName: "tray")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(JTColors.textSecondary.opacity(0.5))
                }
            }
            .frame(width: diameter - (lineWidth * 2) - 12)
        }
    }

    private var sideLegend: some View {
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

    private var belowLegendView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: JTSpacing.s) {
                ForEach(segments) { segment in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(segment.color)
                            .frame(width: 6, height: 6)
                        Text(segment.label)
                            .font(.caption2)
                            .foregroundStyle(JTColors.textSecondary)
                            .lineLimit(1)
                            .fixedSize()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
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

#Preview("Side legend") {
    JTGlassCard {
        JTDonutChart(segments: [
            JTDonutSegment(label: "En cours", value: 4, color: JTColors.teal),
            JTDonutSegment(label: "Entretiens", value: 3, color: JTColors.amber),
            JTDonutSegment(label: "Offres", value: 2, color: JTColors.success),
            JTDonutSegment(label: "Refusées", value: 3, color: JTColors.danger)
        ])
    }
    .padding()
    .background(JTColors.appBackground)
}

#Preview("Below legend") {
    JTFlatCard {
        JTDonutChart(
            segments: [
                JTDonutSegment(label: "En cours", value: 4, color: JTColors.teal),
                JTDonutSegment(label: "Entretiens", value: 3, color: JTColors.amber),
                JTDonutSegment(label: "Offres", value: 2, color: JTColors.success)
            ],
            centerLabel: "total",
            diameter: 140,
            lineWidth: 14,
            layout: .belowLegend
        )
    }
    .padding()
    .background(JTColors.appBackground)
}
