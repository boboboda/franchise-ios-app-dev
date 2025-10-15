// FranchiseRepository.swift
// 위치: franchiseApp/Features/Franchise/Data/Repository/FranchiseRepository.swift
import Foundation

// MARK: - Repository 에러 정의
enum RepositoryError: LocalizedError {
    case apiError(String)
    case cacheError(String)
    case invalidInput(String)
    
    var errorDescription: String? {
        switch self {
        case .apiError(let message):
            return "API 에러: \(message)"
        case .cacheError(let message):
            return "캐시 에러: \(message)"
        case .invalidInput(let message):
            return "입력 에러: \(message)"
        }
    }
}

// MARK: - Repository Protocol
protocol FranchiseRepositoryProtocol {
    // 기본 조회
    func getFranchises(page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error>
    func getFranchisesByCategory(categoryName: String, page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error>
    func searchFranchises(query: String, page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error>
    func getFranchiseById(franchiseId: String) async -> Result<FranchiseDetailData, Error>
    func getCategories() async -> Result<[CategoryData], Error>
    
    // 메타데이터
    func getServerMetadata() async -> Result<ServerMetadata, Error>
    func checkForUpdates() async -> Result<UpdateInfo, Error>
    
    // 동기화
    func initialSync() async throws
    func syncRemainingData(progressHandler: @escaping (Int, Int) -> Void) async
    func applyUpdate(_ updateInfo: UpdateInfo) async throws
    
    func getLocalFranchiseCount() -> Int
    func getLocalMetadata() -> SyncMetadata?
}

// MARK: - Repository 구현
class FranchiseRepository: FranchiseRepositoryProtocol {
    private let franchiseService: FranchiseServiceProtocol
    private let localDataSource: FranchiseLocalDataSource  // ✅ 추가
    
    // ✅ 생성자 수정
    init(
        franchiseService: FranchiseServiceProtocol,
        localDataSource: FranchiseLocalDataSource
    ) {
        self.franchiseService = franchiseService
        self.localDataSource = localDataSource
        print("📦 FranchiseRepository 생성됨 (LocalDataSource 포함)")
    }
    
    // MARK: - 기본 조회 (로컬 우선)
    
    /// 프랜차이즈 목록 조회 (로컬 우선, 없으면 서버)
    func getFranchises(page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error> {
        // 로컬에 데이터가 있으면 로컬에서
        if localDataSource.hasData() {
            return getFranchisesFromLocal(page: page, size: size, sortOrder: sortOrder)
        }
        
        // 없으면 서버에서
        return await getFranchisesFromServer(page: page, size: size, sortOrder: sortOrder)
    }
    
    /// 로컬에서 조회
    private func getFranchisesFromLocal(page: Int, size: Int, sortOrder: String) -> Result<PagingResponse<FranchiseData>, Error> {
        print("📖 [Repository] 로컬에서 조회: page=\(page), sortOrder=\(sortOrder)")
        
        let franchises = localDataSource.getFranchises(page: page, size: size, sortOrder: sortOrder)
        let totalCount = localDataSource.getTotalCount()
        
        // ✅ 메타데이터가 있으면 메타데이터 기준 사용
        var totalElements = totalCount
        var totalPages = (totalCount + size - 1) / size
        
        if let metadata = localDataSource.getMetadata() {
            totalElements = metadata.totalElements  // 서버 전체 개수
            totalPages = metadata.totalPages        // 서버 전체 페이지
            print("📊 [Repository] 메타데이터 기준 사용:")
            print("   totalElements: \(totalElements)")
            print("   totalPages: \(totalPages)")
        }
        
        let response = PagingResponse(
            content: franchises,
            totalElements: totalElements,
            totalPages: totalPages,
            currentPage: page,
            hasNext: page * size < totalCount,  // 로컬 기준
            hasPrevious: page > 1
        )
        
        print("✅ [Repository] 로컬에서 \(franchises.count)개 조회 완료")
        return .success(response)
    }
    
    /// 서버에서 조회
    private func getFranchisesFromServer(page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error> {
        print("🌐 [Repository] 서버에서 조회: page=\(page)")
        
        do {
            let response = try await franchiseService.getFranchises(
                page: page,
                size: size,
                sortOrder: sortOrder
            )
            
            if response.success, let pagingData = response.data {
                let domainModel = pagingData.toDomainModel { dto in
                    dto.toDomainModel()
                }
                
                print("✅ [Repository] 서버에서 \(domainModel.content.count)개 조회 완료")
                return .success(domainModel)
            } else {
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch {
            return .failure(error)
        }
    }
    
    // MARK: - 카테고리별 조회
    
    func getFranchisesByCategory(categoryName: String, page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error> {
        // 로컬에 데이터가 있으면 로컬에서
        if localDataSource.hasData() {
            let franchises = localDataSource.getFranchisesByCategory(
                category: categoryName,
                page: page,
                size: size,
                sortOrder: sortOrder
            )
            
            let totalCount = localDataSource.getCountByCategory(category: categoryName)
            
            let response = PagingResponse(
                content: franchises,
                totalElements: totalCount,
                totalPages: (totalCount + size - 1) / size,
                currentPage: page,
                hasNext: page * size < totalCount,
                hasPrevious: page > 1
            )
            
            return .success(response)
        }
        
        // 서버에서 조회
        do {
            let response = try await franchiseService.getFranchisesByCategory(
                category: categoryName,
                page: page,
                size: size,
                sortOrder: sortOrder
            )
            
            if response.success, let pagingData = response.data {
                let domainModel = pagingData.toDomainModel { $0.toDomainModel() }
                return .success(domainModel)
            } else {
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch {
            return .failure(error)
        }
    }
    
    // MARK: - 검색
    
    func searchFranchises(query: String, page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error> {
        // 로컬에 데이터가 있으면 로컬에서 검색
        if localDataSource.hasData() {
            let franchises = localDataSource.searchFranchises(
                query: query,
                page: page,
                size: size,
                sortOrder: sortOrder
            )
            
            // 검색 결과 총 개수 계산 (간단히 현재 결과 기반)
            let totalCount = franchises.count
            
            let response = PagingResponse(
                content: franchises,
                totalElements: totalCount,
                totalPages: max(1, (totalCount + size - 1) / size),
                currentPage: page,
                hasNext: false,
                hasPrevious: false
            )
            
            return .success(response)
        }
        
        // 서버에서 검색
        do {
            let response = try await franchiseService.searchFranchises(
                query: query,
                page: page,
                size: size,
                sortOrder: sortOrder
            )
            
            if response.success, let pagingData = response.data {
                let domainModel = pagingData.toDomainModel { $0.toDomainModel() }
                return .success(domainModel)
            } else {
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch {
            return .failure(error)
        }
    }
        
    // MARK: - 상세 조회 (서버 직접 요청)
    func getFranchiseById(franchiseId: String) async -> Result<FranchiseDetailData, Error> {
        print("🔍 [Repository] 프랜차이즈 상세 조회: id=\(franchiseId)")
        
        // ✅ 서버에서 직접 조회 (캐싱 없음 - 항상 최신 데이터)
        do {
            let response = try await franchiseService.getFranchiseById(id: franchiseId)
            
            if response.success, let detailData = response.data {
                // ✅ FranchiseDetailDTO → FranchiseDetailData 변환
                let domainModel = detailData.toDomainModel()
                print("✅ [Repository] 서버에서 상세 조회 성공: \(domainModel.name)")
                print("   - basicInfo: \(domainModel.basicInfo != nil ? "있음" : "없음")")
                print("   - financialInfo: \(domainModel.financialInfo != nil ? "있음" : "없음")")
                print("   - storeInfo: \(domainModel.storeInfo != nil ? "있음" : "없음")")
                print("   - costInfo: \(domainModel.costInfo != nil ? "있음" : "없음")")
                return .success(domainModel)
            } else {
                print("❌ [Repository] 서버 응답 실패: \(response.message)")
                return .failure(RepositoryError.apiError(response.message))
            }
            
        } catch {
            print("❌ [Repository] 서버 요청 실패: \(error.localizedDescription)")
            return .failure(error)
        }
    }
    
    // MARK: - 카테고리
    
    func getCategories() async -> Result<[CategoryData], Error> {
        do {
            let response = try await franchiseService.getCategories()
            
            if response.success {
                let categories = response.data.map { $0.toDomainModel() }
                return .success(categories)
            } else {
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch {
            return .failure(error)
        }
    }
}


extension FranchiseRepository {
    
    // MARK: - 서버 메타데이터 조회
    /// 서버로부터 메타데이터 조회 (lastCompanyId 기반)
    /// - Returns: Result<ServerMetadata, Error>
    func getServerMetadata() async -> Result<ServerMetadata, Error> {
        print("🔄 [Repository] 서버 메타데이터 조회 시작")
        
        do {
            let response = try await franchiseService.getMetadata()
            
            if response.success {
                // DTO → Domain Model 변환 (여기서 totalPages, totalElements 계산)
                let domainModel = response.data.toDomainModel()
                
                print("✅ [Repository] 서버 메타데이터 변환 완료:")
                domainModel.printInfo()
                
                return .success(domainModel)
            } else {
                print("❌ [Repository] 메타데이터 API 응답 실패: \(response.message)")
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch let error as NetworkError {
            print("❌ [Repository] 메타데이터 네트워크 에러: \(error)")
            return .failure(error)
        } catch {
            print("❌ [Repository] 메타데이터 알 수 없는 에러: \(error)")
            return .failure(error)
        }
    }
    
    // MARK: - 업데이트 확인
    /// 서버와 로컬 데이터 비교하여 업데이트 필요 여부 확인
    /// - Returns: Result<UpdateInfo, Error>
    func checkForUpdates() async -> Result<UpdateInfo, Error> {
        print("🔄 [Repository] 업데이트 확인 시작")
        
        // 1. 서버 메타데이터 가져오기
        let serverMetadataResult = await getServerMetadata()
        
        guard case .success(let serverMetadata) = serverMetadataResult else {
            if case .failure(let error) = serverMetadataResult {
                print("❌ [Repository] 서버 메타데이터 조회 실패: \(error)")
                return .failure(error)
            }
            return .failure(RepositoryError.apiError("서버 메타데이터 조회 실패"))
        }
        
        // 2. 로컬 메타데이터 가져오기
     
        
        let localMetadata = localDataSource.getMetadata()
        
        if let local = localMetadata {
            print("📊 [Repository] 로컬 메타데이터:")
            print("   총 페이지: \(local.totalPages)")
            print("   총 데이터: \(local.totalElements)")
            print("   동기화된 페이지: \(local.syncedPages)")
        } else {
            print("⚠️ [Repository] 로컬 메타데이터 없음")
        }
        
        // 3. 비교하여 업데이트 정보 생성
        let updateInfo = serverMetadata.compare(with: localMetadata)
        
        print("✅ [Repository] 업데이트 확인 완료:")
        print("   타입: \(updateInfo.type)")
        print("   메시지: \(updateInfo.message)")
        
        if let pages = updateInfo.affectedPages {
            print("   영향받는 페이지: \(pages.lowerBound)~\(pages.upperBound)")
        }
        
        return .success(updateInfo)
    }
    
    // MARK: - 첫 페이지 비교 (추가 업데이트 감지)
    /// 첫 페이지 데이터를 비교하여 최상단 새 데이터 감지
    /// - Returns: Result<UpdateInfo, Error>
    func checkFirstPageUpdate() async -> Result<UpdateInfo, Error> {
        print("🔄 [Repository] 첫 페이지 업데이트 확인")
        
     
        // 1. 로컬 첫 번째 아이템 확인
        guard let localFirstItem = localDataSource.getFirstItem() else {
            print("⚠️ [Repository] 로컬 데이터 없음")
            return .success(UpdateInfo(
                type: .upToDate,
                affectedPages: nil,
                message: "로컬 데이터 없음"
            ))
        }
        
        // 2. 서버 첫 페이지 가져오기
        let serverFirstPageResult = await getFranchises(page: 1, size: 20, sortOrder: "desc")
        
        guard case .success(let serverFirstPage) = serverFirstPageResult,
              let serverFirstItem = serverFirstPage.content.first else {
            print("❌ [Repository] 서버 첫 페이지 조회 실패")
            return .failure(RepositoryError.apiError("서버 첫 페이지 조회 실패"))
        }
        
        // 3. ID 비교
        print("📊 [Repository] ID 비교:")
        print("   로컬 첫 ID: \(localFirstItem.id)")
        print("   서버 첫 ID: \(serverFirstItem.id)")
        
        if serverFirstItem.id > localFirstItem.id {
            let newItemsCount = serverFirstItem.id - localFirstItem.id
            print("⚠️ [Repository] 새 데이터 감지: \(newItemsCount)개")
            
            // 영향받는 페이지 계산 (20개씩이므로)
            let affectedPageCount = (newItemsCount + 19) / 20
            
            return .success(UpdateInfo(
                type: .newDataOnTop,
                affectedPages: 1...max(1, affectedPageCount),
                message: "최상단 \(newItemsCount)개 새 데이터 추가됨"
            ))
        }
        
        print("✅ [Repository] 최신 상태 유지")
        return .success(UpdateInfo(
            type: .upToDate,
            affectedPages: nil,
            message: "최신 상태"
        ))
    }
}


// MARK: - 동기화 관련 메서드
extension FranchiseRepository {
    
    // MARK: - 초기 동기화 (스플래시용)
    
    /// 초기 동기화: 첫 페이지만 다운로드 (20개)
    /// - Throws: 네트워크 에러
    func initialSync() async throws {
        print("🔄 [Repository] === 초기 동기화 시작 ===")
        
        // 1. 서버 메타데이터 가져오기
        print("📡 [Repository] 서버 메타데이터 조회 중...")
        let metadataResult = await getServerMetadata()
        
        guard case .success(let serverMetadata) = metadataResult else {
            if case .failure(let error) = metadataResult {
                throw error
            }
            throw RepositoryError.apiError("메타데이터 조회 실패")
        }
        
        print("✅ [Repository] 서버 메타데이터:")
        print("   총 페이지: \(serverMetadata.totalPages)")
        print("   총 데이터: \(serverMetadata.totalElements)")
        
        // 2. 첫 페이지 다운로드 (최신순 20개)
        print("📥 [Repository] 첫 페이지 다운로드 중...")
        let firstPageResult = await getFranchisesFromServer(
               page: 1,
               size: 20,
               sortOrder: "asc"  // ← 이렇게 변경!
           )
        
        guard case .success(let firstPage) = firstPageResult else {
            if case .failure(let error) = firstPageResult {
                throw error
            }
            throw RepositoryError.apiError("첫 페이지 다운로드 실패")
        }
        
        print("✅ [Repository] 첫 페이지 \(firstPage.content.count)개 다운로드 완료")
        
        // 3. 로컬에 저장
        print("💾 [Repository] 로컬 DB에 저장 중...")
        localDataSource.saveFranchises(firstPage.content, page: 1)
        
        // 4. 메타데이터 저장
        let initialMetadata = SyncMetadata(
            totalPages: serverMetadata.totalPages,
            totalElements: serverMetadata.totalElements,
            syncedPages: 1,  // 첫 페이지만 동기화됨
            syncedElements: firstPage.content.count,
            isFullySynced: false,  // 아직 전체 동기화 안 됨
            lastSyncDate: Date(),
            lastPageNumber: serverMetadata.totalPages,
            lastPageItemCount: serverMetadata.calculateLastPageItemCount()
        )
        
        localDataSource.saveMetadata(initialMetadata)
        
        print("✅ [Repository] === 초기 동기화 완료 ===")
        print("   동기화된 페이지: 1/\(serverMetadata.totalPages)")
        print("   동기화된 데이터: \(firstPage.content.count)/\(serverMetadata.totalElements)")
    }
    
    // MARK: - 백그라운드 전체 동기화
    
    /// 나머지 데이터 전체 동기화 (백그라운드)
    /// - Parameter progressHandler: 진행률 콜백 (현재페이지, 총페이지)
    func syncRemainingData(progressHandler: ((Int, Int) -> Void)) async {
        print("🔄 [Repository] === 백그라운드 동기화 시작 ===")
        
        // 1. 로컬 메타데이터 확인
        guard let localMetadata = localDataSource.getMetadata() else {
            print("❌ [Repository] 로컬 메타데이터 없음, 초기 동기화 필요")
            return
        }
        
        // 이미 전체 동기화 완료되었는지 확인
        if localMetadata.isFullySynced {
            print("✅ [Repository] 이미 전체 동기화 완료됨")
            return
        }
        
        let syncedPages = localMetadata.syncedPages  // 1
        let totalPages = localMetadata.totalPages    // 611
        
        print("📊 [Repository] 동기화 현황:")
        print("   완료된 페이지: \(syncedPages)")
        print("   총 페이지: \(totalPages)")
        print("   남은 페이지: \(totalPages - syncedPages)")
        
        // 2. 나머지 페이지 다운로드 (2~611)
        for page in (syncedPages + 1)...totalPages {
            do {
                let pageResult = await getFranchisesFromServer(
                    page: page,
                    size: 20,
                    sortOrder: "asc"
                )
                
                guard case .success(let pageData) = pageResult else {
                    print("⚠️ [Repository] 페이지 \(page) 다운로드 실패")
                    continue
                }
                
                localDataSource.saveFranchises(pageData.content, page: page)
                localDataSource.updateSyncedPages(page)
                
                // ✅ 진행률 콜백 호출 (Optional 체크 불필요)
                progressHandler(page, totalPages)
                
                if page % 10 == 0 || page == totalPages {
                    let progress = (page * 100) / totalPages
                    print("📥 [Repository] 진행: \(page)/\(totalPages) (\(progress)%)")
                }
                
                try await Task.sleep(nanoseconds: 100_000_000)
                
            } catch {
                print("❌ [Repository] 페이지 \(page) 에러: \(error)")
            }
        }
        
        localDataSource.setFullySynced(true)
        
        print("✅ [Repository] === 백그라운드 동기화 완료 ===")
        localDataSource.printStatus()
    }
    
    
    // MARK: - 증분 업데이트 적용
    
    /// 업데이트 정보에 따라 증분 업데이트 적용
    /// - Parameter updateInfo: checkForUpdates()로 얻은 업데이트 정보
    /// - Throws: 네트워크 에러
    func applyUpdate(_ updateInfo: UpdateInfo) async throws {
        print("🔄 [Repository] === 증분 업데이트 시작 ===")
        print("   타입: \(updateInfo.type)")
        print("   메시지: \(updateInfo.message)")
        
        switch updateInfo.type {
        case .newPages:
            // 새 페이지 추가됨
            try await applyNewPages(updateInfo)
            
        case .lastPageUpdated:
            // 마지막 페이지 데이터 추가됨
            try await applyLastPageUpdate(updateInfo)
            
        case .newDataOnTop:
            // 최상단 새 데이터 추가됨
            try await applyTopDataUpdate(updateInfo)
            
        case .upToDate:
            print("✅ [Repository] 이미 최신 상태")
        }
        
        print("✅ [Repository] === 증분 업데이트 완료 ===")
    }
    
    // MARK: - Private 헬퍼 메서드
    
    /// 새 페이지 다운로드
    private func applyNewPages(_ updateInfo: UpdateInfo) async throws {
        guard let pages = updateInfo.affectedPages else { return }
        
        print("📥 [Repository] 새 페이지 다운로드: \(pages.lowerBound)~\(pages.upperBound)")
        
        for page in pages {
            let result = await getFranchisesFromServer(page: page, size: 20, sortOrder: "asc")
            
            guard case .success(let pageData) = result else {
                print("⚠️ [Repository] 페이지 \(page) 다운로드 실패")
                continue
            }
            
            localDataSource.saveFranchises(pageData.content, page: page)
            print("✅ [Repository] 페이지 \(page) 저장 완료")
        }
        
        // 메타데이터 업데이트
        if let metadata = localDataSource.getMetadata() {
            let serverMetadata = try await getServerMetadata().get()
            let updatedMetadata = SyncMetadata(
                totalPages: serverMetadata.totalPages,
                totalElements: serverMetadata.totalElements,
                syncedPages: pages.upperBound,
                syncedElements: serverMetadata.totalElements,
                isFullySynced: pages.upperBound == serverMetadata.totalPages,
                lastSyncDate: Date(),
                lastPageNumber: serverMetadata.totalPages,
                lastPageItemCount: serverMetadata.calculateLastPageItemCount()
            )
            localDataSource.saveMetadata(updatedMetadata)
        }
    }
    
    /// 마지막 페이지 재다운로드
    private func applyLastPageUpdate(_ updateInfo: UpdateInfo) async throws {
        guard let pages = updateInfo.affectedPages else { return }
        
        let lastPage = pages.upperBound
        print("🔄 [Repository] 마지막 페이지 재다운로드: \(lastPage)")
        
        // 기존 마지막 페이지 삭제
        localDataSource.deletePageData(page: lastPage)
        
        // 새로 다운로드
        let result = await getFranchisesFromServer(page: lastPage, size: 20, sortOrder: "asc")
        
        guard case .success(let pageData) = result else {
            throw RepositoryError.apiError("마지막 페이지 다운로드 실패")
        }
        
        localDataSource.saveFranchises(pageData.content, page: lastPage)
        
        // 메타데이터 업데이트
        let serverMetadata = try await getServerMetadata().get()
        if var metadata = localDataSource.getMetadata() {
            metadata = SyncMetadata(
                totalPages: serverMetadata.totalPages,
                totalElements: serverMetadata.totalElements,
                syncedPages: metadata.syncedPages,
                syncedElements: serverMetadata.totalElements,
                isFullySynced: metadata.isFullySynced,
                lastSyncDate: Date(),
                lastPageNumber: serverMetadata.totalPages,
                lastPageItemCount: serverMetadata.calculateLastPageItemCount()
            )
            localDataSource.saveMetadata(metadata)
        }
        
        print("✅ [Repository] 마지막 페이지 업데이트 완료")
    }
    
    /// 최상단 데이터 재다운로드
    private func applyTopDataUpdate(_ updateInfo: UpdateInfo) async throws {
        guard let pages = updateInfo.affectedPages else { return }
        
        print("🔄 [Repository] 최상단 페이지 재다운로드: \(pages.lowerBound)~\(pages.upperBound)")
        
        for page in pages {
            // 기존 페이지 삭제
            localDataSource.deletePageData(page: page)
            
            // 새로 다운로드
            let result = await getFranchisesFromServer(page: page, size: 20, sortOrder: "desc")
            
            guard case .success(let pageData) = result else {
                print("⚠️ [Repository] 페이지 \(page) 다운로드 실패")
                continue
            }
            
            localDataSource.saveFranchises(pageData.content, page: page)
            print("✅ [Repository] 페이지 \(page) 업데이트 완료")
        }
    }
}


#if DEBUG
extension FranchiseRepository {
    /// 🧹 로컬 데이터 전체 삭제 (테스트용)
    func clearAllLocalData() async {
        print("🧹 [Repository] === 로컬 데이터 전체 삭제 시작 ===")
        
        // LocalDataSource의 deleteAll 호출
        localDataSource.deleteAllData()
        
        print("✅ [Repository] === 로컬 데이터 전체 삭제 완료 ===")
        
        // 삭제 후 상태 확인
        localDataSource.printStatus()
    }
}
#endif

// FranchiseRepository.swift 맨 끝에 추가
extension FranchiseRepository {
    /// 로컬에 저장된 전체 프랜차이즈 개수 조회
    func getLocalFranchiseCount() -> Int {
        return localDataSource.getTotalCount()
    }
    
    /// 로컬 메타데이터 조회
    func getLocalMetadata() -> SyncMetadata? {
        return localDataSource.getMetadata()
    }
}
