import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tag(0)

                ApplicationsListView()
                    .tag(1)

                NewApplicationView(onSaved: { selectedTab = 1 })
                    .tag(2)

                LibraryView()
                    .tag(3)

                ProfileView()
                    .tag(4)
            }
            .toolbar(.hidden, for: .tabBar)

            JTBottomTabBar(selection: $selectedTab)
                .padding(.bottom, JTSpacing.s)
        }
    }
}

#Preview {
    MainTabView()
}
