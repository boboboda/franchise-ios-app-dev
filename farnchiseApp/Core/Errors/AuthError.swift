// Core/Errors/AuthError.swift
import Foundation

enum AuthError: Error, LocalizedError {
    case invalidInput(String)
    case loginFailed(String)
    case signUpFailed(String)
    case updateFailed(String)
    case networkError
    case tokenExpired
    case userNotFound
    case invalidCredentials
    case serverError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidInput(let message):
            return message
        case .loginFailed(let message):
            return message
        case .signUpFailed(let message):
            return message
        case .updateFailed(let message):
            return message
        case .networkError:
            return "네트워크 오류가 발생했습니다"
        case .tokenExpired:
            return "토큰이 만료되었습니다"
        case .userNotFound:
            return "사용자를 찾을 수 없습니다"
        case .invalidCredentials:
            return "이메일 또는 비밀번호가 올바르지 않습니다"
        case .serverError(let message):
            return "서버 오류: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .invalidInput:
            return "입력 정보를 다시 확인해주세요"
        case .loginFailed, .invalidCredentials:
            return "이메일과 비밀번호를 다시 확인해주세요"
        case .signUpFailed:
            return "회원가입 정보를 다시 확인해주세요"
        case .networkError:
            return "인터넷 연결을 확인하고 다시 시도해주세요"
        case .tokenExpired:
            return "다시 로그인해주세요"
        case .userNotFound:
            return "회원가입을 먼저 진행해주세요"
        case .updateFailed:
            return "잠시 후 다시 시도해주세요"
        case .serverError:
            return "잠시 후 다시 시도해주세요"
        }
    }
}
