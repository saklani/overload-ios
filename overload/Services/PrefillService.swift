import Foundation
import SwiftData

struct PrefillService {
    static func lastPerformance(for exercise: Exercise?, in context: ModelContext) -> [(weight: Double, reps: Int)]? {
        guard let exercise else { return nil }

        var descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { $0.isCompleted },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 50

        let workouts = (try? context.fetch(descriptor)) ?? []
        for workout in workouts {
            if let we = workout.exercises?.first(where: { $0.exercise?.id == exercise.id }) {
                guard let sets = we.sets, !sets.isEmpty else { continue }
                return sets
                    .sorted { $0.setNumber < $1.setNumber }
                    .map { (weight: $0.weight, reps: $0.reps) }
            }
        }
        return nil
    }
}
