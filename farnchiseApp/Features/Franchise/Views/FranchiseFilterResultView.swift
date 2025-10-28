//
//  FranchiseFilterResultView.swift
//  farnchiseApp
//
//  필터 결과 화면 (개선 버전)
//

import SwiftUI

struct FranchiseFilterResultView: View {
    
    @ObservedObject var viewModel: FranchiseFilterViewModel
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading && viewModel.franchises.isEmpty {
                    // 초기 로딩
                    loadingView
                } else if viewModel.franchises.isEmpty {
                    // 결과 없음
                    emptyView
                } else {
                    // 결과 리스트
                    resultList
                }
            }
            .navigationTitle("검색 결과")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("필터")
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !viewModel.franchises.isEmpty {
                        Menu {
                            Button {
                                // TODO: 정렬 옵션
                            } label: {
                                Label("최신순", systemImage: "arrow.down")
                            }
                            
                            Button {
                                // TODO: 정렬 옵션
                            } label: {
                                Label("가나다순", systemImage: "textformat")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("검색 중...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Result List
    
    private var resultList: some View {
        ScrollView {
            VStack(spacing: 0) {
                // 결과 요약
                resultSummary
                
                // 리스트
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.franchises, id: \.companyId) { franchise in
                        NavigationLink(destination: franchiseDetailView(franchise)) {
                            FranchiseFilterResultCard(franchise: franchise)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    
                    // 페이징 로더
                    if viewModel.hasNext {
                        ProgressView()
                            .padding()
                            .onAppear {
                                Task {
                                    await viewModel.loadNextPage()
                                }
                            }
                    } else if !viewModel.franchises.isEmpty {
                        // 마지막 페이지 표시
                        Text("마지막 페이지입니다")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding()
                    }
                }
                .padding()
            }
        }
        .refreshable {
            await viewModel.applyFilter()
        }
    }
    
    // MARK: - Result Summary
    
    private var resultSummary: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("총 \(viewModel.totalElements)개")
                        .font(.headline)
                    
                    if viewModel.hasActiveFilter {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption2)
                            Text("필터 적용됨")
                                .font(.caption)
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(viewModel.currentPage) / \(viewModel.totalPages)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("페이지")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            
            Divider()
        }
    }
    
    // MARK: - Empty View
    
    private var emptyView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "magnifyingglass")
                .font(.system(size: 70))
                .foregroundColor(.gray.opacity(0.5))
            
            VStack(spacing: 8) {
                Text("검색 결과가 없습니다")
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text("필터 조건을 변경해보세요")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Button {
                dismiss()
            } label: {
                HStack {
                    Image(systemName: "slider.horizontal.3")
                    Text("필터 수정")
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            
            Spacer()
        }
    }
    
    // MARK: - Detail View (Placeholder)
    
    private func franchiseDetailView(_ franchise: FranchiseListItemDTO) -> some View {
        VStack {
            Text("상세 화면 (구현 예정)")
            Text(franchise.brandName)
                .font(.title)
        }
    }
}

// MARK: - Result Card

struct FranchiseFilterResultCard: View {
    let franchise: FranchiseListItemDTO
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // 헤더
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    // 브랜드명
                    Text(franchise.brandName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    // 회사명
                    Text(franchise.companyName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 카테고리 뱃지
                if !franchise.category.isEmpty && franchise.category != "미분류" {
                    Text(franchise.category)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(6)
                }
            }
            
            Divider()
            
            // 주요 정보
            VStack(spacing: 10) {
                if franchise.totalInvestment > 0 {
                    InfoRow(
                        icon: "won.sign.circle.fill",
                        iconColor: .blue,
                        title: "예상 투자금",
                        value: formatCurrency(franchise.totalInvestment)
                    )
                }
                
                if franchise.averageSales > 0 {
                    InfoRow(
                        icon: "chart.line.uptrend.xyaxis",
                        iconColor: .green,
                        title: "평균 매출",
                        value: formatCurrency(franchise.averageSales)
                    )
                }
                
                if franchise.totalStores > 0 {
                    InfoRow(
                        icon: "storefront.fill",
                        iconColor: .orange,
                        title: "가맹점 수",
                        value: "\(franchise.totalStores)개"
                    )
                }
                
                if franchise.terminationRate > 0 {
                    InfoRow(
                        icon: "exclamationmark.triangle.fill",
                        iconColor: franchise.terminationRate > 5 ? .red : .yellow,
                        title: "해지율",
                        value: String(format: "%.1f%%", franchise.terminationRate)
                    )
                }
            }
            
            // 하단 정보
            HStack {
                // 로열티 표시
                HStack(spacing: 4) {
                    Image(systemName: franchise.hasRoyalty ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(franchise.hasRoyalty ? .green : .gray)
                    Text(franchise.hasRoyalty ? "로열티 있음" : "로열티 없음")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 등록일
                Text(formatDate(franchise.crawledAt))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
    
    // MARK: - Helpers
    
    private func formatCurrency(_ value: Int) -> String {
        if value == 0 { return "-" }
        
        let million = Double(value) / 1_000_000
        if million >= 10_000 {
            let billion = million / 10_000
            return String(format: "%.1f억원", billion)
        } else if million >= 1000 {
            let billion = million / 10_000
            return String(format: "%.2f억원", billion)
        } else {
            return "\(Int(million / 10))천만원"
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: dateString) else { return "" }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "yy.MM.dd"
        return displayFormatter.string(from: date)
    }
}

struct InfoRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(iconColor)
                .frame(width: 24)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .leading)
            
            Spacer()
            
            Text(value)
                .font(.callout)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
    }
}

// MARK: - Preview

#Preview {
    FranchiseFilterResultView(
        viewModel: FranchiseFilterViewModel(
            franchiseService: FranchiseService(
                networkManager: NetworkManager(baseURL: "https://www.buyoungsilcoding.com/franchise/api")
            )
        )
    )
}
