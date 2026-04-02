import SwiftUI
import SwiftData

struct ExercisesTabView: View {
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]
    @State private var searchText = ""
    @State private var selectedMuscleGroup: String?

    private var muscleGroups: [String] {
        Array(Set(allExercises.map(\.muscleGroup))).sorted()
    }

    private var filteredExercises: [Exercise] {
        var result = allExercises
        if let group = selectedMuscleGroup {
            result = result.filter { $0.muscleGroup == group }
        }
        if !searchText.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        return result
    }

    var body: some View {
        NavigationStack {
            List {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        FilterChip(title: "All", isSelected: selectedMuscleGroup == nil) {
                            selectedMuscleGroup = nil
                        }
                        ForEach(muscleGroups, id: \.self) { group in
                            FilterChip(title: group, isSelected: selectedMuscleGroup == group) {
                                selectedMuscleGroup = group
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                ForEach(filteredExercises) { exercise in
                    NavigationLink {
                        ExerciseDetailView(exercise: exercise)
                    } label: {
                        ExerciseRowView(exercise: exercise)
                    }
                }
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search exercises")
            .navigationTitle("Exercises")
        }
    }
}

#Preview {
    ExercisesTabView()
        .modelContainer(previewContainer)
}
