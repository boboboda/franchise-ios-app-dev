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

// MARK: - Repository Protocol (Android와 동일한 인터페이스)
protocol FranchiseRepositoryProtocol {
    /// 전체 프랜차이즈 목록 조회
    func getFranchises(page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error>
    
    /// 카테고리별 프랜차이즈 목록 조회
    func getFranchisesByCategory(categoryName: String, page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error>
    
    /// 프랜차이즈 검색
    func searchFranchises(query: String, page: Int, size: Int, sortOrder: String) async -> Result<PagingResponse<FranchiseData>, Error>
    
    /// 프랜차이즈 상세 조회
    func getFranchiseById(franchiseId: String) async -> Result<FranchiseData, Error>
    
    /// 카테고리 목록 조회
    func getCategories() async -> Result<[CategoryData], Error>
}

// MARK: - Repository 구현
class FranchiseRepository: FranchiseRepositoryProtocol {
    private let franchiseService: FranchiseServiceProtocol
    
    // TODO: 나중에 로컬 캐싱 구현을 위한 준비
    // private let localDataSource: FranchiseLocalDataSource?
    // private let cacheManager: CacheManager?
    
    init(franchiseService: FranchiseServiceProtocol) {
        self.franchiseService = franchiseService
        print("📦 FranchiseRepository 생성됨")
    }
    
    // MARK: - 1. 전체 프랜차이즈 목록 조회
    func getFranchises(page: Int, size: Int = 20, sortOrder: String = "asc") async -> Result<PagingResponse<FranchiseData>, Error> {
        print("🔄 [Repository] 프랜차이즈 목록 조회 시작: page=\(page), size=\(size), sortOrder=\(sortOrder)")
        
        // TODO: 로컬 캐시 확인 로직 (나중에 구현)
        
        do {
            let response = try await franchiseService.getFranchises(
                page: page,
                size: size,
                sortOrder: sortOrder
            )
            
            if response.success, let pagingData = response.data {
                // DTO → Domain Model 변환
                let domainModel = pagingData.toDomainModel { dto in
                    dto.toDomainModel()
                }
                
                // TODO: 로컬 캐시 저장 로직 (나중에 구현)
                
                print("✅ [Repository] 프랜차이즈 \(domainModel.content.count)개 변환 완료")
                return .success(domainModel)
            } else {
                print("❌ [Repository] API 응답 실패: \(response.message)")
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch let error as NetworkError {
            print("❌ [Repository] 네트워크 에러: \(error)")
            
            // TODO: 네트워크 에러 시 캐시 데이터 반환 로직 (나중에 구현)
            
            return .failure(error)
        } catch {
            print("❌ [Repository] 알 수 없는 에러: \(error)")
            return .failure(error)
        }
    }
    
    // MARK: - 2. 카테고리별 프랜차이즈 목록 조회
    func getFranchisesByCategory(categoryName: String, page: Int, size: Int = 20, sortOrder: String = "asc") async -> Result<PagingResponse<FranchiseData>, Error> {
        print("🔄 [Repository] 카테고리별 목록 조회 시작: category=\(categoryName), page=\(page)")
        
        // TODO: 로컬 캐시 확인 로직 (나중에 구현)
        
        do {
            let response = try await franchiseService.getFranchisesByCategory(
                category: categoryName,
                page: page,
                size: size,
                sortOrder: sortOrder
            )
            
            if response.success, let pagingData = response.data {
                let domainModel = pagingData.toDomainModel { dto in
                    dto.toDomainModel()
                }
                
                // TODO: 로컬 캐시 저장 로직 (나중에 구현)
                
                print("✅ [Repository] 카테고리별 프랜차이즈 \(domainModel.content.count)개 변환 완료")
                return .success(domainModel)
            } else {
                print("❌ [Repository] API 응답 실패: \(response.message)")
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch let error as NetworkError {
            print("❌ [Repository] 네트워크 에러: \(error)")
            return .failure(error)
        } catch {
            print("❌ [Repository] 알 수 없는 에러: \(error)")
            return .failure(error)
        }
    }
    
    // MARK: - 3. 프랜차이즈 검색
    func searchFranchises(query: String, page: Int = 1, size: Int = 20, sortOrder: String = "asc") async -> Result<PagingResponse<FranchiseData>, Error> {
        print("🔄 [Repository] 검색 시작: query=\(query), page=\(page)")
        
        // 입력 검증
        guard !query.isEmpty else {
            return .failure(RepositoryError.invalidInput("검색어를 입력해주세요"))
        }
        
        // TODO: 로컬 캐시에서 검색 로직 (나중에 구현)
        
        do {
            let response = try await franchiseService.searchFranchises(
                query: query,
                page: page,
                size: size,
                sortOrder: sortOrder
            )
            
            if response.success, let pagingData = response.data {
                let domainModel = pagingData.toDomainModel { dto in
                    dto.toDomainModel()
                }
                
                // TODO: 검색 결과 캐시 저장 (나중에 구현)
                
                print("✅ [Repository] 검색 결과 \(domainModel.content.count)개 변환 완료")
                return .success(domainModel)
            } else {
                print("❌ [Repository] API 응답 실패: \(response.message)")
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch let error as NetworkError {
            print("❌ [Repository] 네트워크 에러: \(error)")
            return .failure(error)
        } catch {
            print("❌ [Repository] 알 수 없는 에러: \(error)")
            return .failure(error)
        }
    }
    
    // MARK: - 4. 프랜차이즈 상세 조회
    func getFranchiseById(franchiseId: String) async -> Result<FranchiseData, Error> {
        print("🔄 [Repository] 상세 조회 시작: id=\(franchiseId)")
        
        // 입력 검증
        guard !franchiseId.isEmpty else {
            return .failure(RepositoryError.invalidInput("올바르지 않은 프랜차이즈 ID입니다"))
        }
        
        // TODO: 로컬 캐시 확인 로직 (나중에 구현)
        
        do {
            let response = try await franchiseService.getFranchiseById(id: franchiseId)
            
            if response.success, let detailData = response.data {
                let domainModel = detailData.toDomainModel()
                
                // TODO: 로컬 캐시 저장 로직 (나중에 구현)
                
                print("✅ [Repository] 프랜차이즈 상세 변환 완료: \(domainModel.name)")
                return .success(domainModel)
            } else {
                print("❌ [Repository] API 응답 실패: \(response.message)")
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch let error as NetworkError {
            print("❌ [Repository] 네트워크 에러: \(error)")
            return .failure(error)
        } catch {
            print("❌ [Repository] 알 수 없는 에러: \(error)")
            return .failure(error)
        }
    }
    
    // MARK: - 5. 카테고리 목록 조회
    func getCategories() async -> Result<[CategoryData], Error> {
        print("🔄 [Repository] 카테고리 목록 조회 시작")
        
        // TODO: 로컬 캐시 확인 (1시간 유효) - 나중에 구현
        
        do {
            let response = try await franchiseService.getCategories()
            
            if response.success {
                let categories = response.data.map { $0.toDomainModel() }
                
                // TODO: 로컬 캐시 저장 로직 (나중에 구현)
                
                print("✅ [Repository] 카테고리 \(categories.count)개 변환 완료")
                return .success(categories)
            } else {
                print("❌ [Repository] API 응답 실패: \(response.message)")
                
                // TODO: API 실패 시 캐시 데이터 반환 (나중에 구현)
                
                return .failure(RepositoryError.apiError(response.message))
            }
        } catch let error as NetworkError {
            print("❌ [Repository] 네트워크 에러: \(error)")
            
            // TODO: 네트워크 에러 시 캐시 데이터 반환 (나중에 구현)
            
            return .failure(error)
        } catch {
            print("❌ [Repository] 알 수 없는 에러: \(error)")
            return .failure(error)
        }
    }
}

// MARK: - 로컬 캐싱 관련 메서드 (나중에 구현할 껍데기)
private extension FranchiseRepository {
    
    // TODO: 로컬 캐시 확인
    func checkLocalCache(page: Int, size: Int, sortOrder: String) async -> PagingResponse<FranchiseData>? {
        // 구현 예정
        return nil
    }
    
    // TODO: 로컬 캐시 저장
    func saveToLocalCache(data: PagingResponse<FranchiseData>) async {
        // 구현 예정
    }
    
    // TODO: 에러 시 캐시 데이터 반환
    func getCachedDataOnError() async -> PagingResponse<FranchiseData>? {
        // 구현 예정
        return nil
    }
    
    // TODO: ID로 캐시 조회
    func getFromLocalCache(id: String) async -> FranchiseData? {
        // 구현 예정
        return nil
    }
    
    // TODO: 캐시된 카테고리 조회
    func getCachedCategories() async -> [CategoryData]? {
        // 구현 예정
        return nil
    }
    
    // TODO: 카테고리 캐시 저장
    func saveCategoriesToCache(_ categories: [CategoryData]) async {
        // 구현 예정
    }
    
    // TODO: 캐시 유효성 검사
    func isCacheValid() -> Bool {
        // 구현 예정
        return false
    }
}
