import Foundation
import SwiftData

@Model
final class RoutineExercise {
    var order: Int
    var defaultSets: Int
    var defaultReps: Int
    var defaultWeight: Double

    var exercise: Exercise?
    @Relationship(inverse: \Routine.exercises) var routine: Routine?

    init(order: Int = 0, defaultSets: Int = 3, defaultReps: Int = 10, defaultWeight: Double = 0, exercise: Exercise? = nil) {
        self.order = order
        self.defaultSets = defaultSets
        self.defaultReps = defaultReps
        self.defaultWeight = defaultWeight
        self.exercise = exercise
    }
}
