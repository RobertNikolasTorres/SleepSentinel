import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var vm: SleepVM
    @State private var currentPage = 0
    @State private var isAnimating = false
    
    var body: some View {
        permissionsPage
    }
        
    private var permissionsPage: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.2, blue: 0.5),
                    Color(red: 0.15, green: 0.25, blue: 0.6)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                VStack(spacing: 24) {
                    Spacer()
                    
                    VStack {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 72))
                            .foregroundStyle(
                                LinearGradient(
                                    gradient: Gradient(colors: [.red, .pink]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .scaleEffect(isAnimating ? 1.1 : 0.95)
                            .animation(
                                Animation.easeInOut(duration: 1.5)
                                    .repeatForever(autoreverses: true),
                                value: isAnimating
                            )
                    }
                    .onAppear {
                        isAnimating = true
                    }
                    
                    VStack(spacing: 12) {
                        Text("Welcome to")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.9))
                        
                        Text("SleepSentinel")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    gradient: Gradient(colors: [.cyan, .blue]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("Your Personal Sleep Guardian")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    
                    Spacer()
                }
                .frame(maxHeight: .infinity)
                
                // Information cards
                VStack(spacing: 14) {
                    infoCard(
                        title: "Track Your Sleep",
                        description: "Monitor your sleep patterns and get insights into your rest quality",
                        icon: "moon.stars.fill",
                        colors: [Color(red: 0.3, green: 0.4, blue: 0.8), Color(red: 0.2, green: 0.3, blue: 0.7)]
                    )
                    
                    infoCard(
                        title: "Health Integration",
                        description: "Securely connects to Apple Health to read your sleep data",
                        icon: "heart.circle.fill",
                        colors: [Color(red: 1.0, green: 0.3, blue: 0.4), Color(red: 0.9, green: 0.2, blue: 0.3)]
                    )
                    
                    infoCard(
                        title: "Privacy First",
                        description: "All your data stays on your device. We never share or sell your information",
                        icon: "lock.shield.fill",
                        colors: [Color(red: 0.2, green: 0.8, blue: 0.4), Color(red: 0.1, green: 0.7, blue: 0.3)]
                    )
                }
                .padding(16)
                .background(Color.black.opacity(0.2))
                .cornerRadius(20)
                
                VStack(spacing: 12) {
                    Button(action: {
                        vm.requestHKAuth()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            if vm.hkAuthorized {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    vm.completeOnboarding()
                                }
                            }
                        }
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "heart.fill")
                                .font(.headline)
                            Text("Connect to Apple Health")
                                .font(.headline.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundStyle(.white)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.pink, .red]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(14)
                        .shadow(color: Color.red.opacity(0.4), radius: 12, x: 0, y: 6)
                    }
                    
                    Text("We'll never access anything without your permission")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding(20)
            }
            .padding(.vertical, 24)
        }
    }
    
    private func infoCard(
        title: String,
        description: String,
        icon: String,
        colors: [Color]
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .center, spacing: 4) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(.white)
            }
            .frame(width: 48, height: 48)
            .background(
                LinearGradient(gradient: Gradient(colors: colors), startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(12)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(0.1),
                    Color.white.opacity(0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(12)
        .backdrop()
    }
}

extension View {
    func backdrop() -> some View {
        self.background(Color.black.opacity(0.1))
    }
}
