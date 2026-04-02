import SwiftUI

struct AppTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 8))
    }
}

extension TextFieldStyle where Self == AppTextFieldStyle {
    static var app: AppTextFieldStyle { AppTextFieldStyle() }
}

// MARK: - Convenience views for labeled numeric inputs

struct AppNumberField: View {
    let label: String
    @Binding var value: Double
    var unit: String? = nil
    var keyboard: UIKeyboardType = .decimalPad

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 4) {
                TextField("0", value: $value, format: .number)
                    .keyboardType(keyboard)
                    .textFieldStyle(.app)
                if let unit {
                    Text(unit)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct AppIntField: View {
    let label: String
    @Binding var value: Int
    var unit: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 4) {
                TextField("0", value: $value, format: .number)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.app)
                if let unit {
                    Text(unit)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var weight: Double = 80.0
    @Previewable @State var reps: Int = 8

    VStack(spacing: 16) {
        AppNumberField(label: "Weight", value: $weight, unit: "kg")
        AppIntField(label: "Reps", value: $reps)

        TextField("Standalone", text: .constant("test"))
            .textFieldStyle(.app)
    }
    .padding()
}
