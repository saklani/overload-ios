import SwiftUI

struct CardModifier: ViewModifier {
    var cornerRadius: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: cornerRadius))
    }
}

struct MaterialCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
    }
}

extension View {
    func card(cornerRadius: CGFloat = 12) -> some View {
        modifier(CardModifier(cornerRadius: cornerRadius))
    }

    func materialCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(MaterialCardModifier(cornerRadius: cornerRadius))
    }
}

#Preview {
    VStack(spacing: 16) {
        VStack {
            Text("Max Weight")
                .font(.caption)
            Text("82.5 kg")
                .font(.title3.bold())
        }
        .card()

        Text("Overlay content")
            .materialCard()
    }
    .padding()
}
