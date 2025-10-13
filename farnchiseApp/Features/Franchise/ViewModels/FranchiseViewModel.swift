// FranchiseViewModel.swift
// 위치: franchiseApp/Features/Franchise/ViewModels/FranchiseViewModel.swift
import Foundation
import SwiftUI

@MainActor
class FranchiseViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var franchises: [FranchiseData] = []
    @Published var categories: [CategoryData] = []
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var errorMessage: String?
    
    // 페이징 정보
    @Published var currentPage = 1
    @Published var totalPages = 0
    @Published var totalElements = 0
    @Published var hasNext = false
    @Published var hasPrevious = false
    
    // MARK: - Private Properties
    private let repository: FranchiseRepositoryProtocol
    private let defaultPageSize = 20
    private var currentSortOrder: String = "asc"
    private var currentCategory: String?
    
    // MARK: - Initialization
    init(repository: FranchiseRepositoryProtocol) {
        self.repository = repository
        print("📦 FranchiseViewModel 생성됨")
    }
    
    // MARK: - Public Methods
    
    /// 초기 데이터 로드
    func loadInitialData(category: String = "전체", sortOrder: String = "asc") async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        currentPage = 1
        currentSortOrder = sortOrder
        currentCategory = category == "전체" ? nil : category
        franchises = []
        
        print("🔄 [ViewModel] 초기 데이터 로드: category=\(category), sortOrder=\(sortOrder)")
        
        // 카테고리와 프랜차이즈를 동시에 로드
        async let categoriesResult: () = loadCategories()
        async let franchisesResult: () = loadFranchisesInternal(category: currentCategory, page: 1, sortOrder: sortOrder)
        
        let _ = await (categoriesResult, franchisesResult)
        
        isLoading = false
        print("✅ [ViewModel] 초기 데이터 로드 완료")
    }
    
    /// 카테고리 로드
    func loadCategories() async {
        print("📥 [ViewModel] 카테고리 로드")
        
        let result = await repository.getCategories()
        
        switch result {
        case .success(let loadedCategories):
            // ✅ 모든 카테고리의 count 합산
            let totalCount = loadedCategories.reduce(0) { $0 + $1.count }
            
            // "전체" 카테고리에 총 개수 설정
            var allCategories = [CategoryData(name: "전체", count: totalCount)]
            allCategories.append(contentsOf: loadedCategories)
            categories = allCategories
            
            print("✅ [ViewModel] 카테고리 로드 완료: \(categories.count)개 (총 \(totalCount)개 프랜차이즈)")
            
        case .failure(let error):
            print("❌ [ViewModel] 카테고리 로드 실패: \(error)")
            categories = [
                CategoryData(name: "전체", count: 0),
                CategoryData(name: "외식", count: 0),
                CategoryData(name: "서비스", count: 0),
                CategoryData(name: "도소매", count: 0)
            ]
        }
    }
    
    /// 프랜차이즈 검색
    func searchFranchises(query: String, sortOrder: String = "asc") async {
        guard !query.isEmpty else {
            await loadInitialData(sortOrder: sortOrder)
            return
        }
        
        isLoading = true
        errorMessage = nil
        currentPage = 1
        currentSortOrder = sortOrder
        currentCategory = nil
        franchises = []
        
        print("🔍 [ViewModel] 검색: query=\(query)")
        
        let result = await repository.searchFranchises(
            query: query,
            page: 1,
            size: defaultPageSize,
            sortOrder: sortOrder
        )
        
        switch result {
        case .success(let pagingResponse):
            handlePagingResponse(pagingResponse, isInitial: true)
            print("✅ [ViewModel] 검색 결과: \(franchises.count)개")
            
        case .failure(let error):
            handleError(error, context: "검색")
        }
        
        isLoading = false
    }
    
    /// 프랜차이즈 상세 조회
    func getFranchiseDetail(id: Int) async -> FranchiseData? {
        print("📥 [ViewModel] 프랜차이즈 상세 조회: id=\(id)")
        
        let result = await repository.getFranchiseById(franchiseId: String(id))
        
        switch result {
        case .success(let franchise):
            print("✅ [ViewModel] 프랜차이즈 상세 로드: \(franchise.name)")
            return franchise
            
        case .failure(let error):
            handleError(error, context: "상세 조회")
            return nil
        }
    }
    
    /// 다음 페이지 로드 (무한 스크롤)
    func loadNextPage() async {
        guard !isLoadingMore && hasNext else {
            print("⚠️ [ViewModel] 더 이상 로드할 페이지 없음")
            return
        }
        
        isLoadingMore = true
        let nextPage = currentPage + 1
        
        print("📥 [ViewModel] 다음 페이지 로드: page=\(nextPage)")
        
        await loadFranchisesInternal(
            category: currentCategory,
            page: nextPage,
            sortOrder: currentSortOrder,
            append: true
        )
        
        isLoadingMore = false
    }
    
    /// 무한 스크롤 트리거 체크
    func loadMoreIfNeeded(currentItem: FranchiseData) async {
        guard let index = franchises.firstIndex(where: { $0.id == currentItem.id }),
              index >= franchises.count - 5 else {
            return
        }
        
        await loadNextPage()
    }
    
    /// 새로고침
    func refresh(category: String = "전체", sortOrder: String = "asc") async {
        print("🔄 [ViewModel] 새로고침")
        await loadInitialData(category: category, sortOrder: sortOrder)
    }
    
    /// 정렬 변경
    func changeSortOrder(to sortOrder: String, category: String = "전체") async {
        print("🔄 [ViewModel] 정렬 변경: \(sortOrder)")
        await loadInitialData(category: category, sortOrder: sortOrder)
    }
    
    /// 카테고리 변경
    func changeCategory(to category: String, sortOrder: String = "asc") async {
        print("🔄 [ViewModel] 카테고리 변경: \(category)")
        await loadInitialData(category: category, sortOrder: sortOrder)
    }
    
    /// 에러 초기화
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Helper Methods
    
    /// 프랜차이즈 로드 (내부용)
    private func loadFranchisesInternal(
        category: String?,
        page: Int,
        sortOrder: String,
        append: Bool = false
    ) async {
        let result: Result<PagingResponse<FranchiseData>, Error>
        
        if let category = category {
            result = await repository.getFranchisesByCategory(
                categoryName: category,
                page: page,
                size: defaultPageSize,
                sortOrder: sortOrder
            )
        } else {
            result = await repository.getFranchises(
                page: page,
                size: defaultPageSize,
                sortOrder: sortOrder
            )
        }
        
        switch result {
        case .success(let pagingResponse):
            handlePagingResponse(pagingResponse, isInitial: !append)
            
        case .failure(let error):
            handleError(error, context: "프랜차이즈 로드")
        }
    }
    
    /// PagingResponse 처리
    private func handlePagingResponse(_ pagingResponse: PagingResponse<FranchiseData>, isInitial: Bool) {
        if isInitial {
            franchises = pagingResponse.content
        } else {
            franchises.append(contentsOf: pagingResponse.content)
        }
        
        updatePagingInfo(from: pagingResponse)
        
        print("✅ [ViewModel] 데이터 로드 완료: \(pagingResponse.content.count)개 (총 \(franchises.count)개)")
    }
    
    /// 페이징 정보 업데이트
    private func updatePagingInfo(from pagingResponse: PagingResponse<FranchiseData>) {
        currentPage = pagingResponse.currentPage
        totalPages = pagingResponse.totalPages
        totalElements = pagingResponse.totalElements
        hasNext = pagingResponse.hasNext
        hasPrevious = pagingResponse.hasPrevious
        
        print("📊 [ViewModel] 페이징: page \(currentPage)/\(totalPages), total: \(totalElements)")
    }
    
    /// 에러 처리
    private func handleError(_ error: Error, context: String) {
        errorMessage = "\(context) 실패"
        print("❌ [ViewModel] \(context) 실패: \(error)")
        
        if let repositoryError = error as? RepositoryError {
            switch repositoryError {
            case .apiError(let message):
                errorMessage = "서버 오류: \(message)"
            case .cacheError(let message):
                errorMessage = "캐시 오류: \(message)"
            case .invalidInput(let message):
                errorMessage = "입력 오류: \(message)"
            }
        } else if let networkError = error as? NetworkError {
            errorMessage = networkError.errorDescription ?? "알 수 없는 오류"
            
            if let suggestion = networkError.recoverySuggestion {
                errorMessage = (errorMessage ?? "") + "\n\(suggestion)"
            }
        }
    }
}

// MARK: - 편의 속성
extension FranchiseViewModel {
    var isAnyLoading: Bool {
        return isLoading || isLoadingMore
    }
    
    var hasData: Bool {
        return !franchises.isEmpty
    }
    
    var hasError: Bool {
        return errorMessage != nil
    }
    
    var pagingInfoText: String {
        return "페이지 \(currentPage)/\(totalPages) (총 \(totalElements)개)"
    }
}
