import SwiftUI
import SwiftData
import UserNotifications

struct ContentView: View {
    @State private var authManager = AuthManager()

    var body: some View {
        if authManager.isSignedIn {
            TabView {
                Tab("Workout", systemImage: "figure.strengthtraining.traditional") {
                    WorkoutTabView()
                }
                Tab("History", systemImage: "clock.arrow.circlepath") {
                    HistoryTabView()
                }
                Tab("Exercises", systemImage: "dumbbell") {
                    ExercisesTabView()
                }
                Tab("Settings", systemImage: "gearshape") {
                    SettingsView(authManager: authManager)
                }
            }
            .task {
                let center = UNUserNotificationCenter.current()
                _ = try? await center.requestAuthorization(options: [.alert, .sound])
            }
        } else {
            SignInView(authManager: authManager)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            Exercise.self,
            Routine.self,
            RoutineExercise.self,
            Workout.self,
            WorkoutExercise.self,
            ExerciseSet.self,
            PersonalRecord.self,
        ], inMemory: true)
}
