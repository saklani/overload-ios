import SwiftUI
import SwiftData

struct RoutineDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var routine: Routine

    @State private var isEditing = false
    @State private var showExercisePicker = false

    private var sortedExercises: [RoutineExercise] {
        (routine.exercises ?? []).sorted { $0.order < $1.order }
    }

    var body: some View {
        List {
            Section("Exercises") {
                ForEach(sortedExercises) { re in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(re.exercise?.name ?? "Unknown")
                            .font(.headline)
                        HStack(spacing: 16) {
                            Label("\(re.defaultSets) sets", systemImage: "number")
                            Label("\(re.defaultReps) reps", systemImage: "arrow.counterclockwise")
                            if re.defaultWeight > 0 {
                                Label("\(re.defaultWeight, specifier: "%.1f") kg", systemImage: "scalemass")
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                }
                .onDelete { offsets in
                    let sorted = sortedExercises
                    for index in offsets {
                        modelContext.delete(sorted[index])
                    }
                }

                if isEditing {
                    Button {
                        showExercisePicker = true
                    } label: {
                        Label("Add Exercise", systemImage: "plus.circle")
                    }
                }
            }
        }
        .navigationTitle(routine.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(isEditing ? "Done" : "Edit") {
                    isEditing.toggle()
                }
            }
        }
        .environment(\.editMode, .constant(isEditing ? .active : .inactive))
        .sheet(isPresented: $showExercisePicker) {
            ExercisePickerView { exercise in
                let nextOrder = routine.exercises?.count ?? 0
                let re = RoutineExercise(order: nextOrder, exercise: exercise)
                routine.exercises = (routine.exercises ?? []) + [re]
                modelContext.insert(re)
            }
        }
    }
}

#Preview {
    @Previewable @State var routine = Routine(name: "Push Day")
    NavigationStack {
        RoutineDetailView(routine: routine)
    }
    .modelContainer(previewContainer)
}
