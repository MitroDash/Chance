import Foundation
import Security

/// Shares one local, nonsecret preference between Chance and its extension.
/// No account credentials or cloud storage are used.
enum SharedLanguagePreference {
    private static func query() -> [String: Any]? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "ChanceSharedKeychainGroup") as? String,
              !group.isEmpty, !group.contains("$(") else { return nil }
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccessGroup as String: group,
            kSecAttrService as String: "Chance.local-preferences",
            kSecAttrAccount as String: "widget-language"
        ]
    }

    static func read() -> ChanceLanguage? {
        guard var request = query() else { return nil }
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        request[kSecReturnData as String] = true
        var result: CFTypeRef?
        guard SecItemCopyMatching(request as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data,
              let code = String(data: data, encoding: .utf8) else { return nil }
        return ChanceLanguage(rawValue: code)
    }

    @discardableResult static func write(_ language: ChanceLanguage) -> OSStatus {
        guard var request = query() else { return errSecMissingEntitlement }
        let data = Data(language.rawValue.utf8)
        let update = [kSecValueData as String: data]
        let status = SecItemUpdate(request as CFDictionary, update as CFDictionary)
        guard status == errSecItemNotFound else { return status }
        request[kSecValueData as String] = data
        request[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let added = SecItemAdd(request as CFDictionary, nil)
        if added == errSecDuplicateItem {
            request.removeValue(forKey: kSecValueData as String)
            request.removeValue(forKey: kSecAttrAccessible as String)
            return SecItemUpdate(request as CFDictionary, update as CFDictionary)
        }
        return added
    }
}
