// Features/Auth/Domain/Repository/AuthRepositoryProtocol.swift
import Foundation

protocol AuthRepositoryProtocol {
    /// 앱 시작 시 토큰 체크 및 초기화
    func initialize() async
    
    /// 현재 로그인 상태 확인
    func isLoggedIn() -> Bool
    
    /// 현재 유저 정보 가져오기
    func getCurrentUser() async -> User?
    
    /// 로그인
    func login(request: LoginRequest) async -> Result<User, Error>
    
    /// 회원가입
    func signUp(request: SignUpRequest) async -> Result<User, Error>
    
    /// 로그아웃
    func logout() async -> Result<Void, Error>
    
    /// FCM 토큰 업데이트
    func updateFcmToken(_ token: String) async -> Result<Void, Error>
    
    /// 자동 로그인 설정 변경
    func updateAutoLoginState(_ autoLogin: Bool) async -> Result<Void, Error>
    
    func deleteUser(userId: String) async throws
    
    func deleteAllUser() async throws
}
