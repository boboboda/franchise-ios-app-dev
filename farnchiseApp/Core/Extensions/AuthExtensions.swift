// Core/Extensions/AuthExtensions.swift
import Foundation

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
extension String {
    var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
    
    var isValidPassword: Bool {
        return count >= 6 && !isEmpty
    }
    
    var isValidName: Bool {
        return count >= 2 && !isEmpty
    }
    
    var isValidPhone: Bool {
        // 한국 전화번호 패턴 (간단 버전)
        let phoneRegex = "^01[0-9]-?[0-9]{4}-?[0-9]{4}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: self) || self.count >= 10
    }
}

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
