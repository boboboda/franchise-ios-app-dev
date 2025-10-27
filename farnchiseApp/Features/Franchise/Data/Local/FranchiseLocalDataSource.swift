// FranchiseLocalDataSource.swift
// 위치: farnchiseApp/Features/Franchise/Data/Local/FranchiseLocalDataSource.swift
import Foundation
import RealmSwift

/// 프랜차이즈 로컬 데이터 소스
/// - Realm을 사용하여 로컬 DB 접근
class FranchiseLocalDataSource {
    
    private let realmManager = RealmManager.shared
    
    // MARK: - Franchise Data CRUD
    
    /// 프랜차이즈 데이터 저장 (페이지 단위)
    /// - Parameters:
    ///   - franchises: 저장할 프랜차이즈 배열
    ///   - page: 페이지 번호
    func saveFranchises(_ franchises: [FranchiseData], page: Int) {
        print("💾 [LocalDataSource] 프랜차이즈 \(franchises.count)개 저장 시작 (페이지: \(page))")
        
        let models = franchises.enumerated().map { index, franchise in
            FranchiseRealmModel(
                from: franchise,
                pageNumber: page,
                positionInPage: index
            )
        }
        
        // Realm에 배치 저장 (update: .modified로 기존 데이터 덮어쓰기)
        realmManager.saveAll(models, update: .modified)
        
        print("✅ [LocalDataSource] 프랜차이즈 \(franchises.count)개 저장 완료")
    }
    
    /// 프랜차이즈 페이징 조회 (정렬 포함)
    /// - Parameters:
    ///   - page: 페이지 번호 (1부터 시작)
    ///   - size: 페이지 크기 (기본 20)
    ///   - sortOrder: 정렬 순서 ("desc", "asc", "popularity", "name")
    /// - Returns: 프랜차이즈 배열
    func getFranchises(page: Int, size: Int = 20, sortOrder: String = "desc") -> [FranchiseData] {
        print("📖 [LocalDataSource] 프랜차이즈 조회: page=\(page), size=\(size), sortOrder=\(sortOrder)")
        
        guard let realm = try? Realm() else {
            print("❌ [LocalDataSource] Realm 인스턴스 생성 실패")
            return []
        }
        
        // 정렬 적용
        let sortedResults: Results<FranchiseRealmModel>
        switch sortOrder {
        case "desc":
            sortedResults = FranchiseRealmModel.sortedByLatest(realm)
        case "asc":
            sortedResults = FranchiseRealmModel.sortedByOldest(realm)
        case "popularity":
            sortedResults = FranchiseRealmModel.sortedByPopularity(realm)
        case "name":
            sortedResults = FranchiseRealmModel.sortedByName(realm)
        default:
            sortedResults = FranchiseRealmModel.sortedByLatest(realm)
        }
        
        // 페이징 적용
        let offset = (page - 1) * size
        let pagedResults = Array(sortedResults.dropFirst(offset).prefix(size))
        
        let domainModels = pagedResults.map { $0.toDomainModel() }
        
        print("✅ [LocalDataSource] \(domainModels.count)개 조회 완료")
        return domainModels
    }
    
    /// 카테고리별 프랜차이즈 조회
    func getFranchisesByCategory(
        category: String,
        page: Int,
        size: Int = 20,
        sortOrder: String = "desc"
    ) -> [FranchiseData] {
        print("📖 [LocalDataSource] 카테고리별 조회: category=\(category), page=\(page)")
        
        guard let realm = try? Realm() else { return [] }
        
        let filtered = realm.objects(FranchiseRealmModel.self)
            .filter("category == %@", category)
        
        // 정렬
        let sorted: Results<FranchiseRealmModel>
        switch sortOrder {
        case "desc":
            sorted = filtered.sorted(byKeyPath: "createdAt", ascending: false)
        case "asc":
            sorted = filtered.sorted(byKeyPath: "createdAt", ascending: true)
        case "popularity":
            sorted = filtered.sorted(byKeyPath: "totalStores", ascending: false)
        case "name":
            sorted = filtered.sorted(byKeyPath: "name", ascending: true)
        default:
            sorted = filtered.sorted(byKeyPath: "createdAt", ascending: false)
        }
        
        // 페이징
        let offset = (page - 1) * size
        let paged = Array(sorted.dropFirst(offset).prefix(size))
        
        return paged.map { $0.toDomainModel() }
    }

    func searchFranchises(
           query: String,
           page: Int,
           size: Int = 20,
           sortOrder: String = "desc"
       ) -> [FranchiseData] {
           print("🔍 [LocalDataSource] 검색: query=\(query), page=\(page)")
           
           guard let realm = try? Realm() else { return [] }
           
           // ✅ brandName으로 검색 (대소문자 구분 없음)
           let filtered = realm.objects(FranchiseRealmModel.self)
               .filter("brandName CONTAINS[c] %@", query)
           
           // 정렬
           let sorted: Results<FranchiseRealmModel>
           switch sortOrder {
           case "desc":
               sorted = filtered.sorted(byKeyPath: "createdAt", ascending: false)
           case "asc":
               sorted = filtered.sorted(byKeyPath: "createdAt", ascending: true)
           case "popularity":
               sorted = filtered.sorted(byKeyPath: "totalStores", ascending: false)
           case "name":
               sorted = filtered.sorted(byKeyPath: "brandName", ascending: true)
           default:
               sorted = filtered.sorted(byKeyPath: "createdAt", ascending: false)
           }
           
           // 페이징
           let offset = (page - 1) * size
           let paged = Array(sorted.dropFirst(offset).prefix(size))
           
           return paged.map { $0.toDomainModel() }
       }
       
       // ✅ 새로 추가: 검색 결과 총 개수
       func getSearchCount(query: String) -> Int {
           guard let realm = try? Realm() else { return 0 }
           
           let count = realm.objects(FranchiseRealmModel.self)
               .filter("brandName CONTAINS[c] %@", query)
               .count
           
           print("📊 [LocalDataSource] 검색 결과 총 개수: \(count)개 (query: \(query))")
           return count
       }
    
    /// 특정 ID의 프랜차이즈 조회
    func getFranchiseById(id: Int) -> FranchiseData? {
        guard let model = realmManager.fetchById(FranchiseRealmModel.self, id: id) else {
            return nil
        }
        return model.toDomainModel()
    }
    
    /// 전체 프랜차이즈 개수
    func getTotalCount() -> Int {
        let count = realmManager.fetchAll(FranchiseRealmModel.self).count
        print("📊 [LocalDataSource] 총 데이터 개수: \(count)")
        return count
    }
    
    /// 카테고리별 개수
    func getCountByCategory(category: String) -> Int {
        guard let realm = try? Realm() else { return 0 }
        return realm.objects(FranchiseRealmModel.self)
            .filter("category == %@", category)
            .count
    }
    
    /// 첫 번째 아이템 조회 (최신 데이터 확인용)
    func getFirstItem() -> FranchiseData? {
        guard let realm = try? Realm() else { return nil }
        
        let first = realm.objects(FranchiseRealmModel.self)
            .sorted(byKeyPath: "createdAt", ascending: false)
            .first
        
        return first?.toDomainModel()
    }
    
    /// 특정 페이지의 데이터 개수 조회
    func getPageItemCount(page: Int) -> Int {
        guard let realm = try? Realm() else { return 0 }
        
        return realm.objects(FranchiseRealmModel.self)
            .filter("pageNumber == %@", page)
            .count
    }
    
    /// 마지막 페이지의 데이터 개수 조회
    func getLastPageItemCount() -> Int {
        let metadata = getMetadata()
        guard let lastPage = metadata?.lastPageNumber else { return 0 }
        return getPageItemCount(page: lastPage)
    }
    
    /// 특정 페이지 데이터 삭제
    func deletePageData(page: Int) {
        print("🗑️ [LocalDataSource] 페이지 \(page) 데이터 삭제")
        
        guard let realm = try? Realm() else { return }
        
        let itemsToDelete = realm.objects(FranchiseRealmModel.self)
            .filter("pageNumber == %@", page)
        
        do {
            try realm.write {
                realm.delete(itemsToDelete)
            }
            print("✅ [LocalDataSource] 페이지 \(page) 삭제 완료")
        } catch {
            print("❌ [LocalDataSource] 페이지 삭제 실패: \(error)")
        }
    }
    
    /// 모든 프랜차이즈 데이터 삭제
    func deleteAllFranchises() {
        print("🗑️ [LocalDataSource] 모든 프랜차이즈 데이터 삭제")
        realmManager.deleteAll(FranchiseRealmModel.self)
    }
    
    
    
    // MARK: - Metadata CRUD
    
    /// 메타데이터 저장
    func saveMetadata(_ metadata: SyncMetadata) {
        print("💾 [LocalDataSource] 메타데이터 저장: syncedPages=\(metadata.syncedPages)/\(metadata.totalPages)")
        
        let model = metadata.toRealmModel()
        model.lastUpdateCheckDate = Date()
        
        realmManager.save(model, update: .modified)
        
        print("✅ [LocalDataSource] 메타데이터 저장 완료")
    }
    
    /// 메타데이터 조회
    func getMetadata() -> SyncMetadata? {
        guard let model = realmManager.fetchById(SyncMetadataRealmModel.self, id: "metadata") else {
            print("⚠️ [LocalDataSource] 메타데이터 없음")
            return nil
        }
        
        return model.toDomainModel()
    }
    
    /// 메타데이터 존재 여부
    func hasMetadata() -> Bool {
        return getMetadata() != nil
    }
    
    /// 메타데이터 삭제
    func deleteMetadata() {
        print("🗑️ [LocalDataSource] 메타데이터 삭제")
        realmManager.deleteById(SyncMetadataRealmModel.self, id: "metadata")
    }
    
    /// 전체 동기화 완료 플래그 업데이트
    func setFullySynced(_ value: Bool) {
        guard let model = realmManager.fetchById(SyncMetadataRealmModel.self, id: "metadata") else {
            print("⚠️ [LocalDataSource] 메타데이터 없음, 업데이트 불가")
            return
        }
        
        realmManager.update(SyncMetadataRealmModel.self, primaryKey: "metadata") { realmModel in
            realmModel.isFullySynced = value
            realmModel.lastSyncDate = Date()
        }
        
        print("✅ [LocalDataSource] 전체 동기화 플래그: \(value)")
    }
    
    /// 동기화된 페이지 수 업데이트
    func updateSyncedPages(_ pages: Int) {
        realmManager.update(SyncMetadataRealmModel.self, primaryKey: "metadata") { model in
            model.syncedPages = pages
            model.lastSyncDate = Date()
        }
    }
    
    // MARK: - Utility Methods
    
    /// 로컬 DB 전체 초기화 (개발용)
    func clearAllData() {
        print("🗑️ [LocalDataSource] 전체 데이터 삭제 (프랜차이즈 + 메타데이터)")
        deleteAllFranchises()
        deleteMetadata()
        print("✅ [LocalDataSource] 전체 삭제 완료")
    }
    
    /// 데이터 존재 여부 확인
    func hasData() -> Bool {
        return getTotalCount() > 0
    }
    
    /// 로컬 DB 상태 출력 (디버깅용)
    func printStatus() {
        print("📊 [LocalDataSource] === 로컬 DB 상태 ===")
        print("   - 총 데이터: \(getTotalCount())개")
        
        if let metadata = getMetadata() {
            print("   - 동기화 상태: \(metadata.syncedPages)/\(metadata.totalPages) 페이지")
            print("   - 진행률: \(metadata.syncProgressPercentage)%")
            print("   - 전체 완료: \(metadata.isFullySynced ? "예" : "아니오")")
            if let lastSync = metadata.lastSyncDate {
                print("   - 마지막 동기화: \(lastSync)")
            }
        } else {
            print("   - 메타데이터: 없음")
        }
        print("=============================")
    }
}


// MARK: - 개발/테스트용 메서드
#if DEBUG
extension FranchiseLocalDataSource {
    /// 🧹 모든 데이터 삭제 (테스트용)
    func deleteAllData() {
        print("🧹 [LocalDataSource] === 전체 데이터 삭제 시작 ===")
        
        do {
            let realm = try Realm()
            
            let franchiseCount = realm.objects(FranchiseRealmModel.self).count
            let metadataCount = realm.objects(SyncMetadataRealmModel.self).count
            
            try realm.write {
                // 1. 프랜차이즈 데이터 삭제
                let franchises = realm.objects(FranchiseRealmModel.self)
                realm.delete(franchises)
                print("   ✅ 프랜차이즈 \(franchiseCount)개 삭제")
                
                // 2. 메타데이터 삭제
                let metadata = realm.objects(SyncMetadataRealmModel.self)
                realm.delete(metadata)
                print("   ✅ 메타데이터 \(metadataCount)개 삭제")
            }
            
            print("✅ [LocalDataSource] === 전체 데이터 삭제 완료 ===")
            
        } catch {
            print("❌ [LocalDataSource] 데이터 삭제 실패: \(error)")
        }
    }
}
#endif


