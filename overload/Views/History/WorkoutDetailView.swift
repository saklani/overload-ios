import SwiftUI
import SwiftData

struct WorkoutDetailView: View {
    let workout: Workout

    private var sortedExercises: [WorkoutExercise] {
        (workout.exercises ?? []).sorted { $0.order < $1.order }
    }

    var body: some View {
        List {
            Section {
                LabeledContent("Date", value: workout.date, format: .dateTime.month().day().year())
                LabeledContent("Duration", value: formatDuration(workout.duration))
                if let routineName = workout.routine?.name {
                    LabeledContent("Routine", value: routineName)
                }
                LabeledContent("Total Volume", value: "\(String(format: "%.0f", totalVolume)) kg")
            }

            ForEach(sortedExercises) { we in
                Section(we.exercise?.name ?? "Exercise") {
                    let sortedSets = (we.sets ?? []).sorted { $0.setNumber < $1.setNumber }
                    ForEach(sortedSets) { set in
                        HStack {
                            Text("Set \(set.setNumber)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(set.weight, specifier: "%.1f") kg")
                            Text("×")
                                .foregroundStyle(.secondary)
                            Text("\(set.reps) reps")
                            if set.isPersonalRecord {
                                PRBadgeView()
                            }
                        }
                        .font(.body)
                    }
                }
            }
        }
        .navigationTitle(workout.routine?.name ?? "Workout")
    }

    private var totalVolume: Double {
        sortedExercises.reduce(0) { total, we in
            total + (we.sets ?? [])
                .filter(\.isCompleted)
                .reduce(0) { $0 + $1.weight * Double($1.reps) }
        }
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let hours = minutes / 60
        let remainingMinutes = minutes % 60
        if hours > 0 {
            return "\(hours)h \(remainingMinutes)m"
        }
        return "\(minutes)m"
    }
}

#Preview {
    NavigationStack {
        WorkoutDetailView(workout: Workout(date: .now, duration: 3720, isCompleted: true))
    }
    .modelContainer(previewContainer)
}
