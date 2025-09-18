import SwiftUI

struct FranchiseListView: View {
    // 콜백 함수들
    let onCardTap: (Int) -> Void
    let onLogout: () -> Void
    
    // 로컬 상태들
    @State private var searchQuery = ""
    @State private var selectedCategory = "전체"
    @State private var sortOption: SortOption = .latest
    @State private var showMenu = false
    @State private var isLoading = false
    @State private var franchises: [FranchiseData] = []
    @State private var categories: [CategoryData] = []
    @State private var showProfileMenu = false
    
    init(
        onCardTap: @escaping (Int) -> Void,
        onLogout: @escaping () -> Void
    ) {
        self.onCardTap = onCardTap
        self.onLogout = onLogout
    }
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ZStack {
                    // 메인 컨텐츠
                    VStack(spacing: 0) {
                        // 검색바
                        SearchBar(searchText: $searchQuery)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                        
                        // 카테고리 필터 + 정렬
                        filterAndSortSection
                        
                        // 프랜차이즈 리스트
                        franchiseList
                    }
                    .background(Color(UIColor.systemGroupedBackground))
                    .disabled(showMenu) // 메뉴가 열려있을 때 메인 컨텐츠 비활성화
                    
                    // 사이드 메뉴 오버레이 (배경)
                    if showMenu {
                        Color.black.opacity(0.5)
                            .ignoresSafeArea()
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    showMenu = false
                                }
                            }
                    }
                    
                    // 사이드 메뉴
                    CategorySideMenu(
                        categories: categories,
                        selectedCategory: $selectedCategory,
                        isVisible: showMenu,
                        onDismiss: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showMenu = false
                            }
                        }
                    )
                    .offset(x: showMenu ? 0 : -280) // 메뉴 너비만큼 왼쪽으로 이동
                }
            }
            .navigationTitle("프랜차이즈365")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showMenu.toggle()
                        }
                    }) {
                        Image(systemName: "line.horizontal.3")
                            .foregroundColor(Color(hex: "374151"))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showProfileMenu.toggle() }) {
                        Image(systemName: "person.circle")
                            .foregroundColor(Color(hex: "374151"))
                    }
                    .confirmationDialog("프로필", isPresented: $showProfileMenu) {
                        Button("로그아웃") { onLogout() }
                        Button("취소", role: .cancel) { }
                    }
                }
            }
        }
        .onAppear {
            loadInitialData()
        }
    }
    
    // MARK: - 필터 및 정렬 섹션
    private var filterAndSortSection: some View {
        HStack {
            // 카테고리 필터 표시
            HStack(spacing: 8) {
                Image(systemName: "line.horizontal.3.decrease")
                    .font(.caption)
                    .foregroundColor(Color(hex: "6B7280"))
                
                Text("\(selectedCategory) (\(filteredFranchises.count)개)")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundColor(Color(hex: "374151"))
            }
            
            Spacer()
            
            // 정렬 버튼
            Button(action: { toggleSortOption() }) {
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
    }
    
    // MARK: - 프랜차이즈 리스트
    private var franchiseList: some View {
        Group {
            if filteredFranchises.isEmpty && !isLoading {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredFranchises) { franchise in
                            FranchiseCard(franchise: franchise) {
                                onCardTap(franchise.id)
                            }
                            .padding(.horizontal, 16)
                        }
                        
                        // 로딩 인디케이터
                        if isLoading {
                            ProgressView()
                                .padding()
                        }
                    }
                    .padding(.vertical, 16)
                }
            }
        }
    }
    
    // MARK: - 빈 상태
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 64))
                .foregroundColor(Color(hex: "9CA3AF"))
            
            Text("검색 결과가 없습니다.")
                .font(.callout)
                .foregroundColor(Color(hex: "6B7280"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 계산된 속성
    private var filteredFranchises: [FranchiseData] {
        var result = franchises
        
        // 카테고리 필터링
        if selectedCategory != "전체" {
            result = result.filter { $0.category == selectedCategory }
        }
        
        // 검색 필터링
        if !searchQuery.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchQuery) ||
                $0.brandName.localizedCaseInsensitiveContains(searchQuery)
            }
        }
        
        // 정렬
        switch sortOption {
        case .latest:
            result = result.sorted { $0.createdAt > $1.createdAt }
        case .oldest:
            result = result.sorted { $0.createdAt < $1.createdAt }
        }
        
        return result
    }
    
    // MARK: - 액션 함수들
    private func toggleSortOption() {
        sortOption = sortOption == .latest ? .oldest : .latest
    }
    
    private func loadInitialData() {
        // Mock 데이터 로드 (실제로는 ViewModel에서 처리)
        franchises = FranchiseData.mockData
        categories = CategoryData.mockData
    }
}

// MARK: - 카테고리 사이드 메뉴
struct CategorySideMenu: View {
    let categories: [CategoryData]
    @Binding var selectedCategory: String
    let isVisible: Bool
    let onDismiss: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            // 메뉴 컨텐츠
            VStack(alignment: .leading, spacing: 0) {
                // 헤더
                HStack {
                    Text("카테고리")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color(hex: "1F2937"))
                    
                    Spacer()
                    
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .foregroundColor(Color(hex: "6B7280"))
                            .font(.system(size: 16))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
                
                Divider()
                    .background(Color(hex: "E5E7EB"))
                
                // 카테고리 리스트
                ScrollView {
                    LazyVStack(spacing: 0) {
                     
                        // 개별 카테고리 항목들
                        ForEach(categories) { category in
                            CategoryMenuItem(
                                categoryName: category.name,
                                count: category.count,
                                isSelected: category.name == selectedCategory
                            ) {
                                selectedCategory = category.name
                                onDismiss()
                            }
                        }
                    }
                }
                
                Spacer()
            }
            .frame(width: 280)
            .frame(maxHeight: .infinity)
            .background(
                Color.white
                    .ignoresSafeArea(.all)
            )
            .shadow(color: Color.black.opacity(0.15), radius: 10, x: 2, y: 0)
            
            Spacer()
        }
        .allowsHitTesting(isVisible) // 메뉴가 보이지 않을 때 터치 이벤트 차단
    }
}

struct CategoryMenuItem: View {
    let categoryName: String
    let count: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(categoryName)
                    .font(.callout)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? Color(hex: "1F2937") : Color(hex: "6B7280"))
                
                Spacer()
                
                Text("\(count)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color(hex: "9CA3AF"))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(isSelected ? Color(hex: "F3F4F6") : Color.clear)
        }
        .buttonStyle(PlainButtonStyle())
    }
}


// MARK: - 프리뷰
struct FranchiseListView_Previews: PreviewProvider {
    static var previews: some View {
        FranchiseListView(
            onCardTap: { id in
                print("Card tapped: \(id)")
            },
            onLogout: {
                print("Logout")
            }
        )
    }
}
