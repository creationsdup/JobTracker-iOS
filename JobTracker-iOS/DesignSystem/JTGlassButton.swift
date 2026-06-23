import SwiftUI

struct JTGlassButton: View {
    let iconName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: iconName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(JTColors.primaryNavy)
                .frame(width: 48, height: 48)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().strokeBorder(JTColors.borderSoft.opacity(0.6), lineWidth: 1))
                .jtShadow(.card)
        }
        .buttonStyle(.jtPressable)
    }
}

#Preview {
    JTGlassButton(iconName: "plus") {}
        .padding()
        .background(JTColors.appBackground)
}
