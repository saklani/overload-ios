import SwiftUI
import SwiftData

@main
struct overloadApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Exercise.self,
            Routine.self,
            RoutineExercise.self,
            Workout.self,
            WorkoutExercise.self,
            ExerciseSet.self,
            PersonalRecord.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    let context = sharedModelContainer.mainContext
                    ExerciseLoader.importIfNeeded(context: context)
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
