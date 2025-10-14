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
    
    // ✅ 동기화 상태 (새로 추가)
    @Published var syncProgress: Int = 0           // 백그라운드 동기화 진행률 (0~100)
    @Published var isFullySynced: Bool = false     // 전체 동기화 완료 여부
    @Published var isSyncing: Bool = false
    
    // MARK: - Initialization
    init(repository: FranchiseRepositoryProtocol) {
        self.repository = repository
        print("📦 FranchiseViewModel 생성됨")
        
        Task {
                  await initialize()
              }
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
    
    
    // MARK: 테스트
    
    func testLocalDataSource() {
        let localDataSource = FranchiseLocalDataSource()
        
        // 상태 확인
        localDataSource.printStatus()
        // 출력:
        // 📊 [LocalDataSource] === 로컬 DB 상태 ===
        //    - 총 데이터: 0개
        //    - 메타데이터: 없음
        
        print("✅ 로컬 DB 정상 작동!")
    }
    
    // 간단한 테스트
    func testMetadata() async {
        
        // 1. 서버 메타데이터 조회
        let metadataResult = await repository.getServerMetadata()
        
        switch metadataResult {
        case .success(let metadata):
            print("✅ 메타데이터 조회 성공")
            print("   총 페이지: \(metadata.totalPages)")
            print("   총 데이터: \(metadata.totalElements)")
            
        case .failure(let error):
            print("❌ 메타데이터 조회 실패: \(error)")
        }
        
        // 2. 업데이트 확인
        let updateResult = await repository.checkForUpdates()
        
        switch updateResult {
        case .success(let updateInfo):
            print("✅ 업데이트 확인 완료")
            print("   타입: \(updateInfo.type)")
            print("   메시지: \(updateInfo.message)")
            
            if updateInfo.needsUpdate {
                print("   ⚠️ 업데이트 필요!")
                if let pages = updateInfo.affectedPages {
                    print("   영향받는 페이지: \(pages)")
                }
            }
            
        case .failure(let error):
            print("❌ 업데이트 확인 실패: \(error)")
        }
    }
    
    
    
    
    
    
    
    // MARK: - Private Helper Methods
    
    /// ViewModel 초기화 (앱 시작 시 자동 실행)
        private func initialize() async {
            print("🔄 [ViewModel] === 초기화 시작 ===")
            
            // 1. 로컬에 데이터가 있는지 확인
            let hasData = await checkLocalData()
            
            if hasData {
                // 로컬 데이터 있음 → 로컬에서 로드 + 백그라운드 업데이트
                print("✅ [ViewModel] 로컬 데이터 존재")
                await loadFromLocal()
                
                // 백그라운드에서 업데이트 확인
                Task.detached(priority: .background) {
                    await self.checkAndApplyUpdates()
                }
            } else {
                // 로컬 데이터 없음 → 초기 동기화 필요
                print("⚠️ [ViewModel] 로컬 데이터 없음, 초기 동기화 시작")
                await performInitialSync()
            }
            
            print("✅ [ViewModel] === 초기화 완료 ===")
        }
    
    /// 로컬 데이터 존재 여부 확인
        private func checkLocalData() async -> Bool {
            let result = await repository.getFranchises(page: 1, size: 1, sortOrder: "desc")
            
            switch result {
            case .success(let response):
                return !response.content.isEmpty
            case .failure:
                return false
            }
        }
    
    
    
    private func loadFromLocal() async {
            print("📖 [ViewModel] 로컬에서 데이터 로드")
            isLoading = true
            
            let result = await repository.getFranchises(
                page: 1,
                size: defaultPageSize,
                sortOrder: currentSortOrder
            )
            
            switch result {
            case .success(let response):
                franchises = response.content
                totalPages = response.totalPages
                totalElements = response.totalElements
                hasNext = response.hasNext
                currentPage = 1
                
                print("✅ [ViewModel] 로컬에서 \(franchises.count)개 로드 완료")
                
            case .failure(let error):
                errorMessage = "데이터 로드 실패: \(error.localizedDescription)"
                print("❌ [ViewModel] 로컬 로드 실패: \(error)")
            }
            
            isLoading = false
        }
    
    
    /// 초기 동기화 수행 (처음 실행 시)
        private func performInitialSync() async {
            print("🔄 [ViewModel] === 초기 동기화 시작 ===")
            isLoading = true
            isSyncing = true
            errorMessage = nil
            
            do {
                // 1. 초기 동기화 (첫 20개)
                print("📥 [ViewModel] Repository.initialSync() 호출")
                try await repository.initialSync()
                
                print("✅ [ViewModel] 초기 동기화 완료, 로컬에서 데이터 로드")
                
                // 2. 로컬에서 데이터 로드
                await loadFromLocal()
                
                // 3. 백그라운드 전체 동기화 시작
                print("🔄 [ViewModel] 백그라운드 동기화 시작")
                startBackgroundSync()
                
            } catch {
                errorMessage = "초기 동기화 실패: \(error.localizedDescription)"
                print("❌ [ViewModel] 초기 동기화 실패: \(error)")
            }
            
            isLoading = false
            print("✅ [ViewModel] === 초기 동기화 메서드 완료 ===")
        }
        
        /// 백그라운드 전체 동기화 시작
        private func startBackgroundSync() {
            Task.detached(priority: .background) {
                print("🔄 [ViewModel] 백그라운드 Task 생성")
                
                // Repository의 syncRemainingData() 호출
                await self.repository.syncRemainingData { currentPage, totalPages in
                    // 진행률 콜백 (메인 스레드에서 UI 업데이트)
                    Task { @MainActor in
                        let progress = (currentPage * 100) / totalPages
                        self.syncProgress = progress
                        
                        // 로그 (10페이지마다)
                        if currentPage % 10 == 0 || currentPage == totalPages {
                            print("📥 [ViewModel] 백그라운드 동기화 진행: \(progress)% (\(currentPage)/\(totalPages))")
                        }
                    }
                }
                
                // 완료 처리 (메인 스레드)
                Task { @MainActor in
                    self.isFullySynced = true
                    self.isSyncing = false
                    self.syncProgress = 100
                    print("✅ [ViewModel] 백그라운드 동기화 완료!")
                    
                    // 선택: 완료 후 데이터 새로고침
                    // await self.loadFromLocal()
                }
            }
        }
        
        /// 업데이트 확인 및 적용 (재실행 시)
        private func checkAndApplyUpdates() async {
            print("🔄 [ViewModel] 업데이트 확인 시작")
            
            // Repository의 checkForUpdates() 호출
            let result = await repository.checkForUpdates()
            
            switch result {
            case .success(let updateInfo):
                print("📊 [ViewModel] 업데이트 정보: \(updateInfo.message)")
                
                if updateInfo.needsUpdate {
                    print("⚠️ [ViewModel] 업데이트 필요, 적용 시작")
                    
                    do {
                        // Repository의 applyUpdate() 호출
                        try await repository.applyUpdate(updateInfo)
                        print("✅ [ViewModel] 업데이트 적용 완료")
                        
                        // 업데이트 후 데이터 새로고침
                        await loadFromLocal()
                        
                    } catch {
                        print("❌ [ViewModel] 업데이트 적용 실패: \(error)")
                    }
                } else {
                    print("✅ [ViewModel] 최신 상태 유지")
                }
                
            case .failure(let error):
                print("❌ [ViewModel] 업데이트 확인 실패: \(error)")
            }
        }
    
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
