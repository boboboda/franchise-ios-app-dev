// Features/Auth/Data/Network/AuthEndpoint.swift (TokenManager DI 대응)
import Foundation

enum AuthEndpoint {
    case login(LoginRequest)
    case signUp(SignUpRequest)
    case logout(String?) // 토큰을 직접 전달받음
    case getCurrentUser(String?) // 토큰을 직접 전달받음
    case updateFcmToken(UpdateFcmTokenRequest, String?) // 토큰을 직접 전달받음
    case updateAutoLogin(UpdateAutoLoginRequest, String?) // 토큰을 직접 전달받음
}

extension AuthEndpoint: EndpointProtocol {
    var path: String {
        switch self {
        case .login:
            return "/auth/login"
        case .signUp:
            return "/auth/signup"
        case .logout:
            return "/auth/logout"
        case .getCurrentUser:
            return "/auth/user"
        case .updateFcmToken:
            return "/auth/fcm-token"
        case .updateAutoLogin:
            return "/auth/auto-login"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .login, .signUp, .updateFcmToken, .updateAutoLogin:
            return .POST
        case .logout:
            return .POST
        case .getCurrentUser:
            return .GET
        }
    }
    
    var body: Data? {
        switch self {
        case .login(let request):
            return try? JSONEncoder().encode(request)
        case .signUp(let request):
            return try? JSONEncoder().encode(request)
        case .updateFcmToken(let request, _):
            return try? JSONEncoder().encode(request)
        case .updateAutoLogin(let request, _):
            return try? JSONEncoder().encode(request)
        case .logout, .getCurrentUser:
            return nil
        }
    }
    
    var headers: [String: String] {
        var headers = ["Content-Type": "application/json"]
        
        // 토큰이 필요한 엔드포인트 - 토큰을 매개변수로 받음
        switch self {
        case .logout(let token):
            if let token = token {
                headers["Authorization"] = "Bearer \(token)"
            }
        case .getCurrentUser(let token):
            if let token = token {
                headers["Authorization"] = "Bearer \(token)"
            }
        case .updateFcmToken(_, let token):
            if let token = token {
                headers["Authorization"] = "Bearer \(token)"
            }
        case .updateAutoLogin(_, let token):
            if let token = token {
                headers["Authorization"] = "Bearer \(token)"
            }
        default:
            break
        }
        
        return headers
    }
}
