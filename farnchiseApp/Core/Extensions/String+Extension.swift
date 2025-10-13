// String+Extension.swift
// 위치: franchiseApp/Core/Extensions/String+Extension.swift
import Foundation

extension String {
    /// 주소에서 우편번호를 제거하고 실제 주소만 추출
    /// - Returns: 정제된 주소 문자열
    func extractCleanAddress() -> String {
        var cleanAddress = self.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // "우 :" 또는 "우:" 부분이 있으면 제거
        if cleanAddress.contains("우") && cleanAddress.contains(":") {
            // 정규식으로 "우 : " 또는 "우:" 패턴 찾기
            let pattern = "우\\s*:\\s*"
            if let range = cleanAddress.range(of: pattern, options: .regularExpression) {
                cleanAddress = String(cleanAddress[range.upperBound...])
            }
        }
        
        // 앞부분의 숫자(우편번호)와 공백 제거
        var result = ""
        var foundNonDigit = false
        
        for char in cleanAddress {
            if foundNonDigit {
                result.append(char)
            } else if !char.isNumber && !char.isWhitespace {
                foundNonDigit = true
                result.append(char)
            }
        }
        
        result = result.trimmingCharacters(in: .whitespaces)
        
        return result.isEmpty ? "주소 정보 없음" : result
    }
    
    /// 이메일 유효성 검사
    var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
    
    /// 비밀번호 유효성 검사 (6자 이상)
    var isValidPassword: Bool {
        return count >= 6
    }
    
    /// 이름 유효성 검사 (2자 이상)
    var isValidName: Bool {
        return count >= 2
    }
    
    var isValidPhone: Bool {
        // 한국 전화번호 패턴 (간단 버전)
        let phoneRegex = "^01[0-9]-?[0-9]{4}-?[0-9]{4}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: self) || self.count >= 10
    }
}

// MARK: - UserData → User 변환 (API → Domain)
extension UserData {
    func toDomainModel() -> User {
        return User(
            id: id,
            email: email,
            name: name,
            phone: phone,
            role: role,
            userType: UserType(rawValue: userType) ?? .entrepreneur,
            fcmToken: fcmToken,
            termsAgreed: termsAgreed,
            marketingAgreed: marketingAgreed,
            autoLoginState: autoLoginState
        )
    }
}

// MARK: - String 확장 (유효성 검증)


// MARK: - Result 확장 (편의 메서드)
extension Result where Failure == Error {
    var isSuccess: Bool {
        if case .success = self {
            return true
        }
        return false
    }
    
    var isFailure: Bool {
        return !isSuccess
    }
    
    var value: Success? {
        if case .success(let value) = self {
            return value
        }
        return nil
    }
    
    var error: Error? {
        if case .failure(let error) = self {
            return error
        }
        return nil
    }
}

// MARK: - UserType 확장
extension UserType {
    var permissions: [String] {
        switch self {
        case .consultant:
            return ["view_all_franchises", "manage_users", "access_analytics"]
        case .entrepreneur:
            return ["view_franchises", "create_inquiry"]
        }
    }
    
    var badgeColor: String {
        switch self {
        case .consultant:
            return "#3B82F6" // Blue
        case .entrepreneur:
            return "#10B981" // Green
        }
    }
}
