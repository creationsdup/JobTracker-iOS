import SwiftUI

/// The app's shared background: solid white. Used once behind every screen's
/// content — never layer two of these in the same view hierarchy.
struct JTAppBackground: View {
    var body: some View {
        JTColors.appBackground
            .ignoresSafeArea()
    }
}

#Preview {
    JTAppBackground()
}
