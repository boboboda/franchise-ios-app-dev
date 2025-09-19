// Features/Auth/Data/Network/AuthService.swift (TokenManager DI 대응)
import Foundation

protocol AuthServiceProtocol {
    func login(_ request: LoginRequest) async throws -> AuthResponse
    func signUp(_ request: SignUpRequest) async throws -> AuthResponse
    func logout(token: String) async throws -> SimpleResponse
    func getCurrentUser(token: String) async throws -> UserInfoResponse
    func updateFcmToken(_ request: UpdateFcmTokenRequest, token: String) async throws -> SimpleResponse
    func updateAutoLoginState(_ request: UpdateAutoLoginRequest, token: String) async throws -> SimpleResponse
}

class AuthService: AuthServiceProtocol {
    private let networkManager: NetworkManager
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
        print("🔐 AuthService 생성됨")
    }
    
    func login(_ request: LoginRequest) async throws -> AuthResponse {
        return try await networkManager.request(
            endpoint: AuthEndpoint.login(request),
            responseType: AuthResponse.self
        )
    }
    
    func signUp(_ request: SignUpRequest) async throws -> AuthResponse {
        return try await networkManager.request(
            endpoint: AuthEndpoint.signUp(request),
            responseType: AuthResponse.self
        )
    }
    
    func logout(token: String) async throws -> SimpleResponse {
        return try await networkManager.request(
            endpoint: AuthEndpoint.logout(token),
            responseType: SimpleResponse.self
        )
    }
    
    func getCurrentUser(token: String) async throws -> UserInfoResponse {
        return try await networkManager.request(
            endpoint: AuthEndpoint.getCurrentUser(token),
            responseType: UserInfoResponse.self
        )
    }
    
    func updateFcmToken(_ request: UpdateFcmTokenRequest, token: String) async throws -> SimpleResponse {
        return try await networkManager.request(
            endpoint: AuthEndpoint.updateFcmToken(request, token),
            responseType: SimpleResponse.self
        )
    }
    
    func updateAutoLoginState(_ request: UpdateAutoLoginRequest, token: String) async throws -> SimpleResponse {
        return try await networkManager.request(
            endpoint: AuthEndpoint.updateAutoLogin(request, token),
            responseType: SimpleResponse.self
        )
    }
}
