import Foundation

// 프랜차이즈 상태
enum FranchiseStatus: String, CaseIterable {
    case new = "NEW"
    case popular = "POPULAR"
    case hot = "HOT"
    case stable = "STABLE"
    case growing = "GROWING"
    
    var displayName: String {
        switch self {
        case .new: return "신규"
        case .popular: return "인기"
        case .hot: return "HOT"
        case .stable: return "안정"
        case .growing: return "성장"
        }
    }
    
    var colors: [String] {
        switch self {
        case .new: return ["059669", "10B981"] // 초록
        case .popular: return ["DC2626", "EF4444"] // 빨강
        case .hot: return ["EA580C", "F97316"] // 주황
        case .stable: return ["2563EB", "3B82F6"] // 파랑
        case .growing: return ["7C3AED", "8B5CF6"] // 보라
        }
    }
}

// 정렬 옵션
enum SortOption: String, CaseIterable {
    case latest = "desc"
    case oldest = "asc"
    
    var displayName: String {
        switch self {
        case .latest: return "최신순"
        case .oldest: return "등록순"
        }
    }
    
    var iconName: String {
        switch self {
        case .latest: return "arrow.down"
        case .oldest: return "arrow.up"
        }
    }
}

// 프랜차이즈 데이터 (간단 버전 - 리스트용)
struct FranchiseData: Identifiable {
    let id: Int
    let name: String
    let brandName: String
    let category: String
    let ceo: String
    let businessType: String
    let establishedDate: String
    let registrationNumber: String
    let address: String
    let phone: String
    let status: FranchiseStatus
    let imageUrl: String?
    let totalStores: Int
    let directStores: Int
    let franchiseStores: Int
    let createdAt: String
    let updatedAt: String
}


// 카테고리 데이터
struct CategoryData: Identifiable {
    var id: String { name }  // name을 ID로 사용
    let name: String
    let count: Int
}


// 페이징 응답
struct PagingResponse<T> {
    let content: [T]
    let totalElements: Int
    let totalPages: Int
    let currentPage: Int
    let hasNext: Bool
    let hasPrevious: Bool
}

// MARK: - Mock 데이터 (테스트용)
extension FranchiseData {
    static let mockData: [FranchiseData] = [
        FranchiseData(
            id: 1,
            name: "맥도날드",
            brandName: "맥도날드",
            category: "양식",
            ceo: "김철수",
            businessType: "법인",
            establishedDate: "1990-03-15",
            registrationNumber: "123-45-67890",
            address: "서울특별시 강남구 테헤란로 123",
            phone: "02-1234-5678",
            status: .popular,
            imageUrl: nil,
            totalStores: 450,
            directStores: 50,
            franchiseStores: 400,
            createdAt: "2024-01-01T00:00:00Z",
            updatedAt: "2024-01-01T00:00:00Z"
        ),
        FranchiseData(
            id: 2,
            name: "BBQ치킨",
            brandName: "BBQ",
            category: "치킨·피자",
            ceo: "이영희",
            businessType: "법인",
            establishedDate: "2000-07-20",
            registrationNumber: "234-56-78901",
            address: "경기도 성남시 분당구 판교역로 235",
            phone: "031-1234-5678",
            status: .hot,
            imageUrl: nil,
            totalStores: 320,
            directStores: 20,
            franchiseStores: 300,
            createdAt: "2024-01-02T00:00:00Z",
            updatedAt: "2024-01-02T00:00:00Z"
        ),
        FranchiseData(
            id: 3,
            name: "스타벅스",
            brandName: "스타벅스",
            category: "카페·디저트",
            ceo: "박민수",
            businessType: "법인",
            establishedDate: "1999-12-01",
            registrationNumber: "345-67-89012",
            address: "서울특별시 중구 명동길 456",
            phone: "02-2345-6789",
            status: .stable,
            imageUrl: nil,
            totalStores: 800,
            directStores: 200,
            franchiseStores: 600,
            createdAt: "2024-01-03T00:00:00Z",
            updatedAt: "2024-01-03T00:00:00Z"
        ),
        FranchiseData(
            id: 4,
            name: "김치찌개 전문점",
            brandName: "김치마을",
            category: "한식",
            ceo: "정다영",
            businessType: "개인",
            establishedDate: "2020-05-10",
            registrationNumber: "456-78-90123",
            address: "부산광역시 해운대구 센텀로 789",
            phone: "051-3456-7890",
            status: .new,
            imageUrl: nil,
            totalStores: 25,
            directStores: 5,
            franchiseStores: 20,
            createdAt: "2024-01-04T00:00:00Z",
            updatedAt: "2024-01-04T00:00:00Z"
        ),
        FranchiseData(
            id: 5,
            name: "파스타 마니아",
            brandName: "파스타마니아",
            category: "양식",
            ceo: "최호준",
            businessType: "법인",
            establishedDate: "2018-09-15",
            registrationNumber: "567-89-01234",
            address: "대구광역시 수성구 동대구로 321",
            phone: "053-4567-8901",
            status: .growing,
            imageUrl: nil,
            totalStores: 85,
            directStores: 15,
            franchiseStores: 70,
            createdAt: "2024-01-05T00:00:00Z",
            updatedAt: "2024-01-05T00:00:00Z"
        )
    ]
}

extension CategoryData {
    static let mockData: [CategoryData] = [
        CategoryData(name: "전체", count: 1200),
        CategoryData(name: "한식", count: 350),
        CategoryData(name: "중식", count: 120),
        CategoryData(name: "일식", count: 180),
        CategoryData(name: "양식", count: 200),
        CategoryData(name: "카페·디저트", count: 250),
        CategoryData(name: "치킨·피자", count: 100)
    ]
}


