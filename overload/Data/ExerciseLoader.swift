import Foundation
import SwiftData

struct ExerciseLoader {
    struct ExerciseJSON: Codable {
        let id: String
        let name: String
        let muscleGroup: String
        let equipment: String
        let category: String
    }

    static func importIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<Exercise>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        if count > 0 { return }

        guard let url = Bundle.main.url(forResource: "exercises", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let exercises = try? JSONDecoder().decode([ExerciseJSON].self, from: data) else {
            return
        }

        for e in exercises {
            let exercise = Exercise(
                id: e.id,
                name: e.name,
                muscleGroup: e.muscleGroup,
                equipment: e.equipment,
                category: e.category
            )
            context.insert(exercise)
        }

        try? context.save()
    }
}
