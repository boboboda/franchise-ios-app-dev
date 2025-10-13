// FranchiseResponse.swift
// 위치: franchiseApp/Features/Franchise/Data/Network/FranchiseResponse.swift
import Foundation

// MARK: - 공통 API 응답 래퍼 (Android의 ApiResponse와 동일)
struct ApiResponse<T: Codable>: Codable {
    let success: Bool
    let message: String
    let data: T?
}

// MARK: - 페이징 응답 DTO (서버 응답용 - Network Layer)
struct PagingResponseDto<T: Codable>: Codable {
    let content: [T]           // Android: content
    let totalElements: Int     // Android: totalElements
    let totalPages: Int        // Android: totalPages
    let currentPage: Int       // Android: currentPage
    let hasNext: Bool          // Android: hasNext
    let hasPrevious: Bool      // Android: hasPrevious
}

// MARK: - DTO에서 Domain Model로 변환 Extension
extension PagingResponseDto {
    /// DTO → Domain PagingResponse 변환
    func toDomainModel<Domain>(transform: (T) -> Domain) -> PagingResponse<Domain> {
        return PagingResponse(
            content: content.map(transform),
            totalElements: totalElements,
            totalPages: totalPages,
            currentPage: currentPage,
            hasNext: hasNext,
            hasPrevious: hasPrevious
        )
    }
}

// MARK: - 프랜차이즈 목록 응답
typealias FranchiseListResponse = ApiResponse<PagingResponseDto<FranchiseListItemDTO>>

// MARK: - 프랜차이즈 상세 응답
typealias FranchiseDetailResponse = ApiResponse<FranchiseDetailDTO>

// MARK: - 카테고리 응답
struct CategoryResponse: Codable {
    let success: Bool
    let message: String
    let data: [CategoryDTO]
}

// MARK: - 프랜차이즈 목록용 간단한 DTO (Android의 FranchiseListItemDto와 동일)
struct FranchiseListItemDTO: Codable {
    let id: Int
    let name: String
    let brandName: String
    let category: String
    let ceo: String
    let businessType: String
    let address: String
    let phone: String
    let status: String
    let imageUrl: String?
    let totalStores: Int
    let directStores: Int
    let franchiseStores: Int
    let establishedDate: String
    let registrationNumber: String
    let createdAt: String
    let updatedAt: String
    
    // DTO → Domain Model 변환
    func toDomainModel() -> FranchiseData {
        return FranchiseData(
            id: id,
            name: name,
            brandName: brandName,
            category: category,
            ceo: ceo,
            businessType: businessType,
            establishedDate: establishedDate,
            registrationNumber: registrationNumber,
            address: address,
            phone: phone,
            status: FranchiseStatus(rawValue: status) ?? .stable,
            imageUrl: imageUrl,
            totalStores: totalStores,
            directStores: directStores,
            franchiseStores: franchiseStores,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

// MARK: - 프랜차이즈 상세 DTO (Android의 FranchiseDetailDto와 동일)
struct FranchiseDetailDTO: Codable {
    let id: Int
    let name: String
    let brandName: String
    let category: String
    let ceo: String
    let businessType: String
    let address: String
    let phone: String
    let status: String
    let imageUrl: String?
    
    // 상세 정보 전체
    let basicInfo: [String: AnyCodable]?
    let businessStatus: [String: AnyCodable]?
    let legalCompliance: [String: AnyCodable]?
    let franchiseeCosts: [String: AnyCodable]?
    let businessTerms: [String: AnyCodable]?
    
    // 안드로이드 앱 호환용 파싱된 데이터
    let financialInfo: [String: AnyCodable]?
    let storeInfo: [String: AnyCodable]?
    let costInfo: [String: AnyCodable]?
    let contractInfo: [String: AnyCodable]?
    let legalInfo: [String: AnyCodable]?
    
    let createdAt: String
    let updatedAt: String
    
    // DTO → Domain Model 변환
    func toDomainModel() -> FranchiseData {
        return FranchiseData(
            id: id,
            name: name,
            brandName: brandName,
            category: category,
            ceo: ceo,
            businessType: businessType,
            establishedDate: createdAt,
            registrationNumber: "",
            address: address,
            phone: phone,
            status: FranchiseStatus(rawValue: status) ?? .stable,
            imageUrl: imageUrl,
            totalStores: 0,
            directStores: 0,
            franchiseStores: 0,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

// MARK: - 카테고리 DTO
struct CategoryDTO: Codable {
    let name: String
    let count: Int
    
    // DTO → Domain Model 변환
    func toDomainModel() -> CategoryData {
        return CategoryData(name: name, count: count)
    }
}

// MARK: - AnyCodable (동적 JSON 파싱용)
struct AnyCodable: Codable {
    let value: Any
    
    init(_ value: Any) {
        self.value = value
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let intValue = try? container.decode(Int.self) {
            value = intValue
        } else if let doubleValue = try? container.decode(Double.self) {
            value = doubleValue
        } else if let stringValue = try? container.decode(String.self) {
            value = stringValue
        } else if let boolValue = try? container.decode(Bool.self) {
            value = boolValue
        } else if let arrayValue = try? container.decode([AnyCodable].self) {
            value = arrayValue.map { $0.value }
        } else if let dictValue = try? container.decode([String: AnyCodable].self) {
            value = dictValue.mapValues { $0.value }
        } else {
            value = NSNull()
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch value {
        case let intValue as Int:
            try container.encode(intValue)
        case let doubleValue as Double:
            try container.encode(doubleValue)
        case let stringValue as String:
            try container.encode(stringValue)
        case let boolValue as Bool:
            try container.encode(boolValue)
        case let arrayValue as [Any]:
            try container.encode(arrayValue.map { AnyCodable($0) })
        case let dictValue as [String: Any]:
            try container.encode(dictValue.mapValues { AnyCodable($0) })
        default:
            try container.encodeNil()
        }
    }
}
