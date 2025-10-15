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


// MARK: - 상세 정보 모델들 (Android 호환)

// 기본 현황 정보
struct BasicInfo: Codable {
    let numBrands: Int                  // 브랜드 수
    let numAffiliates: Int              // 계열사 수
    let employees: EmployeeData         // 임직원 현황
    let businessStartDate: String?      // 사업 개시일
}

// 임직원 현황
struct EmployeeData: Codable {
    let executives: Int                 // 임원 수
    let employees: Int                  // 직원 수
    let year: String                    // 기준 연도
}

// 재무 정보
struct FinancialInfo: Codable {
    let financialData: [YearlyFinancialData]        // 연도별 재무 데이터
    let advertisingCosts: [YearlyAdvertisingData]   // 연도별 광고비 데이터
}

// 연도별 재무 데이터
struct YearlyFinancialData: Codable {
    let year: String                    // 연도
    let assets: String                  // 자산 (천원)
    let capital: String                 // 자본 (천원)
    let revenue: String                 // 매출액 (천원)
    let netProfit: String               // 순이익 (천원)
    let liabilities: String             // 부채 (천원)
    let operatingProfit: String         // 영업이익 (천원)
}

// 연도별 광고비 데이터
struct YearlyAdvertisingData: Codable {
    let year: String                    // 연도
    let promotionCost: String           // 판촉비 (천원)
    let advertisingCost: String         // 광고비 (천원)
}

// 매장 정보
struct StoreInfo: Codable {
    let totalStores: Int
    let directStores: Int
    let franchiseStores: Int
    let regionalHeadquarters: Int
    let storesByRegion: [RegionalStoreData]
    let storeChanges: [YearlyStoreChangeData]
    let salesByRegion: [RegionalSalesData]
}

// 지역별 매장 데이터
struct RegionalStoreData: Codable, Identifiable {
    let id = UUID()
    let region: String
    let year: String
    let totalStores: Int
    let directStores: Int
    let franchiseStores: Int
    
    enum CodingKeys: String, CodingKey {
        case region, year
        case totalStores = "total_stores"
        case directStores = "direct_stores"
        case franchiseStores = "franchise_stores"
    }
    
    init(region: String, year: String, totalStores: Int, directStores: Int, franchiseStores: Int) {
        self.region = region
        self.year = year
        self.totalStores = totalStores
        self.directStores = directStores
        self.franchiseStores = franchiseStores
    }
}

// 연도별 매장 변동 데이터
struct YearlyStoreChangeData: Codable, Identifiable {
    let id = UUID()
    let year: String
    let nameChanges: Int
    let newOpenings: Int
    let contractTerminations: Int
    let contractCancellations: Int
    
    enum CodingKeys: String, CodingKey {
        case year
        case nameChanges = "name_changes"
        case newOpenings = "new_openings"
        case contractTerminations = "contract_terminations"
        case contractCancellations = "contract_cancellations"
    }
    
    init(year: String, nameChanges: Int, newOpenings: Int, contractTerminations: Int, contractCancellations: Int) {
        self.year = year
        self.nameChanges = nameChanges
        self.newOpenings = newOpenings
        self.contractTerminations = contractTerminations
        self.contractCancellations = contractCancellations
    }
}

// 지역별 매출 데이터
struct RegionalSalesData: Codable, Identifiable {
    let id = UUID()
    let region: String
    let year: String
    let avgSales: String
    let franchiseCount: Int
    let avgSalesPerArea: String
    
    enum CodingKeys: String, CodingKey {
        case region, year
        case avgSales = "avg_sales"
        case franchiseCount = "franchise_count"
        case avgSalesPerArea = "avg_sales_per_area"
    }
    
    init(region: String, year: String, avgSales: String, franchiseCount: Int, avgSalesPerArea: String) {
        self.region = region
        self.year = year
        self.avgSales = avgSales
        self.franchiseCount = franchiseCount
        self.avgSalesPerArea = avgSalesPerArea
    }
}

// 비용 정보
struct CostInfo: Codable {
    let joinFee: String                 // 가입비 (천원)
    let educationFee: String            // 교육비 (천원)
    let securityDeposit: String         // 보증금 (천원)
    let otherCosts: String              // 기타비용 (천원)
    let totalInitialCost: String        // 총 초기비용 (천원)
    let interiorCost: String            // 인테리어 비용 (천원)
    let interiorCostPerArea: String     // 단위면적당 인테리어 비용 (천원)
    let standardArea: String            // 기준 점포면적 (㎡)
    let depositInfo: DepositInfo        // 보증금 정보
}

// 보증금 정보
struct DepositInfo: Codable {
    let depositType: String             // 예치제, 보증보험 등
    let depositAmount: String           // 보증금액 (천원)
}

// 계약 정보
struct ContractInfo: Codable {
    let initialPeriodYears: Int         // 최초 계약기간 (년)
    let extensionPeriodYears: Int       // 연장 계약기간 (년)
    let businessStartDate: String?      // 사업 개시일
}

// 법적 정보
struct LegalInfo: Codable {
    let ftcCorrections: Int             // 공정위 시정조치 건수
    let civilLawsuits: Int              // 민사소송 건수
    let criminalConvictions: Int        // 형사처벌 건수
}

// MARK: - 확장된 프랜차이즈 상세 데이터
struct FranchiseDetailData: Identifiable {
    let id: Int
    let name: String
    let brandName: String
    let category: String
    let ceo: String
    let businessType: String
    let establishedDate: String
    let registrationNumber: String
    let firstRegistrationDate: String
    let lastRegistrationDate: String
    let address: String
    let phone: String
    let fax: String?
    let status: FranchiseStatus
    let imageUrl: String?
    
    // 상세 정보
    let basicInfo: BasicInfo?
    let financialInfo: FinancialInfo?
    let storeInfo: StoreInfo?
    let costInfo: CostInfo?
    let contractInfo: ContractInfo?
    let legalInfo: LegalInfo?
    
    let createdAt: String
    let updatedAt: String
    
    // FranchiseData → FranchiseDetailData 변환
    init(from franchise: FranchiseData,
         basicInfo: BasicInfo? = nil,
         financialInfo: FinancialInfo? = nil,
         storeInfo: StoreInfo? = nil,
         costInfo: CostInfo? = nil,
         contractInfo: ContractInfo? = nil,
         legalInfo: LegalInfo? = nil) {
        
        self.id = franchise.id
        self.name = franchise.name
        self.brandName = franchise.brandName
        self.category = franchise.category
        self.ceo = franchise.ceo
        self.businessType = franchise.businessType
        self.establishedDate = franchise.establishedDate
        self.registrationNumber = franchise.registrationNumber
        self.firstRegistrationDate = franchise.createdAt
        self.lastRegistrationDate = franchise.updatedAt
        self.address = franchise.address
        self.phone = franchise.phone
        self.fax = nil
        self.status = franchise.status
        self.imageUrl = franchise.imageUrl
        
        self.basicInfo = basicInfo
        self.financialInfo = financialInfo
        self.storeInfo = storeInfo
        self.costInfo = costInfo
        self.contractInfo = contractInfo
        self.legalInfo = legalInfo
        
        self.createdAt = franchise.createdAt
        self.updatedAt = franchise.updatedAt
    }
}

// MARK: - Mock 데이터 (상세 정보 포함)
extension FranchiseDetailData {
    static let mockDetailData: [FranchiseDetailData] = [
        FranchiseDetailData(
            from: FranchiseData.mockData[0],
            basicInfo: BasicInfo(
                numBrands: 1,
                numAffiliates: 0,
                employees: EmployeeData(executives: 5, employees: 25, year: "2024"),
                businessStartDate: "1990-03-15"
            ),
            financialInfo: FinancialInfo(
                financialData: [
                    YearlyFinancialData(
                        year: "2024",
                        assets: "500000",
                        capital: "300000",
                        revenue: "1000000",
                        netProfit: "50000",
                        liabilities: "200000",
                        operatingProfit: "80000"
                    )
                ],
                advertisingCosts: [
                    YearlyAdvertisingData(
                        year: "2024",
                        promotionCost: "30000",
                        advertisingCost: "20000"
                    )
                ]
            ),
            storeInfo: StoreInfo(
                totalStores: 450,
                directStores: 50,
                franchiseStores: 400,
                regionalHeadquarters: 5,
                storesByRegion: [
                    RegionalStoreData(region: "서울", year: "2024", totalStores: 150, directStores: 20, franchiseStores: 130),
                    RegionalStoreData(region: "경기", year: "2024", totalStores: 120, directStores: 15, franchiseStores: 105)
                ],
                storeChanges: [
                    YearlyStoreChangeData(year: "2024", nameChanges: 0, newOpenings: 8, contractTerminations: 2, contractCancellations: 1)
                ],
                salesByRegion: [
                    RegionalSalesData(region: "서울", year: "2024", avgSales: "50000", franchiseCount: 130, avgSalesPerArea: "1500")
                ]
            ),
            costInfo: CostInfo(
                joinFee: "5000",
                educationFee: "1000",
                securityDeposit: "10000",
                otherCosts: "2000",
                totalInitialCost: "18000",
                interiorCost: "3000",
                interiorCostPerArea: "300",
                standardArea: "33",
                depositInfo: DepositInfo(depositType: "예치제", depositAmount: "10000")
            ),
            contractInfo: ContractInfo(
                initialPeriodYears: 3,
                extensionPeriodYears: 2,
                businessStartDate: "1990-03-15"
            ),
            legalInfo: LegalInfo(
                ftcCorrections: 0,
                civilLawsuits: 0,
                criminalConvictions: 0
            )
        )
    ]
}
