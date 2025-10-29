import SwiftUI

@main
struct SleepSentinelApp: App {
    
    @StateObject private var sleepVM = SleepVM()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(sleepVM)
                .onAppear {
                    sleepVM.requestHKAuth()
                }
        }
    }
}
