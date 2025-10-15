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
    
    // ✅ DTO → FranchiseDetailData 변환
    func toDomainModel() -> FranchiseDetailData {
        // FranchiseData 먼저 생성 (기본 정보)
        let baseFranchise = FranchiseData(
            id: id,
            name: name,
            brandName: brandName,
            category: category,
            ceo: ceo,
            businessType: businessType,
            establishedDate: extractValue(from: basicInfo, key: "사업자등록일") ?? createdAt,
            registrationNumber: extractValue(from: basicInfo, key: "등록번호") ?? "",
            address: address,
            phone: phone,
            status: FranchiseStatus(rawValue: status) ?? .stable,
            imageUrl: imageUrl,
            totalStores: extractInt(from: storeInfo, key: "totalStores") ?? 0,
            directStores: extractInt(from: storeInfo, key: "directStores") ?? 0,
            franchiseStores: extractInt(from: storeInfo, key: "franchiseStores") ?? 0,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
        
        // FranchiseDetailData 생성 (상세 정보 포함)
        return FranchiseDetailData(
            from: baseFranchise,
            basicInfo: parseBasicInfo(),
            financialInfo: parseFinancialInfo(),
            storeInfo: parseStoreInfo(),
            costInfo: parseCostInfo(),
            contractInfo: parseContractInfo(),
            legalInfo: parseLegalInfo()
        )
    }
    
    // MARK: - 파싱 헬퍼 메서드들
    
    private func extractValue(from dict: [String: AnyCodable]?, key: String) -> String? {
        return dict?[key]?.value as? String
    }
    
    
    
    private func extractInt(from dict: [String: AnyCodable]?, key: String) -> Int? {
        return dict?[key]?.value as? Int
    }
    
    /// 배열 추출 헬퍼 함수
    private func extractArray(from dict: [String: AnyCodable]?, key: String) -> [[String: Any]]? {
        guard let anyCodable = dict?[key] else { return nil }
        
        if let arrayValue = anyCodable.value as? [Any] {
            return arrayValue.compactMap { $0 as? [String: Any] }
        }
        
        return nil
    }
    
    private func parseBasicInfo() -> BasicInfo? {
        guard let basicInfoDict = basicInfo else { return nil }
        
        let numBrands = extractInt(from: basicInfoDict, key: "numBrands") ?? 1
        let numAffiliates = extractInt(from: basicInfoDict, key: "numAffiliates") ?? 0
        
        // employees 파싱
        var employeeData = EmployeeData(executives: 0, employees: 0, year: "2024")
        if let employeesDict = basicInfoDict["employees"]?.value as? [String: Any] {
            let executives = employeesDict["executives"] as? Int ?? 0
            let employeesCount = employeesDict["employees"] as? Int ?? 0
            let year = employeesDict["year"] as? String ?? "2024"
            employeeData = EmployeeData(executives: executives, employees: employeesCount, year: year)
        }
        
        let businessStartDate = extractValue(from: basicInfoDict, key: "businessStartDate")
        
        return BasicInfo(
            numBrands: numBrands,
            numAffiliates: numAffiliates,
            employees: employeeData,
            businessStartDate: businessStartDate
        )
    }
    
    private func parseFinancialInfo() -> FinancialInfo? {
        guard let financialInfoDict = financialInfo else { return nil }
        
        var financialDataArray: [YearlyFinancialData] = []
        var advertisingCostsArray: [YearlyAdvertisingData] = []
        
        // financialData 배열 파싱
        if let financialDataRaw = financialInfoDict["financialData"]?.value as? [[String: Any]] {
            financialDataArray = financialDataRaw.compactMap { dict in
                guard let year = dict["year"] as? String else { return nil }
                
                // ✅ 스네이크 케이스와 카멜 케이스 둘 다 체크
                let netProfit = dict["netProfit"] as? String ?? dict["net_profit"] as? String ?? "0"
                let operatingProfit = dict["operatingProfit"] as? String ?? dict["operating_profit"] as? String ?? "0"
                
                return YearlyFinancialData(
                    year: year,
                    assets: dict["assets"] as? String ?? "0",
                    capital: dict["capital"] as? String ?? "0",
                    revenue: dict["revenue"] as? String ?? "0",
                    netProfit: netProfit,
                    liabilities: dict["liabilities"] as? String ?? "0",
                    operatingProfit: operatingProfit
                )
            }
        }
        
        // advertisingCosts 배열 파싱
        if let advertisingCostsRaw = financialInfoDict["advertisingCosts"]?.value as? [[String: Any]] {
            advertisingCostsArray = advertisingCostsRaw.compactMap { dict in
                guard let year = dict["year"] as? String else { return nil }
                
                // ✅ 스네이크 케이스와 카멜 케이스 둘 다 체크
                let promotionCost = dict["promotionCost"] as? String ?? dict["promotion_cost"] as? String ?? "0"
                let advertisingCost = dict["advertisingCost"] as? String ?? dict["advertising_cost"] as? String ?? "0"
                
                return YearlyAdvertisingData(
                    year: year,
                    promotionCost: promotionCost,
                    advertisingCost: advertisingCost
                )
            }
        }
        
        return FinancialInfo(
            financialData: financialDataArray,
            advertisingCosts: advertisingCostsArray
        )
    }
    
    private func parseStoreInfo() -> StoreInfo? {
        // 1️⃣ storeInfo에서 기본 숫자만 추출
        let totalStores = extractInt(from: storeInfo, key: "totalStores") ?? 0
        let directStores = extractInt(from: storeInfo, key: "directStores") ?? 0
        let franchiseStores = extractInt(from: storeInfo, key: "franchiseStores") ?? 0
        let regionalHeadquarters = extractInt(from: storeInfo, key: "regionalHeadquarters") ?? 0
        
        // 2️⃣ businessStatus.sections에서 실제 배열 데이터 파싱
        var storesByRegion: [RegionalStoreData] = []
        var storeChanges: [YearlyStoreChangeData] = []
        var salesByRegion: [RegionalSalesData] = []
        
        if let businessStatusDict = businessStatus,
           let sectionsAny = businessStatusDict["sections"]?.value,
           let sectionsArray = sectionsAny as? [[String: Any]] {
            
            print("📦 businessStatus.sections 개수: \(sectionsArray.count)")
            
            for section in sectionsArray {
                guard let title = section["title"] as? String else { continue }
                print("📋 섹션 제목: \(title)")
                
                // A. 가맹점 및 직영점 현황
                if title.contains("가맹점 및 직영점 현황") {
                    if let dataArray = section["data"] as? [[String: Any]] {
                        print("   📊 가맹점 데이터 개수: \(dataArray.count)")
                        
                        for item in dataArray {
                            guard let region = item["region"] as? String,
                                  let yearData = item["year_data"] as? [String: Any] else { continue }
                            
                            for (year, data) in yearData {
                                guard let regionData = data as? [String: Any] else { continue }
                                
                                let total = (regionData["total"] as? String)?.replacingOccurrences(of: ",", with: "").toInt() ?? 0
                                let direct = (regionData["direct_count"] as? String)?.replacingOccurrences(of: ",", with: "").toInt() ?? 0
                                let franchise = (regionData["franchise_count"] as? String)?.replacingOccurrences(of: ",", with: "").toInt() ?? 0
                                
                                storesByRegion.append(RegionalStoreData(
                                    region: region,
                                    year: year,
                                    totalStores: total,
                                    directStores: direct,
                                    franchiseStores: franchise
                                ))
                            }
                        }
                        print("   ✅ storesByRegion 파싱 완료: \(storesByRegion.count)개")
                    }
                }
                
                // B. 가맹점 변동 현황
                else if title.contains("가맹점 변동 현황") {
                    if let dataArray = section["data"] as? [[String: Any]] {
                        print("   📊 변동 데이터 개수: \(dataArray.count)")
                        
                        for item in dataArray {
                            guard let year = item["year"] as? String else { continue }
                            
                            let nameChanges = (item["name_changes"] as? String)?.replacingOccurrences(of: ",", with: "").toInt() ?? 0
                            let newOpenings = (item["new_openings"] as? String)?.replacingOccurrences(of: ",", with: "").toInt() ?? 0
                            let contractTerminations = (item["contract_terminations"] as? String)?.replacingOccurrences(of: ",", with: "").toInt() ?? 0
                            let contractCancellations = (item["contract_cancellations"] as? String)?.replacingOccurrences(of: ",", with: "").toInt() ?? 0
                            
                            storeChanges.append(YearlyStoreChangeData(
                                year: year,
                                nameChanges: nameChanges,
                                newOpenings: newOpenings,
                                contractTerminations: contractTerminations,
                                contractCancellations: contractCancellations
                            ))
                        }
                        print("   ✅ storeChanges 파싱 완료: \(storeChanges.count)개")
                    }
                }
                
                // C. 평균 매출액
                else if title.contains("평균 매출액") {
                    if let dataArray = section["data"] as? [[String: Any]] {
                        print("   📊 매출 데이터 개수: \(dataArray.count)")
                        
                        for item in dataArray {
                            guard let region = item["region"] as? String,
                                  let yearData = item["year_data"] as? [String: Any] else { continue }
                            
                            for (year, data) in yearData {
                                guard let salesData = data as? [String: Any] else { continue }
                                
                                let avgSales = salesData["avg_sales"] as? String ?? "0"
                                let franchiseCount = (salesData["franchise_count"] as? String)?.replacingOccurrences(of: ",", with: "").toInt() ?? 0
                                let avgSalesPerArea = salesData["avg_sales_per_area"] as? String ?? "0"
                                
                                salesByRegion.append(RegionalSalesData(
                                    region: region,
                                    year: year,
                                    avgSales: avgSales,
                                    franchiseCount: franchiseCount,
                                    avgSalesPerArea: avgSalesPerArea
                                ))
                            }
                        }
                        print("   ✅ salesByRegion 파싱 완료: \(salesByRegion.count)개")
                    }
                }
            }
        } else {
            print("⚠️ businessStatus.sections를 찾을 수 없습니다")
        }
        
        print("📊 최종 파싱 결과:")
        print("   storesByRegion: \(storesByRegion.count)개")
        print("   storeChanges: \(storeChanges.count)개")
        print("   salesByRegion: \(salesByRegion.count)개")
        
        return StoreInfo(
            totalStores: totalStores,
            directStores: directStores,
            franchiseStores: franchiseStores,
            regionalHeadquarters: regionalHeadquarters,
            storesByRegion: storesByRegion,
            storeChanges: storeChanges,
            salesByRegion: salesByRegion
        )
    }
    
    private func parseCostInfo() -> CostInfo? {
        // franchiseeCosts.sections에서 파싱 (안드로이드와 동일)
        guard let franchiseeCostsDict = franchiseeCosts,
              let sectionsAny = franchiseeCostsDict["sections"]?.value,
              let sectionsArray = sectionsAny as? [[String: Any]] else {
            print("⚠️ franchiseeCosts.sections를 찾을 수 없습니다")
            return nil
        }
        
        var joinFee = "0"
        var educationFee = "0"
        var securityDeposit = "0"
        var otherCosts = "0"
        var totalInitialCost = "0"
        var interiorCost = "0"
        var interiorCostPerArea = "0"
        var standardArea = "0"
        var depositType = "해당없음"
        var depositAmount = "0"
        
        print("📦 franchiseeCosts.sections 개수: \(sectionsArray.count)")
        
        for section in sectionsArray {
            guard let title = section["title"] as? String else { continue }
            print("📋 섹션 제목: \(title)")
            
            // A. 가맹점사업자 부담금
            if title.contains("가맹점사업자 부담금") {
                if let dataArray = section["data"] as? [[String: Any]] {
                    print("   📊 부담금 데이터 개수: \(dataArray.count)")
                    
                    for item in dataArray {
                        guard let key = item["key"] as? String else { continue }
                        let value = item["value"] as? String ?? "0"
                        
                        print("   🔑 key: \(key), value: \(value)")
                        
                        switch key {
                        case "join_fee":
                            joinFee = value
                        case "education_fee":
                            educationFee = value
                        case "security_deposit":
                            securityDeposit = value
                        case "other_costs":
                            otherCosts = value
                            print("   ✅ 기타비용 설정: \(otherCosts)")
                        case "total":
                            totalInitialCost = value
                        default:
                            break
                        }
                    }
                }
            }
            
            // B. 인테리어 비용
            else if title.contains("인테리어 비용") {
                if let dataArray = section["data"] as? [[String: Any]] {
                    print("   📊 인테리어 데이터 개수: \(dataArray.count)")
                    
                    for item in dataArray {
                        guard let key = item["key"] as? String else { continue }
                        let value = item["value"] as? String ?? "0"
                        
                        switch key {
                        case "cost_per_area":
                            interiorCostPerArea = value
                        case "standard_area":
                            standardArea = value
                        case "total_cost":
                            interiorCost = value
                        default:
                            break
                        }
                    }
                }
            }
            
            // C. 가맹금 예치
            else if title.contains("가맹금 예치") {
                if let dataDict = section["data"] as? [String: Any] {
                    depositType = dataDict["deposit_type"] as? String ?? "해당없음"
                    depositAmount = dataDict["deposit_amount"] as? String ?? "0"
                    print("   ✅ 보증금: \(depositType) - \(depositAmount)")
                }
            }
        }
        
        print("📊 최종 파싱 결과:")
        print("   joinFee: \(joinFee)")
        print("   educationFee: \(educationFee)")
        print("   securityDeposit: \(securityDeposit)")
        print("   otherCosts: \(otherCosts)")
        print("   totalInitialCost: \(totalInitialCost)")
        
        return CostInfo(
            joinFee: joinFee,
            educationFee: educationFee,
            securityDeposit: securityDeposit,
            otherCosts: otherCosts,
            totalInitialCost: totalInitialCost,
            interiorCost: interiorCost,
            interiorCostPerArea: interiorCostPerArea,
            standardArea: standardArea,
            depositInfo: DepositInfo(depositType: depositType, depositAmount: depositAmount)
        )
    }
    
    private func parseContractInfo() -> ContractInfo? {
        guard let contractInfoDict = contractInfo else { return nil }
        
        let initialPeriodYears = extractInt(from: contractInfoDict, key: "initialPeriodYears") ?? 0
        let extensionPeriodYears = extractInt(from: contractInfoDict, key: "extensionPeriodYears") ?? 0
        let businessStartDate = extractValue(from: contractInfoDict, key: "businessStartDate")
        
        return ContractInfo(
            initialPeriodYears: initialPeriodYears,
            extensionPeriodYears: extensionPeriodYears,
            businessStartDate: businessStartDate
        )
    }
    
    private func parseLegalInfo() -> LegalInfo? {
        guard let legalInfoDict = legalInfo else { return nil }
        
        let ftcCorrections = extractInt(from: legalInfoDict, key: "ftcCorrections") ?? 0
        let civilLawsuits = extractInt(from: legalInfoDict, key: "civilLawsuits") ?? 0
        let criminalConvictions = extractInt(from: legalInfoDict, key: "criminalConvictions") ?? 0
        
        return LegalInfo(
            ftcCorrections: ftcCorrections,
            civilLawsuits: civilLawsuits,
            criminalConvictions: criminalConvictions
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

extension String {
    func toInt() -> Int {
        return Int(self) ?? 0
    }
}
