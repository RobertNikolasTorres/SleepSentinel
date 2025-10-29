import SwiftUI
import Foundation

struct SettingsView: View {
    
    @EnvironmentObject var vm: SleepVM

    @State private var targetBedtimeDate = Date()
    @State private var targetWakeDate = Date()
    @State private var showingExport = false
    @State private var showingClearAlert = false
    @State private var exportedCSV = ""
    @State private var isRefreshing = false
    @State private var isResyncing = false
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.95, green: 0.92, blue: 1.0),
                        Color(red: 0.9, green: 0.95, blue: 1.0)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 18) {
                        // Schedule Tolerance Section
                        settingsSectionCard(
                            title: "Schedule Tolerance",
                            icon: "clock.badge",
                            colors: [Color(red: 0.3, green: 0.6, blue: 1.0), Color(red: 0.2, green: 0.4, blue: 0.9)]
                        ) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Tolerance Window")
                                        .foregroundStyle(.white)
                                    Spacer()
                                    HStack(spacing: 2) {
                                        Image(systemName: "plus.minus")
                                            .font(.caption)
                                            .foregroundStyle(.cyan)
                                        Text("\(vm.settings.midpointToleranceMinutes) min")
                                            .foregroundStyle(.cyan)
                                            .fontWeight(.semibold)
                                    }
                                }
                                
                                Slider(
                                    value: Binding(
                                        get: { Double(vm.settings.midpointToleranceMinutes) },
                                        set: { newValue in
                                            var newSettings = vm.settings
                                            newSettings.midpointToleranceMinutes = Int(newValue)
                                            vm.updateSettings(newSettings)
                                        }
                                    ),
                                    in: 15...120,
                                    step: 15
                                )
                                .tint(.cyan)
                                
                                HStack {
                                    Text("15 min")
                                        .font(.caption2)
                                        .foregroundStyle(.white.opacity(0.6))
                                    Spacer()
                                    Text("120 min")
                                        .font(.caption2)
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                            }
                        }
                        
                        settingsSectionCard(
                            title: "Sleep Schedule",
                            icon: "calendar",
                            colors: [Color(red: 0.8, green: 0.3, blue: 1.0), Color(red: 0.7, green: 0.2, blue: 0.9)]
                        ) {
                            VStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Label("Target Bedtime", systemImage: "moon.fill")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.white)
                                    
                                    DatePicker("", selection: $targetBedtimeDate, displayedComponents: .hourAndMinute)
                                        .labelsHidden()
                                        .onChange(of: targetBedtimeDate) { oldValue, newValue in
                                            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                                            var newSettings = vm.settings
                                            newSettings.targetBedtime = components
                                            vm.updateSettings(newSettings)
                                        }
                                        .tint(.yellow)
                                }
                                .padding(10)
                                .background(Color.yellow.opacity(0.15))
                                .cornerRadius(8)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Label("Target Wake Time", systemImage: "sun.max.fill")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.white)
                                    
                                    DatePicker("", selection: $targetWakeDate, displayedComponents: .hourAndMinute)
                                        .labelsHidden()
                                        .onChange(of: targetWakeDate) { oldValue, newValue in
                                            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                                            var newSettings = vm.settings
                                            newSettings.targetWake = components
                                            vm.updateSettings(newSettings)
                                        }
                                        .tint(.orange)
                                }
                                .padding(10)
                                .background(Color.orange.opacity(0.15))
                                .cornerRadius(8)
                                
                                HStack {
                                    Image(systemName: "hourglass.tophalf.fill")
                                        .font(.callout)
                                        .foregroundStyle(.green)
                                    Text("Sleep Target")
                                        .foregroundStyle(.white)
                                    Spacer()
                                    Text(String(format: "%.1f hours", vm.settings.targetSleepHours))
                                        .foregroundStyle(.green)
                                        .fontWeight(.semibold)
                                }
                                .padding(10)
                                .background(Color.green.opacity(0.15))
                                .cornerRadius(8)
                            }
                        }
                        
                        settingsSectionCard(
                            title: "Notifications",
                            icon: "bell.badge.fill",
                            colors: [Color(red: 1.0, green: 0.3, blue: 0.5), Color(red: 0.9, green: 0.2, blue: 0.4)]
                        ) {
                            VStack(spacing: 12) {
                                Toggle(isOn: Binding(
                                    get: { vm.settings.remindersEnabled },
                                    set: { newValue in
                                        var newSettings = vm.settings
                                        newSettings.remindersEnabled = newValue
                                        vm.updateSettings(newSettings)
                                        if newValue {
                                            Task { await vm.requestNotificationPermission() }
                                        }
                                    }
                                )) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "bell.fill")
                                            .foregroundStyle(.pink)
                                        Text("Bedtime Reminders")
                                            .foregroundStyle(.white)
                                    }
                                }
                                .tint(.pink)
                                
                                if vm.settings.remindersEnabled {
                                    HStack(spacing: 8) {
                                        Image(systemName: "info.circle.fill")
                                            .foregroundStyle(.cyan)
                                            .font(.caption)
                                        Text("You'll receive a reminder 30 minutes before your target bedtime")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.8))
                                    }
                                    .padding(10)
                                    .background(Color.cyan.opacity(0.15))
                                    .cornerRadius(8)
                                }
                            }
                        }
                        
                        // Data Sync Section
                        settingsSectionCard(
                            title: "Data Sync",
                            icon: "arrow.triangle.2.circlepath",
                            colors: [Color(red: 0.2, green: 0.8, blue: 0.4), Color(red: 0.1, green: 0.7, blue: 0.3)]
                        ) {
                            VStack(spacing: 10) {
                                Button(action: {
                                    print("🔵 Refresh button tapped")
                                    isRefreshing = true
                                    Task {
                                        await vm.runAnchoredFetch()
                                        isRefreshing = false
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "arrow.clockwise.circle.fill")
                                            .foregroundStyle(.cyan)
                                        Text("Refresh Sleep Data")
                                            .foregroundStyle(.white)
                                        Spacer()
                                        if isRefreshing || vm.isLoading {
                                            ProgressView()
                                                .tint(.cyan)
                                        }
                                    }
                                    .padding(10)
                                    .background(Color.cyan.opacity(0.2))
                                    .cornerRadius(8)
                                }
                                .disabled(isRefreshing || vm.isLoading)
                                
                                Button(action: {
                                    print("🟠 Force Resync button tapped")
                                    isResyncing = true
                                    vm.forceFullResync()
                                    Task {
                                        try? await Task.sleep(nanoseconds: 2_000_000_000)
                                        isResyncing = false
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "arrow.2.squarepath")
                                            .foregroundStyle(.orange)
                                        Text("Force Full Resync")
                                            .foregroundStyle(.white)
                                        Spacer()
                                        if isResyncing || vm.isLoading {
                                            ProgressView()
                                                .tint(.orange)
                                        }
                                    }
                                    .padding(10)
                                    .background(Color.orange.opacity(0.2))
                                    .cornerRadius(8)
                                }
                                .disabled(isResyncing || vm.isLoading)
                                
                                Divider()
                                    .background(Color.white.opacity(0.2))
                                
                                if let lastUpdate = vm.lastUpdate {
                                    HStack {
                                        Image(systemName: "clock.fill")
                                            .foregroundStyle(.yellow)
                                        Text("Last Updated")
                                            .foregroundStyle(.white.opacity(0.8))
                                        Spacer()
                                        Text(lastUpdate, style: .relative)
                                            .foregroundStyle(.yellow)
                                            .fontWeight(.semibold)
                                    }
                                    .font(.subheadline)
                                    .padding(10)
                                    .background(Color.yellow.opacity(0.1))
                                    .cornerRadius(8)
                                }
                                
                                HStack {
                                    Image(systemName: "heart.fill")
                                        .foregroundStyle(vm.hkAuthorized ? .green : .red)
                                    Text("HealthKit Status")
                                        .foregroundStyle(.white)
                                    Spacer()
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(vm.hkAuthorized ? Color.green : Color.red)
                                            .frame(width: 8, height: 8)
                                        Text(vm.hkAuthorized ? "Connected" : "Not Connected")
                                            .foregroundStyle(vm.hkAuthorized ? .green : .red)
                                            .fontWeight(.semibold)
                                    }
                                }
                                .padding(10)
                                .background(vm.hkAuthorized ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                                .cornerRadius(8)
                                
                                if !vm.hkAuthorized {
                                    Button(action: {
                                        print("❤️ Connect to HealthKit tapped")
                                        vm.requestHKAuth()
                                    }) {
                                        HStack {
                                            Image(systemName: "heart.fill")
                                            Text("Connect to HealthKit")
                                                .frame(maxWidth: .infinity)
                                        }
                                        .foregroundStyle(.white)
                                        .padding(10)
                                        .background(
                                            LinearGradient(
                                                gradient: Gradient(colors: [.pink, .red]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .cornerRadius(8)
                                    }
                                }
                            }
                        }
                        
                        // Data Management Section
                        settingsSectionCard(
                            title: "Data Management",
                            icon: "square.and.arrow.up.fill",
                            colors: [Color(red: 1.0, green: 0.6, blue: 0.2), Color(red: 0.9, green: 0.5, blue: 0.1)]
                        ) {
                            VStack(spacing: 10) {
                                Button(action: {
                                    print("📤 Export button tapped")
                                    exportedCSV = vm.exportCSV()
                                    showingExport = true
                                }) {
                                    HStack {
                                        Image(systemName: "square.and.arrow.up.circle.fill")
                                            .foregroundStyle(.blue)
                                        Text("Export Sleep Data (CSV)")
                                            .foregroundStyle(.white)
                                        Spacer()
                                    }
                                    .padding(10)
                                    .background(Color.blue.opacity(0.2))
                                    .cornerRadius(8)
                                }
                                
                                Button(role: .destructive, action: {
                                    print("🗑️ Clear data button tapped")
                                    showingClearAlert = true
                                }) {
                                    HStack {
                                        Image(systemName: "trash.circle.fill")
                                        Text("Clear All Data")
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .foregroundStyle(.white)
                                    .padding(10)
                                    .background(Color.red.opacity(0.2))
                                    .cornerRadius(8)
                                }
                            }
                        }
                        
                        // About Section
                        settingsSectionCard(
                            title: "About",
                            icon: "info.circle.fill",
                            colors: [Color(red: 0.5, green: 0.3, blue: 1.0), Color(red: 0.4, green: 0.2, blue: 0.9)]
                        ) {
                            VStack(spacing: 10) {
                                NavigationLink(destination: InferredSleepView()) {
                                    HStack {
                                        Image(systemName: "sparkles")
                                            .foregroundStyle(.purple)
                                        Text("Inferred Sleep Data")
                                            .foregroundStyle(.white)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundStyle(.white.opacity(0.5))
                                    }
                                    .padding(10)
                                    .background(Color.purple.opacity(0.2))
                                    .cornerRadius(8)
                                }
                                

                                
                                Divider()
                                    .background(Color.white.opacity(0.2))
                                

                                if !vm.inferredCandidates.isEmpty {
                                    HStack {
                                        Image(systemName: "sparkles")
                                            .foregroundStyle(.orange)
                                        Text("Pending Candidates")
                                            .foregroundStyle(.white)
                                        Spacer()
                                        Text("\(vm.inferredCandidates.count)")
                                            .foregroundStyle(.orange)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(10)
                                    .background(Color.orange.opacity(0.1))
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                    .padding(12)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadDatesFromSettings()
            }
            .sheet(isPresented: $showingExport) {
                ShareSheet(activityItems: [exportedCSV])
            }
            .alert("Clear All Data?", isPresented: $showingClearAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) {
                    print("🗑️ User confirmed clear")
                    vm.clearAllData()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        Task {
                            await vm.runAnchoredFetch()
                        }
                    }
                }
            } message: {
                Text("This will remove all cached sleep data from the app. Your data in HealthKit will not be affected. This action cannot be undone.")
            }
        }
    }
    
    private func settingsSectionCard<Content: View>(
        title: String,
        icon: String,
        colors: [Color],
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(.white)
                
                Text(title)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                
                Spacer()
            }
            .padding(12)
            .background(
                LinearGradient(gradient: Gradient(colors: colors), startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(10)
            
            content()
        }
        .padding(12)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.2, green: 0.3, blue: 0.7),
                    Color(red: 0.15, green: 0.25, blue: 0.65)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
        
    private func loadDatesFromSettings() {
        if let hour = vm.settings.targetBedtime.hour,
           let minute = vm.settings.targetBedtime.minute {
            targetBedtimeDate = Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? Date()
        }
        
        if let hour = vm.settings.targetWake.hour,
           let minute = vm.settings.targetWake.minute {
            targetWakeDate = Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? Date()
        }
    }
}
