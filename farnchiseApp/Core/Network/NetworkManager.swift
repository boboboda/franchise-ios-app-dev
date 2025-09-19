// Core/Network/NetworkManager.swift (개선됨)
import Foundation

enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
    case PATCH = "PATCH"
}

protocol EndpointProtocol {
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var body: Data? { get }
}

class NetworkManager {
    
    let baseURL: String
    private let session: URLSession
    
    // Singleton 제거 - DI로 주입받도록 변경
    init(baseURL: String, session: URLSession = URLSession.shared) {
        self.baseURL = baseURL
        self.session = session
        print("🌐 NetworkManager 생성됨 - BaseURL: \(baseURL)")
    }
    
    func request<T: Codable>(
        endpoint: EndpointProtocol,
        responseType: T.Type
    ) async throws -> T {
        
        // URL 생성
        guard let url = URL(string: baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }
        
        // URLRequest 생성
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body
        
        // 헤더 설정
        for (key, value) in endpoint.headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // 타임아웃 설정
        request.timeoutInterval = 30.0
        
        // 디버그 로그
        logRequest(endpoint: endpoint, url: url)
        
        do {
            // 네트워크 요청
            let (data, response) = try await session.data(for: request)
            
            // 응답 검증
            try validateResponse(response: response, data: data)
            
            // JSON 디코딩
            return try decodeResponse(data: data, responseType: responseType)
            
        } catch let error as NetworkError {
            throw error
        } catch {
            print("❌ Network Error: \(error)")
            throw NetworkError.networkError(error)
        }
    }
    
    // MARK: - Private Methods
    
    private func logRequest(endpoint: EndpointProtocol, url: URL) {
        print("🌐 [\(endpoint.method.rawValue)] \(url)")
        
        // 헤더 로그 (민감정보 제외)
        let safeHeaders = endpoint.headers.filter { !$0.key.lowercased().contains("authorization") }
        if !safeHeaders.isEmpty {
            print("📋 Headers: \(safeHeaders)")
        }
        
        // 요청 바디 로그
        if let body = endpoint.body,
           let bodyString = String(data: body, encoding: .utf8) {
            print("📤 Request Body: \(bodyString)")
        }
    }
    
    private func validateResponse(response: URLResponse, data: Data) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        print("📥 Response Status: \(httpResponse.statusCode)")
        
        // 응답 데이터 로그 (민감정보 제외)
        if let responseString = String(data: data, encoding: .utf8) {
            let truncatedResponse = responseString.count > 500
                ? String(responseString.prefix(500)) + "..."
                : responseString
            print("📥 Response Body: \(truncatedResponse)")
        }
        
        // 상태 코드별 처리
        switch httpResponse.statusCode {
        case 200...299:
            // 성공
            break
        case 400:
            throw NetworkError.badRequest
        case 401:
            throw NetworkError.unauthorized
        case 403:
            throw NetworkError.forbidden
        case 404:
            throw NetworkError.notFound
        case 500...599:
            throw NetworkError.serverError
        default:
            throw NetworkError.unknown(httpResponse.statusCode)
        }
    }
    
    private func decodeResponse<T: Codable>(data: Data, responseType: T.Type) throws -> T {
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(T.self, from: data)
        } catch {
            print("❌ Decoding Error: \(error)")
            
            // 디코딩 실패 시 원본 데이터 출력 (디버그용)
            if let responseString = String(data: data, encoding: .utf8) {
                print("🔍 Failed to decode data: \(responseString)")
            }
            
            throw NetworkError.decodingError(error)
        }
    }
}

// MARK: - NetworkError
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case badRequest
    case unauthorized
    case forbidden
    case notFound
    case serverError
    case networkError(Error)
    case decodingError(Error)
    case unknown(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "잘못된 URL입니다"
        case .invalidResponse:
            return "잘못된 응답입니다"
        case .badRequest:
            return "잘못된 요청입니다"
        case .unauthorized:
            return "인증이 필요합니다"
        case .forbidden:
            return "접근 권한이 없습니다"
        case .notFound:
            return "요청한 리소스를 찾을 수 없습니다"
        case .serverError:
            return "서버 오류가 발생했습니다"
        case .networkError(let error):
            return "네트워크 오류: \(error.localizedDescription)"
        case .decodingError(let error):
            return "데이터 파싱 오류: \(error.localizedDescription)"
        case .unknown(let statusCode):
            return "알 수 없는 오류 (상태 코드: \(statusCode))"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "인터넷 연결을 확인하고 다시 시도해주세요"
        case .unauthorized:
            return "다시 로그인해주세요"
        case .serverError:
            return "잠시 후 다시 시도해주세요"
        default:
            return nil
        }
    }
}
