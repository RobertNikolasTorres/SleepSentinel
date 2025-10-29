import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var vm: SleepVM
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Home", systemImage: "moon.zzz")
                }
                .tag(0)
            
            TrendsView()
                .tabItem {
                    Label("Trends", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(1)
            
            TimelineView()
                .tabItem {
                    Label("Timeline", systemImage: "clock")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(3)
        }
        .onAppear {
            if !vm.hkAuthorized {
                vm.requestHKAuth()
            }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(SleepVM())
}
