import SwiftUI

/// Shows a company's favicon-derived logo when a known domain exists, otherwise an
/// initials avatar in a deterministic color.
struct CompanyLogoView: View {
    let companyName: String
    var size: CGFloat = 44

    @State private var domain: String?
    @State private var lookedUp = false

    var body: some View {
        Group {
            if let domain, let url = URL(string: "https://www.google.com/s2/favicons?domain=\(domain)&sz=128") {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image.resizable().scaledToFit()
                    } else {
                        initialsAvatar
                    }
                }
            } else {
                initialsAvatar
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.25, style: .continuous))
        .task {
            guard !lookedUp else { return }
            lookedUp = true
            domain = await CompanyDomainService.shared.domain(for: companyName)
        }
    }

    private var initialsAvatar: some View {
        ZStack {
            avatarColor
            Text(initials)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(Color.white)
        }
    }

    private var initials: String {
        let words = companyName.split(separator: " ").prefix(2)
        return words.compactMap(\.first).map(String.init).joined().uppercased()
    }

    private var avatarColor: Color {
        let palette: [Color] = [JTColors.accentCyan, JTColors.deepNavy, JTColors.primaryNavy, JTColors.success, JTColors.warning]
        let index = abs(companyName.hashValue) % palette.count
        return palette[index]
    }
}

#Preview {
    HStack {
        CompanyLogoView(companyName: "SNCF Voyageurs")
        CompanyLogoView(companyName: "Airbus")
        CompanyLogoView(companyName: "Acme Corp")
    }
    .padding()
}
