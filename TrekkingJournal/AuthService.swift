import Foundation
import Observation
import LocalAuthentication
import Security

@MainActor
@Observable
final class AuthService {
    var isUnlocked = false
    var message: String?
    var hasPIN: Bool { readPIN() != nil }

    func authenticate() async {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return
        }
        do {
            isUnlocked = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Unlock your trekking journal")
        } catch {
            message = "Use your 4-digit PIN to continue."
        }
    }

    func savePIN(_ pin: String) -> Bool {
        guard pin.count == 4, pin.allSatisfy(\.isNumber) else { return false }
        let data = Data(pin.utf8)
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "TrekkingJournal.PIN",
            kSecAttrAccount as String: "local-user"]
        SecItemDelete(query as CFDictionary)
        var insert = query
        insert[kSecValueData as String] = data
        return SecItemAdd(insert as CFDictionary, nil) == errSecSuccess
    }

    func verifyPIN(_ pin: String) -> Bool {
        guard let saved = readPIN() else { return false }
        let valid = saved == pin
        if valid { isUnlocked = true }
        return valid
    }

    private func readPIN() -> String? {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "TrekkingJournal.PIN",
            kSecAttrAccount as String: "local-user",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}