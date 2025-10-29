import SwiftUI
import Charts
import Combine
import Foundation

struct TrendsView: View {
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
                        if !vm.nights.isEmpty {
                            sleepStatsOverview
                            durationChart
                            midpointChart
                            consistencyMetrics
                        } else {
                            emptyStateView
                        }
                    }
                    .padding(12)
                }
            }
            .navigationTitle("Sleep Trends")
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("No Trend Data Yet")
                .font(.title3.bold())
                .foregroundStyle(.gray)
            
            Text("Sleep data will appear here as you track your sleep")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.6))
        .cornerRadius(16)
    }
    
    private var sleepStatsOverview: some View {
        VStack(spacing: 12) {
            HStack {
                Text("30-Day Overview")
                    .font(.headline.bold())
                    .foregroundStyle(.gray)
                
                Image(systemName: "chart.bar.fill")
                    .font(.headline)
                    .foregroundStyle(.blue)
                
                Spacer()
            }
            
            HStack(spacing: 12) {
                statCard(
                    title: "Avg Sleep",
                    value: averageSleep(),
                    unit: "hrs",
                    icon: "zzz.circle.fill",
                    colors: [Color(red: 0.3, green: 0.6, blue: 1.0), Color(red: 0.2, green: 0.4, blue: 0.9)]
                )
                
                statCard(
                    title: "Max Sleep",
                    value: maxSleep(),
                    unit: "hrs",
                    icon: "star.fill",
                    colors: [Color(red: 1.0, green: 0.7, blue: 0.2), Color(red: 0.9, green: 0.6, blue: 0.1)]
                )
                
                statCard(
                    title: "Min Sleep",
                    value: minSleep(),
                    unit: "hrs",
                    icon: "moon.zzz.fill",
                    colors: [Color(red: 0.8, green: 0.3, blue: 1.0), Color(red: 0.7, green: 0.2, blue: 0.9)]
                )
            }
        }
    }
    
    private func statCard(title: String, value: String, unit: String, icon: String, colors: [Color]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(.white)
                
                Spacer()
            }
            .frame(height: 24)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(gradient: Gradient(colors: colors), startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(6)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .center, spacing: 2) {
                    Text(value)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text(unit)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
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
        .cornerRadius(10)
    }
        
    private var durationChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sleep Duration")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text("Last 30 days")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chart.bar.fill")
                    .font(.title3)
                    .foregroundStyle(.cyan)
            }
            .padding(12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.3, green: 0.6, blue: 1.0),
                        Color(red: 0.2, green: 0.4, blue: 0.9)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(10)
            
            Chart(Array(vm.nights.prefix(30).reversed())) { night in
                BarMark(
                    x: .value("Date", night.date, unit: .day),
                    y: .value("Hours", (night.asleep ?? 0) / 3600.0)
                )
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            sleepQualityColor((night.asleep ?? 0) / 3600.0).opacity(0.8),
                            sleepQualityColor((night.asleep ?? 0) / 3600.0)
                        ]),
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
                .cornerRadius(4)
            }
            .frame(height: 240)
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 4, 8, 12])
            }
            .chartXAxis {
                AxisMarks(format: .dateTime.month().day())
            }
            .padding(.horizontal, 8)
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
    
    private var midpointChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sleep Midpoint")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text("Sleep timing patterns")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "clock.fill")
                    .font(.title3)
                    .foregroundStyle(.yellow)
            }
            .padding(12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.8, green: 0.3, blue: 1.0),
                        Color(red: 0.7, green: 0.2, blue: 0.9)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(10)
            
            Chart(Array(vm.nights.prefix(30).reversed()).filter { $0.midpoint != nil }) { night in
                LineMark(
                    x: .value("Date", night.date, unit: .day),
                    y: .value("Hour", midpointHour(night.midpoint!))
                )
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.purple, .pink]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .lineStyle(StrokeStyle(lineWidth: 3))
                .interpolationMethod(.catmullRom)
                
                PointMark(
                    x: .value("Date", night.date, unit: .day),
                    y: .value("Hour", midpointHour(night.midpoint!))
                )
                .foregroundStyle(.white)
                .symbolSize(40)
            }
            .frame(height: 240)
            .chartYScale(domain: 0...24)
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 6, 12, 18, 24])
            }
            .chartXAxis {
                AxisMarks(format: .dateTime.month().day())
            }
            .padding(.horizontal, 8)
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
    
    private var consistencyMetrics: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Consistency Analysis")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.green)
            }
            .padding(12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.2, green: 0.8, blue: 0.4),
                        Color(red: 0.1, green: 0.7, blue: 0.3)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(10)
            
            HStack(spacing: 12) {
                consistencyStatBox(
                    title: "Std Dev",
                    value: stdDeviation(),
                    unit: "h",
                    icon: "chart.line.uptrend.xyaxis"
                )
                
                consistencyStatBox(
                    title: "Regularity",
                    value: regularityIndex(),
                    unit: "%",
                    icon: "target"
                )
            }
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
    
    private func consistencyStatBox(title: String, value: String, unit: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(.white)
                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                Spacer()
            }
            
            HStack(alignment: .center, spacing: 2) {
                Text(value)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.white.opacity(0.1))
        .cornerRadius(8)
    }

    private func midpointHour(_ date: Date) -> Double {
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        return Double(components.hour ?? 0) + Double(components.minute ?? 0) / 60.0
    }
    
    private func sleepQualityColor(_ hours: Double) -> Color {
        switch hours {
        case 8...24: return Color(red: 0.2, green: 0.8, blue: 0.4)  // Green
        case 7..<8: return Color(red: 0.3, green: 0.6, blue: 1.0)   // Blue
        case 6..<7: return Color(red: 1.0, green: 0.7, blue: 0.2)   // Orange
        default: return Color(red: 1.0, green: 0.2, blue: 0.2)      // Red
        }
    }
    
    private func averageSleep() -> String {
        let recent = Array(vm.nights.prefix(30))
        guard !recent.isEmpty else { return "n/a" }
        
        let sleepTimes = recent.compactMap { $0.asleep }
        guard !sleepTimes.isEmpty else { return "n/a" }
        
        let avg = sleepTimes.reduce(0, +) / Double(sleepTimes.count)
        let avgHours = avg / 3600.0
        
        guard avgHours.isFinite && avgHours >= 0 && avgHours <= 24 else { return "n/a" }
        
        return String(format: "%.1f", avgHours)
    }
    
    private func maxSleep() -> String {
        let recent = Array(vm.nights.prefix(30))
        guard !recent.isEmpty else { return "n/a" }
        
        let sleepTimes = recent.compactMap { $0.asleep }
        guard !sleepTimes.isEmpty else { return "n/a" }
        
        let maxTime = sleepTimes.max() ?? 0
        let maxHours = maxTime / 3600.0
        
        return String(format: "%.1f", maxHours)
    }
    
    private func minSleep() -> String {
        let recent = Array(vm.nights.prefix(30))
        guard !recent.isEmpty else { return "n/a" }
        
        let sleepTimes = recent.compactMap { $0.asleep }
        guard !sleepTimes.isEmpty else { return "n/a" }
        
        let minTime = sleepTimes.min() ?? 0
        let minHours = minTime / 3600.0
        
        return String(format: "%.1f", minHours)
    }
    
    private func stdDeviation() -> String {
        guard let stdDev = vm.getMidpointStdDev() else { return "n/a" }
        return String(format: "%.2f", stdDev)
    }
    
    private func regularityIndex() -> String {
        guard let regularity = vm.getRegularityIndex() else { return "n/a" }
        return String(format: "%.0f", regularity)
    }
}
