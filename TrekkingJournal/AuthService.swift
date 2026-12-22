import Foundation
import Observation
import LocalAuthentication
import Security
import CryptoKit

@MainActor
@Observable
final class AuthService {
    private let keychainService = "TrekkingJournal.PIN"
    private let keychainAccount = "local-user"
    private let saltLength = 16
    private let digestLength = 32

    var isUnlocked = false
    var message: String?

    var hasPIN: Bool { readStoredPIN() != nil }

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
            message = isUnlocked ? nil : "Face ID was not successful. Enter your 4-digit PIN."
        } catch {
            message = "Face ID was not successful. Enter your 4-digit PIN."
        }
    }

    @discardableResult
    func savePIN(_ pin: String) -> Bool {
        guard pin.count == 4, pin.allSatisfy(\.isNumber) else { return false }

        let salt = Data((0..<saltLength).map { _ in UInt8.random(in: .min ... .max) })
        let digest = Data(SHA256.hash(data: salt + Data(pin.utf8)))
        let storedValue = salt + digest

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(query as CFDictionary)

        var item = query
        item[kSecValueData as String] = storedValue
        item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }

    func verifyPIN(_ pin: String) -> Bool {
        guard pin.count == 4, pin.allSatisfy(\.isNumber),
              let storedValue = readStoredPIN() else {
            message = "No valid PIN is configured. Set up a new PIN."
            return false
        }

        if storedValue.count == saltLength + digestLength {
            let salt = storedValue.prefix(saltLength)
            let savedDigest = storedValue.suffix(digestLength)
            let candidateDigest = Data(SHA256.hash(data: Data(salt) + Data(pin.utf8)))
            let matches = zip(savedDigest, candidateDigest).reduce(UInt8(0)) {
                $0 | ($1.0 ^ $1.1)
            } == 0

            guard matches else {
                message = "Incorrect PIN. Please try again."
                return false
            }
        } else if let legacyPIN = String(data: storedValue, encoding: .utf8), legacyPIN == pin {
            guard savePIN(pin) else {
                message = "PIN verified, but secure storage could not be upgraded."
                return false
            }
        } else {
            message = "Incorrect PIN. Please try again."
            return false
        }

        isUnlocked = true
        message = nil
        return true
    }

    private func readStoredPIN() -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else {
            return nil
        }
        return result as? Data
    }
}
