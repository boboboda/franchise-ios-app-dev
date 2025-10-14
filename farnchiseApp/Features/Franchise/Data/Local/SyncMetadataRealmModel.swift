// SyncMetadataRealmModel.swift
import Foundation
import RealmSwift

/// 동기화 메타데이터 Realm Model
/// - 전체 동기화 상태를 추적하는 단일 레코드
class SyncMetadataRealmModel: Object {
    
    // MARK: - Primary Key (항상 "metadata"로 고정)
    @Persisted(primaryKey: true) var id: String = "metadata"
    
    // MARK: - Server Metadata
    @Persisted var totalPages: Int = 0           // 서버 전체 페이지 수 (예: 611)
    @Persisted var totalElements: Int = 0        // 서버 전체 데이터 개수 (예: 12220)
    
    // MARK: - Local Sync Status
    @Persisted var syncedPages: Int = 0          // 로컬에 저장된 페이지 수 (예: 1 → 611)
    @Persisted var syncedElements: Int = 0       // 로컬에 저장된 데이터 개수
    @Persisted var isFullySynced: Bool = false   // 전체 동기화 완료 여부
    
    // MARK: - Timestamps
    @Persisted var lastSyncDate: Date?           // 마지막 동기화 시간
    @Persisted var lastUpdateCheckDate: Date?    // 마지막 업데이트 확인 시간
    @Persisted var createdAt: Date = Date()      // 최초 생성 시간
    
    // MARK: - Last Page Tracking (마지막 페이지 개수 추적)
    @Persisted var lastPageNumber: Int = 0       // 마지막 페이지 번호
    @Persisted var lastPageItemCount: Int = 0    // 마지막 페이지의 데이터 개수 (예: 20 or 10)
    
    // MARK: - Convenience Initializer
    convenience init(
        totalPages: Int,
        totalElements: Int,
        syncedPages: Int,
        syncedElements: Int,
        isFullySynced: Bool,
        lastPageNumber: Int,
        lastPageItemCount: Int
    ) {
        self.init()
        self.totalPages = totalPages
        self.totalElements = totalElements
        self.syncedPages = syncedPages
        self.syncedElements = syncedElements
        self.isFullySynced = isFullySynced
        self.lastSyncDate = Date()
        self.lastPageNumber = lastPageNumber
        self.lastPageItemCount = lastPageItemCount
    }
    
    // MARK: - Domain Model Conversion
    func toDomainModel() -> SyncMetadata {
        return SyncMetadata(
            totalPages: self.totalPages,
            totalElements: self.totalElements,
            syncedPages: self.syncedPages,
            syncedElements: self.syncedElements,
            isFullySynced: self.isFullySynced,
            lastSyncDate: self.lastSyncDate,
            lastPageNumber: self.lastPageNumber,
            lastPageItemCount: self.lastPageItemCount
        )
    }
    
    // MARK: - Helper Methods
    
    /// 동기화 진행률 계산 (0.0 ~ 1.0)
    func syncProgress() -> Double {
        guard totalPages > 0 else { return 0.0 }
        return Double(syncedPages) / Double(totalPages)
    }
    
    /// 동기화 진행률 퍼센트 (0 ~ 100)
    func syncProgressPercentage() -> Int {
        return Int(syncProgress() * 100)
    }
    
    /// 남은 페이지 수
    func remainingPages() -> Int {
        return max(0, totalPages - syncedPages)
    }
    
    /// 업데이트가 필요한지 확인 (24시간 경과)
    func needsUpdateCheck() -> Bool {
        guard let lastCheck = lastUpdateCheckDate else { return true }
        let dayInSeconds: TimeInterval = 24 * 60 * 60
        return Date().timeIntervalSince(lastCheck) > dayInSeconds
    }
}

// MARK: - Domain Model
/// 도메인 레이어에서 사용할 동기화 메타데이터 모델
struct SyncMetadata {
    let totalPages: Int
    let totalElements: Int
    let syncedPages: Int
    let syncedElements: Int
    let isFullySynced: Bool
    let lastSyncDate: Date?
    let lastPageNumber: Int
    let lastPageItemCount: Int
    
    /// 동기화 진행률 (0.0 ~ 1.0)
    var syncProgress: Double {
        guard totalPages > 0 else { return 0.0 }
        return Double(syncedPages) / Double(totalPages)
    }
    
    /// 동기화 진행률 퍼센트 (0 ~ 100)
    var syncProgressPercentage: Int {
        return Int(syncProgress * 100)
    }
    
    /// 남은 페이지 수
    var remainingPages: Int {
        return max(0, totalPages - syncedPages)
    }
    
    /// Realm Model로 변환
    func toRealmModel() -> SyncMetadataRealmModel {
        let model = SyncMetadataRealmModel()
        model.totalPages = totalPages
        model.totalElements = totalElements
        model.syncedPages = syncedPages
        model.syncedElements = syncedElements
        model.isFullySynced = isFullySynced
        model.lastSyncDate = lastSyncDate
        model.lastPageNumber = lastPageNumber
        model.lastPageItemCount = lastPageItemCount
        return model
    }
}

// MARK: - Update Info (업데이트 정보)
/// 서버 데이터 업데이트 감지 정보
struct UpdateInfo {
    let type: UpdateType
    let affectedPages: ClosedRange<Int>?
    let message: String
    
    enum UpdateType {
        case newPages              // 새로운 페이지 추가됨
        case lastPageUpdated       // 마지막 페이지 데이터 추가됨
        case newDataOnTop          // 최상단 새 데이터 추가됨
        case upToDate              // 최신 상태
    }
    
    /// 업데이트 필요 여부
    var needsUpdate: Bool {
        return type != .upToDate
    }
}
