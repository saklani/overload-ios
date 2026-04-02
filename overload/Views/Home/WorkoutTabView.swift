import SwiftUI
import SwiftData

struct WorkoutTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Workout> { !$0.isCompleted }) private var activeWorkouts: [Workout]
    @Query(sort: \Routine.createdAt, order: .reverse) private var routines: [Routine]
    @State private var showCreateRoutine = false

    private var activeWorkout: Workout? { activeWorkouts.first }

    var body: some View {
        NavigationStack {
            if let workout = activeWorkout {
                ActiveWorkoutView(workout: workout)
            } else {
                List {
                    Section {
                        Button {
                            startEmptyWorkout()
                        } label: {
                            Label("Start Empty Workout", systemImage: "plus.circle.fill")
                        }
                        .buttonStyle(.appPrimary)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .listRowBackground(Color.clear)
                    }

                    Section("Routines") {
                        ForEach(routines) { routine in
                            RoutineCardRow(routine: routine) {
                                startWorkoutFromRoutine(routine)
                            }
                        }
                        .onDelete(perform: deleteRoutines)

                        Button {
                            showCreateRoutine = true
                        } label: {
                            Label("Add Routine", systemImage: "plus.circle")
                        }
                    }
                }
                .navigationTitle("Workout")
                .sheet(isPresented: $showCreateRoutine) {
                    CreateRoutineView()
                }
            }
        }
    }

    private func startEmptyWorkout() {
        let workout = Workout()
        modelContext.insert(workout)
    }

    private func startWorkoutFromRoutine(_ routine: Routine) {
        let workout = Workout(routine: routine)
        modelContext.insert(workout)

        let routineExercises = (routine.exercises ?? []).sorted { $0.order < $1.order }
        for re in routineExercises {
            let we = WorkoutExercise(order: re.order, exercise: re.exercise)
            workout.exercises = (workout.exercises ?? []) + [we]
            modelContext.insert(we)

            let prefilled = PrefillService.lastPerformance(for: re.exercise, in: modelContext)
            let sets: [(weight: Double, reps: Int)]
            if let prefilled {
                sets = prefilled
            } else {
                sets = (0..<re.defaultSets).map { _ in (weight: re.defaultWeight, reps: re.defaultReps) }
            }

            for (i, setData) in sets.enumerated() {
                let set = ExerciseSet(setNumber: i + 1, weight: setData.weight, reps: setData.reps)
                we.sets = (we.sets ?? []) + [set]
                modelContext.insert(set)
            }
        }
    }

    private func deleteRoutines(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(routines[index])
        }
    }
}

struct RoutineCardRow: View {
    let routine: Routine
    let onStart: () -> Void

    var body: some View {
        NavigationLink {
            RoutineDetailView(routine: routine)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(routine.name)
                        .font(.headline)
                    Text("\(routine.exercises?.count ?? 0) exercises")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    onStart()
                } label: {
                    Image(systemName: "play.fill")
                        .font(.body)
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.accentColor, in: Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    WorkoutTabView()
        .modelContainer(previewContainer)
}
