// FavoritesView.swift
import SwiftUI

struct FavoritesView: View {
    // MARK: - Properties
    @Binding var favoritesList: [FranchiseData]
    @Binding var comparisonList: [FranchiseData]
    let onCardTap: (Int) -> Void
    
    var body: some View {
        ScrollView {
            if favoritesList.isEmpty {
                emptyStateView
            } else {
                franchiseListView
            }
        }
        .background(Color(hex: "F5F5F5"))
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "star")
                .font(.system(size: 60))
                .foregroundColor(Color(hex: "D1D5DB"))
            
            Text("관심 프랜차이즈를 추가해보세요")
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "6B7280"))
            
            Text("프랜차이즈 카드의 별 아이콘을 눌러\n관심목록에 추가할 수 있습니다")
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "9CA3AF"))
                .multilineTextAlignment(.center)
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 100)
    }
    
    // MARK: - Franchise List
    private var franchiseListView: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 8)],
            spacing: 16
        ) {
            ForEach(favoritesList, id: \.id) { franchise in
                FranchiseCard(franchise: franchise) {
                    onCardTap(franchise.id)
                }
                .overlay(
                    actionButtonsOverlay(for: franchise)
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }
    
    // MARK: - Action Buttons Overlay
    private func actionButtonsOverlay(for franchise: FranchiseData) -> some View {
        VStack {
            HStack {
                Spacer()
                
                VStack(spacing: 8) {
                    // 관심목록 제거 버튼
                    Button(action: {
                        toggleFavorite(franchise)
                    }) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.yellow)
                            .frame(width: 36, height: 36)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                    
                    // 비교 추가/제거 버튼
                    Button(action: {
                        toggleComparison(franchise)
                    }) {
                        Image(systemName: isInComparison(franchise) ? "minus.circle.fill" : "plus.circle")
                            .font(.system(size: 16))
                            .foregroundColor(isInComparison(franchise) ? Color(hex: "2563EB") : Color(hex: "6B7280"))
                            .frame(width: 36, height: 36)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                }
                .padding(12)
            }
            Spacer()
        }
    }
    
    // MARK: - Helper Functions
    private func isInComparison(_ franchise: FranchiseData) -> Bool {
        comparisonList.contains(where: { $0.id == franchise.id })
    }
    
    private func toggleFavorite(_ franchise: FranchiseData) {
        if let index = favoritesList.firstIndex(where: { $0.id == franchise.id }) {
            withAnimation {
                favoritesList.remove(at: index)
            }
        }
    }
    
    private func toggleComparison(_ franchise: FranchiseData) {
        if let index = comparisonList.firstIndex(where: { $0.id == franchise.id }) {
            withAnimation {
                comparisonList.remove(at: index)
            }
        } else if comparisonList.count < 3 {
            withAnimation {
                comparisonList.append(franchise)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    FavoritesView(
        favoritesList: .constant(FranchiseData.mockData),
        comparisonList: .constant([]),
        onCardTap: { _ in }
    )
}
