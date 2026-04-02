import Foundation
import SwiftData

@Model
final class Workout {
    var date: Date
    var duration: TimeInterval
    var isCompleted: Bool
    var notes: String

    @Relationship(deleteRule: .cascade) var exercises: [WorkoutExercise]?
    var routine: Routine?

    init(date: Date = .now, duration: TimeInterval = 0, isCompleted: Bool = false, notes: String = "", exercises: [WorkoutExercise] = [], routine: Routine? = nil) {
        self.date = date
        self.duration = duration
        self.isCompleted = isCompleted
        self.notes = notes
        self.exercises = exercises
        self.routine = routine
    }
}
