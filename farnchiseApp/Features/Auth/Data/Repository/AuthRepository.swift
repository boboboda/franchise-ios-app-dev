// Features/Auth/Data/Repository/AuthRepository.swift (DI 대응)
import Foundation

class AuthRepository: AuthRepositoryProtocol {
   
    
    
    
    private let authService: AuthServiceProtocol
    private let tokenManager: TokenManager
    private let authLocalDataSource: AuthLocalDataSource
    
    init(authService: AuthServiceProtocol,
         tokenManager: TokenManager,
         authLocalDataSource: AuthLocalDataSource) {
        self.authService = authService
        self.tokenManager = tokenManager
        self.authLocalDataSource = authLocalDataSource
        print("📦 AuthRepository 생성됨")
    }
    
    func initialize() async {
        if !tokenManager.isTokenValid() {
            print("🔑 토큰 없음 또는 만료됨 - 로컬 데이터 정리")
            tokenManager.clearToken()
            authLocalDataSource.deleteAllUser()
        } else {
            print("🔑 유효한 토큰 발견")
        }
    }
    
    func deleteAllUser() async throws {
        authLocalDataSource.deleteAllUser()
    }
    
    
    
    func deleteUser(userId: String) async throws {
           // ========================================
           // 📌 Realm 데이터베이스에서 사용자 삭제
        // ========================================
        authLocalDataSource.deleteUserById(userId)
       }
    
    func isLoggedIn() -> Bool {
        return tokenManager.isTokenValid()
    }
    
    func getCurrentUser() async -> User? {
           // 1️⃣ 토큰 확인
           guard let token = tokenManager.getToken() else {
               print("🔑 토큰 없음")
               return nil
           }
           
           // 2️⃣ 토큰 유효성 확인
           guard tokenManager.isTokenValid() else {
               print("🔑 토큰 만료됨 - 로컬 데이터 정리")
               tokenManager.clearToken()
               authLocalDataSource.deleteAllUser()
               return nil
           }
           
           // 3️⃣ 토큰 유효 → 로컬에서 조회
           if let localUser = authLocalDataSource.getUser() {
               print("👤 로컬에서 사용자 정보 조회: \(localUser.email)")
               return localUser
           }
           
           // 4️⃣ 로컬에 없음 → 서버에서 조회
           print("⚠️ 로컬에 사용자 정보 없음 - 서버에서 조회 시도")
           do {
               let response = try await authService.getCurrentUser(token: token)
               
               if response.success, let userData = response.data?.user {
                   let user = userData.toDomainModel()
                   authLocalDataSource.saveUser(user)
                   print("🌐 서버에서 사용자 정보 조회 및 저장: \(user.email)")
                   return user
               } else {
                   print("❌ 서버 조회 실패: \(response.message)")
                   return nil
               }
           } catch {
               print("❌ getCurrentUser API 에러: \(error)")
               
               // 5️⃣ 401 에러(토큰 무효) → 로컬 정리
               if case NetworkError.unauthorized = error {
                   print("🔑 토큰 무효화됨 - 로컬 데이터 정리")
                   tokenManager.clearToken()
                   authLocalDataSource.deleteAllUser()
               }
               
               return nil
           }
       }
    
    func login(request: LoginRequest) async -> Result<User, Error> {
        do {
            let response = try await authService.login(request)
            
            if response.success, let authData = response.data {
                let user = authData.user.toDomainModel()
                
                // 토큰과 사용자 정보 저장
                tokenManager.saveToken(authData.token)
                authLocalDataSource.saveUser(user)
                
                print("✅ 로그인 성공: \(user.email)")
                return .success(user)
            } else {
                print("❌ 로그인 실패: \(response.message)")
                return .failure(AuthError.loginFailed(response.message))
            }
        } catch {
            print("❌ 로그인 에러: \(error)")
            return .failure(error)
        }
    }
    
    func signUp(request: SignUpRequest) async -> Result<User, Error> {
        do {
            let response = try await authService.signUp(request)
            
            if response.success, let authData = response.data {
                let user = authData.user.toDomainModel()
                
                // 토큰과 사용자 정보 저장
                tokenManager.saveToken(authData.token)
                authLocalDataSource.saveUser(user)
                
                print("✅ 회원가입 성공: \(user.email)")
                return .success(user)
            } else {
                print("❌ 회원가입 실패: \(response.message)")
                return .failure(AuthError.signUpFailed(response.message))
            }
        } catch {
            print("❌ 회원가입 에러: \(error)")
            return .failure(error)
        }
    }
    
    func logout() async -> Result<Void, Error> {
        do {
            // API 호출 (토큰이 있을 때만)
            if let token = tokenManager.getToken(), tokenManager.isTokenValid() {
                do {
                    _ = try await authService.logout(token: token)
                    print("🌐 로그아웃 API 호출 성공")
                } catch {
                    print("⚠️ 로그아웃 API 실패 (로컬 정리는 진행): \(error)")
                }
            }
            
            // 로컬 데이터 정리
            tokenManager.clearToken()
            authLocalDataSource.deleteAllUser()
            
            print("✅ 로그아웃 완료")
            return .success(())
        } catch {
            print("❌ 로그아웃 에러: \(error)")
            return .failure(error)
        }
    }
    
    func updateFcmToken(_ fcmToken: String) async -> Result<Void, Error> {
        guard let token = tokenManager.getToken(), tokenManager.isTokenValid() else {
            return .failure(AuthError.tokenExpired)
        }
        
        do {
            let request = UpdateFcmTokenRequest(fcmToken: fcmToken)
            let response = try await authService.updateFcmToken(request, token: token)
            
            if response.success {
                // 로컬 사용자 정보도 업데이트
                if let currentUser = authLocalDataSource.getUser() {
                    let updatedUser = User(
                        id: currentUser.id,
                        email: currentUser.email,
                        name: currentUser.name,
                        phone: currentUser.phone,
                        role: currentUser.role,
                        userType: currentUser.userType,
                        fcmToken: fcmToken,
                        termsAgreed: currentUser.termsAgreed,
                        marketingAgreed: currentUser.marketingAgreed,
                        autoLoginState: currentUser.autoLoginState
                    )
                    authLocalDataSource.updateUser(updatedUser)
                }
                
                print("✅ FCM 토큰 업데이트 성공")
                return .success(())
            } else {
                return .failure(AuthError.updateFailed(response.message))
            }
        } catch {
            print("❌ FCM 토큰 업데이트 에러: \(error)")
            return .failure(error)
        }
    }
    
    func updateAutoLoginState(_ autoLogin: Bool) async -> Result<Void, Error> {
        guard let token = tokenManager.getToken(), tokenManager.isTokenValid() else {
            return .failure(AuthError.tokenExpired)
        }
        
        do {
            let request = UpdateAutoLoginRequest(autoLoginState: autoLogin)
            let response = try await authService.updateAutoLoginState(request, token: token)
            
            if response.success {
                // 로컬 사용자 정보도 업데이트
                if let currentUser = authLocalDataSource.getUser() {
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
                    authLocalDataSource.updateUser(updatedUser)
                }
                
                print("✅ 자동 로그인 설정 업데이트 성공")
                return .success(())
            } else {
                return .failure(AuthError.updateFailed(response.message))
            }
        } catch {
            print("❌ 자동 로그인 설정 업데이트 에러: \(error)")
            return .failure(error)
        }
    }
}
