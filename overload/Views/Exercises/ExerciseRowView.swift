import SwiftUI
import SwiftData

struct ExerciseRowView: View {
    let exercise: Exercise

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(exercise.name)
                .font(.body)
            HStack {
                Text(exercise.muscleGroup)
                Text("·")
                Text(exercise.equipment)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    ExerciseRowView(exercise: Exercise(id: "bench", name: "Barbell Bench Press", muscleGroup: "Chest", equipment: "Barbell", category: "Strength"))
        .modelContainer(previewContainer)
}
