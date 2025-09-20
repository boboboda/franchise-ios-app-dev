// FranchiseListView.swift - 드롭다운 메뉴로 수정된 버전
import SwiftUI

struct FranchiseListView: View {
    let onCardTap: (Int) -> Void
    let onLogout: () -> Void
    
    @State private var searchText = ""
    @State private var selectedCategory = "전체"
    @State private var sortOption = FranchiseSortOption.recent
    @State private var showMenu = false
    @State private var franchises: [FranchiseData] = []
    @State private var categories: [CategoryData] = []
    @State private var isLoading = false
    @State private var isLoadingMore = false
    @State private var hasMorePages = true
    @State private var currentPage = 1
    
    // 필터링된 프랜차이즈 리스트
    var filteredFranchises: [FranchiseData] {
        let categoryFiltered = selectedCategory == "전체"
            ? franchises
            : franchises.filter { $0.category == selectedCategory }
        
        let searchFiltered = searchText.isEmpty
            ? categoryFiltered
            : categoryFiltered.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        
        return searchFiltered.sorted { (first: FranchiseData, second: FranchiseData) -> Bool in
            switch sortOption {
            case .recent:
                return first.createdAt > second.createdAt
            case .alphabetical:
                return first.name < second.name
            case .popularityDesc:
                return first.totalStores > second.totalStores
            case .ratingDesc:
                return first.totalStores > second.totalStores
            }
        }
    }
    
    var body: some View {
        ZStack {
            NavigationView {
                VStack(spacing: 0) {
                    // 검색바
                    searchSection
                    
                    // 필터 및 정렬
                    filterAndSortSection
                    
                    Divider()
                    
                    // 프랜차이즈 그리드
                    franchiseGridView
                }
                .background(Color(hex: "F5F5F5"))
                .refreshable {
                    await refreshData()
                }
                .overlay(
                    // 사이드 메뉴 배경
                    Color.black.opacity(showMenu ? 0.3 : 0)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showMenu = false
                            }
                        }
                        .allowsHitTesting(showMenu)
                )
                .overlay(
                    // 사이드 메뉴
                    CategorySideMenu(
                        categories: categories,
                        selectedCategory: selectedCategory,
                        onCategorySelected: { category in
                            selectedCategory = category
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showMenu = false
                            }
                        },
                        onDismiss: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showMenu = false
                            }
                        }
                    )
                    .offset(x: showMenu ? 0 : -280)
                )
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
                
                // 드롭다운 메뉴로 변경된 부분
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            // 프로필 액션 (필요시 추가)
                            print("프로필 선택됨")
                        }) {
                            Label("프로필", systemImage: "person.circle")
                        }
                        
                        Divider()
                        
                        Button(action: onLogout) {
                            Label("로그아웃", systemImage: "arrow.right.square")
                        }
                    } label: {
                        Image(systemName: "person.circle")
                            .foregroundColor(Color(hex: "374151"))
                    }
                }
            }
        }
        .onAppear {
            loadInitialData()
        }
    }
    
    // MARK: - 검색 섹션
    private var searchSection: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color(hex: "9CA3AF"))
                    .font(.system(size: 16))
                
                TextField("프랜차이즈 이름으로 검색...", text: $searchText)
                    .font(.callout)
                    .foregroundColor(Color(hex: "1F2937"))
                
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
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
        .background(Color.white)
    }
    
    // MARK: - 프랜차이즈 그리드 뷰
    private var franchiseGridView: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                ],
                spacing: 16
            ) {
                ForEach(filteredFranchises, id: \.id) { franchise in
                    FranchiseCard(franchise: franchise) {
                        onCardTap(franchise.id)
                    }
                }
                
                // 무한 스크롤 로딩
                if isLoadingMore && hasMorePages {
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
                    .onAppear {
                        loadMoreData()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }
    
    // MARK: - 데이터 로딩 메서드들
    private func loadInitialData() {
        guard !isLoading else { return }
        
        isLoading = true
        Task {
            await loadCategories()
            await loadFranchises()
            isLoading = false
        }
    }
    
    private func loadCategories() async {
        categories = [
            CategoryData(name: "전체", count: 1200),     // count 수정
            CategoryData(name: "음식", count: 450),
            CategoryData(name: "카페", count: 280),
            CategoryData(name: "편의점", count: 120),
            CategoryData(name: "교육", count: 95),
            CategoryData(name: "뷰티", count: 180),
            CategoryData(name: "패션", count: 65),
            CategoryData(name: "서비스", count: 140)
        ]
    }
    
    private func loadFranchises() async {
        let mockData = (1...20).map { index in
            FranchiseData(
                id: index,
                name: "프랜차이즈 \(index)",
                brandName: "브랜드 \(index)",
                category: categories.randomElement()?.name ?? "음식",
                ceo: "대표자 \(index)",
                businessType: "법인",
                establishedDate: "2020-01-01",
                registrationNumber: "123-45-6789\(index)",
                address: "서울시 강남구",
                phone: "02-1234-567\(index)",
                status: .stable,
                imageUrl: nil,
                totalStores: Int.random(in: 10...500),
                directStores: Int.random(in: 1...50),
                franchiseStores: Int.random(in: 10...450),
                createdAt: "2024-01-0\(min(index, 9))",
                updatedAt: "2024-01-0\(min(index, 9))"
            )
        }
        
        if currentPage == 1 {
            franchises = mockData
        } else {
            franchises.append(contentsOf: mockData)
        }
    }
    
    private func refreshData() async {
        currentPage = 1
        hasMorePages = true
        await loadFranchises()
    }
    
    private func loadMoreData() {
        guard !isLoadingMore && hasMorePages else { return }
        
        isLoadingMore = true
        currentPage += 1
        
        Task {
            await loadFranchises()
            isLoadingMore = false
            
            if currentPage >= 5 {
                hasMorePages = false
            }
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
}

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
