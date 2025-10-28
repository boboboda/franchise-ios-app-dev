//
//  FranchiseContainer.swift
//  farnchiseApp
//
//  Franchise 기능 DI Container
//

import Foundation

class FranchiseContainer {
    
    // MARK: - Dependencies
    
    private let networkManager: NetworkManager
    private let environment: AppEnvironment
    
    // MARK: - Lazy Properties
    
    private lazy var franchiseService: FranchiseService = {
        return FranchiseService(networkManager: networkManager)
    }()
    
    private lazy var franchiseRepository: FranchiseRepository = {
        return FranchiseRepositoryImpl(franchiseService: franchiseService)
    }()
    
    // MARK: - Initialization
    
    init(networkManager: NetworkManager, environment: AppEnvironment) {
        self.networkManager = networkManager
        self.environment = environment
        print("📦 [FranchiseContainer] 생성됨")
    }
    
    func initialize() {
        print("🔧 [FranchiseContainer] 초기화...")
    }
    
    // MARK: - Factory Methods
    
    /// FranchiseViewModel 생성
    @MainActor
    func makeFranchiseViewModel() -> FranchiseViewModel {
        return FranchiseViewModel(repository: franchiseRepository)
    }
    
    /// ✅ FranchiseFilterViewModel 생성 (새로 추가)
    @MainActor
    func makeFranchiseFilterViewModel() -> FranchiseFilterViewModel {
        return FranchiseFilterViewModel(franchiseService: franchiseService)
    }
    
    // MARK: - Getters
    
    func getFranchiseService() -> FranchiseService {
        return franchiseService
    }
    
    func getFranchiseRepository() -> FranchiseRepository {
        return franchiseRepository
    }
    
    // MARK: - Cleanup
    
    func cleanup() {
        print("🧹 [FranchiseContainer] 정리 중...")
    }
}
