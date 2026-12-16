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
            message = "Face ID is unavailable. Enter your 4-digit PIN."
            return
        }

        do {
            isUnlocked = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Unlock your trekking journal"
            )
            message = nil
        } catch {
            message = "Face ID was not successful. Enter your 4-digit PIN."
        }
    }

    func savePIN(_ pin: String) -> Bool {
        guard pin.count == 4, pin.allSatisfy(\.isNumber) else { return false }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "TrekkingJournal.PIN",
            kSecAttrAccount as String: "local-user"
        ]
        SecItemDelete(query as CFDictionary)
        var item = query
        item[kSecValueData as String] = Data(pin.utf8)
        item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }

    func verifyPIN(_ pin: String) -> Bool {
        guard let savedPIN = readPIN(), pin.count == 4 else {
            message = "No PIN is configured. Set up a new PIN."
            return false
        }
        guard savedPIN == pin else {
            message = "Incorrect PIN. Please try again."
            return false
        }
        isUnlocked = true
        message = nil
        return true
    }

    private func readPIN() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "TrekkingJournal.PIN",
            kSecAttrAccount as String: "local-user",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
