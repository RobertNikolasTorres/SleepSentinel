import Foundation
//import Combine
//import SwiftUI

struct SleepSettings: Codable {
    var targetBedtime = DateComponents(hour: 23, minute: 0)
    var targetWake = DateComponents(hour: 7, minute: 0)
    var midpointToleranceMinutes = 45
    var remindersEnabled = false
    var hasCompletedOnboarding = false                       
}

extension SleepSettings {
    var bedtimeFormatted: String {
        guard let hour = targetBedtime.hour, let minute = targetBedtime.minute else {
            return "11:00 PM"
        }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let date = Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? Date()
        return formatter.string(from: date)
    }
    
    var wakeFormatted: String {
        guard let hour = targetWake.hour, let minute = targetWake.minute else {
            return "7:00 AM"
        }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let date = Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? Date()
        return formatter.string(from: date)
    }
    
    var targetSleepHours: Double {
        guard let bedHour = targetBedtime.hour,
              let bedMinute = targetBedtime.minute,
              let wakeHour = targetWake.hour,
              let wakeMinute = targetWake.minute else {
            return 8.0
        }
        
        var bedTimeMinutes = bedHour * 60 + bedMinute
        let wakeTimeMinutes = wakeHour * 60 + wakeMinute
        
        if wakeTimeMinutes < bedTimeMinutes {
            bedTimeMinutes -= 24 * 60
        }
        
        let totalMinutes = wakeTimeMinutes - bedTimeMinutes
        return Double(totalMinutes) / 60.0
    }
    
    var isValid: Bool {
        return targetBedtime.hour != nil &&
               targetBedtime.minute != nil &&
               targetWake.hour != nil &&
               targetWake.minute != nil
    }
}
