//
//  FranchiseFilterViewModel.swift
//  farnchiseApp
//
//  프랜차이즈 필터 상태 관리 ViewModel
//

import Foundation
import Combine

/// 프랜차이즈 필터 ViewModel
///
/// 필터 UI의 상태를 관리하고 필터링된 결과를 제공합니다
@MainActor
class FranchiseFilterViewModel: ObservableObject {
    
    // MARK: - Published Properties (UI 바인딩)
    
    /// 필터링된 프랜차이즈 목록
    @Published var franchises: [FranchiseListItemDTO] = []  // ← 타입 수정
    
    /// 로딩 상태
    @Published var isLoading: Bool = false
    
    /// 에러 메시지
    @Published var errorMessage: String?
    
    /// 에러 발생 여부
    @Published var showError: Bool = false
    
    // MARK: - 투자금 필터
    
    /// 투자금 최소값 (원)
    @Published var minInvestment: Double = 0
    
    /// 투자금 최대값 (원)
    @Published var maxInvestment: Double = 500_000_000
    
    /// 투자금 슬라이더 활성화 여부
    @Published var investmentFilterEnabled: Bool = false
    
    // MARK: - 매출 필터
    
    /// 평균매출 최소값 (원)
    @Published var minRevenue: Double = 0
    
    /// 평균매출 최대값 (원)
    @Published var maxRevenue: Double = 1_000_000_000
    
    /// 매출 슬라이더 활성화 여부
    @Published var revenueFilterEnabled: Bool = false
    
    // MARK: - 가맹점 수 필터
    
    /// 최소 가맹점 수
    @Published var minStores: String = ""
    
    /// 최대 가맹점 수
    @Published var maxStores: String = ""
    
    /// 가맹점 수 필터 활성화 여부
    @Published var storesFilterEnabled: Bool = false
    
    // MARK: - 해지율 필터
    
    /// 최대 해지율 (%)
    @Published var maxTerminationRate: String = ""
    
    /// 해지율 필터 활성화 여부
    @Published var terminationRateFilterEnabled: Bool = false
    
    // MARK: - 로열티 필터
    
    /// 로열티 필터 옵션
    @Published var royaltyFilter: RoyaltyFilterOption = .all
    
    // MARK: - 카테고리 필터
    
    /// 선택된 카테고리
    @Published var selectedCategory: String?
    
    // MARK: - 페이징
    
    /// 현재 페이지
    @Published var currentPage: Int = 1
    
    /// 전체 페이지 수
    @Published var totalPages: Int = 0
    
    /// 전체 아이템 수
    @Published var totalElements: Int = 0
    
    /// 다음 페이지 존재 여부
    @Published var hasNext: Bool = false
    
    /// 이전 페이지 존재 여부
    @Published var hasPrevious: Bool = false
    
    // MARK: - Constants (필터 범위 설정)
    
    /// 투자금 범위
    struct InvestmentRange {
        static let min: Double = 0
        static let max: Double = 500_000_000  // 5억원
        static let step: Double = 10_000_000  // 1천만원 단위
    }
    
    /// 매출 범위
    struct RevenueRange {
        static let min: Double = 0
        static let max: Double = 1_000_000_000  // 10억원
        static let step: Double = 50_000_000    // 5천만원 단위
    }
    
    /// 가맹점 수 범위
    struct StoresRange {
        static let min: Int = 0
        static let max: Int = 1000
    }
    
    /// 해지율 범위
    struct TerminationRateRange {
        static let min: Int = 0
        static let max: Int = 100  // 최대 100%
    }
    
    // MARK: - Dependencies
    
    private let franchiseService: FranchiseService
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init(franchiseService: FranchiseService) {
        self.franchiseService = franchiseService
        setupDefaultValues()
        print("🎛️ [FilterViewModel] 초기화 완료")
    }
    
    /// 기본값 설정
    private func setupDefaultValues() {
        // 투자금 기본값: 전체 범위
        minInvestment = InvestmentRange.min
        maxInvestment = InvestmentRange.max
        
        // 매출 기본값: 전체 범위
        minRevenue = RevenueRange.min
        maxRevenue = RevenueRange.max
    }
    
    // MARK: - Filter Actions
    
    /// 필터 적용
    ///
    /// 현재 설정된 필터 조건으로 프랜차이즈를 조회합니다
    func applyFilter() async {
        isLoading = true
        errorMessage = nil
        currentPage = 1  // 필터 적용 시 첫 페이지로
        
        do {
            let filter = buildFilterRequest()
            print("📊 [FilterViewModel] 필터 적용: \(filter)")
            
            let response = try await franchiseService.getFranchisesWithFilter(filter: filter)
            
            // 응답 데이터 확인
            guard let data = response.data else {
                throw NSError(domain: "FilterViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "응답 데이터가 없습니다"])
            }
            
            // 결과 업데이트
            self.franchises = data.content  // ← 이제 타입 일치
            self.totalPages = data.totalPages
            self.totalElements = data.totalElements
            self.currentPage = data.currentPage
            self.hasNext = data.hasNext
            self.hasPrevious = data.hasPrevious
            
            print("✅ [FilterViewModel] 필터 적용 성공: \(data.totalElements)개 중 \(data.content.count)개 조회")
            
        } catch {
            self.errorMessage = "필터 조회 실패: \(error.localizedDescription)"
            self.showError = true
            print("❌ [FilterViewModel] 필터 적용 실패: \(error)")
        }
        
        isLoading = false
    }
    
    /// 필터 초기화
    ///
    /// 모든 필터 조건을 기본값으로 되돌립니다
    func resetFilter() {
        // 투자금 초기화
        minInvestment = InvestmentRange.min
        maxInvestment = InvestmentRange.max
        investmentFilterEnabled = false
        
        // 매출 초기화
        minRevenue = RevenueRange.min
        maxRevenue = RevenueRange.max
        revenueFilterEnabled = false
        
        // 가맹점 수 초기화
        minStores = ""
        maxStores = ""
        storesFilterEnabled = false
        
        // 해지율 초기화
        maxTerminationRate = ""
        terminationRateFilterEnabled = false
        
        // 로열티 초기화
        royaltyFilter = .all
        
        // 카테고리 초기화
        selectedCategory = nil
        
        // 결과 초기화
        franchises = []
        currentPage = 1
        totalPages = 0
        totalElements = 0
        
        print("🔄 [FilterViewModel] 필터 초기화 완료")
    }
    
    /// FranchiseFilterRequest 생성
    ///
    /// 현재 ViewModel의 상태를 FranchiseFilterRequest로 변환합니다
    ///
    /// - Returns: API 요청용 필터 객체
    private func buildFilterRequest() -> FranchiseFilterRequest {
        var filter = FranchiseFilterRequest()
        
        // 투자금 필터 (활성화된 경우에만)
        if investmentFilterEnabled {
            filter.minInvestment = Int(minInvestment)
            filter.maxInvestment = Int(maxInvestment)
        }
        
        // 매출 필터 (활성화된 경우에만)
        if revenueFilterEnabled {
            filter.minRevenue = Int(minRevenue)
            filter.maxRevenue = Int(maxRevenue)
        }
        
        // 가맹점 수 필터 (값이 있는 경우에만)
        if storesFilterEnabled {
            if let min = Int(minStores), min > 0 {
                filter.minStores = min
            }
            if let max = Int(maxStores), max > 0 {
                filter.maxStores = max
            }
        }
        
        // 해지율 필터 (값이 있는 경우에만)
        if terminationRateFilterEnabled {
            if let max = Int(maxTerminationRate), max > 0 {
                filter.maxTerminationRate = max
            }
        }
        
        // 로열티 필터
        switch royaltyFilter {
        case .withRoyalty:
            filter.hasRoyalty = true
        case .withoutRoyalty:
            filter.hasRoyalty = false
        case .all:
            filter.hasRoyalty = nil
        }
        
        // 카테고리 필터
        filter.category = selectedCategory
        
        // 페이징
        filter.page = currentPage
        filter.size = 20
        
        return filter
    }
    
    // MARK: - Pagination
    
    /// 다음 페이지 로드
    func loadNextPage() async {
        guard hasNext, !isLoading else { return }
        
        currentPage += 1
        isLoading = true
        
        do {
            let filter = buildFilterRequest()
            let response = try await franchiseService.getFranchisesWithFilter(filter: filter)
            
            guard let data = response.data else { return }
            
            // 기존 목록에 추가
            self.franchises.append(contentsOf: data.content)
            self.hasNext = data.hasNext
            self.hasPrevious = data.hasPrevious
            
            print("✅ [FilterViewModel] \(currentPage) 페이지 로드 완료")
            
        } catch {
            self.errorMessage = "페이지 로드 실패: \(error.localizedDescription)"
            self.showError = true
            currentPage -= 1  // 실패 시 원복
        }
        
        isLoading = false
    }
    
    // MARK: - Convenience Methods
    
    /// 필터가 활성화되어 있는지 확인
    ///
    /// - Returns: 하나라도 활성화된 필터가 있으면 true
    var hasActiveFilter: Bool {
        return investmentFilterEnabled ||
               revenueFilterEnabled ||
               storesFilterEnabled ||
               terminationRateFilterEnabled ||
               royaltyFilter != .all ||
               selectedCategory != nil
    }
    
    /// 투자금 포맷팅
    ///
    /// - Parameter value: 투자금 (원)
    /// - Returns: 포맷된 문자열 (예: "5천만원")
    func formatInvestment(_ value: Double) -> String {
        let million = value / 1_000_000
        if million >= 10_000 {
            return "\(Int(million / 10_000))억원"
        } else {
            return "\(Int(million / 10))천만원"
        }
    }
    
    /// 매출 포맷팅
    ///
    /// - Parameter value: 매출 (원)
    /// - Returns: 포맷된 문자열 (예: "2억원")
    func formatRevenue(_ value: Double) -> String {
        let million = value / 1_000_000
        if million >= 10_000 {
            return "\(Int(million / 10_000))억원"
        } else if million >= 1000 {
            let billion = million / 10_000
            return String(format: "%.1f억원", billion)
        } else {
            return "\(Int(million / 10))천만원"
        }
    }
}

// MARK: - RoyaltyFilterOption

/// 로열티 필터 옵션
enum RoyaltyFilterOption: String, CaseIterable {
    case all = "전체"
    case withRoyalty = "로열티 있음"
    case withoutRoyalty = "로열티 없음"
    
    var icon: String {
        switch self {
        case .all:
            return "circle"
        case .withRoyalty:
            return "checkmark.circle.fill"
        case .withoutRoyalty:
            return "xmark.circle.fill"
        }
    }
}

// MARK: - Preset Extension

extension FranchiseFilterViewModel {
    
    /// 프리셋 적용
    ///
    /// - Parameter preset: 적용할 프리셋
    func applyPreset(_ preset: FranchiseFilterRequest) {
        // ViewModel 상태 업데이트
        if let min = preset.minInvestment, let max = preset.maxInvestment {
            minInvestment = Double(min)
            maxInvestment = Double(max)
            investmentFilterEnabled = true
        }
        
        if let min = preset.minRevenue, let max = preset.maxRevenue {
            minRevenue = Double(min)
            maxRevenue = Double(max)
            revenueFilterEnabled = true
        }
        
        if let min = preset.minStores {
            minStores = "\(min)"
            storesFilterEnabled = true
        }
        if let max = preset.maxStores {
            maxStores = "\(max)"
            storesFilterEnabled = true
        }
        
        if let maxRate = preset.maxTerminationRate {
            maxTerminationRate = "\(maxRate)"
            terminationRateFilterEnabled = true
        }
        
        if let hasRoyalty = preset.hasRoyalty {
            royaltyFilter = hasRoyalty ? .withRoyalty : .withoutRoyalty
        } else {
            royaltyFilter = .all
        }
        
        selectedCategory = preset.category
        
        print("🎯 [FilterViewModel] 프리셋 적용 완료")
    }
    
    /// 초보 창업자 프리셋 적용
    func applyBeginnersPreset() {
        applyPreset(.forBeginners)
    }
    
    /// 고매출 프리셋 적용
    func applyHighRevenuePreset() {
        applyPreset(.highRevenue)
    }
    
    /// 안정성 프리셋 적용
    func applyStablePreset() {
        applyPreset(.stable)
    }
}
