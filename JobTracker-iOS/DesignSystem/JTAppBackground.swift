import SwiftUI

/// The app's shared background: a soft cool-to-warm gradient with a few very
/// subtle, heavily blurred color blobs. Used once behind every screen's content
/// — never layer two of these in the same view hierarchy, the blobs would double up.
struct JTAppBackground: View {
    var body: some View {
        ZStack {
            JTColors.appBackground

            blob(JTColors.gradientBlueStart, opacity: 0.18, size: 280)
                .offset(x: -130, y: -280)
            blob(JTColors.accent, opacity: 0.14, size: 240)
                .offset(x: 150, y: -60)
            blob(JTColors.softPeach, opacity: 0.20, size: 300)
                .offset(x: -110, y: 360)
        }
        .ignoresSafeArea()
    }

    private func blob(_ color: Color, opacity: Double, size: CGFloat) -> some View {
        Circle()
            .fill(color.opacity(opacity))
            .frame(width: size, height: size)
            .blur(radius: size * 0.26)
    }
}

#Preview {
    JTAppBackground()
}
