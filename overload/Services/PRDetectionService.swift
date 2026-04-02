import Foundation
import SwiftData

struct PRDetectionService {
    static func detectAndSavePRs(for workout: Workout, in context: ModelContext) {
        guard let workoutExercises = workout.exercises else { return }

        for we in workoutExercises {
            guard let exercise = we.exercise,
                  let sets = we.sets?.filter({ $0.isCompleted }),
                  !sets.isEmpty else { continue }

            let metrics: [(PRType, Double)] = [
                (.maxWeight, sets.map(\.weight).max() ?? 0),
                (.maxReps, Double(sets.map(\.reps).max() ?? 0)),
                (.maxVolume, sets.reduce(0.0) { $0 + $1.weight * Double($1.reps) }),
                (.oneRM, sets.map { estimatedOneRM(weight: $0.weight, reps: $0.reps) }.max() ?? 0),
            ]

            for (prType, newValue) in metrics {
                guard newValue > 0 else { continue }

                let typeRaw = prType.rawValue
                let exerciseID = exercise.persistentModelID

                var descriptor = FetchDescriptor<PersonalRecord>(
                    predicate: #Predicate<PersonalRecord> { pr in
                        pr.type == typeRaw
                    }
                )
                descriptor.fetchLimit = 100

                let allPRs = (try? context.fetch(descriptor)) ?? []
                let existingPR = allPRs.first { $0.exercise?.persistentModelID == exerciseID }

                if let existing = existingPR {
                    if newValue > existing.value {
                        existing.value = newValue
                        existing.date = workout.date
                        flagPRSets(sets: sets, prType: prType, value: newValue)
                    }
                } else {
                    let pr = PersonalRecord(type: typeRaw, value: newValue, date: workout.date, exercise: exercise)
                    context.insert(pr)
                    flagPRSets(sets: sets, prType: prType, value: newValue)
                }
            }
        }
    }

    static func estimatedOneRM(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return weight * (1 + Double(reps) / 30.0)
    }

    private static func flagPRSets(sets: [ExerciseSet], prType: PRType, value: Double) {
        switch prType {
        case .maxWeight:
            sets.first(where: { $0.weight == value })?.isPersonalRecord = true
        case .maxReps:
            sets.first(where: { $0.reps == Int(value) })?.isPersonalRecord = true
        case .oneRM:
            sets.first(where: { estimatedOneRM(weight: $0.weight, reps: $0.reps) == value })?.isPersonalRecord = true
        case .maxVolume:
            break
        }
    }
}
