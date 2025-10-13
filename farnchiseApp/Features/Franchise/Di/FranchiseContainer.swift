// FranchiseContainer.swift
import Foundation

class FranchiseContainer {
    private let networkManager: NetworkManager
    private let environment: AppEnvironment
    
    private lazy var franchiseService: FranchiseServiceProtocol = {
        return FranchiseService(networkManager: networkManager)
    }()
    
    private lazy var franchiseRepository: FranchiseRepositoryProtocol = {
        return FranchiseRepository(franchiseService: franchiseService)
    }()
    
    init(networkManager: NetworkManager, environment: AppEnvironment) {
        self.networkManager = networkManager
        self.environment = environment
        print("📦 FranchiseContainer 생성됨")
    }
    
    @MainActor
    func makeFranchiseViewModel() -> FranchiseViewModel {
        return FranchiseViewModel(repository: franchiseRepository)
    }
    
    func getFranchiseRepository() -> FranchiseRepositoryProtocol {
        return franchiseRepository
    }
    
    func initialize() {
        print("🔧 FranchiseContainer 초기화")
    }
    
    func cleanup() {
        print("🧹 FranchiseContainer 정리")
    }
}
