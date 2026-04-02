import Foundation
import SwiftData

@Model
final class Exercise {
    @Attribute(.unique) var id: String
    var name: String
    var muscleGroup: String
    var equipment: String
    var category: String

    var workoutExercises: [WorkoutExercise]?
    var routineExercises: [RoutineExercise]?
    var personalRecords: [PersonalRecord]?

    init(id: String = "", name: String = "", muscleGroup: String = "", equipment: String = "", category: String = "") {
        self.id = id
        self.name = name
        self.muscleGroup = muscleGroup
        self.equipment = equipment
        self.category = category
    }
}
