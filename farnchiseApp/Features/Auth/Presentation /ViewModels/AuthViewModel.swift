// Features/Auth/Presentation/ViewModels/AuthViewModel.swift
import Foundation
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var authState: AuthState = .initial
    
    private let authUseCases: AuthUseCases
    private let authRepository: AuthRepositoryProtocol
    
    init(authUseCases: AuthUseCases, authRepository: AuthRepositoryProtocol) {
        self.authUseCases = authUseCases
        self.authRepository = authRepository
        
        Task {
            // 1초 지연 후 초기화 (Android와 동일)
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            await initializeAuth()
        }
    }
    
    // MARK: - Public Methods
    
    func login(email: String, password: String, autoLogin: Bool) async {
        authState = .loading
        
        let result = await authUseCases.login.execute(
            email: email,
            password: password,
            autoLogin: autoLogin
        )
        
        switch result {
        case .success(let user):
            authState = .authenticated(user)
        case .failure(let error):
            authState = .error(error.localizedDescription)
        }
    }
    
    func signUp(request: SignUpRequest) async {
        authState = .loading
        
        let result = await authUseCases.signUp.execute(request: request)
        
        switch result {
        case .success(let user):
            authState = .authenticated(user)
        case .failure(let error):
            authState = .error(error.localizedDescription)
        }
    }
    
    func logout() async {
        authState = .loading
        
        let result = await authUseCases.logout.execute()
        
        switch result {
        case .success:
            authState = .unauthenticated
        case .failure(let error):
            authState = .error(error.localizedDescription)
        }
    }
    
    func updateFcmToken(_ token: String) async {
        let result = await authUseCases.updateFcmToken.execute(token: token)
        
        switch result {
        case .success:
            print("✅ FCM 토큰 업데이트 성공")
        case .failure(let error):
            print("❌ FCM 토큰 업데이트 실패: \(error.localizedDescription)")
        }
    }
    
    func updateAutoLoginState(_ autoLogin: Bool) async {
        let result = await authUseCases.updateAutoLogin.execute(autoLogin: autoLogin)
        
        switch result {
        case .success:
            print("✅ 자동 로그인 설정 업데이트 성공")
            // 현재 사용자 상태도 업데이트
            if case .authenticated(let currentUser) = authState {
                let updatedUser = User(
                    id: currentUser.id,
                    email: currentUser.email,
                    name: currentUser.name,
                    phone: currentUser.phone,
                    role: currentUser.role,
                    userType: currentUser.userType,
                    fcmToken: currentUser.fcmToken,
                    termsAgreed: currentUser.termsAgreed,
                    marketingAgreed: currentUser.marketingAgreed,
                    autoLoginState: autoLogin
                )
                authState = .authenticated(updatedUser)
            }
        case .failure(let error):
            print("❌ 자동 로그인 설정 업데이트 실패: \(error.localizedDescription)")
        }
    }
    
    func clearError() {
        if case .error = authState {
            authState = .unauthenticated
        }
    }
    
    func retry() async {
        await initializeAuth()
    }
    
    
    func deleteAllUser() async {
        do {
           try await authRepository.deleteAllUser()
        } catch {
            print("❌ deleteAllUser 에러: \(error)")
        }
        
    }
    
    func deleteById(userId: String) async {
        do {
            try await authRepository.deleteUser(userId: userId)
        } catch {
            print("❌ deleteById 에러: \(error)")
        }
    }
    
    
    // MARK: - Private Methods
    
    private func initializeAuth() async {
        do {
            await authRepository.initialize()
            
            let currentUser = await authUseCases.getCurrentUser.execute()
            
            if let user = currentUser {
                authState = .authenticated(user)
                print("🔐 인증된 사용자 발견: \(user.email)")
            } else {
                authState = .unauthenticated
                print("🔓 인증되지 않은 상태")
            }
        } catch {
            print("❌ Auth 초기화 에러: \(error)")
            authState = .unauthenticated
        }
    }
    
    
    @MainActor
        func deleteAccount(userId: String) async throws {
            // 1. 로딩 상태로 변경
            authState = .loading
            
            do {
                // 2. 로컬 데이터베이스에서 사용자 삭제
                try await authRepository.deleteUser(userId: userId)
                
                // 3. 인증 상태를 미인증으로 변경
                authState = .unauthenticated
                
                print("✅ 회원 탈퇴 성공: \(userId)")
                
            } catch {
                // 4. 에러 발생 시 에러 상태로 변경
                authState = .error(error.localizedDescription)
                print("❌ 회원 탈퇴 실패: \(error)")
                throw error
            }
        }
}


extension AuthViewModel {
    
    // 에러 상태 확인 편의 프로퍼티
    var isError: Bool {
        if case .error = authState {
            return true
        }
        return false
    }
    
    // 에러 메시지 가져오기
    var errorMessage: String? {
        if case .error(let message) = authState {
            return message
        }
        return nil
    }
    
}
