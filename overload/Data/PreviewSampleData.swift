import SwiftData
import Foundation

@MainActor
let previewContainer: ModelContainer = {
    let schema = Schema([
        Exercise.self,
        Routine.self,
        RoutineExercise.self,
        Workout.self,
        WorkoutExercise.self,
        ExerciseSet.self,
        PersonalRecord.self,
    ])
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [config])
    let context = container.mainContext

    // Sample exercises
    let benchPress = Exercise(id: "barbell_bench_press", name: "Barbell Bench Press", muscleGroup: "Chest", equipment: "Barbell", category: "Strength")
    let squat = Exercise(id: "barbell_back_squat", name: "Barbell Back Squat", muscleGroup: "Legs", equipment: "Barbell", category: "Strength")
    let deadlift = Exercise(id: "conventional_deadlift", name: "Conventional Deadlift", muscleGroup: "Back", equipment: "Barbell", category: "Strength")
    let ohp = Exercise(id: "overhead_press", name: "Overhead Press", muscleGroup: "Shoulders", equipment: "Barbell", category: "Strength")
    let curl = Exercise(id: "barbell_curl", name: "Barbell Curl", muscleGroup: "Arms", equipment: "Barbell", category: "Strength")
    let latPulldown = Exercise(id: "lat_pulldown", name: "Lat Pulldown", muscleGroup: "Back", equipment: "Cable", category: "Strength")

    for exercise in [benchPress, squat, deadlift, ohp, curl, latPulldown] {
        context.insert(exercise)
    }

    // Sample routine
    let routine = Routine(name: "Push Day")
    context.insert(routine)

    let re1 = RoutineExercise(order: 0, defaultSets: 4, defaultReps: 8, defaultWeight: 80, exercise: benchPress)
    let re2 = RoutineExercise(order: 1, defaultSets: 3, defaultReps: 10, defaultWeight: 50, exercise: ohp)
    routine.exercises = [re1, re2]
    context.insert(re1)
    context.insert(re2)

    // Sample completed workout
    let completedWorkout = Workout(
        date: Calendar.current.date(byAdding: .day, value: -2, to: .now)!,
        duration: 3720,
        isCompleted: true,
        routine: routine
    )
    context.insert(completedWorkout)

    let we1 = WorkoutExercise(order: 0, exercise: benchPress)
    completedWorkout.exercises = [we1]
    context.insert(we1)

    let set1 = ExerciseSet(setNumber: 1, weight: 80, reps: 8, isCompleted: true)
    let set2 = ExerciseSet(setNumber: 2, weight: 82.5, reps: 6, isCompleted: true, isPersonalRecord: true)
    let set3 = ExerciseSet(setNumber: 3, weight: 80, reps: 7, isCompleted: true)
    we1.sets = [set1, set2, set3]
    context.insert(set1)
    context.insert(set2)
    context.insert(set3)

    // Sample PR
    let pr1 = PersonalRecord(type: PRType.maxWeight.rawValue, value: 82.5, date: completedWorkout.date, exercise: benchPress)
    let pr2 = PersonalRecord(type: PRType.oneRM.rawValue, value: 99.0, date: completedWorkout.date, exercise: benchPress)
    let pr3 = PersonalRecord(type: PRType.maxReps.rawValue, value: 8, date: completedWorkout.date, exercise: benchPress)
    let pr4 = PersonalRecord(type: PRType.maxVolume.rawValue, value: 1735, date: completedWorkout.date, exercise: benchPress)
    context.insert(pr1)
    context.insert(pr2)
    context.insert(pr3)
    context.insert(pr4)

    // Sample in-progress workout
    let activeWorkout = Workout(date: .now, isCompleted: false)
    context.insert(activeWorkout)

    let we2 = WorkoutExercise(order: 0, exercise: squat)
    activeWorkout.exercises = [we2]
    context.insert(we2)

    let aSet1 = ExerciseSet(setNumber: 1, weight: 100, reps: 5, isCompleted: true)
    let aSet2 = ExerciseSet(setNumber: 2, weight: 100, reps: 5)
    let aSet3 = ExerciseSet(setNumber: 3, weight: 100, reps: 5)
    we2.sets = [aSet1, aSet2, aSet3]
    context.insert(aSet1)
    context.insert(aSet2)
    context.insert(aSet3)

    return container
}()
