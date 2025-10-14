// FranchiseService.swift
import Foundation

protocol FranchiseServiceProtocol {
    func getFranchises(page: Int, size: Int, sortOrder: String) async throws -> FranchiseListResponse
    func getFranchisesByCategory(category: String, page: Int, size: Int, sortOrder: String) async throws -> FranchiseListResponse
    func getFranchiseById(id: String) async throws -> FranchiseDetailResponse
    func getCategories() async throws -> CategoryResponse
    func searchFranchises(query: String, page: Int, size: Int, sortOrder: String) async throws -> FranchiseListResponse
    func getMetadata() async throws -> MetadataResponse
}

class FranchiseService: FranchiseServiceProtocol {
    func getMetadata() async throws -> MetadataResponse {
            print("🌐 [Franchise] 메타데이터 요청 (마지막 ID 조회)")
            
            let endpoint = FranchiseEndpoints.metadata
            
            guard let url = URL(string: networkManager.baseURL + endpoint.path) else {
                throw NetworkError.invalidURL
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            print("📡 [Franchise] 메타데이터 HTTP Status: \(httpResponse.statusCode)")
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw NetworkError.unknown(httpResponse.statusCode)
            }
            
            // JSON 디코딩
            let decoded = try JSONDecoder().decode(MetadataResponse.self, from: data)
            
            // 도메인 모델로 변환하여 정보 출력
            let domainMetadata = decoded.data.toDomainModel()
            print("✅ [Franchise] 메타데이터 수신:")
            print("   마지막 ID: \(decoded.data.lastCompanyId)")
            print("   계산된 총 페이지: \(domainMetadata.totalPages)")
            print("   계산된 총 데이터: \(domainMetadata.totalElements)")
            
            return decoded
        }
    
    private let networkManager: NetworkManager
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
        print("📦 FranchiseService 생성됨")
    }
    
    // MARK: - 1. 전체 프랜차이즈 목록 조회
    func getFranchises(page: Int, size: Int, sortOrder: String = "asc") async throws -> FranchiseListResponse {
        print("🌐 [Franchise] 목록 요청: page=\(page), size=\(size), sortOrder=\(sortOrder)")
        
        let endpoint = FranchiseEndpoints.list(page: page, size: size, sortOrder: sortOrder)
        
        guard let url = URL(string: networkManager.baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        print("📡 [Franchise] HTTP Status: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.unknown(httpResponse.statusCode)
        }
        
        let decoded = try JSONDecoder().decode(FranchiseListResponse.self, from: data)
        print("✅ [Franchise] 목록 수신: \(decoded.data?.content.count ?? 0)개")
        
        return decoded
    }
    
    // MARK: - 2. 카테고리별 프랜차이즈 목록 조회
    func getFranchisesByCategory(category: String, page: Int, size: Int, sortOrder: String = "asc") async throws -> FranchiseListResponse {
        print("🌐 [Franchise] 카테고리별 목록 요청: category=\(category), page=\(page), size=\(size)")
        
        let endpoint = FranchiseEndpoints.listByCategory(
            category: category,
            page: page,
            size: size,
            sortOrder: sortOrder
        )
        
        guard let url = URL(string: networkManager.baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        print("📡 [Franchise] HTTP Status: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.unknown(httpResponse.statusCode)
        }
        
        let decoded = try JSONDecoder().decode(FranchiseListResponse.self, from: data)
        print("✅ [Franchise] 카테고리별 목록 수신: \(decoded.data?.content.count ?? 0)개")
        
        return decoded
    }
    
    // MARK: - 3. 프랜차이즈 상세 조회
    func getFranchiseById(id: String) async throws -> FranchiseDetailResponse {
        print("🌐 [Franchise] 상세 요청: id=\(id)")
        
        guard let idInt = Int(id) else {
            throw NetworkError.invalidURL
        }
        
        let endpoint = FranchiseEndpoints.detail(id: idInt)
        
        guard let url = URL(string: networkManager.baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        print("📡 [Franchise] HTTP Status: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.unknown(httpResponse.statusCode)
        }
        
        let decoded = try JSONDecoder().decode(FranchiseDetailResponse.self, from: data)
        print("✅ [Franchise] 상세 수신: \(decoded.data?.name ?? "")")
        
        return decoded
    }
    
    // MARK: - 4. 카테고리 목록 조회
    func getCategories() async throws -> CategoryResponse {
        print("🌐 [Franchise] 카테고리 요청")
        
        let endpoint = FranchiseEndpoints.categories
        
        guard let url = URL(string: networkManager.baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        print("📡 [Franchise] HTTP Status: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.unknown(httpResponse.statusCode)
        }
        
        let decoded = try JSONDecoder().decode(CategoryResponse.self, from: data)
        let categoryNames = decoded.data.map { $0.name }.joined(separator: ", ")
        print("✅ [Franchise] 카테고리 수신: \(decoded.data.count)개")
        print("📋 [Franchise] 카테고리 목록: \(categoryNames)")
        
        return decoded
    }
    
    // MARK: - 5. 프랜차이즈 검색
    func searchFranchises(query: String, page: Int = 1, size: Int = 20, sortOrder: String = "asc") async throws -> FranchiseListResponse {
        print("🌐 [Franchise] 검색 요청: query=\(query), page=\(page), size=\(size)")
        
        let endpoint = FranchiseEndpoints.search(
            query: query,
            page: page,
            size: size,
            sortOrder: sortOrder
        )
        
        guard let url = URL(string: networkManager.baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        print("📡 [Franchise] HTTP Status: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.unknown(httpResponse.statusCode)
        }
        
        let decoded = try JSONDecoder().decode(FranchiseListResponse.self, from: data)
        print("✅ [Franchise] 검색 결과: \(decoded.data?.content.count ?? 0)개")
        
        return decoded
    }
}

