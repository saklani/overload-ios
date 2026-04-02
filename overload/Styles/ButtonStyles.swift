import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(Color.accentColor.opacity(configuration.isPressed ? 0.8 : 1), in: RoundedRectangle(cornerRadius: 10))
            .foregroundStyle(.white)
            .fontWeight(.semibold)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(Color.accentColor.opacity(configuration.isPressed ? 0.15 : 0.1), in: RoundedRectangle(cornerRadius: 10))
            .foregroundStyle(Color.accentColor)
            .fontWeight(.medium)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var appPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var appSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

#Preview {
    VStack(spacing: 12) {
        Button {} label: {
            Label("Start Empty Workout", systemImage: "plus.circle.fill")
        }
        .buttonStyle(.appPrimary)

        Button {} label: {
            Label("Add Routine", systemImage: "plus.circle")
        }
        .buttonStyle(.appSecondary)
    }
    .padding()
}
