// FranchiseRealmModel.swift
import Foundation
import RealmSwift

/// Realm 로컬 DB에 저장할 프랜차이즈 모델
class FranchiseRealmModel: Object {
    
    // MARK: - Primary Key
    @Persisted(primaryKey: true) var id: Int
    
    // MARK: - Basic Information
    @Persisted var name: String
    @Persisted var brandName: String
    @Persisted var category: String
    @Persisted var ceo: String
    @Persisted var businessType: String
    @Persisted var address: String
    @Persisted var phone: String
    @Persisted var status: String
    @Persisted var imageUrl: String?
    
    // MARK: - Store Information
    @Persisted var totalStores: Int
    @Persisted var directStores: Int
    @Persisted var franchiseStores: Int
    
    // MARK: - Additional Information
    @Persisted var establishedDate: String
    @Persisted var registrationNumber: String
    
    // MARK: - Timestamps
    @Persisted var createdAt: Date
    @Persisted var updatedAt: Date
    
    // MARK: - Pagination Tracking (페이지 추적용)
    @Persisted var pageNumber: Int        // 이 데이터가 속한 페이지 번호
    @Persisted var positionInPage: Int    // 페이지 내에서의 위치 (0~19)
    
    // MARK: - Sync Metadata
    @Persisted var syncedAt: Date         // 로컬에 저장된 시간
    
    // MARK: - Convenience Initializer
    convenience init(from domain: FranchiseData, pageNumber: Int, positionInPage: Int) {
        self.init()
        self.id = domain.id
        self.name = domain.name
        self.brandName = domain.brandName
        self.category = domain.category
        self.ceo = domain.ceo
        self.businessType = domain.businessType
        self.address = domain.address
        self.phone = domain.phone
        self.status = domain.status.rawValue
        self.imageUrl = domain.imageUrl
        self.totalStores = domain.totalStores
        self.directStores = domain.directStores
        self.franchiseStores = domain.franchiseStores
        self.establishedDate = domain.establishedDate
        self.registrationNumber = domain.registrationNumber
        self.createdAt = ISO8601DateFormatter().date(from: domain.createdAt) ?? Date()
        self.updatedAt = ISO8601DateFormatter().date(from: domain.updatedAt) ?? Date()
        self.pageNumber = pageNumber
        self.positionInPage = positionInPage
        self.syncedAt = Date()
    }
    
    // MARK: - Domain Model Conversion
    func toDomainModel() -> FranchiseData {
        let isoFormatter = ISO8601DateFormatter()
        
        return FranchiseData(
            id: self.id,
            name: self.name,
            brandName: self.brandName,
            category: self.category,
            ceo: self.ceo,
            businessType: self.businessType,
            establishedDate: self.establishedDate,
            registrationNumber: self.registrationNumber,
            address: self.address,
            phone: self.phone,
            status: FranchiseStatus(rawValue: self.status) ?? .stable,
            imageUrl: self.imageUrl,
            totalStores: self.totalStores,
            directStores: self.directStores,
            franchiseStores: self.franchiseStores,
            createdAt: isoFormatter.string(from: self.createdAt),
            updatedAt: isoFormatter.string(from: self.updatedAt)
        )
    }
}

// MARK: - Realm Query Extensions
extension FranchiseRealmModel {
    
    /// 특정 페이지의 데이터만 조회
    static func filterByPage(_ realm: Realm, page: Int) -> Results<FranchiseRealmModel> {
        return realm.objects(FranchiseRealmModel.self)
            .filter("pageNumber == %@", page)
            .sorted(byKeyPath: "positionInPage", ascending: true)
    }
    
    /// 최신순 정렬
    static func sortedByLatest(_ realm: Realm) -> Results<FranchiseRealmModel> {
        return realm.objects(FranchiseRealmModel.self)
            .sorted(byKeyPath: "createdAt", ascending: false)
    }
    
    /// 등록순 정렬
    static func sortedByOldest(_ realm: Realm) -> Results<FranchiseRealmModel> {
        return realm.objects(FranchiseRealmModel.self)
            .sorted(byKeyPath: "createdAt", ascending: true)
    }
    
    /// 인기순 정렬 (매장 수 기준)
    static func sortedByPopularity(_ realm: Realm) -> Results<FranchiseRealmModel> {
        return realm.objects(FranchiseRealmModel.self)
            .sorted(byKeyPath: "totalStores", ascending: false)
    }
    
    /// 가나다순 정렬
    static func sortedByName(_ realm: Realm) -> Results<FranchiseRealmModel> {
        return realm.objects(FranchiseRealmModel.self)
            .sorted(byKeyPath: "name", ascending: true)
    }
}
