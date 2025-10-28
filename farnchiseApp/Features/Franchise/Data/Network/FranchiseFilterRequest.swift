//
//  FranchiseFilterRequest.swift
//  farnchiseApp
//
//  필터 API 요청에 사용되는 모델
//

import Foundation

/// 프랜차이즈 필터 요청 파라미터
///
/// 사용자가 선택한 필터 조건을 서버로 전송하기 위한 구조체
/// 모든 필드는 optional이며, 값이 있는 필드만 Query Parameter로 전송됩니다
struct FranchiseFilterRequest {
    
    // MARK: - 투자금 필터
    
    /// 최소 투자금 (원)
    /// 예: 50000000 (5천만원)
    var minInvestment: Int?
    
    /// 최대 투자금 (원)
    /// 예: 100000000 (1억원)
    var maxInvestment: Int?
    
    // MARK: - 매출 필터
    
    /// 최소 평균매출 (원)
    /// 예: 200000000 (2억원)
    var minRevenue: Int?
    
    /// 최대 평균매출 (원)
    /// 예: 500000000 (5억원)
    var maxRevenue: Int?
    
    // MARK: - 가맹점 수 필터
    
    /// 최소 가맹점 수
    /// 예: 100
    var minStores: Int?
    
    /// 최대 가맹점 수
    /// 예: 500
    var maxStores: Int?
    
    // MARK: - 해지율 필터
    
    /// 최대 해지율 (%)
    /// 예: 5 → 해지율 5% 이하만 조회
    var maxTerminationRate: Int?
    
    // MARK: - 로열티 필터
    
    /// 로열티 유무
    /// - true: 로열티 있는 브랜드만
    /// - false: 로열티 없는 브랜드만
    /// - nil: 전체
    var hasRoyalty: Bool?
    
    // MARK: - 카테고리 필터
    
    /// 업종 카테고리
    /// 예: "외식", "서비스", "도소매"
    var category: String?
    
    // MARK: - 페이징 & 정렬
    
    /// 페이지 번호 (1부터 시작)
    var page: Int = 1
    
    /// 페이지당 항목 수
    var size: Int = 20
    
    /// 정렬 순서
    /// - "asc": 오래된순
    /// - "desc": 최신순
    var sortOrder: String = "desc"
    
    // MARK: - 초기화
    
    /// 기본 생성자
    /// 모든 필터가 비어있는 상태로 초기화
    init() {}
    
    /// 편의 생성자 - 투자금 범위만 설정
    init(minInvestment: Int, maxInvestment: Int) {
        self.minInvestment = minInvestment
        self.maxInvestment = maxInvestment
    }
    
    // MARK: - Query Parameters 변환
    
    /// 필터 조건을 URLQueryItem 배열로 변환
    ///
    /// nil이 아닌 필드만 Query Parameter로 변환합니다
    ///
    /// - Returns: URLQueryItem 배열
    ///
    /// - Example:
    /// ```swift
    /// var filter = FranchiseFilterRequest()
    /// filter.minInvestment = 50000000
    /// filter.maxInvestment = 100000000
    ///
    /// let queryItems = filter.toQueryItems()
    /// // [
    /// //   URLQueryItem(name: "minInvestment", value: "50000000"),
    /// //   URLQueryItem(name: "maxInvestment", value: "100000000"),
    /// //   URLQueryItem(name: "page", value: "1"),
    /// //   URLQueryItem(name: "size", value: "20"),
    /// //   URLQueryItem(name: "sortOrder", value: "desc")
    /// // ]
    /// ```
    func toQueryItems() -> [URLQueryItem] {
        var items: [URLQueryItem] = []
        
        // 투자금 필터
        if let minInvestment = minInvestment {
            items.append(URLQueryItem(name: "minInvestment", value: "\(minInvestment)"))
        }
        if let maxInvestment = maxInvestment {
            items.append(URLQueryItem(name: "maxInvestment", value: "\(maxInvestment)"))
        }
        
        // 매출 필터
        if let minRevenue = minRevenue {
            items.append(URLQueryItem(name: "minRevenue", value: "\(minRevenue)"))
        }
        if let maxRevenue = maxRevenue {
            items.append(URLQueryItem(name: "maxRevenue", value: "\(maxRevenue)"))
        }
        
        // 가맹점 수 필터
        if let minStores = minStores {
            items.append(URLQueryItem(name: "minStores", value: "\(minStores)"))
        }
        if let maxStores = maxStores {
            items.append(URLQueryItem(name: "maxStores", value: "\(maxStores)"))
        }
        
        // 해지율 필터
        if let maxTerminationRate = maxTerminationRate {
            items.append(URLQueryItem(name: "maxTerminationRate", value: "\(maxTerminationRate)"))
        }
        
        // 로열티 필터
        if let hasRoyalty = hasRoyalty {
            items.append(URLQueryItem(name: "hasRoyalty", value: hasRoyalty ? "true" : "false"))
        }
        
        // 카테고리 필터
        if let category = category {
            items.append(URLQueryItem(name: "category", value: category))
        }
        
        // 페이징 & 정렬 (항상 포함)
        items.append(URLQueryItem(name: "page", value: "\(page)"))
        items.append(URLQueryItem(name: "size", value: "\(size)"))
        items.append(URLQueryItem(name: "sortOrder", value: sortOrder))
        
        return items
    }
    
    // MARK: - 필터 활성화 여부
    
    /// 필터가 적용되었는지 확인
    ///
    /// 기본값(page, size, sortOrder)을 제외한 필터가 하나라도 설정되어 있으면 true
    ///
    /// - Returns: 필터 활성화 여부
    var isActive: Bool {
        return minInvestment != nil ||
               maxInvestment != nil ||
               minRevenue != nil ||
               maxRevenue != nil ||
               minStores != nil ||
               maxStores != nil ||
               maxTerminationRate != nil ||
               hasRoyalty != nil ||
               category != nil
    }
    
    /// 필터 초기화
    ///
    /// 모든 필터 조건을 기본값으로 되돌립니다
    mutating func reset() {
        minInvestment = nil
        maxInvestment = nil
        minRevenue = nil
        maxRevenue = nil
        minStores = nil
        maxStores = nil
        maxTerminationRate = nil
        hasRoyalty = nil
        category = nil
        page = 1
        size = 20
        sortOrder = "desc"
    }
}

// MARK: - 편의 생성자 확장

extension FranchiseFilterRequest {
    
    /// 초보 창업자 추천 필터 프리셋
    ///
    /// - 투자금: 3천만원 ~ 8천만원
    /// - 해지율: 3% 이하
    /// - 로열티: 없음
    static var forBeginners: FranchiseFilterRequest {
        var filter = FranchiseFilterRequest()
        filter.minInvestment = 30_000_000
        filter.maxInvestment = 80_000_000
        filter.maxTerminationRate = 3
        filter.hasRoyalty = false
        return filter
    }
    
    /// 고매출 브랜드 필터 프리셋
    ///
    /// - 평균매출: 5억원 이상
    /// - 가맹점: 100개 이상
    static var highRevenue: FranchiseFilterRequest {
        var filter = FranchiseFilterRequest()
        filter.minRevenue = 500_000_000
        filter.minStores = 100
        return filter
    }
    
    /// 안정적인 브랜드 필터 프리셋
    ///
    /// - 해지율: 3% 이하
    /// - 가맹점: 50개 이상
    static var stable: FranchiseFilterRequest {
        var filter = FranchiseFilterRequest()
        filter.maxTerminationRate = 3
        filter.minStores = 50
        return filter
    }
}

// MARK: - CustomStringConvertible (디버깅용)

extension FranchiseFilterRequest: CustomStringConvertible {
    var description: String {
        var parts: [String] = []
        
        if let min = minInvestment, let max = maxInvestment {
            parts.append("투자금: \(formatNumber(min))원 ~ \(formatNumber(max))원")
        }
        if let min = minRevenue, let max = maxRevenue {
            parts.append("매출: \(formatNumber(min))원 ~ \(formatNumber(max))원")
        }
        if let min = minStores, let max = maxStores {
            parts.append("점포수: \(min) ~ \(max)개")
        }
        if let maxRate = maxTerminationRate {
            parts.append("해지율: \(maxRate)% 이하")
        }
        if let hasRoyalty = hasRoyalty {
            parts.append("로열티: \(hasRoyalty ? "있음" : "없음")")
        }
        if let category = category {
            parts.append("카테고리: \(category)")
        }
        
        return parts.isEmpty ? "필터 없음" : parts.joined(separator: ", ")
    }
    
    private func formatNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
}
