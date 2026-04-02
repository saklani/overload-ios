import SwiftUI
import SwiftData

struct HistoryTabView: View {
    @Query(
        filter: #Predicate<Workout> { $0.isCompleted },
        sort: \Workout.date,
        order: .reverse
    ) private var workouts: [Workout]

    var body: some View {
        NavigationStack {
            List(workouts) { workout in
                NavigationLink {
                    WorkoutDetailView(workout: workout)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(workout.routine?.name ?? "Workout")
                            .font(.headline)
                        Text(workout.date, format: .dateTime.month().day().year())
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        HStack {
                            Label(formatDuration(workout.duration), systemImage: "clock")
                            Spacer()
                            Label("\(workout.exercises?.count ?? 0) exercises", systemImage: "figure.strengthtraining.traditional")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            }
            .overlay {
                if workouts.isEmpty {
                    ContentUnavailableView("No Workouts Yet", systemImage: "clock.arrow.circlepath", description: Text("Completed workouts will appear here."))
                }
            }
            .navigationTitle("History")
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
    HistoryTabView()
        .modelContainer(previewContainer)
}
