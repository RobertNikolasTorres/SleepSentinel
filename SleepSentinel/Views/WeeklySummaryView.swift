import SwiftUI
import Charts

struct WeeklySummaryView: View {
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
                    VStack(spacing: 18) {
                        if vm.nights.isEmpty {
                            emptyStateView
                        } else {
                            weekComparisonHeader
                            metricsComparison
                            qualityTrendChart
                            dayByDayComparison
                            bestWorstNights
                        }
                    }
                    .padding(12)
                }
            }
            .navigationTitle("Weekly Summary")
        }
    }
        
    private var weekComparisonHeader: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.cyan)
                        Text("This Week")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                    }
                    Text(weekDateRange(offset: 0))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "arrow.left.arrow.right")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.6))
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 6) {
                    HStack(spacing: 6) {
                        Text("Last Week")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                        Image(systemName: "calendar.circle")
                            .font(.title3)
                            .foregroundStyle(.purple)
                    }
                    Text(weekDateRange(offset: -7))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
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
            .cornerRadius(12)
        }
    }
        
    private var metricsComparison: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Key Metrics")
                    .font(.headline.bold())
                    .foregroundStyle(.gray)
                
                Image(systemName: "chart.bar.fill")
                    .font(.headline)
                    .foregroundStyle(.blue)
                
                Spacer()
            }
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                comparisonCard(
                    title: "Avg Sleep",
                    thisWeek: getWeeklyAverage(offset: 0),
                    lastWeek: getWeeklyAverage(offset: -7),
                    format: "%.1fh",
                    icon: "zzz.circle.fill",
                    colors: [Color(red: 0.3, green: 0.6, blue: 1.0), Color(red: 0.2, green: 0.4, blue: 0.9)],
                    higherIsBetter: true
                )
                
                comparisonCard(
                    title: "Avg Efficiency",
                    thisWeek: getWeeklyEfficiency(offset: 0),
                    lastWeek: getWeeklyEfficiency(offset: -7),
                    format: "%.0f%%",
                    icon: "bolt.fill",
                    colors: [Color(red: 1.0, green: 0.7, blue: 0.2), Color(red: 0.9, green: 0.6, blue: 0.1)],
                    higherIsBetter: true
                )
                
                comparisonCard(
                    title: "Consistency",
                    thisWeek: getWeeklyConsistency(offset: 0),
                    lastWeek: getWeeklyConsistency(offset: -7),
                    format: "±%.1fh",
                    icon: "clock.badge.fill",
                    colors: [Color(red: 0.8, green: 0.3, blue: 1.0), Color(red: 0.7, green: 0.2, blue: 0.9)],
                    higherIsBetter: false
                )
                
                comparisonCard(
                    title: "On Schedule",
                    thisWeek: getWeeklyRegularity(offset: 0),
                    lastWeek: getWeeklyRegularity(offset: -7),
                    format: "%.0f%%",
                    icon: "checkmark.circle.fill",
                    colors: [Color(red: 0.2, green: 0.8, blue: 0.4), Color(red: 0.1, green: 0.7, blue: 0.3)],
                    higherIsBetter: true
                )
            }
        }
    }
    
    private func comparisonCard(
        title: String,
        thisWeek: Double?,
        lastWeek: Double?,
        format: String,
        icon: String,
        colors: [Color],
        higherIsBetter: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(.white)
            }
            .frame(height: 28)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(gradient: Gradient(colors: colors), startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(8)
            
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.8))
            
            if let thisWeek = thisWeek {
                HStack(alignment: .top, spacing: 4) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(format: format, thisWeek))
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        Text("This week")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    if let lastWeek = lastWeek {
                        let change = thisWeek - lastWeek
                        let isImprovement = higherIsBetter ? change > 0 : change < 0
                        let icon = change > 0 ? "arrow.up.right" : change < 0 ? "arrow.down.right" : "minus"
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            HStack(spacing: 2) {
                                Image(systemName: icon)
                                    .font(.caption2.bold())
                                    .foregroundStyle(.white)
                                Text(String(format: format, abs(change)))
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                            }
                            .padding(4)
                            .background(
                                isImprovement ? Color.green.opacity(0.3) : change == 0 ? Color.gray.opacity(0.2) : Color.red.opacity(0.3)
                            )
                            .cornerRadius(4)
                            
                            Text("vs last week")
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.6))
                        }
                    }
                }
            } else {
                Text("n/a")
                    .font(.title2.bold())
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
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
        
    private var qualityTrendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Sleep Quality Trend")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text("14-day pattern analysis")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.title3)
                    .foregroundStyle(.blue)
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
            
            let twoWeeks = Array(vm.nights.prefix(14).reversed())
            
            Chart(twoWeeks) { night in
                if let efficiency = night.efficiency {
                    LineMark(
                        x: .value("Date", night.date),
                        y: .value("Efficiency", efficiency)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.cyan, .blue]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .lineStyle(StrokeStyle(lineWidth: 3))
                    .interpolationMethod(.catmullRom)
                    
                    AreaMark(
                        x: .value("Date", night.date),
                        y: .value("Efficiency", efficiency)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.blue.opacity(0.4), .blue.opacity(0.1)]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                    
                    PointMark(
                        x: .value("Date", night.date),
                        y: .value("Efficiency", efficiency)
                    )
                    .foregroundStyle(.white)
                    .symbolSize(36)
                }
            }
            .frame(height: 240)
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 25, 50, 75, 100])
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
        
    private var dayByDayComparison: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Day by Day")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                
                Spacer()
                
                Image(systemName: "calendar")
                    .font(.headline)
                    .foregroundStyle(.cyan)
            }
            .padding(12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.2, green: 0.5, blue: 0.8),
                        Color(red: 0.15, green: 0.4, blue: 0.75)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(10)
            
            VStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { dayOffset in
                    let thisWeekNight = getNight(daysAgo: dayOffset)
                    let lastWeekNight = getNight(daysAgo: dayOffset + 7)
                    
                    dayComparisonRow(
                        dayName: dayName(daysAgo: dayOffset),
                        thisWeek: thisWeekNight,
                        lastWeek: lastWeekNight
                    )
                }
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
    
    private func dayComparisonRow(dayName: String, thisWeek: SleepNight?, lastWeek: SleepNight?) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(dayName)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
            }
            .frame(width: 50, alignment: .leading)
            
            if let thisWeek = thisWeek, let asleep = thisWeek.asleep {
                HStack(spacing: 4) {
                    Image(systemName: "moon.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                    Text(formatHours(asleep))
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(6)
                .background(Color.yellow.opacity(0.2))
                .cornerRadius(6)
            } else {
                Text("-")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.4))
                    .frame(maxWidth: .infinity)
            }
            
            Image(systemName: "arrow.left.arrow.right")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.5))
            
            if let lastWeek = lastWeek, let asleep = lastWeek.asleep {
                HStack(spacing: 4) {
                    Image(systemName: "moon.fill")
                        .font(.caption)
                        .foregroundStyle(.purple)
                    Text(formatHours(asleep))
                        .font(.subheadline.bold())
                        .foregroundStyle(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(6)
                .background(Color.purple.opacity(0.2))
                .cornerRadius(6)
            } else {
                Text("-")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.4))
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(8)
        .background(Color.white.opacity(0.08))
        .cornerRadius(8)
    }
    
    private var bestWorstNights: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("This Week's Highlights")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                
                Spacer()
                
                Image(systemName: "star.fill")
                    .font(.headline)
                    .foregroundStyle(.yellow)
            }
            .padding(12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 1.0, green: 0.7, blue: 0.2),
                        Color(red: 0.9, green: 0.6, blue: 0.1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(10)
            
            let thisWeekNights = getWeekNights(offset: 0)
            
            if let best = thisWeekNights.max(by: { ($0.asleep ?? 0) < ($1.asleep ?? 0) }) {
                highlightCard(
                    title: "Best Night",
                    night: best,
                    icon: "star.fill",
                    color: .green,
                    colors: [Color(red: 0.2, green: 0.8, blue: 0.4), Color(red: 0.1, green: 0.7, blue: 0.3)]
                )
            }
            
            if let worst = thisWeekNights.min(by: { ($0.asleep ?? 0) < ($1.asleep ?? 0) }) {
                highlightCard(
                    title: "Needs Improvement",
                    night: worst,
                    icon: "moon.zzz.fill",
                    color: .orange,
                    colors: [Color(red: 1.0, green: 0.5, blue: 0.2), Color(red: 0.9, green: 0.4, blue: 0.1)]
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
    
    private func highlightCard(
        title: String,
        night: SleepNight,
        icon: String,
        color: Color,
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
            .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.7))
                
                Text(night.date, style: .date)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                
                if let asleep = night.asleep {
                    HStack(spacing: 4) {
                        Image(systemName: "zzz.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                        Text(formatHours(asleep))
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                    }
                }
            }
            
            Spacer()
            
            if let efficiency = night.efficiency {
                VStack(alignment: .center, spacing: 2) {
                    Text("\(Int(efficiency))")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("%")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                    Text("Efficiency")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .frame(width: 50)
                .padding(8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.08))
        .cornerRadius(10)
    }
        
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("No Weekly Data Yet")
                .font(.title3.bold())
                .foregroundStyle(.gray)
            
            Text("Weekly summaries will appear once you have at least a week of sleep data")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.6))
        .cornerRadius(16)
    }
        
    private func weekDateRange(offset: Int) -> String {
        let calendar = Calendar.current
        let today = Date()
        let startOfWeek = calendar.date(byAdding: .day, value: offset, to: today)!
        let endOfWeek = calendar.date(byAdding: .day, value: offset + 6, to: today)!
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        
        return "\(formatter.string(from: startOfWeek)) - \(formatter.string(from: endOfWeek))"
    }
    
    private func getWeekNights(offset: Int) -> [SleepNight] {
        let calendar = Calendar.current
        let today = Date()
        let startDate = calendar.date(byAdding: .day, value: offset, to: today)!
        let endDate = calendar.date(byAdding: .day, value: offset + 7, to: today)!
        
        return vm.nights.filter { $0.date >= startDate && $0.date < endDate }
    }
    
    private func getWeeklyAverage(offset: Int) -> Double? {
        let nights = getWeekNights(offset: offset)
        let sleepTimes = nights.compactMap { $0.asleep }
        guard !sleepTimes.isEmpty else { return nil }
        return sleepTimes.reduce(0, +) / Double(sleepTimes.count) / 3600.0
    }
    
    private func getWeeklyEfficiency(offset: Int) -> Double? {
        let nights = getWeekNights(offset: offset)
        let efficiencies = nights.compactMap { $0.efficiency }
        guard !efficiencies.isEmpty else { return nil }
        return efficiencies.reduce(0, +) / Double(efficiencies.count)
    }
    
    private func getWeeklyConsistency(offset: Int) -> Double? {
        let nights = getWeekNights(offset: offset)
        let midpoints = nights.compactMap { $0.midpoint?.timeIntervalSince1970 }
        guard midpoints.count >= 3 else { return nil }
        
        let mean = midpoints.reduce(0, +) / Double(midpoints.count)
        let variance = midpoints.map { pow($0 - mean, 2) }.reduce(0, +) / Double(midpoints.count)
        return sqrt(variance) / 3600.0
    }
    
    private func getWeeklyRegularity(offset: Int) -> Double? {
        let nights = getWeekNights(offset: offset)
        guard !nights.isEmpty else { return nil }
        
        let onSchedule = nights.filter { vm.isOnSchedule($0) }.count
        return (Double(onSchedule) / Double(nights.count)) * 100
    }
    
    private func getNight(daysAgo: Int) -> SleepNight? {
        let calendar = Calendar.current
        let targetDate = calendar.date(byAdding: .day, value: -daysAgo, to: Date())!
        let targetDayStart = calendar.startOfDay(for: targetDate)
        
        return vm.nights.first { calendar.startOfDay(for: $0.date) == targetDayStart }
    }
    
    private func dayName(daysAgo: Int) -> String {
        let calendar = Calendar.current
        let date = calendar.date(byAdding: .day, value: -daysAgo, to: Date())!
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    private func formatHours(_ interval: TimeInterval) -> String {
        let hours = interval / 3600.0
        return String(format: "%.1fh", hours)
    }
}
