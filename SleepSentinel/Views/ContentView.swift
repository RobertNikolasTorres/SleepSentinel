import SwiftUI
import Foundation

struct ContentView: View {
    
    @EnvironmentObject var vm: SleepVM
    
    var body: some View {
        Group {
            if !vm.settings.hasCompletedOnboarding {
                OnboardingView()
            }

            else {
                MainTabView()
            }
        }
        .alert("Error", isPresented: .constant(vm.errorMessage != nil)) {
            Button("OK") { vm.errorMessage = nil }
        } message: {
            if let errorMessage = vm.errorMessage {
                Text(errorMessage)
            }
        }
    }
}
