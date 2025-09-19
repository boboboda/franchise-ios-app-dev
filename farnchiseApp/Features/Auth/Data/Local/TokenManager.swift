// Features/Auth/Data/Local/TokenManager.swift (Singleton 제거)
import Foundation
import Security

class TokenManager {
    private let tokenKey = "auth_token"
    
    // Singleton 제거 - DI로 주입받도록 변경
    init() {
        print("🔑 TokenManager 생성됨")
    }
    
    // MARK: - 토큰 관리
    
    func saveToken(_ token: String) {
        let data = Data(token.utf8)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey,
            kSecValueData as String: data
        ]
        
        // 기존 토큰 삭제
        SecItemDelete(query as CFDictionary)
        
        // 새 토큰 저장
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status == errSecSuccess {
            print("✅ 토큰 저장 성공")
        } else {
            print("❌ 토큰 저장 실패: \(status)")
        }
    }
    
    func getToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess {
            if let data = dataTypeRef as? Data {
                return String(data: data, encoding: .utf8)
            }
        }
        
        return nil
    }
    
    func clearToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        if status == errSecSuccess || status == errSecItemNotFound {
            print("✅ 토큰 삭제 성공")
        } else {
            print("❌ 토큰 삭제 실패: \(status)")
        }
    }
    
    func isTokenValid() -> Bool {
        guard let token = getToken() else { return false }
        return !token.isEmpty && !isTokenExpired(token)
    }
    
    // MARK: - JWT 토큰 처리
    
    func getDecodedToken() -> TokenPayload? {
        guard let token = getToken() else { return nil }
        
        let parts = token.components(separatedBy: ".")
        guard parts.count == 3 else { return nil }
        
        let payload = parts[1]
        guard let data = decodeBase64(payload),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        
        return TokenPayload(
            userId: json["userId"] as? String ?? "",
            email: json["email"] as? String ?? "",
            exp: json["exp"] as? TimeInterval ?? 0
        )
    }
    
    // MARK: - Private Methods
    
    private func isTokenExpired(_ token: String) -> Bool {
        let parts = token.components(separatedBy: ".")
        guard parts.count == 3 else { return true }
        
        let payload = parts[1]
        guard let data = decodeBase64(payload),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let exp = json["exp"] as? TimeInterval else {
            return true
        }
        
        return Date().timeIntervalSince1970 >= exp
    }
    
    private func decodeBase64(_ string: String) -> Data? {
        var base64 = string
        let remainder = base64.count % 4
        if remainder > 0 {
            base64 += String(repeating: "=", count: 4 - remainder)
        }
        return Data(base64Encoded: base64)
    }
}

// MARK: - TokenPayload
struct TokenPayload {
    let userId: String
    let email: String
    let exp: TimeInterval
}
