import Foundation
import SwiftData

enum PRType: String, CaseIterable, Codable {
    case oneRM
    case maxWeight
    case maxReps
    case maxVolume

    var displayName: String {
        switch self {
        case .oneRM: "Estimated 1RM"
        case .maxWeight: "Max Weight"
        case .maxReps: "Max Reps"
        case .maxVolume: "Max Volume"
        }
    }
}

@Model
final class PersonalRecord {
    var type: String
    var value: Double
    var date: Date

    var exercise: Exercise?

    init(type: String = PRType.oneRM.rawValue, value: Double = 0, date: Date = .now, exercise: Exercise? = nil) {
        self.type = type
        self.value = value
        self.date = date
        self.exercise = exercise
    }
}
