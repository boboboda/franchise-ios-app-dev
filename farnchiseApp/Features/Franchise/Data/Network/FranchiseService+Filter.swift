//
//  FranchiseService+Filter.swift
//  farnchiseApp
//
//  프랜차이즈 필터 API 호출 함수
//

import Foundation

// MARK: - FranchiseService Extension (필터)

extension FranchiseService {
    
    /// 고급 필터로 프랜차이즈 조회
    ///
    /// 사용자가 선택한 필터 조건에 맞는 프랜차이즈 목록을 조회합니다
    ///
    /// - Parameters:
    ///   - filter: 필터 조건
    ///
    /// - Returns: 필터링된 프랜차이즈 목록 (페이징 포함)
    ///
    /// - Throws: 네트워크 오류 또는 디코딩 오류
    ///
    /// - Example:
    /// ```swift
    /// var filter = FranchiseFilterRequest()
    /// filter.minInvestment = 50_000_000
    /// filter.maxInvestment = 100_000_000
    /// filter.maxTerminationRate = 5
    ///
    /// let response = try await franchiseService.getFranchisesWithFilter(filter: filter)
    /// print("총 \(response.data?.totalElements ?? 0)개 중 \(response.data?.content.count ?? 0)개 조회")
    /// ```
    func getFranchisesWithFilter(filter: FranchiseFilterRequest) async throws -> FranchiseListResponse {
        
        print("🌐 [Franchise] 필터 요청 시작")
        print("📊 [Franchise] 필터 조건: \(filter)")
        
        // STEP 1: URL 구성
        let endpoint = FranchiseEndpoints.filter(filter: filter)
        
        guard var urlComponents = URLComponents(string: networkManager.baseURL + endpoint.path) else {
            print("❌ [Franchise] 잘못된 URL")
            throw NetworkError.invalidURL
        }
        
        // STEP 2: Query Parameters 추가
        urlComponents.queryItems = filter.toQueryItems()
        
        guard let url = urlComponents.url else {
            print("❌ [Franchise] URL 생성 실패")
            throw NetworkError.invalidURL
        }
        
        print("📡 [Franchise] 요청 URL: \(url.absoluteString)")
        
        // STEP 3: URLRequest 생성
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // STEP 4: 네트워크 요청
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // STEP 5: HTTP 상태 코드 확인
        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ [Franchise] 잘못된 응답")
            throw NetworkError.invalidResponse
        }
        
        print("📡 [Franchise] HTTP Status: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            print("❌ [Franchise] HTTP 에러: \(httpResponse.statusCode)")
            throw NetworkError.unknown(httpResponse.statusCode)
        }
        
        // STEP 6: JSON 디코딩
        do {
            let decoded = try JSONDecoder().decode(FranchiseListResponse.self, from: data)
            
            let count = decoded.data?.content.count ?? 0
            let total = decoded.data?.totalElements ?? 0
            
            print("✅ [Franchise] 필터 조회 성공: 총 \(total)개 중 \(count)개 조회")
            
            return decoded
        } catch {
            print("❌ [Franchise] 디코딩 실패: \(error)")
            throw NetworkError.invalidResponse
        }
    }
    
    /// 필터 적용된 프랜차이즈 조회 (간편 버전 - 투자금만)
    ///
    /// 투자금 범위만 설정하여 빠르게 조회
    ///
    /// - Parameters:
    ///   - minInvestment: 최소 투자금
    ///   - maxInvestment: 최대 투자금
    ///   - page: 페이지 번호 (기본값: 1)
    ///   - size: 페이지 크기 (기본값: 20)
    ///
    /// - Returns: 필터링된 프랜차이즈 목록
    func getFranchisesByInvestment(
        min minInvestment: Int,
        max maxInvestment: Int,
        page: Int = 1,
        size: Int = 20
    ) async throws -> FranchiseListResponse {
        
        var filter = FranchiseFilterRequest()
        filter.minInvestment = minInvestment
        filter.maxInvestment = maxInvestment
        filter.page = page
        filter.size = size
        
        return try await getFranchisesWithFilter(filter: filter)
    }
    
    /// 카테고리 + 투자금으로 필터링 (간편 버전)
    ///
    /// - Parameters:
    ///   - category: 카테고리 (예: "외식")
    ///   - minInvestment: 최소 투자금
    ///   - maxInvestment: 최대 투자금
    ///
    /// - Returns: 필터링된 프랜차이즈 목록
    func getFranchisesByCategoryAndInvestment(
        category: String,
        min minInvestment: Int,
        max maxInvestment: Int
    ) async throws -> FranchiseListResponse {
        
        var filter = FranchiseFilterRequest()
        filter.category = category
        filter.minInvestment = minInvestment
        filter.maxInvestment = maxInvestment
        
        return try await getFranchisesWithFilter(filter: filter)
    }
}
