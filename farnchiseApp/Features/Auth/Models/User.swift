import Foundation

// MARK: - Auth 상태 정의
enum AuthState {
    case initial
    case loading
    case authenticated(User)
    case unauthenticated
    case error(String)
}

// MARK: - User Model
struct User: Codable, Identifiable {
    let id: String
    let email: String
    let name: String
    let phone: String
    let userType: UserType
    let termsAgreed: Bool
    let marketingAgreed: Bool
    let createdAt: Date
    
    init(
        id: String = UUID().uuidString,
        email: String,
        name: String,
        phone: String,
        userType: UserType,
        termsAgreed: Bool,
        marketingAgreed: Bool,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.email = email
        self.name = name
        self.phone = phone
        self.userType = userType
        self.termsAgreed = termsAgreed
        self.marketingAgreed = marketingAgreed
        self.createdAt = createdAt
    }
}

// 사용자 타입 정의
enum UserType: String, CaseIterable, Codable {
    case entrepreneur = "ENTREPRENEUR"
    case consultant = "CONSULTANT"
    
    var displayName: String {
        switch self {
        case .entrepreneur: return "창업희망자"
        case .consultant: return "컨설턴트"
        }
    }
    
    var icon: String {
        switch self {
        case .entrepreneur: return "🚀"
        case .consultant: return "🎯"
        }
    }
}

// MARK: - SignUpRequest Model
struct SignUpRequest {
    let name: String
    let email: String
    let password: String
    let phone: String
    let userType: UserType
    let termsAgreed: Bool
    let marketingAgreed: Bool
}

// MARK: - LoginRequest Model
struct LoginRequest {
    let email: String
    let password: String
    let autoLogin: Bool
}

// MARK: - AuthError
enum AuthError: LocalizedError {
    case emptyEmail
    case emptyPassword
    case emptyName
    case emptyPhone
    case invalidEmailFormat
    case passwordTooShort
    case nameTooShort
    case invalidCredentials
    case termsNotAgreed
    case networkError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .emptyEmail:
            return "이메일을 입력해주세요"
        case .emptyPassword:
            return "비밀번호를 입력해주세요"
        case .emptyName:
            return "이름을 입력해주세요"
        case .emptyPhone:
            return "전화번호를 입력해주세요"
        case .invalidEmailFormat:
            return "올바른 이메일 형식이 아닙니다"
        case .passwordTooShort:
            return "비밀번호는 6자 이상이어야 합니다"
        case .nameTooShort:
            return "이름은 2자 이상이어야 합니다"
        case .invalidCredentials:
            return "이메일 또는 비밀번호가 올바르지 않습니다"
        case .termsNotAgreed:
            return "이용약관에 동의해주세요"
        case .networkError:
            return "네트워크 연결을 확인해주세요"
        case .unknown:
            return "알 수 없는 오류가 발생했습니다"
        }
    }
}

// MARK: - Mock Data
extension User {
    static let mockUser = User(
        email: "test@test.com",
        name: "테스트 사용자",
        phone: "010-1234-5678",
        userType: .entrepreneur,
        termsAgreed: true,
        marketingAgreed: false
    )
}

// MARK: - 편의 생성자
extension SignUpRequest {
    static func create(
        name: String,
        email: String,
        password: String,
        phone: String,
        userType: UserType,
        termsAgreed: Bool,
        marketingAgreed: Bool
    ) -> SignUpRequest {
        return SignUpRequest(
            name: name,
            email: email,
            password: password,
            phone: phone,
            userType: userType,
            termsAgreed: termsAgreed,
            marketingAgreed: marketingAgreed
        )
    }
}

extension LoginRequest {
    static func create(
        email: String,
        password: String,
        autoLogin: Bool
    ) -> LoginRequest {
        return LoginRequest(
            email: email,
            password: password,
            autoLogin: autoLogin
        )
    }
}
