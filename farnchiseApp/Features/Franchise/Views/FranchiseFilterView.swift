//
//  FranchiseFilterView.swift
//  farnchiseApp
//
//  프랜차이즈 필터 화면 (개선 버전)
//

import SwiftUI

struct FranchiseFilterView: View {
    
    @ObservedObject var viewModel: FranchiseFilterViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var showResults = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ZStack {
                // 메인 컨텐츠
                ScrollView {
                    VStack(spacing: 20) {
                        // 활성화된 필터 요약
                        if viewModel.hasActiveFilter {
                            activeFilterSummary
                        }
                        
                        // 프리셋 버튼들
                        presetSection
                        
                        // 투자금 필터
                        investmentFilterSection
                        
                        // 매출 필터
                        revenueFilterSection
                        
                        // 가맹점 수 필터
                        storesFilterSection
                        
                        // 해지율 필터
                        terminationRateFilterSection
                        
                        // 로열티 필터
                        royaltyFilterSection
                        
                        // 카테고리 필터
                        categoryFilterSection
                        
                        Spacer(minLength: 100)
                    }
                    .padding()
                }
                
                // 하단 고정 버튼
                VStack {
                    Spacer()
                    bottomActionButtons
                }
            }
            .navigationTitle("고급 필터")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("닫기") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("초기화") {
                        withAnimation {
                            viewModel.resetFilter()
                        }
                    }
                    .disabled(!viewModel.hasActiveFilter)
                }
            }
            .alert("오류", isPresented: $viewModel.showError) {
                Button("확인", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다")
            }
        }
        .sheet(isPresented: $showResults) {
            FranchiseFilterResultView(viewModel: viewModel)
        }
    }
    
    // MARK: - Active Filter Summary
    
    private var activeFilterSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
                Text("적용된 필터")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if viewModel.investmentFilterEnabled {
                        FilterChip(
                            text: "투자금",
                            value: "\(viewModel.formatInvestment(viewModel.minInvestment)) ~ \(viewModel.formatInvestment(viewModel.maxInvestment))"
                        ) {
                            viewModel.investmentFilterEnabled = false
                        }
                    }
                    
                    if viewModel.revenueFilterEnabled {
                        FilterChip(
                            text: "매출",
                            value: "\(viewModel.formatRevenue(viewModel.minRevenue)) ~ \(viewModel.formatRevenue(viewModel.maxRevenue))"
                        ) {
                            viewModel.revenueFilterEnabled = false
                        }
                    }
                    
                    if viewModel.storesFilterEnabled {
                        FilterChip(
                            text: "가맹점 수",
                            value: "\(viewModel.minStores) ~ \(viewModel.maxStores)"
                        ) {
                            viewModel.storesFilterEnabled = false
                        }
                    }
                    
                    if viewModel.terminationRateFilterEnabled {
                        FilterChip(
                            text: "해지율",
                            value: "\(viewModel.maxTerminationRate)% 이하"
                        ) {
                            viewModel.terminationRateFilterEnabled = false
                        }
                    }
                    
                    if viewModel.royaltyFilter != .all {
                        FilterChip(
                            text: "로열티",
                            value: viewModel.royaltyFilter.rawValue
                        ) {
                            viewModel.royaltyFilter = .all
                        }
                    }
                    
                    if let category = viewModel.selectedCategory {
                        FilterChip(
                            text: "카테고리",
                            value: category
                        ) {
                            viewModel.selectedCategory = nil
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Preset Section
    
    private var presetSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("추천 프리셋")
                .font(.headline)
                .foregroundColor(.primary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    PresetButton(
                        title: "초보 창업자",
                        subtitle: "3천~8천만원",
                        icon: "person.fill.checkmark",
                        color: .blue
                    ) {
                        withAnimation {
                            viewModel.applyBeginnersPreset()
                        }
                    }
                    
                    PresetButton(
                        title: "고매출",
                        subtitle: "5억원 이상",
                        icon: "chart.line.uptrend.xyaxis",
                        color: .green
                    ) {
                        withAnimation {
                            viewModel.applyHighRevenuePreset()
                        }
                    }
                    
                    PresetButton(
                        title: "안정성",
                        subtitle: "낮은 해지율",
                        icon: "shield.fill",
                        color: .orange
                    ) {
                        withAnimation {
                            viewModel.applyStablePreset()
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Investment Filter Section
    
    private var investmentFilterSection: some View {
        FilterSection(
            title: "투자금 범위",
            isEnabled: $viewModel.investmentFilterEnabled
        ) {
            VStack(alignment: .leading, spacing: 16) {
                // 현재 값 표시
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("최소")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(viewModel.formatInvestment(viewModel.minInvestment))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("최대")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(viewModel.formatInvestment(viewModel.maxInvestment))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
                .padding(.horizontal, 8)
                
                // 최소값 슬라이더
                VStack(alignment: .leading, spacing: 8) {
                    Text("최소 투자금")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Slider(
                        value: $viewModel.minInvestment,
                        in: FranchiseFilterViewModel.InvestmentRange.min...viewModel.maxInvestment,
                        step: FranchiseFilterViewModel.InvestmentRange.step
                    )
                    .tint(.blue)
                }
                
                // 최대값 슬라이더
                VStack(alignment: .leading, spacing: 8) {
                    Text("최대 투자금")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Slider(
                        value: $viewModel.maxInvestment,
                        in: viewModel.minInvestment...FranchiseFilterViewModel.InvestmentRange.max,
                        step: FranchiseFilterViewModel.InvestmentRange.step
                    )
                    .tint(.blue)
                }
            }
        }
    }
    
    // MARK: - Revenue Filter Section
    
    private var revenueFilterSection: some View {
        FilterSection(
            title: "평균매출 범위",
            isEnabled: $viewModel.revenueFilterEnabled
        ) {
            VStack(alignment: .leading, spacing: 16) {
                // 현재 값 표시
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("최소")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(viewModel.formatRevenue(viewModel.minRevenue))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("최대")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(viewModel.formatRevenue(viewModel.maxRevenue))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
                .padding(.horizontal, 8)
                
                // 최소값 슬라이더
                VStack(alignment: .leading, spacing: 8) {
                    Text("최소 매출")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Slider(
                        value: $viewModel.minRevenue,
                        in: FranchiseFilterViewModel.RevenueRange.min...viewModel.maxRevenue,
                        step: FranchiseFilterViewModel.RevenueRange.step
                    )
                    .tint(.green)
                }
                
                // 최대값 슬라이더
                VStack(alignment: .leading, spacing: 8) {
                    Text("최대 매출")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Slider(
                        value: $viewModel.maxRevenue,
                        in: viewModel.minRevenue...FranchiseFilterViewModel.RevenueRange.max,
                        step: FranchiseFilterViewModel.RevenueRange.step
                    )
                    .tint(.green)
                }
            }
        }
    }
    
    // MARK: - Stores Filter Section
    
    private var storesFilterSection: some View {
        FilterSection(
            title: "가맹점 수",
            isEnabled: $viewModel.storesFilterEnabled
        ) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("최소")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("0", text: $viewModel.minStores)
                        .keyboardType(.numberPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(height: 44)
                }
                
                Text("~")
                    .foregroundColor(.secondary)
                    .padding(.top, 20)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("최대")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("1000", text: $viewModel.maxStores)
                        .keyboardType(.numberPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(height: 44)
                }
            }
        }
    }
    
    // MARK: - Termination Rate Filter Section
    
    private var terminationRateFilterSection: some View {
        FilterSection(
            title: "해지율",
            isEnabled: $viewModel.terminationRateFilterEnabled
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    TextField("예: 5", text: $viewModel.maxTerminationRate)
                        .keyboardType(.numberPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 100, height: 44)
                    
                    Text("% 이하")
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "info.circle")
                        .font(.caption)
                        .foregroundColor(.blue)
                    Text("낮을수록 안정적인 브랜드입니다")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    // MARK: - Royalty Filter Section
    
    private var royaltyFilterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("로열티")
                .font(.headline)
            
            Picker("로열티", selection: $viewModel.royaltyFilter) {
                ForEach(RoyaltyFilterOption.allCases, id: \.self) { option in
                    HStack {
                        Image(systemName: option.icon)
                        Text(option.rawValue)
                    }
                    .tag(option)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Category Filter Section
    
    private var categoryFilterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("카테고리")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    CategoryChip(
                        title: "전체",
                        isSelected: viewModel.selectedCategory == nil
                    ) {
                        viewModel.selectedCategory = nil
                    }
                    
                    CategoryChip(
                        title: "외식",
                        isSelected: viewModel.selectedCategory == "외식"
                    ) {
                        viewModel.selectedCategory = "외식"
                    }
                    
                    CategoryChip(
                        title: "서비스",
                        isSelected: viewModel.selectedCategory == "서비스"
                    ) {
                        viewModel.selectedCategory = "서비스"
                    }
                    
                    CategoryChip(
                        title: "도소매",
                        isSelected: viewModel.selectedCategory == "도소매"
                    ) {
                        viewModel.selectedCategory = "도소매"
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Bottom Action Buttons
    
    private var bottomActionButtons: some View {
        VStack(spacing: 0) {
            Divider()
            
            HStack(spacing: 12) {
                // 초기화 버튼
                Button {
                    withAnimation {
                        viewModel.resetFilter()
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("초기화")
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color(.systemGray5))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
                }
                .disabled(!viewModel.hasActiveFilter)
                
                // 적용 버튼
                Button {
                    Task {
                        await viewModel.applyFilter()
                        if !viewModel.franchises.isEmpty {
                            showResults = true
                        }
                    }
                } label: {
                    HStack {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "magnifyingglass")
                            Text("검색")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(viewModel.hasActiveFilter ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(viewModel.isLoading || !viewModel.hasActiveFilter)
            }
            .padding()
            .background(Color(.systemBackground))
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: -2)
        }
    }
}

// MARK: - Supporting Views

/// 필터 섹션 컴포넌트
struct FilterSection<Content: View>: View {
    let title: String
    @Binding var isEnabled: Bool
    let content: Content
    
    init(
        title: String,
        isEnabled: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self._isEnabled = isEnabled
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 헤더 (제목 + 토글)
            HStack {
                Text(title)
                    .font(.headline)
                
                Spacer()
                
                Toggle("", isOn: $isEnabled)
                    .labelsHidden()
            }
            
            // 컨텐츠 (활성화 시에만 표시)
            if isEnabled {
                content
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .opacity(isEnabled ? 1.0 : 0.6)
    }
}

/// 프리셋 버튼
struct PresetButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(width: 120, height: 100)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
    }
}

/// 카테고리 칩
struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(isSelected ? Color.blue : Color(.systemBackground))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

/// 필터 칩 (적용된 필터 표시)
struct FilterChip: View {
    let text: String
    let value: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text(text)
                    .font(.caption2)
                    .foregroundColor(.blue.opacity(0.8))
                Text(value)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.blue.opacity(0.15))
        .cornerRadius(8)
    }
}

// MARK: - Preview

#Preview {
    FranchiseFilterView(
        viewModel: FranchiseFilterViewModel(
            franchiseService: FranchiseService(
                networkManager: NetworkManager(baseURL: "https://www.buyoungsilcoding.com/franchise/api")
            )
        )
    )
}
