import SwiftUI
import SwiftData

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var workout: Workout
    @State private var showExercisePicker = false
    @State private var showCancelConfirmation = false
    @State private var restTimer = RestTimerManager()
    @State private var previousData: [String: [(weight: Double, reps: Int)]] = [:]

    private var sortedExercises: [WorkoutExercise] {
        (workout.exercises ?? []).sorted { $0.order < $1.order }
    }

    var body: some View {
        List {
            ForEach(sortedExercises) { workoutExercise in
                Section {
                    let sortedSets = (workoutExercise.sets ?? []).sorted { $0.setNumber < $1.setNumber }
                    let exerciseID = workoutExercise.exercise?.id ?? ""
                    let prev = previousData[exerciseID]

                    SetHeaderRow()
                        .listRowSeparator(.hidden)

                    ForEach(sortedSets) { set in
                        let idx = set.setNumber - 1
                        SetRowView(
                            set: set,
                            previousWeight: prev.flatMap { idx < $0.count ? $0[idx].weight : nil },
                            previousReps: prev.flatMap { idx < $0.count ? $0[idx].reps : nil },
                            onComplete: { restTimer.start() }
                        )
                    }

                    Button {
                        addSet(to: workoutExercise)
                    } label: {
                        Label("Add Set", systemImage: "plus.circle")
                            .font(.subheadline)
                    }
                } header: {
                    HStack {
                        Text(workoutExercise.exercise?.name ?? "Exercise")
                            .font(.headline)
                        Spacer()
                        Button {
                            removeExercise(workoutExercise)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Section {
                Button {
                    showExercisePicker = true
                } label: {
                    Label("Add Exercise", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle(workout.routine?.name ?? "Workout")
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    let elapsed = timeline.date.timeIntervalSince(workout.date)
                    Text(formatDuration(elapsed))
                        .monospacedDigit()
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    showCancelConfirmation = true
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button("Finish") {
                    finishWorkout()
                }
                .fontWeight(.semibold)
            }
        }
        .sheet(isPresented: $showExercisePicker) {
            ExercisePickerView { exercise in
                addExercise(exercise)
            }
        }
        .confirmationDialog("Cancel Workout?", isPresented: $showCancelConfirmation, titleVisibility: .visible) {
            Button("Discard Workout", role: .destructive) {
                cancelWorkout()
            }
            Button("Keep Training", role: .cancel) {}
        } message: {
            Text("This will discard all progress in this workout.")
        }
        .overlay(alignment: .bottom) {
            if restTimer.isRunning {
                RestTimerView(timer: restTimer)
                    .padding()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut, value: restTimer.isRunning)
        .onAppear {
            loadPreviousData()
        }
    }

    private func loadPreviousData() {
        for we in sortedExercises {
            guard let exercise = we.exercise else { continue }
            if previousData[exercise.id] == nil {
                if let prev = PrefillService.lastPerformance(for: exercise, in: modelContext) {
                    previousData[exercise.id] = prev
                }
            }
        }
    }

    private func addExercise(_ exercise: Exercise) {
        let nextOrder = (workout.exercises?.count ?? 0)
        let we = WorkoutExercise(order: nextOrder, exercise: exercise)
        workout.exercises = (workout.exercises ?? []) + [we]
        modelContext.insert(we)

        let prefilled = PrefillService.lastPerformance(for: exercise, in: modelContext)

        // Store previous data so the "Previous" column always shows last workout's values
        if let prefilled {
            previousData[exercise.id] = prefilled
        }

        let setData: [(weight: Double, reps: Int)]
        if let prefilled {
            setData = prefilled
        } else {
            setData = (0..<3).map { _ in (weight: 0, reps: 0) }
        }

        for (i, data) in setData.enumerated() {
            let set = ExerciseSet(setNumber: i + 1, weight: data.weight, reps: data.reps)
            we.sets = (we.sets ?? []) + [set]
            modelContext.insert(set)
        }
    }

    private func addSet(to workoutExercise: WorkoutExercise) {
        let nextNumber = (workoutExercise.sets?.count ?? 0) + 1
        let lastSet = workoutExercise.sets?.sorted(by: { $0.setNumber < $1.setNumber }).last
        let set = ExerciseSet(
            setNumber: nextNumber,
            weight: lastSet?.weight ?? 0,
            reps: lastSet?.reps ?? 0
        )
        workoutExercise.sets = (workoutExercise.sets ?? []) + [set]
        modelContext.insert(set)
    }

    private func removeExercise(_ workoutExercise: WorkoutExercise) {
        modelContext.delete(workoutExercise)
    }

    private func finishWorkout() {
        workout.isCompleted = true
        workout.duration = Date.now.timeIntervalSince(workout.date)
        PRDetectionService.detectAndSavePRs(for: workout, in: modelContext)
        restTimer.stop()
    }

    private func cancelWorkout() {
        restTimer.stop()
        modelContext.delete(workout)
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let totalSeconds = Int(duration)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    @Previewable @State var workout = Workout(date: .now)
    NavigationStack {
        ActiveWorkoutView(workout: workout)
    }
    .modelContainer(previewContainer)
}
