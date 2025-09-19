// Features/Auth/Domain/Models/AuthRequests.swift
import Foundation

struct LoginRequest: Codable {
    let email: String
    let password: String
    let autoLogin: Bool
    
    init(email: String, password: String, autoLogin: Bool = false) {
        self.email = email
        self.password = password
        self.autoLogin = autoLogin
    }
}

struct SignUpRequest: Codable {
    let email: String
    let password: String
    let name: String
    let phone: String
    let userType: String
    let termsAgreed: Bool
    let marketingAgreed: Bool
    
    init(email: String,
         password: String,
         name: String,
         phone: String,
         userType: UserType,  // ← 여기서 UserType 사용
         termsAgreed: Bool = false,
         marketingAgreed: Bool = false) {
        self.email = email
        self.password = password
        self.name = name
        self.phone = phone
        self.userType = userType.rawValue  // ← 여기서도 UserType 사용
        self.termsAgreed = termsAgreed
        self.marketingAgreed = marketingAgreed
    }
}
