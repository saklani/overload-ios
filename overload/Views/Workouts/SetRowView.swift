import SwiftUI
import SwiftData

struct SetHeaderRow: View {
    var body: some View {
        HStack(spacing: 12) {
            Text("Set")
                .frame(width: 28, alignment: .center)
            
            Spacer()
            Text("Previous")
                .frame(width: 80, alignment: .center)
            
            Spacer()
            Text("Weight")
                .frame(width: 74, alignment: .center)
            Text("Reps")
                .frame(width: 56, alignment: .center)
            Spacer()
            Image(systemName: "checkmark")
                .opacity(0)
                .font(.title2)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.vertical, 2)
    }
}

struct SetRowView: View {
    @Bindable var set: ExerciseSet
    var previousWeight: Double?
    var previousReps: Int?
    var onComplete: () -> Void

    private var previousText: String {
        guard let w = previousWeight, let r = previousReps else { return "—" }
        if w == 0 && r == 0 { return "—" }
        return "\(formatted(w)) kg × \(r)"
    }

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if set.isPersonalRecord {
                    PRBadgeView()
                } else {
                    Text("\(set.setNumber)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 28, alignment: .center)

            Spacer()
            Text(previousText)
                .font(.caption)
                .foregroundStyle(.tertiary)
                .frame(width: 80, alignment: .center)

            Spacer()
            HStack(spacing: 4) {
                TextField("0", value: $set.weight, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.app)
                    .frame(width: 56)
                    .multilineTextAlignment(.center)
                Text("kg")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 74, alignment: .center)

            TextField("0", value: $set.reps, format: .number)
                .keyboardType(.numberPad)
                .textFieldStyle(.app)
                .frame(width: 56, alignment: .center)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                set.isCompleted.toggle()
                if set.isCompleted {
                    onComplete()
                }
            } label: {
                Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(set.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)
        }
        .listRow()
    }

    private func formatted(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", value)
            : String(format: "%.1f", value)
    }
}

#Preview {
    VStack {
        SetHeaderRow()
        SetRowView(
            set: ExerciseSet(setNumber: 1, weight: 85, reps: 6, isCompleted: true, isPersonalRecord: true),
            previousWeight: 80,
            previousReps: 8
        ) {}
        SetRowView(
            set: ExerciseSet(setNumber: 2, weight: 80, reps: 8),
            previousWeight: 80,
            previousReps: 8
        ) {}
        SetRowView(
            set: ExerciseSet(setNumber: 3, weight: 0, reps: 0),
            previousWeight: nil,
            previousReps: nil
        ) {}
    }
    .padding()
    .modelContainer(previewContainer)
}
