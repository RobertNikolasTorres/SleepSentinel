import SwiftUI

struct TimelineView: View {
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
                    VStack(spacing: 16) {
                        if !vm.nights.isEmpty {
                            VStack(spacing: 12) {
                                ForEach(Array(vm.nights.prefix(14))) { night in
                                    timelineBar(night)
                                }
                            }
                            .padding(12)
                        } else {
                            VStack(spacing: 16) {
                                Image(systemName: "moon.zzz")
                                    .font(.system(size: 48))
                                    .foregroundStyle(
                                        LinearGradient(
                                            gradient: Gradient(colors: [.blue, .purple]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                
                                Text("No Timeline Data")
                                    .font(.headline)
                                    .foregroundStyle(.gray)
                                
                                Text("Your sleep timeline will appear here")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(40)
                        }
                    }
                    .padding(12)
                }
            }
            .navigationTitle("Sleep Timeline")
        }
    }
    
    
    private func timelineBar(_ night: SleepNight) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(night.date, style: .date)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text("Sleep Schedule")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }
                
                Spacer()
                
                Image(systemName: "calendar")
                    .font(.system(size: 18))
                    .foregroundStyle(.cyan)
            }
            
            VStack(spacing: 10) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background bar (total 24 hours)
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 40)
                        
                        // Sleep bar with gradient
                        if let bedtime = night.bedtime, let wake = night.wake {
                            let startOffset = timeToOffset(bedtime, in: geometry.size.width)
                            let width = duration(from: bedtime, to: wake, in: geometry.size.width)
                            
                            VStack {
                                HStack {
                                    Image(systemName: "zzz.circle.fill")
                                        .font(.caption)
                                        .foregroundStyle(.white)
                                    Text(timeString(bedtime) + " - " + timeString(wake))
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
                                
                                Spacer()
                            }
                            .frame(height: 40)
                            .frame(width: width)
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
                            .cornerRadius(8)
                            .offset(x: startOffset)
                        }
                    }
                }
                .frame(height: 40)
                
                HStack(spacing: 0) {
                    Text("8 PM")
                        .font(.caption2.bold())
                        .foregroundStyle(.gray)
                    
                    Spacer()
                    
                    Text("12 AM")
                        .font(.caption2.bold())
                        .foregroundStyle(.gray)
                    
                    Spacer()
                    
                    Text("4 AM")
                        .font(.caption2.bold())
                        .foregroundStyle(.gray)
                    
                    Spacer()
                    
                    Text("8 AM")
                        .font(.caption2.bold())
                        .foregroundStyle(.gray)
                }
            }
            
            if let bedtime = night.bedtime, let wake = night.wake {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bedtime")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                        HStack(spacing: 4) {
                            Image(systemName: "moon.fill")
                                .font(.caption)
                            Text(timeString(bedtime))
                                .font(.caption.bold())
                        }
                        .foregroundStyle(.yellow)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color.yellow.opacity(0.2))
                    .cornerRadius(8)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Wake Time")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                        HStack(spacing: 4) {
                            Image(systemName: "sun.max.fill")
                                .font(.caption)
                            Text(timeString(wake))
                                .font(.caption.bold())
                        }
                        .foregroundStyle(.orange)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color.orange.opacity(0.2))
                    .cornerRadius(8)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Duration")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                        HStack(spacing: 4) {
                            Image(systemName: "hourglass.tophalf.fill")
                                .font(.caption)
                            Text(String(format: "%.1f", wake.timeIntervalSince(bedtime) / 3600.0) + "h")
                                .font(.caption.bold())
                        }
                        .foregroundStyle(.cyan)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color.cyan.opacity(0.2))
                    .cornerRadius(8)
                }
            }
        }
        .padding(14)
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
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    private func timeToOffset(_ date: Date, in width: CGFloat) -> CGFloat {
        let hour = Calendar.current.component(.hour, from: date)
        let minute = Calendar.current.component(.minute, from: date)
        
        var adjustedHour = hour
        if hour < 12 {
            adjustedHour += 24
        }
        
        let hoursSince8PM = Double(adjustedHour - 20) + Double(minute) / 60.0
        
        return width * CGFloat(hoursSince8PM / 12.0)
    }
    
    private func duration(from start: Date, to end: Date, in width: CGFloat) -> CGFloat {
        let durationHours = end.timeIntervalSince(start) / 3600.0
        return width * CGFloat(durationHours / 12.0)
    }
    
    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
