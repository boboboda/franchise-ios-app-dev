// Features/Auth/Domain/UseCases/AuthUseCases.swift
import Foundation

// MARK: - UseCase 묶음
struct AuthUseCases {
    let login: LoginUseCase
    let signUp: SignUpUseCase
    let logout: LogoutUseCase
    let getCurrentUser: GetCurrentUserUseCase
    let updateFcmToken: UpdateFcmTokenUseCase
    let updateAutoLogin: UpdateAutoLoginUseCase
}

// MARK: - 로그인 UseCase
class LoginUseCase {
    private let repository: AuthRepositoryProtocol
    
    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(email: String, password: String, autoLogin: Bool) async -> Result<User, Error> {
        // 입력 검증
        guard !email.isEmpty else {
            return .failure(AuthError.invalidInput("이메일을 입력해주세요"))
        }
        
        guard !password.isEmpty else {
            return .failure(AuthError.invalidInput("비밀번호를 입력해주세요"))
        }
        
        guard email.isValidEmail else {
            return .failure(AuthError.invalidInput("올바른 이메일 형식이 아닙니다"))
        }
        
        let request = LoginRequest(email: email, password: password, autoLogin: autoLogin)
        return await repository.login(request: request)
    }
}

// MARK: - 회원가입 UseCase
class SignUpUseCase {
    private let repository: AuthRepositoryProtocol
    
    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(request: SignUpRequest) async -> Result<User, Error> {
        // 입력 검증
        guard !request.email.isEmpty else {
            return .failure(AuthError.invalidInput("이메일을 입력해주세요"))
        }
        
        guard request.email.isValidEmail else {
            return .failure(AuthError.invalidInput("올바른 이메일 형식이 아닙니다"))
        }
        
        guard request.password.isValidPassword else {
            return .failure(AuthError.invalidInput("비밀번호는 6자 이상이어야 합니다"))
        }
        
        guard request.name.isValidName else {
            return .failure(AuthError.invalidInput("이름은 2자 이상이어야 합니다"))
        }
        
        guard request.termsAgreed else {
            return .failure(AuthError.invalidInput("이용약관에 동의해주세요"))
        }
        
        return await repository.signUp(request: request)
    }
}

// MARK: - 로그아웃 UseCase
class LogoutUseCase {
    private let repository: AuthRepositoryProtocol
    
    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute() async -> Result<Void, Error> {
        return await repository.logout()
    }
}

// MARK: - 현재 유저 조회 UseCase
class GetCurrentUserUseCase {
    private let repository: AuthRepositoryProtocol
    
    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute() async -> User? {
        return await repository.getCurrentUser()
    }
}

// MARK: - FCM 토큰 업데이트 UseCase
class UpdateFcmTokenUseCase {
    private let repository: AuthRepositoryProtocol
    
    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(token: String) async -> Result<Void, Error> {
        guard !token.isEmpty else {
            return .failure(AuthError.invalidInput("FCM 토큰이 비어있습니다"))
        }
        
        return await repository.updateFcmToken(token)
    }
}

// MARK: - 자동 로그인 설정 UseCase
class UpdateAutoLoginUseCase {
    private let repository: AuthRepositoryProtocol
    
    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(autoLogin: Bool) async -> Result<Void, Error> {
        return await repository.updateAutoLoginState(autoLogin)
    }
}
