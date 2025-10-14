// MetadataDTO.swift
// 위치: farnchiseApp/Features/Franchise/Data/Network/DTOs/MetadataDTO.swift
import Foundation

// MARK: - Metadata API Response
struct MetadataResponse: Codable {
    let success: Bool
    let message: String
    let data: MetadataDTO
}

// MARK: - Metadata DTO (서버 응답 구조)
struct MetadataDTO: Codable {
    let lastCompanyId: Int  // 서버가 제공하는 마지막 ID
    
    // MARK: - Domain Model Conversion
    /// DTO를 Domain Model로 변환
    /// - Parameter pageSize: 페이지 크기 (기본 20)
    /// - Returns: ServerMetadata
    func toDomainModel(pageSize: Int = 20) -> ServerMetadata {
        // ID가 연속적이므로 lastCompanyId = totalElements
        let totalElements = lastCompanyId
        let totalPages = (totalElements + pageSize - 1) / pageSize
        
        return ServerMetadata(
            totalPages: totalPages,
            totalElements: totalElements,
            lastCompanyId: lastCompanyId,
            lastUpdated: Date()
        )
    }
}

// MARK: - Domain Model
/// 서버 메타데이터 도메인 모델
struct ServerMetadata {
    let totalPages: Int        // 계산된 전체 페이지 수
    let totalElements: Int     // 전체 데이터 개수 (= lastCompanyId)
    let lastCompanyId: Int     // 서버의 마지막 ID
    let lastUpdated: Date      // 조회 시간
    
    /// 마지막 페이지 번호
    var lastPageNumber: Int {
        return totalPages
    }
    
    /// 마지막 페이지의 예상 데이터 개수
    /// - Parameter pageSize: 페이지 크기 (기본 20)
    /// - Returns: 마지막 페이지 아이템 개수
    func calculateLastPageItemCount(pageSize: Int = 20) -> Int {
        let remainder = totalElements % pageSize
        return remainder == 0 ? pageSize : remainder
    }
    
    /// 로컬 메타데이터와 비교하여 업데이트 정보 반환
    /// - Parameter local: 로컬 메타데이터 (없으면 nil)
    /// - Returns: UpdateInfo
    func compare(with local: SyncMetadata?) -> UpdateInfo {
        guard let local = local else {
            // 로컬 데이터 없음 = 초기 동기화 필요
            return UpdateInfo(
                type: .newPages,
                affectedPages: 1...totalPages,
                message: "초기 동기화 필요 (\(totalPages)페이지, \(totalElements)개)"
            )
        }
        
        // 1. 페이지 수 비교
        if totalPages > local.totalPages {
            let newPages = totalPages - local.totalPages
            return UpdateInfo(
                type: .newPages,
                affectedPages: (local.totalPages + 1)...totalPages,
                message: "\(newPages)개 페이지 추가됨 (페이지 \(local.totalPages + 1)~\(totalPages))"
            )
        }
        
        // 2. 총 개수 비교 (같은 페이지 수지만 마지막 페이지에 데이터 추가)
        if totalElements > local.totalElements {
            let newItems = totalElements - local.totalElements
            return UpdateInfo(
                type: .lastPageUpdated,
                affectedPages: totalPages...totalPages,
                message: "마지막 페이지에 \(newItems)개 추가됨"
            )
        }
        
        // 3. 변경 없음
        return UpdateInfo(
            type: .upToDate,
            affectedPages: nil,
            message: "최신 상태입니다"
        )
    }
    
    /// 디버깅용 정보 출력
    func printInfo() {
        print("📊 [ServerMetadata] ===")
        print("   총 페이지: \(totalPages)")
        print("   총 데이터: \(totalElements)")
        print("   마지막 ID: \(lastCompanyId)")
        print("   마지막 페이지 예상 개수: \(calculateLastPageItemCount())")
        print("========================")
    }
}
