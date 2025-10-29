import SwiftUI
import Foundation

struct DashboardView: View {
    @EnvironmentObject var vm: SleepVM
    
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
                    VStack(spacing: 20) {
                        // Loading spinner
                        if vm.isLoading {
                            HStack(spacing: 12) {
                                ProgressView()
                                    .tint(.blue)
                                Text("Loading Sleep Data...")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                        }
                        
                        if let lastNight = vm.nights.first {
                            lastNightCard(lastNight)
                        } else if !vm.isLoading {
                            emptyStateCard
                        }
                        
                        if !vm.nights.isEmpty {
                            metricsGrid
                            quickAccessCards
                            recentNightsList
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Sleep Dashboard")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await vm.runAnchoredFetch() }
                    } label: {
                        Image(systemName: vm.isLoading ? "arrow.clockwise.circle.fill" : "arrow.clockwise.circle")
                            .font(.system(size: 18))
                            .symbolEffect(.rotate, isActive: vm.isLoading)
                            .foregroundStyle(.blue)
                    }
                    .disabled(vm.isLoading)
                }
            }
            .refreshable {
                await vm.runAnchoredFetch()
            }
        }
    }
        
    private func lastNightCard(_ night: SleepNight) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Last Night")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                    Text(night.date, style: .date)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                }
                
                Spacer()
                
                qualityBadge(night.quality)
            }
            
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "zzz.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.yellow)
                        Text(formatDuration(night.asleep))
                            .font(.system(size: 42, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    
                    Text("hours asleep")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                    
                    if let bedtime = night.bedtime, let wake = night.wake {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                                .font(.caption)
                                .foregroundStyle(.cyan)
                            Text("\(bedtime, style: .time) - \(wake, style: .time)")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                        }
                        .padding(6)
                        .background(Color.cyan.opacity(0.2))
                        .cornerRadius(6)
                        .padding(.top, 4)
                    }
                }
                
                Spacer()
                
                if let efficiency = night.efficiency {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.2), lineWidth: 6)
                            
                            Circle()
                                .trim(from: 0, to: efficiency / 100)
                                .stroke(
                                    LinearGradient(
                                        gradient: Gradient(colors: [efficiencyColor(efficiency), efficiencyColor(efficiency).opacity(0.6)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))
                                .animation(.easeInOut(duration: 0.5), value: efficiency)
                        }
                        .frame(width: 76, height: 76)
                        .overlay {
                            VStack(spacing: 2) {
                                Text("\(Int(efficiency))")
                                    .font(.title2.bold())
                                    .foregroundStyle(.white)
                                Text("%")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                        }
                        
                        Text("Efficiency")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    }
                }
            }
            
            if let deviation = vm.getMidpointDeviation(night) {
                HStack(spacing: 8) {
                    Image(systemName: vm.isOnSchedule(night) ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(vm.isOnSchedule(night) ? .green : .orange)
                    
                    Text(scheduleStatusText(deviation: deviation, isOnSchedule: vm.isOnSchedule(night)))
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                    
                    Spacer()
                }
                .padding(10)
                .background(Color(vm.isOnSchedule(night) ? .green : .orange).opacity(0.2))
                .cornerRadius(8)
                .padding(.top, 4)
            }
        }
        .padding(14)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.2, green: 0.3, blue: 0.75),
                    Color(red: 0.15, green: 0.25, blue: 0.7)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 4)
    }
    
    private func qualityBadge(_ quality: SleepQuality) -> some View {
        VStack(spacing: 2) {
            Image(systemName: qualityIcon(quality))
                .font(.title3)
                .foregroundStyle(qualityColor(quality))
            
            Text(quality.rawValue)
                .font(.caption.bold())
                .foregroundStyle(qualityColor(quality))
        }
        .frame(width: 60, height: 60)
        .background(qualityColor(quality).opacity(0.15))
        .cornerRadius(12)
    }
    
    private func qualityIcon(_ quality: SleepQuality) -> String {
        switch quality {
        case .excellent: return "star.fill"
        case .good: return "moon.stars.fill"
        case .fair: return "moon.fill"
        case .poor: return "moon.zzz.fill"
        case .unknown: return "questionmark.circle.fill"
        }
    }
    
    private func qualityColor(_ quality: SleepQuality) -> Color {
        switch quality {
        case .excellent: return .green
        case .good: return .blue
        case .fair: return .orange
        case .poor: return .red
        case .unknown: return .gray
        }
    }
    
    private func scheduleStatusText(deviation: Int, isOnSchedule: Bool) -> String {
        if isOnSchedule {
            return "✓ On Schedule"
        } else if deviation > 0 {
            return "Later by \(abs(deviation)) min"
        } else {
            return "Earlier by \(abs(deviation)) min"
        }
    }
        
    private var emptyStateCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "bed.double.fill")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("No Sleep Data Yet")
                .font(.title3.bold())
                .foregroundStyle(.gray)
            
            Text("Sleep data from Apple Health will appear here automatically")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            
            if !vm.hkAuthorized {
                Button(action: {
                    vm.requestHKAuth()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "heart.fill")
                        Text("Grant Health Access")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(.white)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [.pink, .red]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(10)
                }
                .padding(.top, 8)
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.6))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private var metricsGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Sleep Metrics")
                    .font(.headline.bold())
                    .foregroundStyle(.gray)
                
                Image(systemName: "chart.bar.fill")
                    .font(.headline)
                    .foregroundStyle(.blue)
                
                Spacer()
            }
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                metricCard(
                    "Consistency",
                    value: vm.getMidpointStdDev().map { String(format: "±%.1fh", $0) } ?? "n/a",
                    icon: "clock.badge",
                    colors: [Color(red: 0.3, green: 0.6, blue: 1.0), Color(red: 0.2, green: 0.4, blue: 0.9)]
                )
                
                metricCard(
                    "Social Jetlag",
                    value: vm.getSocialJetlag().map { String(format: "%.1fh", $0) } ?? "n/a",
                    icon: "calendar.badge.clock",
                    colors: [Color(red: 0.8, green: 0.3, blue: 1.0), Color(red: 0.7, green: 0.2, blue: 0.9)]
                )
                
                metricCard(
                    "Regularity",
                    value: vm.getRegularityIndex().map { String(format: "%.0f%%", $0) } ?? "n/a",
                    icon: "checkmark.circle.fill",
                    colors: [Color(red: 0.2, green: 0.8, blue: 0.4), Color(red: 0.1, green: 0.7, blue: 0.3)]
                )
                
                metricCard(
                    "Avg Sleep",
                    value: averageSleep() + "h",
                    icon: "moon.stars.fill",
                    colors: [Color(red: 1.0, green: 0.7, blue: 0.2), Color(red: 0.9, green: 0.6, blue: 0.1)]
                )
            }
        }
    }
    
    private func metricCard(_ title: String, value: String, icon: String, colors: [Color]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(.white)
                
                Spacer()
            }
            .frame(height: 28)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(gradient: Gradient(colors: colors), startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(8)
            
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(.white)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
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
        .cornerRadius(12)
    }
        
    private var recentNightsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Nights")
                    .font(.headline.bold())
                    .foregroundStyle(.gray)
                
                Image(systemName: "calendar")
                    .font(.headline)
                    .foregroundStyle(.cyan)
                
                Spacer()
            }
            
            ForEach(Array(vm.nights.prefix(7))) { night in
                NavigationLink(destination: NightDetailView(night: night)) {
                    nightRow(night)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private func nightRow(_ night: SleepNight) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(night.date, style: .date)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                
                if let bedtime = night.bedtime, let wake = night.wake {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .font(.caption)
                        Text("\(bedtime, style: .time) - \(wake, style: .time)")
                            .font(.caption)
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                if let asleep = night.asleep {
                    HStack(spacing: 4) {
                        Image(systemName: "zzz.circle.fill")
                            .font(.callout)
                            .foregroundStyle(.yellow)
                        
                        Text(formatDuration(asleep))
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                    }
                }
                
                if let efficiency = night.efficiency {
                    HStack(spacing: 4) {
                        Image(systemName: "bolt.fill")
                            .font(.caption)
                        
                        Text("\(Int(efficiency))%")
                            .font(.caption.bold())
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(efficiencyColor(efficiency).opacity(0.3))
                    .foregroundStyle(efficiencyColor(efficiency))
                    .cornerRadius(6)
                }
            }
            
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(12)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.22, green: 0.32, blue: 0.72),
                    Color(red: 0.17, green: 0.27, blue: 0.67)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(10)
    }
    
    private var quickAccessCards: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Quick Access")
                    .font(.headline.bold())
                    .foregroundStyle(.gray)
                
                Image(systemName: "bolt.fill")
                    .font(.headline)
                    .foregroundStyle(.yellow)
                
                Spacer()
            }
            
            NavigationLink(destination: WeeklySummaryView()) {
                quickAccessCard(
                    icon: "calendar.badge.clock",
                    title: "Weekly Summary",
                    colors: [Color(red: 0.3, green: 0.7, blue: 1.0), Color(red: 0.2, green: 0.5, blue: 0.9)]
                )
            }
        }
    }
    
    private func quickAccessCard(icon: String, title: String, colors: [Color]) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(Color.white.opacity(0.2))
                .cornerRadius(8)
            
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(12)
        .background(
            LinearGradient(gradient: Gradient(colors: colors), startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(12)
    }
        
    private func formatDuration(_ interval: TimeInterval?) -> String {
        guard let interval = interval else { return "n/a" }
        let hours = Int(interval / 3600)
        let minutes = Int((interval.truncatingRemainder(dividingBy: 3600)) / 60)
        return String(format: "%d:%02d", hours, minutes)
    }
    
    private func efficiencyColor(_ efficiency: Double) -> Color {
        switch efficiency {
        case 85...100: return .green
        case 70..<85: return .blue
        case 50..<70: return .orange
        default: return .red
        }
    }
    
    private func averageSleep() -> String {
        let recent = Array(vm.nights.prefix(7))
        guard !recent.isEmpty else { return "n/a" }
        
        let sleepTimes = recent.compactMap { $0.asleep }
        guard !sleepTimes.isEmpty else { return "n/a" }
        
        let avg = sleepTimes.reduce(0, +) / Double(sleepTimes.count)
        let avgHours = avg / 3600.0
        
        guard avgHours.isFinite && avgHours >= 0 && avgHours <= 24 else { return "n/a" }
        
        return String(format: "%.1f", avgHours)
    }
}
