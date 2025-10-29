import SwiftUI

struct NightDetailView: View {
    let night: SleepNight
    @EnvironmentObject var vm: SleepVM
    
    var body: some View {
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
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Sleep Night")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.8))
                                Text(night.date, style: .date)
                                    .font(.title.bold())
                                    .foregroundStyle(.white)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "moon.stars.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(.yellow)
                        }
                    }
                    .padding(16)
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
                    
                    // Main sleep info card
                    if let bedtime = night.bedtime, let wake = night.wake {
                        VStack(spacing: 14) {
                            HStack {
                                Text("Sleep Timeline")
                                    .font(.headline.bold())
                                    .foregroundStyle(.white)
                                
                                Spacer()
                                
                                Image(systemName: "clock.circle.fill")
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
                            
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "moon.fill")
                                            .font(.title3)
                                            .foregroundStyle(.yellow)
                                        Text("Bedtime")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.8))
                                    }
                                    Text(bedtime, style: .time)
                                        .font(.title2.bold())
                                        .foregroundStyle(.white)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(Color.yellow.opacity(0.2))
                                .cornerRadius(10)
                                
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.cyan.opacity(0.7))
                                
                                VStack(alignment: .trailing, spacing: 8) {
                                    HStack(spacing: 6) {
                                        Text("Wake Time")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.8))
                                        Image(systemName: "sun.max.fill")
                                            .font(.title3)
                                            .foregroundStyle(.orange)
                                    }
                                    Text(wake, style: .time)
                                        .font(.title2.bold())
                                        .foregroundStyle(.white)
                                }
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(12)
                                .background(Color.orange.opacity(0.2))
                                .cornerRadius(10)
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
                    
                    // Sleep Metrics Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Sleep Metrics")
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                            
                            Spacer()
                            
                            Image(systemName: "chart.bar.fill")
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
                        
                        VStack(spacing: 10) {
                            if night.asleep != nil {
                                metricRow(
                                    title: "Time Asleep",
                                    value: night.sleepFormatted,
                                    icon: "zzz.circle.fill",
                                    colors: [Color(red: 0.3, green: 0.6, blue: 1.0), Color(red: 0.2, green: 0.4, blue: 0.9)]
                                )
                            }
                            
                            if let inBed = night.inBed {
                                let hours = inBed / 3600.0
                                metricRow(
                                    title: "Time in Bed",
                                    value: String(format: "%.1fh", hours),
                                    icon: "bed.double.fill",
                                    colors: [Color(red: 0.8, green: 0.3, blue: 1.0), Color(red: 0.7, green: 0.2, blue: 0.9)]
                                )
                            }
                            
                            if let efficiency = night.efficiency {
                                metricRow(
                                    title: "Sleep Efficiency",
                                    value: "\(Int(efficiency))%",
                                    icon: "bolt.fill",
                                    colors: [Color(red: 1.0, green: 0.7, blue: 0.2), Color(red: 0.9, green: 0.6, blue: 0.1)]
                                )
                            }
                            
                            if let midpoint = night.midpoint {
                                metricRow(
                                    title: "Sleep Midpoint",
                                    value: midpoint.formatted(date: .omitted, time: .shortened),
                                    icon: "clock.circle.fill",
                                    colors: [Color(red: 0.2, green: 0.8, blue: 0.4), Color(red: 0.1, green: 0.7, blue: 0.3)]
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
                    
                    // Schedule Status
                    if let deviation = vm.getMidpointDeviation(night) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Schedule Status")
                                    .font(.headline.bold())
                                    .foregroundStyle(.white)
                                
                                Spacer()
                                
                                Image(systemName: vm.isOnSchedule(night) ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(vm.isOnSchedule(night) ? .green : .orange)
                            }
                            .padding(12)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: vm.isOnSchedule(night) ?
                                        [Color(red: 0.2, green: 0.8, blue: 0.4), Color(red: 0.1, green: 0.7, blue: 0.3)] :
                                        [Color(red: 1.0, green: 0.5, blue: 0.2), Color(red: 0.9, green: 0.4, blue: 0.1)]
                                    ),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(10)
                            
                            HStack(spacing: 12) {
                                Image(systemName: vm.isOnSchedule(night) ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.white)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(vm.isOnSchedule(night) ? "On Schedule" : "Off Schedule")
                                        .font(.headline.bold())
                                        .foregroundStyle(.white)
                                    
                                    if !vm.isOnSchedule(night) {
                                        Text("Deviation: \(abs(deviation)) minutes")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.8))
                                    } else {
                                        Text("Your sleep is within tolerance")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.8))
                                    }
                                }
                                
                                Spacer()
                            }
                            .padding(12)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(10)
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
                    
                    Spacer()
                        .frame(height: 20)
                }
                .padding(12)
            }
        }
        .navigationTitle("Sleep Details")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func metricRow(title: String, value: String, icon: String, colors: [Color]) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .center, spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(.white)
            }
            .frame(width: 40, height: 40)
            .background(
                LinearGradient(gradient: Gradient(colors: colors), startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                Text(value)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
            }
            
            Spacer()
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
}
