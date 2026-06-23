import SwiftUI

/// A subtle tap feedback shared by every design-system button: scales and dims
/// slightly while pressed, then springs back. Use `.buttonStyle(.jtPressable)`.
struct JTPressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == JTPressableButtonStyle {
    static var jtPressable: JTPressableButtonStyle { JTPressableButtonStyle() }
}
