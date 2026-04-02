import SwiftUI

struct SettingsView: View {
    let authManager: AuthManager

    var body: some View {
        NavigationStack {
            List {
                if !authManager.userName.isEmpty {
                    LabeledContent("Name", value: authManager.userName)
                }
                Section("About") {
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    LabeledContent("Build", value: Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                }
               
                Button("Sign Out", role: .destructive) {
                    authManager.signOut()
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView(authManager: AuthManager())
}
