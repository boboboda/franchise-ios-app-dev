// ComparisonUseCase.swift
import Foundation

/// 프랜차이즈 비교 분석 유스케이스
final class ComparisonUseCase {
    
    // MARK: - Singleton
    static let shared = ComparisonUseCase()
    private init() {}
    
    // MARK: - 개별 지표 계산
    
    /// 투자 회수 기간 (개월)
    func calculatePayback(_ franchise: FranchiseData) -> Int {
        // TODO: 실제 API 데이터로 교체
        let initialCost = 15000
        let monthlyProfit = 500
        return initialCost / monthlyProfit
    }
    
    /// 브랜드 성장률 (%)
    func getBrandGrowthRate(_ franchise: FranchiseData) -> Double {
        // TODO: 실제 API 데이터로 교체
        return Double.random(in: 8.0...20.0)
    }
    
    /// 업종 평균 성장률 (%)
    func getIndustryGrowthRate(_ franchise: FranchiseData) -> Double {
        // TODO: 실제 API 데이터로 교체
        return Double.random(in: 3.0...10.0)
    }
    
    /// 성공률 (%)
    func getSuccessRate(_ franchise: FranchiseData) -> Int {
        // TODO: 실제 API 데이터로 교체
        return Int.random(in: 75...95)
    }
    
    /// 계약 해지율 (%)
    func getTerminationRate(_ franchise: FranchiseData) -> Int {
        // TODO: 실제 API 데이터로 교체
        return Int.random(in: 3...12)
    }
    
    // MARK: - 비교 분석 결과
    
    /// 가장 빠른 투자 회수
    func getFastestPayback(from list: [FranchiseData]) -> FranchiseData? {
        return list.min { calculatePayback($0) < calculatePayback($1) }
    }
    
    /// 가장 높은 성장률
    func getHighestGrowth(from list: [FranchiseData]) -> FranchiseData? {
        return list.max { getBrandGrowthRate($0) < getBrandGrowthRate($1) }
    }
    
    /// 가장 높은 성공률
    func getHighestSuccess(from list: [FranchiseData]) -> FranchiseData? {
        return list.max { getSuccessRate($0) < getSuccessRate($1) }
    }
    
    /// 가장 많은 매장
    func getMostStores(from list: [FranchiseData]) -> FranchiseData? {
        return list.max { $0.totalStores < $1.totalStores }
    }
    
    // MARK: - 비교 결과 모델
    
    struct ComparisonResult {
        let fastestPayback: FranchiseData?
        let highestGrowth: FranchiseData?
        let highestSuccess: FranchiseData?
        let mostStores: FranchiseData?
    }
    
    /// 전체 비교 결과 반환
    func analyzeComparison(for list: [FranchiseData]) -> ComparisonResult {
        return ComparisonResult(
            fastestPayback: getFastestPayback(from: list),
            highestGrowth: getHighestGrowth(from: list),
            highestSuccess: getHighestSuccess(from: list),
            mostStores: getMostStores(from: list)
        )
    }
}
