// FranchiseListView.swift
import SwiftUI

struct FranchiseListView: View {
    // MARK: - Callbacks
    let onCardTap: (Int) -> Void
    let onLogout: () -> Void
    let onNavigateToAdmin: () -> Void
    
    // MARK: - Dependencies
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var viewModel: FranchiseViewModel
    
    // MARK: - UI State
    @State private var searchText = ""
    @State private var selectedCategory = "전체"
    @State private var sortOption = FranchiseSortOption.recent
    @State private var showMenu = false
    @State private var showProfileDetail = false
    @State private var showDeleteAlert = false
    
    @Binding var favoritesList: [FranchiseData]
    @Binding var comparisonList: [FranchiseData]
    
    // MARK: - Computed Properties
    var currentUser: User? {
        if case .authenticated(let user) = authViewModel.authState {
            return user
        }
        return nil
    }
    
    var filteredFranchises: [FranchiseData] {
        // ✅ 검색 중일 때는 View 필터링 하지 않음
        if !searchText.isEmpty {
            // ViewModel에서 이미 검색된 결과를 그대로 사용
            return viewModel.franchises.sorted { (first, second) in
                switch sortOption {
                case .recent:
                    return first.createdAt > second.createdAt
                case .alphabetical:
                    return first.brandName < second.brandName  // name → brandName
                case .popularityDesc:
                    return first.totalStores > second.totalStores
                case .ratingDesc:
                    return first.totalStores > second.totalStores
                }
            }
        }
        
        // ✅ 일반 목록 조회 시에만 카테고리 필터링
        let categoryFiltered = selectedCategory == "전체"
            ? viewModel.franchises
            : viewModel.franchises.filter { $0.category == selectedCategory }
        
        return categoryFiltered.sorted { (first, second) in
            switch sortOption {
            case .recent:
                return first.createdAt > second.createdAt
            case .alphabetical:
                return first.brandName < second.brandName
            case .popularityDesc:
                return first.totalStores > second.totalStores
            case .ratingDesc:
                return first.totalStores > second.totalStores
            }
        }
    }
    
    // MARK: - Initialization
    init(
        onCardTap: @escaping (Int) -> Void,
        onLogout: @escaping () -> Void,
        onNavigateToAdmin: @escaping () -> Void,
        favoritesList: Binding<[FranchiseData]>,      // ✅ 추가
        comparisonList: Binding<[FranchiseData]>      // ✅ 추가
    ) {
        self.onCardTap = onCardTap
        self.onLogout = onLogout
        self.onNavigateToAdmin = onNavigateToAdmin
        self._favoritesList = favoritesList           // ✅ 추가
        self._comparisonList = comparisonList         // ✅ 추가
    }
    
    // MARK: - Body
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                searchSection
                filterAndSortSection
                Divider()
                franchiseGridView
            }
            .background(Color(hex: "F5F5F5"))
            .refreshable {
                await viewModel.refresh(
                    category: selectedCategory,
                    sortOrder: sortOption.apiSortOrder
                )
            }
            
//            if showMenu {
//                Color.black.opacity(0.3)
//                    .ignoresSafeArea()
//                    .onTapGesture {
//                        withAnimation(.easeInOut(duration: 0.3)) {
//                            showMenu = false
//                        }
//                    }
//            }
//            
//            CategorySideMenu(
//                categories: viewModel.categories,
//                selectedCategory: selectedCategory,
//                onCategorySelected: { category in
//                    selectedCategory = category
//                    withAnimation(.easeInOut(duration: 0.3)) {
//                        showMenu = false
//                    }
//                    Task {
//                        await viewModel.changeCategory(
//                            to: category,
//                            sortOrder: sortOption.apiSortOrder
//                        )
//                    }
//                },
//                onDismiss: {
//                    withAnimation(.easeInOut(duration: 0.3)) {
//                        showMenu = false
//                    }
//                }
//            )
//            .offset(x: showMenu ? 0 : -280)
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
//        .toolbar {
//            ToolbarItem(placement: .navigationBarLeading) {
//                Button(action: {
//                    withAnimation(.easeInOut(duration: 0.3)) {
//                        showMenu.toggle()
//                    }
//                }) {
//                    Image(systemName: "line.horizontal.3")
//                        .foregroundColor(Color(hex: "374151"))
//                }
//            }
//            
//            ToolbarItem(placement: .principal) {
//                Text("프랜차이즈365")
//                    .font(.headline)
//                    .fontWeight(.bold)
//            }
//            
//            ToolbarItem(placement: .navigationBarTrailing) {
//                if let user = currentUser {
//                    Menu {
//                        Section {
//                            VStack(alignment: .leading, spacing: 4) {
//                                Text(user.name)
//                                    .font(.headline)
//                                Text(user.email)
//                                    .font(.caption)
//                                Text(user.phone)
//                                    .font(.caption)
//                            }
//                        }
//                        
//                        Divider()
//                        
//                        Button(action: { showProfileDetail = true }) {
//                            Label("내 정보", systemImage: "person.circle")
//                        }
//                        
//                        if user.role.lowercased() == "admin" {
//                            Divider()
//                            Button(action: onNavigateToAdmin) {
//                                Label("관리자 도구", systemImage: "gearshape.2.fill")
//                            }
//                        }
//                        
//                        Divider()
//                        
//                        Button(action: onLogout) {
//                            Label("로그아웃", systemImage: "arrow.right.square")
//                        }
//                        
//                        Button(role: .destructive, action: { showDeleteAlert = true }) {
//                            Label("회원 탈퇴", systemImage: "person.crop.circle.badge.minus")
//                        }
//                        
//                    } label: {
//                        HStack(spacing: 4) {
//                            Image(systemName: "person.circle.fill")
//                                .font(.system(size: 20))
//                            if user.role.lowercased() == "admin" {
//                                Image(systemName: "crown.fill")
//                                    .font(.system(size: 12))
//                                    .foregroundColor(.yellow)
//                            }
//                        }
//                        .foregroundColor(Color(hex: "374151"))
//                    }
//                }
//            }
//        }
        .onAppear {
            Task {
                await viewModel.loadInitialData(
                    category: selectedCategory,
                    sortOrder: sortOption.apiSortOrder
                )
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
    
    // MARK: - Search Section
    private var searchSection: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color(hex: "9CA3AF"))
                    .font(.system(size: 16))
                
                TextField("프랜차이즈 이름으로 검색...", text: $searchText)
                    .font(.callout)
                    .foregroundColor(Color(hex: "1F2937"))
                    .onSubmit {
                        Task {
                            if !searchText.isEmpty {
                                await viewModel.searchFranchises(
                                    query: searchText,
                                    sortOrder: sortOption.apiSortOrder
                                )
                            } else {
                                await viewModel.loadInitialData(
                                    category: selectedCategory,
                                    sortOrder: sortOption.apiSortOrder
                                )
                            }
                        }
                    }
                
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                        Task {
                            await viewModel.loadInitialData(
                                category: selectedCategory,
                                sortOrder: sortOption.apiSortOrder
                            )
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color(hex: "9CA3AF"))
                            .font(.system(size: 16))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "E5E7EB"), lineWidth: 1)
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(hex: "F5F5F5"))
    }
    
    // MARK: - Filter & Sort Section
    private var filterAndSortSection: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "line.horizontal.3.decrease")
                    .font(.caption)
                    .foregroundColor(Color(hex: "6B7280"))
                
                Text("\(selectedCategory) (\(viewModel.totalElements)개)")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundColor(Color(hex: "374151"))
            }
            
            Spacer()
            
            Button(action: {
                toggleSortOption()
                Task {
                    await viewModel.changeSortOrder(
                        to: sortOption.apiSortOrder,
                        category: selectedCategory
                    )
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: sortOption.iconName)
                        .font(.caption)
                        .foregroundColor(Color(hex: "6B7280"))
                    
                    Text(sortOption.displayName)
                        .font(.caption)
                        .foregroundColor(Color(hex: "6B7280"))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.white)
    }
    
    // MARK: - Franchise Grid View
    private var franchiseGridView: some View {
        ScrollView {
            if viewModel.isLoading {
                VStack {
                    Spacer()
                    ProgressView("데이터를 불러오는 중...")
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage {
                VStack(spacing: 16) {
                    Spacer()
                    
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                    
                    Text(errorMessage)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    
                    Button("다시 시도") {
                        viewModel.clearError()
                        Task {
                            await viewModel.loadInitialData(
                                category: selectedCategory,
                                sortOrder: sortOption.apiSortOrder
                            )
                        }
                    }
                    .buttonStyle(.bordered)
                    
                    Spacer()
                }
                .padding()
            } else if viewModel.franchises.isEmpty {
                VStack(spacing: 16) {
                    Spacer()
                    
                    Image(systemName: "tray")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    
                    Text(searchText.isEmpty ? "프랜차이즈가 없습니다" : "검색 결과가 없습니다")
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
            } else {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 8)],
                    spacing: 16
                ) {
                    ForEach(filteredFranchises, id: \.id) { franchise in
                        FranchiseCard(franchise: franchise) {
                            onCardTap(franchise.id)
                        }
                        .overlay(
                            // ✅ 이 부분 전체 추가
                            actionButtonsOverlay(for: franchise)
                        )
                        .onAppear {
                            Task {
                                await viewModel.loadMoreIfNeeded(currentItem: franchise)
                            }
                        }
                    }
                    
                    if viewModel.isLoadingMore {
                        HStack {
                            Spacer()
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("더 불러오는 중...")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Spacer()
                        }
                        .padding()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
    }
    
    // MARK: - Private Methods
    private func deleteAccount() async {
        guard let user = currentUser else { return }
        
        do {
            try await authViewModel.deleteAccount(userId: user.id)
            print("✅ 회원 탈퇴 완료")
        } catch {
            print("❌ 회원 탈퇴 실패: \(error)")
        }
    }
    
    private func toggleSortOption() {
        switch sortOption {
        case .recent:
            sortOption = .alphabetical
        case .alphabetical:
            sortOption = .popularityDesc
        case .popularityDesc:
            sortOption = .ratingDesc
        case .ratingDesc:
            sortOption = .recent
        }
    }
    
    // ✅ 여기부터 아래 전체 추가
    // MARK: - Action Buttons Overlay
    private func actionButtonsOverlay(for franchise: FranchiseData) -> some View {
        VStack {
            HStack {
                Spacer()
                
                VStack(spacing: 8) {
                    // 관심목록 버튼
                    Button(action: {
                        toggleFavorite(franchise)
                    }) {
                        Image(systemName: isFavorite(franchise) ? "star.fill" : "star")
                            .font(.system(size: 16))
                            .foregroundColor(isFavorite(franchise) ? .yellow : Color(hex: "6B7280"))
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
    
    // MARK: - Favorites & Comparison Helper Functions
    private func isFavorite(_ franchise: FranchiseData) -> Bool {
        favoritesList.contains(where: { $0.id == franchise.id })
    }
    
    private func isInComparison(_ franchise: FranchiseData) -> Bool {
        comparisonList.contains(where: { $0.id == franchise.id })
    }
    
    private func toggleFavorite(_ franchise: FranchiseData) {
        if let index = favoritesList.firstIndex(where: { $0.id == franchise.id }) {
            withAnimation {
                favoritesList.remove(at: index)
            }
        } else {
            withAnimation {
                favoritesList.append(franchise)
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
  
// MARK: - Sort Options
enum FranchiseSortOption: CaseIterable {
    case recent
    case alphabetical
    case popularityDesc
    case ratingDesc
    
    var displayName: String {
        switch self {
        case .recent: return "최신순"
        case .alphabetical: return "가나다순"
        case .popularityDesc: return "인기순"
        case .ratingDesc: return "평점순"
        }
    }
    
    var iconName: String {
        switch self {
        case .recent: return "clock"
        case .alphabetical: return "textformat.abc"
        case .popularityDesc: return "heart"
        case .ratingDesc: return "star"
        }
    }
    
    // API sortOrder 매핑
    var apiSortOrder: String {
        switch self {
        case .recent: return "desc"  // 최신순 = 내림차순
        case .alphabetical: return "asc"  // 가나다순 = 오름차순
        case .popularityDesc: return "desc"  // 인기순 = 내림차순
        case .ratingDesc: return "desc"  // 평점순 = 내림차순
        }
    }
}
