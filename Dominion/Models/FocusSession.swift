//
//  FocusSession.swift
//  Dominion
//
//  SwiftData model for focus sessions
//

import Foundation
import SwiftData

enum SessionStatus: String, Codable {
    case completed = "Completed"
    case failed = "Failed"
}

enum SessionTag: String, Codable, CaseIterable {
    case highROI = "High ROI"
    case mediumROI = "Medium ROI"
    case lowROI = "Low ROI"
    case deepWork = "Deep Work"
    case learning = "Learning"

    var multiplier: Double {
        switch self {
        case .highROI: return 2.0
        case .mediumROI: return 1.5
        case .lowROI: return 1.0
        case .deepWork: return 2.5
        case .learning: return 1.8
        }
    }
}

@Model
final class FocusSession {
    var id: UUID
    var startTime: Date
    var endTime: Date
    var durationMinutes: Int
    var statusRaw: String
    var earnedAsset: Int
    var tagRaw: String

    var status: SessionStatus {
        get { SessionStatus(rawValue: statusRaw) ?? .failed }
        set { statusRaw = newValue.rawValue }
    }

    var tag: SessionTag {
        get { SessionTag(rawValue: tagRaw) ?? .lowROI }
        set { tagRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        startTime: Date = Date(),
        endTime: Date = Date(),
        durationMinutes: Int = 0,
        status: SessionStatus = .failed,
        earnedAsset: Int = 0,
        tag: SessionTag = .lowROI
    ) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.durationMinutes = durationMinutes
        self.statusRaw = status.rawValue
        self.earnedAsset = earnedAsset
        self.tagRaw = tag.rawValue
    }

    // Calculate potential earnings based on duration and tag multiplier
    static func calculateEarnings(minutes: Int, tag: SessionTag) -> Int {
        let baseRate = 10 // 10 coins per minute
        return Int(Double(minutes * baseRate) * tag.multiplier)
    }
}
