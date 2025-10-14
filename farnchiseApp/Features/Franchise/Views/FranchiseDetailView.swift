import SwiftUI

struct FranchiseDetailView: View {
    let franchiseId: Int
    let onBackClick: () -> Void
    
    @EnvironmentObject var viewModel: FranchiseViewModel
    @State private var selectedTab: DetailTab = .overview
    @State private var franchise: FranchiseData?
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        GeometryReader { geometry in
            if isLoading {
                loadingView
            } else if let franchise = franchise {
                if geometry.size.width > geometry.size.height {
                    // 가로 모드 레이아웃
                    landscapeLayout(franchise: franchise, geometry: geometry)
                } else {
                    // 세로 모드 레이아웃
                    portraitLayout(franchise: franchise, geometry: geometry)
                }
            } else {
                errorView
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            loadFranchiseDetail()
        }
    }
    
    // MARK: - 세로 모드 레이아웃
    private func portraitLayout(franchise: FranchiseData, geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // 대형 헤더
            LargeHeaderView(
                franchise: franchise,
                onBackClick: onBackClick
            )
            .frame(height: 200)
            
            // 탭 섹션
            TabSection(
                selectedTab: $selectedTab,
                onTabSelected: { tab in selectedTab = tab }
            )
            
            // 탭 내용
            ScrollView {
                TabContentView(
                    franchise: franchise,
                    selectedTab: selectedTab
                )
                .padding(16)
            }
        }
    }
    
    // MARK: - 가로 모드 레이아웃
    private func landscapeLayout(franchise: FranchiseData, geometry: GeometryProxy) -> some View {
        HStack(spacing: 0) {
            // 왼쪽: 헤더 정보
            LargeHeaderView(
                franchise: franchise,
                onBackClick: onBackClick
            )
            .frame(width: geometry.size.width * 0.4)
            
            // 오른쪽: 탭과 내용
            VStack(spacing: 0) {
                TabSection(
                    selectedTab: $selectedTab,
                    onTabSelected: { tab in selectedTab = tab }
                )
                
                ScrollView {
                    TabContentView(
                        franchise: franchise,
                        selectedTab: selectedTab
                    )
                    .padding(16)
                }
            }
            .frame(width: geometry.size.width * 0.6)
        }
    }
    
    // MARK: - 로딩 뷰
    private var loadingView: some View {
        VStack {
            ProgressView()
                .scaleEffect(1.5)
            Text("프랜차이즈 정보를 불러오는 중...")
                .font(.callout)
                .foregroundColor(.secondary)
                .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemBackground))
    }
    
    // MARK: - 에러 뷰
    private var errorView: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 64))
                .foregroundColor(.orange)
            
            Text("프랜차이즈 정보를 찾을 수 없습니다.")
                .font(.title3)
                .fontWeight(.medium)
            
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button("뒤로 가기") {
                onBackClick()
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemBackground))
    }
    
    // MARK: - 데이터 로드
    private func loadFranchiseDetail() {
          isLoading = true
          errorMessage = nil
          
          Task {
              print("🔍 [DetailView] 프랜차이즈 조회: id=\(franchiseId)")
              
              let result = await viewModel.getFranchiseDetail(id: franchiseId)
              
              if let franchise = result {
                  self.franchise = franchise
                  self.isLoading = false
                  print("✅ [DetailView] 조회 성공: \(franchise.name)")
              } else {
                  self.errorMessage = "프랜차이즈 정보를 찾을 수 없습니다."
                  self.isLoading = false
                  print("❌ [DetailView] 조회 실패")
              }
          }
      }
}

// MARK: - 대형 헤더 뷰
struct LargeHeaderView: View {
    let franchise: FranchiseData
    let onBackClick: () -> Void
    
    var body: some View {
        ZStack {
            // ✅ 배경만 SafeArea 무시 (탑바까지 확장)
            ZStack {
                // 배경 그라디언트
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "2563EB"),
                        Color(hex: "4F46E5")
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // 장식용 원
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 128, height: 128)
                    .offset(x: 50, y: -50)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }
            .ignoresSafeArea(.all, edges: .top)  // ← 배경만 SafeArea 무시
            
            // ✅ 콘텐츠는 SafeArea 존중
            VStack {
                // 뒤로가기 버튼 (SafeArea 안쪽)
                HStack {
                    Button(action: onBackClick) {
                        HStack(spacing: 8) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("뒤로")
                                .font(.system(size: 18, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                // ❌ .padding(.top, 16) 제거 (자동으로 SafeArea 만큼 떨어짐)
                
                Spacer()
                
                // 제목과 설명
                VStack(alignment: .leading, spacing: 8) {
                    Text(franchise.name)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    Text("\(franchise.category) · 프랜차이즈 정보")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "BFDBFE"))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            // ← 여기는 SafeArea 존중
        }
    }
}

// MARK: - 탭 섹션
struct TabSection: View {
    @Binding var selectedTab: DetailTab
    let onTabSelected: (DetailTab) -> Void
    
    let tabs: [(tab: DetailTab, title: String, icon: String)] = [
        (.overview, "개요", "info.circle"),
        (.financial, "재무", "chart.bar"),
        (.stores, "매장", "storefront"),
        (.costs, "비용", "dollarsign.circle")
    ]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tabs, id: \.tab) { item in
                    TabButton(
                        title: item.title,
                        icon: item.icon,
                        isSelected: selectedTab == item.tab
                    ) {
                        onTabSelected(item.tab)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct TabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : Color(hex: "6B7280"))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color(hex: "2563EB") : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? Color.clear : Color(hex: "E5E7EB"), lineWidth: 1)
                    )
            )
            .shadow(color: isSelected ? Color.black.opacity(0.15) : Color.clear, radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - 탭 내용 뷰
struct TabContentView: View {
    let franchise: FranchiseData
    let selectedTab: DetailTab
    
    var body: some View {
        switch selectedTab {
        case .overview:
            OverviewContent(franchise: franchise)
        case .financial:
            FinancialContent(franchise: franchise)
        case .stores:
            StoreContent(franchise: franchise)
        case .costs:
            CostContent(franchise: franchise)
        }
    }
}

// MARK: - 개요 컨텐츠
struct OverviewContent: View {
    let franchise: FranchiseData
    
    var body: some View {
        VStack(spacing: 16) {
            // 기본 정보
            DetailInfoCard(title: "기본 정보", icon: "info.circle") {
                VStack(spacing: 12) {
                    InfoRow(label: "상호/브랜드", value: franchise.name)
                    InfoRow(label: "대표자", value: franchise.ceo)
                    InfoRow(label: "업종", value: franchise.category)
                    InfoRow(label: "사업자유형", value: franchise.businessType)
                    InfoRow(label: "사업자등록일", value: franchise.establishedDate)
                    InfoRow(label: "등록번호", value: franchise.registrationNumber)
                }
            }
            
            // 매장 정보
            DetailInfoCard(title: "매장 현황", icon: "storefront") {
                VStack(spacing: 12) {
                    InfoRow(label: "전체 매장", value: "\(franchise.totalStores)개")
                    InfoRow(label: "직영점", value: "\(franchise.directStores)개")
                    InfoRow(label: "가맹점", value: "\(franchise.franchiseStores)개")
                }
            }
            
            // 연락처
            DetailInfoCard(title: "연락처", icon: "phone") {
                VStack(spacing: 12) {
                    InfoRow(label: "대표번호", value: franchise.phone)
                    InfoRow(label: "주소", value: franchise.address)
                }
            }
            
            // 상태 정보
            DetailInfoCard(title: "프랜차이즈 상태", icon: "star.circle") {
                HStack {
                    Text("현재 상태")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "6B7280"))
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(LinearGradient(
                                gradient: Gradient(colors: franchise.status.colors.map { Color(hex: $0) }),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: 60, height: 24)
                            .overlay(
                                Text(franchise.status.displayName)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                            )
                    }
                }
            }
        }
    }
}

// MARK: - 재무 컨텐츠
struct FinancialContent: View {
    let franchise: FranchiseData
    
    var body: some View {
        VStack(spacing: 16) {
            // 재무 현황
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: "1F2937"))
                
                VStack(spacing: 20) {
                    HStack {
                        Text("재무 현황")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 20))
                            .foregroundColor(Color(hex: "10B981"))
                    }
                    
                    // Mock 재무 데이터 표시
                    VStack(spacing: 12) {
                        Text("2024년")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        let columns = Array(repeating: GridItem(.flexible()), count: 2)
                        LazyVGrid(columns: columns, spacing: 16) {
                            FinancialItem(label: "자산", value: "500000")
                            FinancialItem(label: "자본", value: "300000")
                            FinancialItem(label: "부채", value: "200000")
                            FinancialItem(label: "매출", value: "1000000")
                        }
                    }
                }
                .padding(20)
            }
            
            // 임직원 현황
            DetailInfoCard(title: "임직원 현황 (2024년)", icon: "person.3") {
                HStack(spacing: 16) {
                    StatCard(
                        value: "5명",
                        label: "임원",
                        color: Color(hex: "2563EB")
                    )
                    
                    StatCard(
                        value: "25명",
                        label: "직원",
                        color: Color(hex: "6B7280")
                    )
                }
            }
        }
    }
}

struct FinancialItem: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "D1D5DB"))
            
            Text(!value.isEmpty ? "\(formatAmount(value))천원" : "미공개")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
        }
    }
}

// MARK: - 매장 컨텐츠
struct StoreContent: View {
    let franchise: FranchiseData
    
    var body: some View {
        VStack(spacing: 16) {
            // 매장 현황
            DetailInfoCard(title: "매장 현황", icon: "storefront") {
                let columns = Array(repeating: GridItem(.flexible()), count: 2)
                LazyVGrid(columns: columns, spacing: 12) {
                    StatCard(
                        value: "50",
                        label: "전체 매장",
                        color: Color(hex: "2563EB")
                    )
                    
                    StatCard(
                        value: "10",
                        label: "직영점",
                        color: Color(hex: "10B981")
                    )
                    
                    StatCard(
                        value: "40",
                        label: "가맹점",
                        color: Color(hex: "7C3AED")
                    )
                    
                    StatCard(
                        value: "5",
                        label: "지역본부",
                        color: Color(hex: "F59E0B")
                    )
                }
            }
            
            // 지역별 분포
            DetailInfoCard(title: "지역별 매장 분포", icon: "location") {
                VStack(spacing: 12) {
                    RegionRow(region: "서울", stores: "15", isMain: true)
                    RegionRow(region: "경기", stores: "12", isMain: true)
                    RegionRow(region: "부산", stores: "8", isMain: false)
                    RegionRow(region: "대구", stores: "6", isMain: false)
                    RegionRow(region: "기타", stores: "9", isMain: false)
                }
            }
            
            // 매장 변동 현황
            DetailInfoCard(title: "매장 변동 현황 (최근 3년)", icon: "chart.line.uptrend.xyaxis") {
                VStack(spacing: 12) {
                    HStack {
                        Text("2024년")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "374151"))
                        
                        Spacer()
                        
                        HStack(spacing: 16) {
                            Text("신규 8개")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "10B981"))
                            
                            Text("종료 2개")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "EF4444"))
                        }
                    }
                    
                    HStack {
                        Text("2023년")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "374151"))
                        
                        Spacer()
                        
                        HStack(spacing: 16) {
                            Text("신규 12개")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "10B981"))
                            
                            Text("종료 3개")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "EF4444"))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 비용 컨텐츠
struct CostContent: View {
    let franchise: FranchiseData
    
    var body: some View {
        VStack(spacing: 16) {
            // 초기 투자 비용
            DetailInfoCard(title: "초기 투자 비용", icon: "dollarsign.circle") {
                VStack(spacing: 12) {
                    CostRow(label: "가입비(가맹비)", amount: "5000")
                    CostRow(label: "교육비", amount: "1000")
                    CostRow(label: "보증금", amount: "10000")
                    CostRow(label: "기타비용", amount: "2000")
                    
                    Divider()
                        .background(Color(hex: "E5E7EB"))
                        .padding(.vertical, 8)
                    
                    CostRow(
                        label: "총 초기 비용",
                        amount: "18000",
                        isTotal: true
                    )
                }
            }
            
            // 인테리어 비용
            DetailInfoCard(title: "인테리어 비용", icon: "hammer") {
                VStack(spacing: 12) {
                    InfoRow(label: "기준점포면적", value: "33㎡")
                    InfoRow(label: "단위면적당 비용", value: "300천원/3.3㎡")
                    CostRow(
                        label: "총 인테리어 비용",
                        amount: "3000",
                        isTotal: true
                    )
                }
            }
            
            // 보증금 정보
            DetailInfoCard(title: "보증금 정보", icon: "shield") {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: "EFF6FF"))
                    
                    HStack {
                        Text("예치제")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "1E40AF"))
                        
                        Spacer()
                        
                        Text("10000천원")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "2563EB"))
                    }
                    .padding(16)
                }
            }
            
            // 계약 조건
            DetailInfoCard(title: "계약 조건", icon: "clock") {
                HStack(spacing: 16) {
                    VStack {
                        InfoRow(label: "최초 계약기간", value: "3년")
                    }
                    
                    VStack {
                        InfoRow(label: "연장 계약기간", value: "2년")
                    }
                }
            }
        }
    }
}

// MARK: - 공통 컴포넌트들
struct DetailInfoCard<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hex: "EFF6FF"))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "2563EB"))
                }
                
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(hex: "1F2937"))
                
                Spacer()
            }
            
            content
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "6B7280"))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "1F2937"))
                .multilineTextAlignment(.trailing)
        }
    }
}

struct CostRow: View {
    let label: String
    let amount: String
    let isTotal: Bool
    
    init(label: String, amount: String, isTotal: Bool = false) {
        self.label = label
        self.amount = amount
        self.isTotal = isTotal
    }
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: isTotal ? 16 : 14, weight: isTotal ? .bold : .regular))
                .foregroundColor(isTotal ? Color(hex: "2563EB") : Color(hex: "6B7280"))
            
            Spacer()
            
            Text("\(formatAmount(amount))천원")
                .font(.system(size: isTotal ? 18 : 14, weight: .bold))
                .foregroundColor(isTotal ? Color(hex: "2563EB") : Color(hex: "1F2937"))
        }
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
            
            VStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(color)
                
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: "6B7280"))
            }
            .padding(16)
        }
    }
}

struct RegionRow: View {
    let region: String
    let stores: String
    let isMain: Bool
    
    var body: some View {
        HStack {
            Text(region)
                .font(.system(size: 14, weight: isMain ? .semibold : .regular))
                .foregroundColor(isMain ? Color(hex: "1E40AF") : Color(hex: "6B7280"))
            
            Spacer()
            
            Text("\(stores)개")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isMain ? Color(hex: "2563EB") : Color(hex: "1F2937"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isMain ? Color(hex: "EFF6FF") : Color.clear)
        )
    }
}

// MARK: - 유틸리티 함수
func formatAmount(_ amount: String) -> String {
    guard let number = Int(amount) else { return amount }
    
    switch number {
    case 1_000_000...:
        return "\(number / 1_000_000)억"
    case 10_000...:
        return "\(number / 10_000)만"
    default:
        return "\(number)"
    }
}

// MARK: - DetailTab Enum
enum DetailTab: CaseIterable {
    case overview
    case financial
    case stores
    case costs
}

// MARK: - 프리뷰
struct FranchiseDetailView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // 세로 모드 프리뷰 (iPhone)
            FranchiseDetailView(
                franchiseId: 1,
                onBackClick: {
                    print("Back clicked")
                }
            )
            .previewDevice("iPhone 15 Pro")
            .previewDisplayName("iPhone 세로")
            
            // 가로 모드 프리뷰 (iPhone)
            FranchiseDetailView(
                franchiseId: 2,
                onBackClick: {
                    print("Back clicked")
                }
            )
            .previewDevice("iPhone 15 Pro")
            .previewInterfaceOrientation(.landscapeLeft)
            .previewDisplayName("iPhone 가로")
            
            // iPad 프리뷰
            FranchiseDetailView(
                franchiseId: 3,
                onBackClick: {
                    print("Back clicked")
                }
            )
            .previewDevice("iPad Air (5th generation)")
            .previewDisplayName("iPad")
            
            // 다크 모드 프리뷰
            FranchiseDetailView(
                franchiseId: 4,
                onBackClick: {
                    print("Back clicked")
                }
            )
            .previewDevice("iPhone 15 Pro")
            .preferredColorScheme(.dark)
            .previewDisplayName("다크 모드")
        }
    }
}

// MARK: - 개별 컴포넌트 프리뷰
struct LargeHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        LargeHeaderView(
            franchise: FranchiseData.mockData[0],
            onBackClick: { print("Back clicked") }
        )
        .frame(height: 200)
        .previewDisplayName("대형 헤더")
    }
}

struct TabSection_Previews: PreviewProvider {
    @State static var selectedTab: DetailTab = .overview
    
    static var previews: some View {
        TabSection(
            selectedTab: .constant(.overview),
            onTabSelected: { tab in
                print("Tab selected: \(tab)")
            }
        )
        .previewDisplayName("탭 섹션")
    }
}

struct OverviewContent_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            OverviewContent(franchise: FranchiseData.mockData[0])
                .padding(16)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .previewDisplayName("개요 컨텐츠")
    }
}

struct FinancialContent_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            FinancialContent(franchise: FranchiseData.mockData[1])
                .padding(16)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .previewDisplayName("재무 컨텐츠")
    }
}

struct StoreContent_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            StoreContent(franchise: FranchiseData.mockData[2])
                .padding(16)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .previewDisplayName("매장 컨텐츠")
    }
}

struct CostContent_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            CostContent(franchise: FranchiseData.mockData[3])
                .padding(16)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .previewDisplayName("비용 컨텐츠")
    }
}

struct DetailInfoCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            DetailInfoCard(title: "기본 정보", icon: "info.circle") {
                VStack(spacing: 12) {
                    InfoRow(label: "상호/브랜드", value: "맥도날드")
                    InfoRow(label: "대표자", value: "김철수")
                    InfoRow(label: "업종", value: "양식")
                }
            }
            
            DetailInfoCard(title: "매장 현황", icon: "storefront") {
                let columns = Array(repeating: GridItem(.flexible()), count: 2)
                LazyVGrid(columns: columns, spacing: 12) {
                    StatCard(
                        value: "450",
                        label: "전체 매장",
                        color: Color(hex: "2563EB")
                    )
                    StatCard(
                        value: "50",
                        label: "직영점",
                        color: Color(hex: "10B981")
                    )
                }
            }
        }
        .padding()
        .background(Color(UIColor.systemGroupedBackground))
        .previewDisplayName("정보 카드")
    }
}

struct StatCard_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 16) {
            StatCard(
                value: "450",
                label: "전체 매장",
                color: Color(hex: "2563EB")
            )
            
            StatCard(
                value: "50",
                label: "직영점",
                color: Color(hex: "10B981")
            )
            
            StatCard(
                value: "400",
                label: "가맹점",
                color: Color(hex: "7C3AED")
            )
        }
        .padding()
        .previewDisplayName("통계 카드")
    }
}

// MARK: - 로딩 및 에러 상태 프리뷰
struct LoadingErrorStates_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // 로딩 상태
            VStack {
                ProgressView()
                    .scaleEffect(1.5)
                Text("프랜차이즈 정보를 불러오는 중...")
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .padding(.top)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(UIColor.systemBackground))
            .previewDisplayName("로딩 상태")
            
            // 에러 상태
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 64))
                    .foregroundColor(.orange)
                
                Text("프랜차이즈 정보를 찾을 수 없습니다.")
                    .font(.title3)
                    .fontWeight(.medium)
                
                Text("네트워크 연결을 확인해주세요.")
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Button("뒤로 가기") {
                    print("Back clicked")
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(UIColor.systemBackground))
            .previewDisplayName("에러 상태")
        }
    }
}
