import Foundation
import SwiftData

@Model
final class WorkoutExercise {
    var order: Int

    var exercise: Exercise?
    @Relationship(inverse: \Workout.exercises) var workout: Workout?
    @Relationship(deleteRule: .cascade) var sets: [ExerciseSet]?

    init(order: Int = 0, exercise: Exercise? = nil, sets: [ExerciseSet] = []) {
        self.order = order
        self.exercise = exercise
        self.sets = sets
    }
}
