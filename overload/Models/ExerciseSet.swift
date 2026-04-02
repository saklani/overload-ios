import Foundation
import SwiftData

@Model
final class ExerciseSet {
    var setNumber: Int
    var weight: Double
    var reps: Int
    var isCompleted: Bool
    var isPersonalRecord: Bool

    @Relationship(inverse: \WorkoutExercise.sets) var workoutExercise: WorkoutExercise?

    init(setNumber: Int = 0, weight: Double = 0, reps: Int = 0, isCompleted: Bool = false, isPersonalRecord: Bool = false) {
        self.setNumber = setNumber
        self.weight = weight
        self.reps = reps
        self.isCompleted = isCompleted
        self.isPersonalRecord = isPersonalRecord
    }
}
