// Core/DI/DIContainer.swift - 수정된 버전
import Foundation

enum AppEnvironment {
    case debug
    case production
    case testing
    
    static var current: AppEnvironment {
        #if DEBUG
        return .debug
        #else
        return .production
        #endif
    }
}

class DIContainer {
    
    // MARK: - Environment
    let environment: AppEnvironment
    
    // MARK: - Feature Containers
    lazy var authContainer: AuthContainer = {
        return AuthContainer(
            networkManager: networkManager,
            environment: environment
        )
    }()
    
    // 나중에 추가할 다른 모듈들
    // lazy var franchiseContainer: FranchiseContainer = { ... }()
    // lazy var profileContainer: ProfileContainer = { ... }()
    
    // MARK: - Core Dependencies
    lazy var networkManager: NetworkManager = {
        let baseURL: String
        switch environment {
        case .debug:
            baseURL = "https://www.buyoungsilcoding.com/franchise/api"
        case .production:
            baseURL = "https://www.buyoungsilcoding.com/franchise/api"
        case .testing:
            baseURL = "https://www.buyoungsilcoding.com/franchise/api"
        }
        
        return NetworkManager(baseURL: baseURL)
    }()
    
    // MARK: - Initialization
    
    init(environment: AppEnvironment) {
        self.environment = environment
        print("🏗️ DIContainer 생성됨 - 환경: \(environment)")
    }
    
    func setup() {
        print("🔧 DIContainer 설정 시작...")
        
        // 1. Core 설정 (Realm 포함)
        setupCoreComponents()
        
        // 2. Feature별 Container 초기화
        setupFeatureContainers()
        
        // 3. 초기화 완료 로그
        logInitializationComplete()
        
        print("✅ DIContainer 설정 완료")
    }
    
    // MARK: - Setup Methods
    
    private func setupCoreComponents() {
        print("⚙️ Core 컴포넌트 초기화...")
        
        // 1. Realm 전역 설정 (가장 먼저)
        RealmConfiguration.shared.configure()
        
        // 2. NetworkManager 초기화
        _ = networkManager
        
        // 3. 기타 Core 컴포넌트들 (필요시 추가)
        // setupAnalytics()
        // setupCrashReporting()
        
        print("✅ Core 컴포넌트 초기화 완료")
    }
    
    private func setupFeatureContainers() {
        print("📦 Feature Container 초기화...")
        
        // Auth Container 초기화
        authContainer.initialize()
        
        // 나중에 추가할 다른 Feature들
        // franchiseContainer.initialize()
        // profileContainer.initialize()
        
        print("✅ Feature Container 초기화 완료")
    }
    
    private func logInitializationComplete() {
        print("📊 === 초기화 현황 ===")
        print("🌐 네트워크: \(networkManager.baseURL)")
        print("🔐 인증: 초기화됨")
        print("💾 Realm: 전역 설정 완료")
        print("🏗️ 환경: \(environment)")
        print("=====================")
    }
    
    // MARK: - Factory Methods (ViewModels) - @MainActor 함수로 변경
    
    /// AuthViewModel 생성 - AuthContainer 거치지 않고 직접 생성
    @MainActor
    func makeAuthViewModel() -> AuthViewModel {
        return AuthViewModel(
            authUseCases: authContainer.getAuthUseCases(),
            authRepository: authContainer.getAuthRepository()
        )
    }
    
    // 나중에 추가할 다른 ViewModel Factory들
    // func makeFranchiseListViewModel() -> FranchiseListViewModel { ... }
    // func makeProfileViewModel() -> ProfileViewModel { ... }
    
    // MARK: - Development Helpers
    
    #if DEBUG
    /// 개발용 전체 데이터 리셋
    func resetAllData() {
        authContainer.resetAllData()
        print("🗑️ 전체 앱 데이터 리셋 완료")
    }
    #endif
    
    // MARK: - Cleanup
    
    func cleanup() {
        print("🧹 DIContainer 정리 중...")
        
        // Feature Container 정리
        authContainer.cleanup()
        
        print("✅ DIContainer 정리 완료")
    }
}
