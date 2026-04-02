import SwiftUI

struct ListRowModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.vertical, 4)
    }
}

extension View {
    func listRow() -> some View {
        modifier(ListRowModifier())
    }
}

#Preview {
    List {
        Text("Row 1").listRow()
        Text("Row 2").listRow()
        Text("Row 3").listRow()
    }
}
