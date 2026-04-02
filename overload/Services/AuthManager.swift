import Foundation
import AuthenticationServices
import Observation

@Observable
final class AuthManager {
    var isSignedIn = false
    var userName: String = ""

    private let userIDKey = "apple_user_id"
    private let userNameKey = "apple_user_name"

    init() {
        checkExistingAuth()
    }

    func handleSignIn(result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                let userID = credential.user
                KeychainHelper.save(userID, forKey: userIDKey)

                if let fullName = credential.fullName {
                    let name = [fullName.givenName, fullName.familyName]
                        .compactMap { $0 }
                        .joined(separator: " ")
                    if !name.isEmpty {
                        UserDefaults.standard.set(name, forKey: userNameKey)
                        userName = name
                    }
                }

                isSignedIn = true
            }
        case .failure:
            isSignedIn = false
        }
    }

    func signOut() {
        KeychainHelper.delete(forKey: userIDKey)
        UserDefaults.standard.removeObject(forKey: userNameKey)
        isSignedIn = false
        userName = ""
    }

    private func checkExistingAuth() {
        guard let userID = KeychainHelper.load(forKey: userIDKey) else {
            isSignedIn = false
            return
        }

        userName = UserDefaults.standard.string(forKey: userNameKey) ?? ""

        let provider = ASAuthorizationAppleIDProvider()
        provider.getCredentialState(forUserID: userID) { state, _ in
            DispatchQueue.main.async {
                self.isSignedIn = (state == .authorized)
            }
        }
    }
}

enum KeychainHelper {
    static func save(_ value: String, forKey key: String) {
        guard let data = value.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(query as CFDictionary)

        let attributes: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
        ]
        SecItemAdd(attributes as CFDictionary, nil)
    }

    static func load(forKey key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(forKey key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(query as CFDictionary)
    }
}
