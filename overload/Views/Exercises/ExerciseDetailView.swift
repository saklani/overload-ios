import SwiftUI
import SwiftData

struct ExerciseDetailView: View {
    let exercise: Exercise

    private var completedWorkoutExercises: [WorkoutExercise] {
        (exercise.workoutExercises ?? [])
            .filter { $0.workout?.isCompleted == true }
            .sorted { ($0.workout?.date ?? .distantPast) > ($1.workout?.date ?? .distantPast) }
    }

    private var personalRecords: [PersonalRecord] {
        (exercise.personalRecords ?? []).sorted { $0.type < $1.type }
    }

    private var hasProgress: Bool {
        !completedWorkoutExercises.isEmpty
    }

    var body: some View {
        List {
            Section("Info") {
                LabeledContent("Muscle Group", value: exercise.muscleGroup)
                LabeledContent("Equipment", value: exercise.equipment)
                LabeledContent("Category", value: exercise.category)
            }

            if !personalRecords.isEmpty {
                Section("Personal Records") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(personalRecords) { pr in
                            PRCardView(pr: pr)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            Section("History") {
                if !hasProgress {
                    Text("No history yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(completedWorkoutExercises) { we in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(we.workout?.date ?? .now, format: .dateTime.month().day().year())
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            let sortedSets = (we.sets ?? []).sorted { $0.setNumber < $1.setNumber }
                            ForEach(sortedSets) { set in
                                HStack {
                                    Text("Set \(set.setNumber)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .frame(width: 44, alignment: .leading)
                                    Text("\(set.weight, specifier: "%.1f") kg × \(set.reps)")
                                        .font(.body)
                                    if set.isPersonalRecord {
                                        PRBadgeView()
                                    }
                                }
                            }
                        }
                        .listRow()
                    }
                }
            }
        }
        .navigationTitle(exercise.name)
    }
}

struct PRCardView: View {
    let pr: PersonalRecord

    private var prType: PRType? {
        PRType(rawValue: pr.type)
    }

    private var formattedValue: String {
        guard let prType else { return "\(pr.value)" }
        switch prType {
        case .maxReps:
            return "\(Int(pr.value))"
        case .maxWeight, .oneRM:
            return String(format: "%.1f kg", pr.value)
        case .maxVolume:
            return String(format: "%.0f kg", pr.value)
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(prType?.displayName ?? pr.type)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(formattedValue)
                .font(.title3)
                .fontWeight(.bold)
            Text(pr.date, format: .dateTime.month().day())
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .card()
    }
}

#Preview("Exercise Detail") {
    NavigationStack {
        ExerciseDetailView(exercise: Exercise(id: "barbell_bench_press", name: "Barbell Bench Press", muscleGroup: "Chest", equipment: "Barbell", category: "Strength"))
    }
    .modelContainer(previewContainer)
}

#Preview("PR Card") {
    PRCardView(pr: PersonalRecord(type: PRType.maxWeight.rawValue, value: 82.5))
        .frame(width: 160)
        .modelContainer(previewContainer)
}
