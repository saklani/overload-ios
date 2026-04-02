import Foundation
import SwiftData

@Model
final class Routine {
    var name: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade) var exercises: [RoutineExercise]?

    init(name: String = "", createdAt: Date = .now, exercises: [RoutineExercise] = []) {
        self.name = name
        self.createdAt = createdAt
        self.exercises = exercises
    }
}
