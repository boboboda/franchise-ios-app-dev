import Foundation
import Combine

// MARK: - AuthViewModel
@MainActor
class AuthViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var authState: AuthState = .initial
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    
    // 실제 프로젝트에서는 Repository나 Service 주입
    // private let authRepository: AuthRepository
    
    init() {
        // 앱 시작시 토큰 확인 (1초 지연으로 스플래시 효과)
        Task {
            try? await Task.sleep(for: .seconds(1))
            await initializeAuth()
        }
    }
    
    // MARK: - Public Methods
    
    /// 앱 시작시 인증 상태 초기화
    func initializeAuth() async {
        authState = .loading
        
        // Mock: 저장된 토큰이 있는지 확인
        if hasValidToken() {
            // Mock user 반환
            let user = User.mockUser
            authState = .authenticated(user)
        } else {
            authState = .unauthenticated
        }
    }
    
    /// 로그인
    func login(email: String, password: String, autoLogin: Bool) async {
        isLoading = true
        errorMessage = nil
        authState = .loading
        
        do {
            // 입력 유효성 검사
            try validateLoginInput(email: email, password: password)
            
            // Mock API 호출 (2초 지연)
            try await Task.sleep(for: .seconds(2))
            
            // Mock: 특정 이메일/비밀번호로 로그인 성공
            if email == "test@test.com" && password == "123456" {
                let user = User.mockUser
                saveUserSession(user: user, autoLogin: autoLogin)
                authState = .authenticated(user)
            } else {
                throw AuthError.invalidCredentials
            }
            
        } catch {
            handleError(error)
        }
        
        isLoading = false
    }
    
    /// 회원가입
    func signUp(request: SignUpRequest) async {
        isLoading = true
        errorMessage = nil
        authState = .loading
        
        do {
            // 입력 유효성 검사
            try validateSignUpInput(request: request)
            
            // Mock API 호출 (2초 지연)
            try await Task.sleep(for: .seconds(2))
            
            // Mock: 회원가입 성공
            let user = User(
                id: UUID().uuidString,
                email: request.email,
                name: request.name,
                phone: request.phone,
                userType: request.userType,
                termsAgreed: request.termsAgreed,
                marketingAgreed: request.marketingAgreed
            )
            
            saveUserSession(user: user, autoLogin: true)
            authState = .authenticated(user)
            
        } catch {
            handleError(error)
        }
        
        isLoading = false
    }
    
    /// 로그아웃
    func logout() async {
        isLoading = true
        authState = .loading
        
        // Mock API 호출
        try? await Task.sleep(for: .seconds(1))
        
        clearUserSession()
        authState = .unauthenticated
        isLoading = false
    }
    
    /// 에러 메시지 클리어
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func validateLoginInput(email: String, password: String) throws {
        guard !email.isEmpty else {
            throw AuthError.emptyEmail
        }
        
        guard !password.isEmpty else {
            throw AuthError.emptyPassword
        }
        
        guard isValidEmail(email) else {
            throw AuthError.invalidEmailFormat
        }
    }
    
    private func validateSignUpInput(request: SignUpRequest) throws {
        guard !request.name.isEmpty else {
            throw AuthError.emptyName
        }
        
        guard request.name.count >= 2 else {
            throw AuthError.nameTooShort
        }
        
        guard !request.email.isEmpty else {
            throw AuthError.emptyEmail
        }
        
        guard isValidEmail(request.email) else {
            throw AuthError.invalidEmailFormat
        }
        
        guard !request.password.isEmpty else {
            throw AuthError.emptyPassword
        }
        
        guard request.password.count >= 6 else {
            throw AuthError.passwordTooShort
        }
        
        guard !request.phone.isEmpty else {
            throw AuthError.emptyPhone
        }
        
        guard request.termsAgreed else {
            throw AuthError.termsNotAgreed
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func handleError(_ error: Error) {
        if let authError = error as? AuthError {
            errorMessage = authError.localizedDescription
            authState = .error(authError.localizedDescription)
        } else {
            errorMessage = "알 수 없는 오류가 발생했습니다."
            authState = .error("알 수 없는 오류가 발생했습니다.")
        }
    }
    
    // MARK: - Mock Storage Methods
    private func hasValidToken() -> Bool {
        // 실제로는 Keychain이나 UserDefaults에서 토큰 확인
        return UserDefaults.standard.string(forKey: "auth_token") != nil
    }
    
    private func saveUserSession(user: User, autoLogin: Bool) {
        // 실제로는 Keychain에 토큰 저장
        UserDefaults.standard.set("mock_token_\(user.id)", forKey: "auth_token")
        UserDefaults.standard.set(autoLogin, forKey: "auto_login")
        
        // 사용자 정보는 UserDefaults나 Core Data에 저장
        if let userData = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(userData, forKey: "user_data")
        }
    }
    
    private func clearUserSession() {
        UserDefaults.standard.removeObject(forKey: "auth_token")
        UserDefaults.standard.removeObject(forKey: "auto_login")
        UserDefaults.standard.removeObject(forKey: "user_data")
    }
}

// MARK: - AuthViewModel Extensions
extension AuthViewModel {
    // 현재 사용자 정보 가져오기
    var currentUser: User? {
        switch authState {
        case .authenticated(let user):
            return user
        default:
            return nil
        }
    }
    
    // 인증 상태 확인
    var isAuthenticated: Bool {
        switch authState {
        case .authenticated:
            return true
        default:
            return false
        }
    }
    
    // 초기화 상태 확인
    var isInitial: Bool {
        switch authState {
        case .initial:
            return true
        default:
            return false
        }
    }
}
