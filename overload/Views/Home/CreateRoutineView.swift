import SwiftUI
import SwiftData

struct CreateRoutineView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var exerciseEntries: [RoutineExerciseEntry] = []
    @State private var showExercisePicker = false

    struct RoutineExerciseEntry: Identifiable {
        let id = UUID()
        var exercise: Exercise
        var defaultSets: Int = 3
        var defaultReps: Int = 10
        var defaultWeight: Double = 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Routine name", text: $name)
                }

                Section("Exercises") {
                    ForEach($exerciseEntries) { $entry in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(entry.exercise.name)
                                .font(.headline)

                            HStack {
                                AppIntField(label: "Sets", value: $entry.defaultSets)
                                AppIntField(label: "Reps", value: $entry.defaultReps)
                                AppNumberField(label: "Weight", value: $entry.defaultWeight, unit: "kg")
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { offsets in
                        exerciseEntries.remove(atOffsets: offsets)
                    }
                    .onMove { from, to in
                        exerciseEntries.move(fromOffsets: from, toOffset: to)
                    }

                    Button {
                        showExercisePicker = true
                    } label: {
                        Label("Add Exercise", systemImage: "plus.circle")
                    }
                }
            }
            .navigationTitle("New Routine")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveRoutine()
                    }
                    .disabled(name.isEmpty || exerciseEntries.isEmpty)
                }
            }
            .sheet(isPresented: $showExercisePicker) {
                ExercisePickerView { exercise in
                    exerciseEntries.append(RoutineExerciseEntry(exercise: exercise))
                }
            }
        }
    }

    private func saveRoutine() {
        let routine = Routine(name: name)
        modelContext.insert(routine)

        for (i, entry) in exerciseEntries.enumerated() {
            let re = RoutineExercise(
                order: i,
                defaultSets: entry.defaultSets,
                defaultReps: entry.defaultReps,
                defaultWeight: entry.defaultWeight,
                exercise: entry.exercise
            )
            routine.exercises = (routine.exercises ?? []) + [re]
            modelContext.insert(re)
        }

        dismiss()
    }
}

#Preview {
    CreateRoutineView()
        .modelContainer(previewContainer)
}
