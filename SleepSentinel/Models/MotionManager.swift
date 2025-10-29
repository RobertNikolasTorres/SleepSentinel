import Foundation
import CoreMotion
//import Combine
//import SwiftUI

@MainActor
class MotionManager: ObservableObject {
    private let activityManager = CMMotionActivityManager()
    private let motionManager = CMMotionManager()
    
    @Published var inferredSleepCandidates: [InferredSleepCandidate] = []
    @Published var isMonitoring = false
    
    func requestAuthorization() {
        guard CMMotionActivityManager.isActivityAvailable() else {
            print("❌ Motion activity not available on this device")
            return
        }
        
        startMonitoring()
    }

    func startMonitoring() {
        guard CMMotionActivityManager.isActivityAvailable() else {
            print("❌ Motion activity not available")
            return
        }
        print("🏃 Starting motion monitoring...")
        isMonitoring = true
        activityManager.startActivityUpdates(to: .main) { [weak self] activity in
            guard let self = self, let activity = activity else { return }
            self.processActivity(activity)
        }
    }
    
    func stopMonitoring() {
        print("⏸️ Stopping motion monitoring")
        activityManager.stopActivityUpdates()
        isMonitoring = false
    }
    
    private func processActivity(_ activity: CMMotionActivity) {
        if activity.stationary {
            detectPotentialSleepOnset(at: activity.startDate)
        }
        
        if activity.walking || activity.running {
            detectPotentialWake(at: activity.startDate)
        }
    }
    
    private func detectPotentialSleepOnset(at date: Date) {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        
        guard (hour >= 20 || hour <= 4) else { return }
        
        let existingCandidate = inferredSleepCandidates.first { candidate in
            candidate.type == .sleepOnset &&
            abs(candidate.timestamp.timeIntervalSince(date)) < 1800 // Within 30 minutes
        }
        
        guard existingCandidate == nil else { return }
        
        print("😴 Detected potential sleep onset at \(date)")
        
        let candidate = InferredSleepCandidate(
            id: UUID(),
            timestamp: date,
            type: .sleepOnset,
            confidence: 0.7,
            source: .motionActivity
        )
        
        inferredSleepCandidates.append(candidate)
        cleanOldCandidates()
    }

    private func detectPotentialWake(at date: Date) {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        
        guard (hour >= 4 && hour <= 11) else { return }
        
        let existingCandidate = inferredSleepCandidates.first { candidate in
            candidate.type == .wake &&
            abs(candidate.timestamp.timeIntervalSince(date)) < 1800 
        }
        
        guard existingCandidate == nil else { return }
        
        print("☀️ Detected potential wake at \(date)")
        
        let candidate = InferredSleepCandidate(
            id: UUID(),
            timestamp: date,
            type: .wake,
            confidence: 0.7,
            source: .motionActivity
        )
        
        inferredSleepCandidates.append(candidate)
        cleanOldCandidates()
    }
    
    func queryHistoricalMotion(from startDate: Date, to endDate: Date, completion: @escaping ([InferredSleepCandidate]) -> Void) {
        guard CMMotionActivityManager.isActivityAvailable() else {
            completion([])
            return
        }
        
        print("🔍 Querying historical motion from \(startDate) to \(endDate)")
        
        activityManager.queryActivityStarting(from: startDate, to: endDate, to: .main) { activities, error in
            if let error = error {
                print("❌ Error querying motion: \(error.localizedDescription)")
                completion([])
                return
            }
            
            guard let activities = activities else {
                completion([])
                return
            }
            
            print("✅ Found \(activities.count) motion activities")
            
            var candidates: [InferredSleepCandidate] = []
            
            for activity in activities {
                if activity.stationary {
                    let hour = Calendar.current.component(.hour, from: activity.startDate)
                    if (hour >= 20 || hour <= 4) {
                        candidates.append(InferredSleepCandidate(
                            id: UUID(),
                            timestamp: activity.startDate,
                            type: .sleepOnset,
                            confidence: activity.confidence.rawValue >= 2 ? 0.8 : 0.6,
                            source: .motionActivity
                        ))
                    }
                }
                
                if (activity.walking || activity.running) {
                    let hour = Calendar.current.component(.hour, from: activity.startDate)
                    if (hour >= 4 && hour <= 11) {
                        candidates.append(InferredSleepCandidate(
                            id: UUID(),
                            timestamp: activity.startDate,
                            type: .wake,
                            confidence: activity.confidence.rawValue >= 2 ? 0.8 : 0.6,
                            source: .motionActivity
                        ))
                    }
                }
            }
            
            completion(candidates)
        }
    }

    private func cleanOldCandidates() {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        inferredSleepCandidates.removeAll { $0.timestamp < weekAgo }
    }
    
    func cleanup() {
        stopMonitoring()
    }
}

struct InferredSleepCandidate: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let type: SleepEventType
    let confidence: Double 
    let source: InferenceSource
    var userAccepted: Bool = false
    var userRejected: Bool = false
    
    enum SleepEventType: String, Codable {
        case sleepOnset = "Sleep Onset"
        case wake = "Wake"
    }
    
    enum InferenceSource: String, Codable {
        case motionActivity = "Motion Activity"
        case deviceMotion = "Device Motion"
        case pattern = "Pattern Analysis"
    }
}
