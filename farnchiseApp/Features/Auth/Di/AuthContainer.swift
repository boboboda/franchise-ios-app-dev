// Features/Auth/DI/AuthContainer.swift - 수정된 버전
import Foundation

class AuthContainer {
    private let networkManager: NetworkManager
    private let environment: AppEnvironment
    
    // 의존성들 (lazy 초기화)
    private lazy var tokenManager: TokenManager = {
        TokenManager()
    }()
    
    // ✅ 수정: RealmManager.shared 싱글톤 사용
    private var realmManager: RealmManager {
        return RealmManager.shared
    }
    
    private lazy var authService: AuthServiceProtocol = {
        AuthService(networkManager: networkManager)
    }()
    
    private lazy var authRepository: AuthRepositoryProtocol = {
        AuthRepository(
            authService: authService,
            tokenManager: tokenManager,
            realmManager: realmManager
        )
    }()
    
    private lazy var authUseCases: AuthUseCases = {
        AuthUseCases(
            login: LoginUseCase(repository: authRepository),
            signUp: SignUpUseCase(repository: authRepository),
            logout: LogoutUseCase(repository: authRepository),
            getCurrentUser: GetCurrentUserUseCase(repository: authRepository),
            updateFcmToken: UpdateFcmTokenUseCase(repository: authRepository),
            updateAutoLogin: UpdateAutoLoginUseCase(repository: authRepository)
        )
    }()
    
    init(networkManager: NetworkManager, environment: AppEnvironment) {
        self.networkManager = networkManager
        self.environment = environment
        print("📦 AuthContainer 생성됨")
    }
    
    func initialize() {
        print("🔧 AuthContainer 초기화 시작...")
        
        Task {
            await authRepository.initialize()
        }
        
        print("✅ AuthContainer 초기화 완료")
    }
    
    func refreshAuthState() {
        print("🔄 Auth 상태 새로고침")
        Task {
            await authRepository.initialize()
        }
    }
    
    // MARK: - 의존성 접근 메소드 (DIContainer에서 사용)
    func getAuthUseCases() -> AuthUseCases {
        return authUseCases
    }
    
    func getAuthRepository() -> AuthRepositoryProtocol {
        return authRepository
    }
    
    func saveCurrentState() {
        print("💾 Auth 상태 저장")
        // 필요시 구현
    }
    
    func cleanup() {
        print("🧹 AuthContainer 정리")
        // 필요시 정리 작업
    }
    
    #if DEBUG
    func resetAllData() {
        tokenManager.clearToken()
        realmManager.clearAllUsers()
        print("🗑️ Auth 데이터 리셋 완료")
    }
    #endif
}
