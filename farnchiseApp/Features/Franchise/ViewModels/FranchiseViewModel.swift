// FranchiseViewModel.swift
// 위치: franchiseApp/Features/Franchise/ViewModels/FranchiseViewModel.swift
import Foundation
import SwiftUI
import Combine

@MainActor
class FranchiseViewModel: ObservableObject {
    // MARK: - Published Properties
    
    // 데이터
    @Published var franchises: [FranchiseData] = []
    @Published var categories: [CategoryData] = []
    
    // 로딩 상태
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var errorMessage: String?
    
    // 페이징 정보
    @Published var currentPage = 1
    @Published var totalPages = 0
    @Published var totalElements = 0
    @Published var hasNext = false
    @Published var hasPrevious = false
    
    // 동기화 상태
    @Published var syncProgress: Int = 0           // 백그라운드 동기화 진행률 (0~100)
    @Published var isFullySynced: Bool = false     // 전체 동기화 완료 여부
    @Published var isSyncing: Bool = false         // 동기화 진행 중 여부
    @Published var localTotalCount: Int = 0        // 로컬에 저장된 전체 데이터 개수
    
    // MARK: - Private Properties
    
    private let repository: FranchiseRepositoryProtocol
    private let defaultPageSize = 20
    private var currentSortOrder: String = "asc"
    private var currentCategory: String?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init(repository: FranchiseRepositoryProtocol) {
        self.repository = repository
        print("📦 FranchiseViewModel 생성됨")
        
        setupCombineBindings()
        
        Task {
            await initialize()
        }
    }
    
    // MARK: - Combine Setup
    
    /// Combine을 이용한 자동 업데이트 설정
    private func setupCombineBindings() {
        print("🔗 [ViewModel] Combine 바인딩 설정")
        
        // ✅ syncProgress 변경 시
        $syncProgress
            .sink { [weak self] progress in
                guard let self = self else { return }
                
                self.localTotalCount = self.repository.getLocalFranchiseCount()
                
                if progress % 10 == 0 || progress == 100 {
                    print("📊 [Combine] 진행: \(progress)%, 로컬: \(self.localTotalCount)개")
                }
            }
            .store(in: &cancellables)
        
        // ✅ isSyncing 변경 시
        $isSyncing
            .sink { [weak self] syncing in
                print("🔄 [Combine] isSyncing: \(syncing)")
                
                if !syncing {
                    // 동기화 중지 시 최종 업데이트
                    self?.localTotalCount = self?.repository.getLocalFranchiseCount() ?? 0
                    print("   최종 로컬 데이터: \(self?.localTotalCount ?? 0)개")
                }
            }
            .store(in: &cancellables)
        
        // ❌ $isFullySynced는 삭제됨 (위에서 처리)
    }
    
    /// Combine에서 호출하는 통계 업데이트
    private func updateLocalStatsFromCombine() {
        localTotalCount = repository.getLocalFranchiseCount()
        
        if let metadata = repository.getLocalMetadata() {
            isFullySynced = metadata.isFullySynced
            print("   📊 로컬: \(localTotalCount)개, 진행: \(syncProgress)%")
        }
    }
    
    // MARK: - Public Methods
    
    func getMetadata() -> SyncMetadata? {
        return repository.getLocalMetadata()
    }
    
    /// 로컬 통계 수동 업데이트
    func updateLocalStats() {
        localTotalCount = repository.getLocalFranchiseCount()
        
        if let metadata = repository.getLocalMetadata() {
            let progress = (metadata.syncedPages * 100) / metadata.totalPages
            syncProgress = progress
            isFullySynced = metadata.isFullySynced
            isSyncing = !metadata.isFullySynced
            
            print("📊 [ViewModel] 로컬 통계 수동 업데이트")
            print("   전체 로컬 데이터: \(localTotalCount)개")
            print("   동기화된 페이지: \(metadata.syncedPages)/\(metadata.totalPages)")
            print("   진행률: \(syncProgress)%")
        }
    }
    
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
        
        async let categoriesResult: () = loadCategories()
        async let franchisesResult: () = loadFranchisesInternal(
            category: currentCategory,
            page: 1,
            sortOrder: sortOrder
        )
        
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
            let totalCount = loadedCategories.reduce(0) { $0 + $1.count }
            var allCategories = [CategoryData(name: "전체", count: totalCount)]
            allCategories.append(contentsOf: loadedCategories)
            categories = allCategories
            
            print("✅ [ViewModel] 카테고리 로드 완료: \(categories.count)개")
            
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
    
    // MARK: - 프랜차이즈 상세 조회
    /// 프랜차이즈 상세 정보 조회 (서버에서 직접 가져옴)
    /// - Parameter id: 프랜차이즈 ID
    /// - Returns: FranchiseDetailData (상세 정보 포함) 또는 nil
    func getFranchiseDetail(id: Int) async -> FranchiseDetailData? {
        print("📥 [ViewModel] 프랜차이즈 상세 조회: id=\(id)")
        
        let result = await repository.getFranchiseById(franchiseId: String(id))
        
        switch result {
        case .success(let franchiseDetail):
            print("✅ [ViewModel] 프랜차이즈 상세 로드 성공: \(franchiseDetail.name)")
            print("   📦 상세 정보:")
            print("      - 기본 정보: \(franchiseDetail.basicInfo != nil ? "✓" : "✗")")
            print("      - 재무 정보: \(franchiseDetail.financialInfo != nil ? "✓" : "✗")")
            print("      - 매장 정보: \(franchiseDetail.storeInfo != nil ? "✓" : "✗")")
            print("      - 비용 정보: \(franchiseDetail.costInfo != nil ? "✓" : "✗")")
            print("      - 계약 정보: \(franchiseDetail.contractInfo != nil ? "✓" : "✗")")
            print("      - 법적 정보: \(franchiseDetail.legalInfo != nil ? "✓" : "✗")")
            return franchiseDetail
            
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
    
    /// ViewModel 초기화
    private func initialize() async {
        print("🔄 [ViewModel] === 초기화 시작 ===")
        
        let hasData = await checkLocalData()
        
        if hasData {
            print("✅ [ViewModel] 로컬 데이터 존재")
            await loadFromLocal()
            
            // ✅ 메타데이터로 동기화 완료 여부 확인
            if let metadata = repository.getLocalMetadata() {
                if metadata.isFullySynced {
                    // 전체 동기화 완료 → 업데이트만 확인
                    print("✅ [ViewModel] 전체 동기화 완료, 업데이트 확인")
                    Task.detached(priority: .background) {
                        await self.checkAndApplyUpdates()
                    }
                } else {
                    // 동기화 중단된 상태 → 백그라운드 동기화 재개
                    print("🔄 [ViewModel] 동기화 미완료, 백그라운드 동기화 재개")
                    startBackgroundSync()
                }
            } else {
                // 메타데이터 없음 → 초기 동기화
                print("⚠️ [ViewModel] 메타데이터 없음, 초기 동기화 시작")
                await performInitialSync()
            }
        } else {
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
    
    /// 로컬에서 데이터 로드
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
    
    /// 초기 동기화 수행
    private func performInitialSync() async {
        print("🔄 [ViewModel] === 초기 동기화 시작 ===")
        isLoading = true
        isSyncing = true
        errorMessage = nil
        
        do {
            print("📥 [ViewModel] Repository.initialSync() 호출")
            try await repository.initialSync()
            
            print("✅ [ViewModel] 초기 동기화 완료, 로컬에서 데이터 로드")
            await loadFromLocal()
            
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
        print("🚀 [ViewModel] startBackgroundSync() 호출됨")
        print("   isSyncing 설정 전: \(isSyncing)")
        
        // ✅ 명시적으로 true 설정
        isSyncing = true
        print("   isSyncing 설정 후: \(isSyncing)")
        
        Task.detached(priority: .background) {
            print("🔄 [ViewModel] 백그라운드 Task 생성")
            
            await self.repository.syncRemainingData { currentPage, totalPages in
                print("🎯 [ViewModel] 콜백 받음: \(currentPage)/\(totalPages)")
                
                DispatchQueue.main.async {
                    let progress = (currentPage * 100) / totalPages
                    
                    self.syncProgress = progress
                    self.localTotalCount = self.repository.getLocalFranchiseCount()
                    self.objectWillChange.send()
                    
                    if currentPage % 10 == 0 || currentPage == totalPages {
                        print("📥 [ViewModel] 동기화: \(progress)% (\(currentPage)/\(totalPages))")
                        print("   로컬: \(self.localTotalCount)개")
                    }
                }
            }
            
            print("🏁 [ViewModel] syncRemainingData 완료, 상태 업데이트 시작")
            
            DispatchQueue.main.async {
                print("✅ [ViewModel] 백그라운드 동기화 완료!")
                
                self.syncProgress = 100
                self.localTotalCount = self.repository.getLocalFranchiseCount()
                
                // ✅ 추가: totalElements 업데이트
                if let metadata = self.repository.getLocalMetadata() {
                    self.totalElements = metadata.totalElements
                    self.totalPages = metadata.totalPages
                    print("   totalElements 업데이트: \(self.totalElements)")
                    print("   totalPages 업데이트: \(self.totalPages)")
                }
                
                self.isFullySynced = true
                self.isSyncing = false
                
                self.objectWillChange.send()
                
                print("   변경 후 - isSyncing: \(self.isSyncing), isFullySynced: \(self.isFullySynced)")
                print("   최종 로컬: \(self.localTotalCount)개")
            }
        }
    }
    
    /// 업데이트 확인 및 적용
    private func checkAndApplyUpdates() async {
        print("🔄 [ViewModel] 업데이트 확인 시작")
        
        let result = await repository.checkForUpdates()
        
        switch result {
        case .success(let updateInfo):
            print("📊 [ViewModel] 업데이트 정보: \(updateInfo.message)")
            
            if updateInfo.needsUpdate {
                print("⚠️ [ViewModel] 업데이트 필요, 적용 시작")
                
                do {
                    try await repository.applyUpdate(updateInfo)
                    print("✅ [ViewModel] 업데이트 적용 완료")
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

// MARK: - Computed Properties

extension FranchiseViewModel {
    var isAnyLoading: Bool {
        isLoading || isLoadingMore
    }
    
    var hasData: Bool {
        !franchises.isEmpty
    }
    
    var hasError: Bool {
        errorMessage != nil
    }
    
    var pagingInfoText: String {
        "페이지 \(currentPage)/\(totalPages) (총 \(totalElements)개)"
    }
}
