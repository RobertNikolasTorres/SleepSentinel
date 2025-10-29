import Foundation
//import Combine
//import SwiftUI

struct SleepNight: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var inBed: TimeInterval?
    var asleep: TimeInterval?
    var bedtime: Date?
    var wake: Date?
    var midpoint: Date?
    var efficiency: Double?
}

extension SleepNight {
    var sleepHours: Double? {
        guard let asleep = asleep else { return nil }
        return asleep / 3600.0
    }
    
    var sleepFormatted: String {
        guard let asleep = asleep else { return "n/a" }
        let hours = Int(asleep / 3600)
        let minutes = Int((asleep.truncatingRemainder(dividingBy: 3600)) / 60)
        return String(format: "%dh %02dm", hours, minutes)
    }
    
    var isComplete: Bool {
        return bedtime != nil && wake != nil && asleep != nil
    }
    
    var quality: SleepQuality {
        guard let efficiency = efficiency else { return .unknown }
        
        switch efficiency {
        case 85...100: return .excellent
        case 70..<85: return .good
        case 50..<70: return .fair
        default: return .poor
        }
    }
}

enum SleepQuality: String, Codable {
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"
    case unknown = "Unknown"
}
