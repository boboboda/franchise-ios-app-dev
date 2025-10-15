// FranchiseTabView.swift
import SwiftUI

struct FranchiseTabView: View {
    // MARK: - Callbacks
    let onCardTap: (Int) -> Void
    let onLogout: () -> Void
    let onNavigateToAdmin: () -> Void
    
    // MARK: - Dependencies
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var viewModel: FranchiseViewModel
    
    // MARK: - State
    @State private var selectedTab: TabType = .list
    @State private var favoritesList: [FranchiseData] = []
    @State private var comparisonList: [FranchiseData] = []
    @State private var showMenu = false
    @State private var showProfileDetail = false
    @State private var showDeleteAlert = false
    @State private var selectedCategory = "전체"
    
    // MARK: - Tab Types
    enum TabType {
        case list
        case favorites
        case comparison
    }
    
    // MARK: - Computed Properties
    var currentUser: User? {
        if case .authenticated(let user) = authViewModel.authState {
            return user
        }
        return nil
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // 탭바 (고정)
                tabBar
                
                Divider()
                
                // 콘텐츠 (탭에 따라 변경)
                tabContent
            }
            .background(Color(hex: "F5F5F5"))
            
            // 사이드 메뉴 (전체 목록 탭에서만)
            if showMenu && selectedTab == .list {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showMenu = false
                        }
                    }
                
                CategorySideMenu(
                    categories: viewModel.categories,
                    selectedCategory: selectedCategory,  // ✅ .constant("전체") → $selectedCategory
                    onCategorySelected: { category in
                        selectedCategory = category  // ✅ 선택된 카테고리 업데이트
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showMenu = false
                        }
                        Task {
                            await viewModel.changeCategory(
                                to: category,
                                sortOrder: "asc"
                            )
                        }
                    },
                    onDismiss: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showMenu = false
                        }
                    }
                )
                .offset(x: showMenu ? 0 : -280)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                if selectedTab == .list {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showMenu.toggle()
                        }
                    }) {
                        Image(systemName: "line.horizontal.3")
                            .foregroundColor(Color(hex: "374151"))
                    }
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("프랜차이즈365")
                    .font(.headline)
                    .fontWeight(.bold)
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                if let user = currentUser {
                    Menu {
                        Section {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.name)
                                    .font(.headline)
                                Text(user.email)
                                    .font(.caption)
                                Text(user.phone)
                                    .font(.caption)
                            }
                        }
                        
                        Divider()
                        
                        Button(action: { showProfileDetail = true }) {
                            Label("내 정보", systemImage: "person.circle")
                        }
                        
                        if user.role.lowercased() == "admin" {
                            Divider()
                            Button(action: onNavigateToAdmin) {
                                Label("관리자 도구", systemImage: "gearshape.2.fill")
                            }
                        }
                        
                        Divider()
                        
                        Button(action: onLogout) {
                            Label("로그아웃", systemImage: "arrow.right.square")
                        }
                        
                        Button(role: .destructive, action: { showDeleteAlert = true }) {
                            Label("회원 탈퇴", systemImage: "person.crop.circle.badge.minus")
                        }
                        
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 20))
                            if user.role.lowercased() == "admin" {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.yellow)
                            }
                        }
                        .foregroundColor(Color(hex: "374151"))
                    }
                }
            }
        }
        .sheet(isPresented: $showProfileDetail) {
            ProfileDetailView()
        }
        .alert("회원 탈퇴", isPresented: $showDeleteAlert) {
            Button("취소", role: .cancel) { }
            Button("탈퇴", role: .destructive) {
                Task {
                    await deleteAccount()
                }
            }
        } message: {
            Text("정말로 탈퇴하시겠습니까? 모든 데이터가 삭제되며 복구할 수 없습니다.")
        }
    }
    
    // MARK: - Tab Bar
    private var tabBar: some View {
        HStack(spacing: 8) {
            TabButton(
                title: "전체 목록",
                isSelected: selectedTab == .list,
                action: { selectedTab = .list }
            )
            
            TabButton(
                title: "관심목록",
                count: favoritesList.count,
                isSelected: selectedTab == .favorites,
                action: { selectedTab = .favorites }
            )
            
            TabButton(
                title: "비교분석",
                count: comparisonList.count,
                isSelected: selectedTab == .comparison,
                action: { selectedTab = .comparison }
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Tab Content
    @ViewBuilder
    private var tabContent: some View {
        Group {
            switch selectedTab {
            case .list:
                FranchiseListView(
                    onCardTap: onCardTap,
                    onLogout: onLogout,
                    onNavigateToAdmin: onNavigateToAdmin,
                    favoritesList: $favoritesList,
                    comparisonList: $comparisonList
                )
                .environmentObject(authViewModel)
                .environmentObject(viewModel)
                
            case .favorites:
                FavoritesView(
                    favoritesList: $favoritesList,
                    comparisonList: $comparisonList,
                    onCardTap: onCardTap
                )
                
            case .comparison:
                ComparisonView(
                    comparisonList: $comparisonList,
                    onCardTap: onCardTap
                )
            }
        }
    }
    
    // MARK: - Helper Functions
    private func deleteAccount() async {
        guard let user = currentUser else { return }
        
        do {
            try await authViewModel.deleteAccount(userId: user.id)
            print("✅ 회원 탈퇴 완료")
        } catch {
            print("❌ 회원 탈퇴 실패: \(error)")
        }
    }
}

// MARK: - Tab Button
struct TabButton: View {
    let title: String
    var count: Int? = nil
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                
                if let count = count, count > 0 {
                    Text("\(count)")
                        .font(.system(size: 12, weight: .bold))
                }
            }
            .foregroundColor(isSelected ? .white : Color(hex: "6B7280"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: "2563EB") : Color(hex: "F3F4F6"))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
