// ComparisonView.swift
import SwiftUI

struct ComparisonView: View {
    // MARK: - Properties
    @Binding var comparisonList: [FranchiseData]
    let onCardTap: (Int) -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 비교 슬롯 (3개)
                comparisonSlotsSection
                
                // 비교 분석 내용
                if comparisonList.count >= 2 {
                    comparisonAnalysisSection
                } else {
                    emptyComparisonGuide
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .background(Color(hex: "F5F5F5"))
    }
    
    // MARK: - Comparison Slots (3개 슬롯)
    private var comparisonSlotsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("비교할 프랜차이즈 (최대 3개)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "1F2937"))
            
            HStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { index in
                    if index < comparisonList.count {
                        filledSlot(franchise: comparisonList[index])
                    } else {
                        emptySlot()
                    }
                }
            }
        }
    }
    
    // MARK: - Filled Slot (선택된 프랜차이즈)
    private func filledSlot(franchise: FranchiseData) -> some View {
        Button(action: {
            onCardTap(franchise.id)
        }) {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    VStack(spacing: 6) {
                        // 프랜차이즈 이름
                        Text(franchise.name)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(hex: "1F2937"))
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                            .frame(height: 36)
                        
                        Divider()
                        
                        // 카테고리
                        Text(franchise.category)
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: "6B7280"))
                            .lineLimit(1)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .frame(height: 100)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "2563EB"), lineWidth: 2)
                    )
                    
                    // 제거 버튼
                    Button(action: {
                        removeFromComparison(franchise)
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(hex: "EF4444"))
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    .offset(x: 8, y: -8)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Empty Slot (빈 슬롯)
    private func emptySlot() -> some View {
        VStack(spacing: 8) {
            Image(systemName: "plus.circle")
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "9CA3AF"))
            
            Text("추가")
                .font(.system(size: 11))
                .foregroundColor(Color(hex: "9CA3AF"))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(Color(hex: "F9FAFB"))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 2, dash: [6, 4])
                )
                .foregroundColor(Color(hex: "D1D5DB"))
        )
    }
    
    // MARK: - Empty Comparison Guide
    private var emptyComparisonGuide: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 50))
                .foregroundColor(Color(hex: "D1D5DB"))
                .padding(.top, 40)
            
            Text("2개 이상 선택하면\n비교 분석을 시작합니다")
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "6B7280"))
                .multilineTextAlignment(.center)
            
            Text("프랜차이즈 카드의 + 버튼을 눌러\n비교목록에 추가해보세요")
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "9CA3AF"))
                .multilineTextAlignment(.center)
                .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Comparison Analysis Section
    private var comparisonAnalysisSection: some View {
        VStack(spacing: 16) {
            // 투자 회수 기간 비교
            investmentComparisonCard
            
            // 매장 수 비교
            storeComparisonCard
            
            // 비교 요약
            comparisonSummaryCard
        }
    }
    
    // MARK: - Investment Comparison Card
    private var investmentComparisonCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "10B981"))
                
                Text("투자 회수 기간")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "1F2937"))
            }
            
            ForEach(comparisonList, id: \.id) { franchise in
                investmentRow(for: franchise)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private func investmentRow(for franchise: FranchiseData) -> some View {
        let paybackMonths = calculatePayback(franchise)
        let maxPayback = comparisonList.map { calculatePayback($0) }.max() ?? 1
        let percentage = Double(maxPayback - paybackMonths) / Double(maxPayback) * 100
        
        return VStack(spacing: 8) {
            HStack {
                Text(franchise.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "374151"))
                
                Spacer()
                
                Text("\(paybackMonths)개월")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(hex: "10B981"))
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: "E5E7EB"))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            paybackMonths <= 24 ? Color(hex: "10B981") :
                            paybackMonths <= 36 ? Color(hex: "F59E0B") :
                            Color(hex: "EF4444")
                        )
                        .frame(width: max(geometry.size.width * CGFloat(percentage) / 100, 20), height: 8)
                }
            }
            .frame(height: 8)
        }
    }
    
    // MARK: - Store Comparison Card
    private var storeComparisonCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "building.2.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "2563EB"))
                
                Text("매장 수 비교")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "1F2937"))
            }
            
            ForEach(comparisonList, id: \.id) { franchise in
                storeRow(for: franchise)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private func storeRow(for franchise: FranchiseData) -> some View {
        HStack(spacing: 12) {
            Text(franchise.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "374151"))
                .frame(width: 100, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("전체")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "6B7280"))
                        .frame(width: 40, alignment: .leading)
                    
                    Text("\(franchise.totalStores)개")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: "2563EB"))
                }
                
                HStack {
                    Text("가맹")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "6B7280"))
                        .frame(width: 40, alignment: .leading)
                    
                    Text("\(franchise.franchiseStores)개")
                        .font(.system(size: 13))
                        .foregroundColor(Color(hex: "374151"))
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Comparison Summary Card
    private var comparisonSummaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "8B5CF6"))
                
                Text("비교 요약")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "1F2937"))
            }
            
            // 가장 빠른 투자 회수
            if let fastest = comparisonList.min(by: { calculatePayback($0) < calculatePayback($1) }) {
                summaryRow(
                    icon: "bolt.fill",
                    iconColor: Color(hex: "10B981"),
                    title: "가장 빠른 투자 회수",
                    value: fastest.name,
                    detail: "\(calculatePayback(fastest))개월"
                )
            }
            
            // 가장 많은 매장
            if let mostStores = comparisonList.max(by: { $0.totalStores < $1.totalStores }) {
                summaryRow(
                    icon: "building.2.fill",
                    iconColor: Color(hex: "2563EB"),
                    title: "가장 많은 매장 수",
                    value: mostStores.name,
                    detail: "\(mostStores.totalStores)개"
                )
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [
                    Color(hex: "EEF2FF"),
                    Color(hex: "F3E8FF")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private func summaryRow(icon: String, iconColor: Color, title: String, value: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(iconColor)
                .frame(width: 32, height: 32)
                .background(Color.white)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "6B7280"))
                
                HStack {
                    Text(value)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "1F2937"))
                    
                    Text(detail)
                        .font(.system(size: 13))
                        .foregroundColor(iconColor)
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Helper Functions
    private func calculatePayback(_ franchise: FranchiseData) -> Int {
        // 임시 계산 (실제로는 franchise의 데이터 사용)
        // 초기 투자비를 월 평균 매출로 나눈 값
        let initialCost = 15000 // 임시값
        let monthlyRevenue = 500 // 임시값
        return initialCost / monthlyRevenue
    }
    
    private func removeFromComparison(_ franchise: FranchiseData) {
        if let index = comparisonList.firstIndex(where: { $0.id == franchise.id }) {
            withAnimation {
                comparisonList.remove(at: index)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ComparisonView(
        comparisonList: .constant(Array(FranchiseData.mockData.prefix(2))),
        onCardTap: { _ in }
    )
}
