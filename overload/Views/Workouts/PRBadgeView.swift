import SwiftUI

struct PRBadgeView: View {
    var body: some View {
        Text("PR")
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(.orange, in: Capsule())
    }
}

#Preview {
    PRBadgeView()
}
