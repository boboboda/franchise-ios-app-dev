// Features/Auth/Data/Models/AuthResponse.swift
import Foundation

// MARK: - API 응답 래퍼
struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let message: String
    let data: T?
}

// MARK: - 사용자 데이터 (API 원본)
struct UserData: Codable {
    let id: String
    let email: String
    let name: String
    let phone: String
    let role: String
    let userType: String
    let fcmToken: String?
    let termsAgreed: Bool
    let marketingAgreed: Bool
    let autoLoginState: Bool
    let createdAt: String
    let updatedAt: String
}

// MARK: - 인증 응답 데이터
struct AuthData: Codable {
    let user: UserData
    let token: String
}

// MARK: - 토큰 검증 응답
struct TokenValidationData: Codable {
    let userId: String
    let email: String
}

// MARK: - 사용자 정보 조회 응답
struct UserInfoData: Codable {
    let user: UserData
}

// MARK: - 업데이트 요청 모델
struct UpdateFcmTokenRequest: Codable {
    let fcmToken: String
}

struct UpdateAutoLoginRequest: Codable {
    let autoLoginState: Bool
}

// MARK: - 타입별 응답 모델들
typealias AuthResponse = APIResponse<AuthData>
typealias UserInfoResponse = APIResponse<UserInfoData>
typealias TokenValidationResponse = APIResponse<TokenValidationData>
typealias SimpleResponse = APIResponse<String>

// MARK: - 에러 응답
struct ErrorResponse: Codable {
    let success: Bool
    let message: String
    let error: String?
    let statusCode: Int
}
