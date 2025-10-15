import SwiftUI

struct FranchiseDetailView: View {
    let franchiseId: Int
    let onBackClick: () -> Void
    
    @EnvironmentObject var viewModel: FranchiseViewModel
    @State private var selectedTab: DetailTab = .overview
    @State private var franchise: FranchiseDetailData?
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        GeometryReader { geometry in
            if isLoading {
                loadingView
            } else if let franchise = franchise {
                if geometry.size.width > geometry.size.height {
                    landscapeLayout(franchise: franchise, geometry: geometry)
                } else {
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
    private func portraitLayout(franchise: FranchiseDetailData, geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            LargeHeaderView(
                franchise: franchise,
                onBackClick: onBackClick
            )
            .frame(height: 200)
            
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
    }
    
    // MARK: - 가로 모드 레이아웃
    private func landscapeLayout(franchise: FranchiseDetailData, geometry: GeometryProxy) -> some View {
        HStack(spacing: 0) {
            LargeHeaderView(
                franchise: franchise,
                onBackClick: onBackClick
            )
            .frame(width: geometry.size.width * 0.4)
            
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
    let franchise: FranchiseDetailData  // ✅ FranchiseDetailData로 변경
    let onBackClick: () -> Void
    
    var body: some View {
        ZStack {
            // 배경만 SafeArea 무시 (탑바까지 확장)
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
            .ignoresSafeArea(.all, edges: .top)
            
            // 콘텐츠는 SafeArea 존중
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
                
                Spacer()
                
                // ✅ 제목을 brandName으로 변경
                VStack(alignment: .leading, spacing: 8) {
                    Text(franchise.brandName)  // ✅ name → brandName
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
        }
    }
}

// MARK: - 탭 섹션
struct TabSection: View {
    @Binding var selectedTab: DetailTab
    let onTabSelected: (DetailTab) -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(DetailTab.allCases, id: \.self) { tab in
                    DetailTabButton(
                        title: tab.displayName,
                        isSelected: selectedTab == tab
                    ) {
                        onTabSelected(tab)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.white)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }
}

// MARK: - 탭 버튼
struct DetailTabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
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
    let franchise: FranchiseDetailData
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
    let franchise: FranchiseDetailData
    
    var body: some View {
        VStack(spacing: 16) {
            // 기본 정보
            DetailInfoCard(title: "기본 정보", icon: "info.circle") {
                VStack(spacing: 12) {
                    // ✅ 상호 추가 (첫 번째)
                    InfoRow(label: "상호", value: franchise.name)
                    
                    // ✅ 영업표지/브랜드 추가 (두 번째)
                    InfoRow(label: "영업표지/브랜드", value: franchise.brandName)
                    
                    InfoRow(label: "대표자", value: franchise.ceo)
                    InfoRow(label: "업종", value: franchise.category)
                    InfoRow(label: "사업자유형", value: franchise.businessType)
                    InfoRow(label: "사업자등록일", value: franchise.establishedDate)
                    
                    // basicInfo가 있으면 추가 정보 표시
                    if let basicInfo = franchise.basicInfo {
                        if basicInfo.numBrands > 0 {
                            InfoRow(label: "브랜드 수", value: "\(basicInfo.numBrands)개")
                        }
                        if basicInfo.numAffiliates > 0 {
                            InfoRow(label: "계열사 수", value: "\(basicInfo.numAffiliates)개")
                        }
                    }
                }
            }
            
            // 매장 정보
            DetailInfoCard(title: "매장 현황", icon: "storefront") {
                VStack(spacing: 12) {
                    InfoRow(label: "전체 매장", value: "\(franchise.storeInfo?.totalStores ?? 0)개")
                    InfoRow(label: "직영점", value: "\(franchise.storeInfo?.directStores ?? 0)개")
                    InfoRow(label: "가맹점", value: "\(franchise.storeInfo?.franchiseStores ?? 0)개")
                }
            }
            
            // 연락처
            DetailInfoCard(title: "연락처", icon: "phone") {
                VStack(spacing: 12) {
                    InfoRow(label: "대표 전화", value: franchise.phone)
                    InfoRow(label: "주소", value: franchise.address)
                }
            }
        }
    }
}

// MARK: - 재무 컨텐츠 (모든 연도 표시)
struct FinancialContent: View {
    let franchise: FranchiseDetailData
    
    // 모든 유효한 재무 데이터 (배열로 변경)
    private var validFinancialData: [YearlyFinancialData] {
        guard let financialInfo = franchise.financialInfo else {
            print("❌ financialInfo가 nil입니다")
            return []
        }
        
        print("📊 전체 재무 데이터 개수: \(financialInfo.financialData.count)")
        
        // 모든 연도 데이터 출력
        for (index, data) in financialInfo.financialData.enumerated() {
            print("[\(index)] 연도: \(data.year)")
            print("  - assets: '\(data.assets)'")
            print("  - liabilities: '\(data.liabilities)'")
            print("  - capital: '\(data.capital)'")
            print("  - revenue: '\(data.revenue)'")
            print("  - operatingProfit: '\(data.operatingProfit)'")
            print("  - netProfit: '\(data.netProfit)'")
        }
        
        let filtered = financialInfo.financialData
            .filter { data in
                // revenue나 assets 중 하나라도 있으면 표시
                let hasRevenue = !data.revenue.isEmpty && data.revenue != "0"
                let hasAssets = !data.assets.isEmpty && data.assets != "0"
                let isValid = hasRevenue || hasAssets
                
                print("🔍 \(data.year)년 필터 결과: \(isValid) (revenue: \(data.revenue), assets: \(data.assets))")
                return isValid
            }
            .sorted { $0.year > $1.year } // 최신 연도가 먼저
        
        print("✅ 필터링 후 개수: \(filtered.count)")
        
        for data in filtered {
            print("📋 표시될 연도: \(data.year)")
        }
        
        return filtered
    }
    
    var body: some View {
        VStack(spacing: 16) {
            if !validFinancialData.isEmpty {
                
                // 모든 연도를 ForEach로 표시
                ForEach(validFinancialData, id: \.year) { yearData in
                    FinancialYearCard(data: yearData)
                }
                
            } else {
              let _ = print("❌ validFinancialData가 비어있습니다")
                
                Text("재무 정보가 없습니다.")
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(40)
            }
        }
    }
}

// MARK: - 연도별 재무 카드 (새로 추가)
struct FinancialYearCard: View {
    let data: YearlyFinancialData
    
    var body: some View {
        let _ = print("🖥️ UI 렌더링: \(data.year)년")
        
        return ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "1F2937"))
            
            VStack(spacing: 20) {
                // 헤더
                HStack {
                    Text("재무 현황 (\(data.year)년)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // 단위 배지
                    HStack(spacing: 8) {
                        Text("단위: 천원")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color(hex: "60A5FA"))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(hex: "1E3A8A").opacity(0.3))
                            )
                        
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 20))
                            .foregroundColor(Color(hex: "60A5FA"))
                    }
                }
                
                // 재무 항목들
                VStack(spacing: 16) {
                    FinancialRow(
                        label: "자산",
                        value: data.assets,
                        color: Color(hex: "10B981")
                    )
                    FinancialRow(
                        label: "부채",
                        value: data.liabilities,
                        color: Color(hex: "EF4444")
                    )
                    FinancialRow(
                        label: "자본",
                        value: data.capital,
                        color: Color(hex: "3B82F6")
                    )
                    FinancialRow(
                        label: "매출액",
                        value: data.revenue,
                        color: Color(hex: "F59E0B")
                    )
                    FinancialRow(
                        label: "영업이익",
                        value: data.operatingProfit,
                        color: Color(hex: "8B5CF6")
                    )
                    FinancialRow(
                        label: "당기순이익",
                        value: data.netProfit,
                        color: Color(hex: "EC4899")
                    )
                }
            }
            .padding(20)
        }
    }
}

// MARK: - FinancialRow (기존 유지)
struct FinancialRow: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        let _ = print("💰 FinancialRow - \(label): '\(value)'")
        
        return HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "D1D5DB"))
            
            Spacer()
            
            if !value.isEmpty && value != "0" {
                let formattedValue = formatAmount(value) + "원"
                let _ = print("   ➡️ 포맷 전: '\(value)' → 포맷 후: '\(formattedValue)'")
                
                Text(formattedValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            } else {
                let _ = print("   ➡️ 빈 값 또는 0")
                
                Text("-")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "6B7280"))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(hex: "374151"))
        )
    }
}

// MARK: - formatAmount (기존 유지)
func formatAmount(_ amount: String) -> String {
    // 1. 쉼표 제거
    let cleanedAmount = amount.replacingOccurrences(of: ",", with: "")
    
    // 2. 숫자만 추출 (특수문자 제거)
    let numberOnly = cleanedAmount.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
    
    // 3. Int 변환
    guard let number = Int(numberOnly), number > 0 else {
        return amount // 변환 실패 시 원본 반환
    }
    
    // 4. 천 단위 쉼표 포맷팅
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    return formatter.string(from: NSNumber(value: number)) ?? amount
}

// MARK: - 빈 상태 뷰 (기존 유지)
struct EmptyStateView: View {
    let icon: String
    let message: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(Color(hex: "9CA3AF"))
            
            Text(message)
                .font(.callout)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "F9FAFB"))
        )
    }
}


// MARK: - 매장 컨텐츠
struct StoreContent: View {
    let franchise: FranchiseDetailData
    
    // 디버깅: storeInfo 확인
    private func debugStoreInfo() {
        print("🏪 ===== 매장 정보 디버깅 시작 =====")
        
        if let storeInfo = franchise.storeInfo {
            print("✅ storeInfo 존재")
            print("   - totalStores: \(storeInfo.totalStores)")
            print("   - directStores: \(storeInfo.directStores)")
            print("   - franchiseStores: \(storeInfo.franchiseStores)")
            print("   - regionalHeadquarters: \(storeInfo.regionalHeadquarters)")
            print("   - storesByRegion 개수: \(storeInfo.storesByRegion.count)")
            print("   - storeChanges 개수: \(storeInfo.storeChanges.count)")
            print("   - salesByRegion 개수: \(storeInfo.salesByRegion.count)")
            
            // storesByRegion 상세
            print("\n📍 storesByRegion 상세:")
            for (index, store) in storeInfo.storesByRegion.enumerated() {
                print("  [\(index)] region: '\(store.region)', year: '\(store.year)', total: \(store.totalStores)")
            }
            
            // storeChanges 상세
            print("\n📊 storeChanges 상세:")
            for (index, change) in storeInfo.storeChanges.enumerated() {
                print("  [\(index)] year: '\(change.year)', new: \(change.newOpenings), cancel: \(change.contractCancellations)")
            }
        } else {
            print("❌ storeInfo가 nil입니다!")
        }
        
        print("🏪 ===== 매장 정보 디버깅 종료 =====\n")
    }
    
    // 연도별 전체 매장 현황 (전체 지역)
    private var yearlyTotalStores: [RegionalStoreData] {
        guard let storeInfo = franchise.storeInfo else {
            print("❌ yearlyTotalStores: storeInfo nil")
            return []
        }
        
        let filtered = storeInfo.storesByRegion
            .filter { $0.region == "전체" }
        
        print("🔍 전체 지역 필터링: \(filtered.count)개")
        for store in filtered {
            print("   - \(store.year)년: \(store.totalStores)개")
        }
        
        let sorted = filtered.sorted { $0.year > $1.year }
        print("✅ yearlyTotalStores 최종: \(sorted.count)개")
        
        return sorted
    }
    
    // 최신 연도
    private var latestYear: String {
        let year = yearlyTotalStores.first?.year ?? "2024"
        print("📅 최신 연도: \(year)")
        return year
    }
    
    // 최신 연도의 지역별 매장 현황
    private var regionalStoresLatestYear: [RegionalStoreData] {
        guard let storeInfo = franchise.storeInfo else {
            print("❌ regionalStoresLatestYear: storeInfo nil")
            return []
        }
        
        let filtered = storeInfo.storesByRegion
            .filter { $0.region != "전체" && $0.year == latestYear && $0.totalStores > 0 }
        
        print("🔍 지역별 필터링 (\(latestYear)년, 매장 > 0): \(filtered.count)개")
        
        let sorted = filtered.sorted { $0.totalStores > $1.totalStores }
        
        return sorted
    }
    
    // 연도별 매장 변동 현황
    private var storeChanges: [YearlyStoreChangeData] {
        guard let storeInfo = franchise.storeInfo else {
            print("❌ storeChanges: storeInfo nil")
            return []
        }
        
        let sorted = storeInfo.storeChanges.sorted { $0.year > $1.year }
        print("📈 매장 변동: \(sorted.count)개")
        
        return sorted
    }
    
    var body: some View {
        let _ = debugStoreInfo() // 디버깅 실행
        
        return VStack(spacing: 16) {
            
            // 1. 연도별 매장 현황
            if !yearlyTotalStores.isEmpty {
                let _ = print("🖥️ UI: 연도별 매장 현황 렌더링")
                
                DetailInfoCard(title: "연도별 매장 현황", icon: "calendar") {
                    VStack(spacing: 12) {
                        ForEach(yearlyTotalStores, id: \.year) { data in
                            VStack(spacing: 8) {
                                HStack {
                                    Text("\(data.year)년")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(Color(hex: "1F2937"))
                                    
                                    Spacer()
                                }
                                
                                HStack(spacing: 12) {
                                    YearlyStoreItem(
                                        label: "전체",
                                        count: data.totalStores,
                                        color: Color(hex: "2563EB")
                                    )
                                    
                                    YearlyStoreItem(
                                        label: "직영",
                                        count: data.directStores,
                                        color: Color(hex: "10B981")
                                    )
                                    
                                    YearlyStoreItem(
                                        label: "가맹",
                                        count: data.franchiseStores,
                                        color: Color(hex: "7C3AED")
                                    )
                                }
                            }
                            .padding(.vertical, 8)
                            
                            if data.year != yearlyTotalStores.last?.year {
                                Divider()
                            }
                        }
                    }
                }
            } else {
                let _ = print("⚠️ UI: 연도별 매장 현황 없음")
                
                Text("연도별 매장 정보가 없습니다.")
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .padding()
            }
            
            // 2. 지역본부 (최신 연도)
            if let storeInfo = franchise.storeInfo, storeInfo.regionalHeadquarters > 0 {
                let _ = print("🖥️ UI: 지역본부 렌더링")
                
                DetailInfoCard(title: "지역본부", icon: "building.2") {
                    InfoRow(
                        label: "지역본부 수",
                        value: "\(storeInfo.regionalHeadquarters)개"
                    )
                }
            }
            
            // 3. 지역별 매장 분포 (최신 연도)
            if !regionalStoresLatestYear.isEmpty {
                let _ = print("🖥️ UI: 지역별 매장 분포 렌더링")
                
                DetailInfoCard(title: "지역별 매장 분포 (\(latestYear)년)", icon: "location") {
                    VStack(spacing: 12) {
                        ForEach(regionalStoresLatestYear, id: \.region) { data in
                            RegionRow(
                                region: data.region,
                                totalStores: data.totalStores,
                                directStores: data.directStores,
                                franchiseStores: data.franchiseStores,
                                isMain: data.totalStores >= 10
                            )
                        }
                    }
                }
            } else {
                let _ = print("⚠️ UI: 지역별 매장 분포 없음")
            }
            
            // 4. 매장 변동 현황
            if !storeChanges.isEmpty {
                let _ = print("🖥️ UI: 매장 변동 현황 렌더링")
                
                DetailInfoCard(title: "매장 변동 현황", icon: "chart.line.uptrend.xyaxis") {
                    VStack(spacing: 12) {
                        ForEach(storeChanges, id: \.year) { data in
                            VStack(spacing: 8) {
                                HStack {
                                    Text("\(data.year)년")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color(hex: "374151"))
                                    
                                    Spacer()
                                }
                                
                                HStack(spacing: 16) {
                                    if data.newOpenings > 0 {
                                        HStack(spacing: 4) {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 12))
                                                .foregroundColor(Color(hex: "10B981"))
                                            Text("신규 \(data.newOpenings)개")
                                                .font(.system(size: 13))
                                                .foregroundColor(Color(hex: "059669"))
                                        }
                                    }
                                    
                                    if data.contractCancellations > 0 {
                                        HStack(spacing: 4) {
                                            Image(systemName: "minus.circle.fill")
                                                .font(.system(size: 12))
                                                .foregroundColor(Color(hex: "EF4444"))
                                            Text("해지 \(data.contractCancellations)개")
                                                .font(.system(size: 13))
                                                .foregroundColor(Color(hex: "DC2626"))
                                        }
                                    }
                                    
                                    if data.nameChanges > 0 {
                                        HStack(spacing: 4) {
                                            Image(systemName: "arrow.triangle.2.circlepath")
                                                .font(.system(size: 12))
                                                .foregroundColor(Color(hex: "F59E0B"))
                                            Text("상호변경 \(data.nameChanges)개")
                                                .font(.system(size: 13))
                                                .foregroundColor(Color(hex: "D97706"))
                                        }
                                    }
                                    
                                    Spacer()
                                }
                            }
                            .padding(.vertical, 8)
                            
                            if data.year != storeChanges.last?.year {
                                Divider()
                            }
                        }
                    }
                }
            } else {
                let _ = print("⚠️ UI: 매장 변동 현황 없음")
            }
        }
    }
}

// MARK: - 나머지 컴포넌트는 동일
struct YearlyStoreItem: View {
    let label: String
    let count: Int
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "6B7280"))
            
            Text("\(count)개")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.1))
        )
    }
}

struct RegionRow: View {
    let region: String
    let totalStores: Int
    let directStores: Int
    let franchiseStores: Int
    let isMain: Bool
    
    var body: some View {
        HStack {
            Text(region)
                .font(.system(size: 14, weight: isMain ? .semibold : .regular))
                .foregroundColor(isMain ? Color(hex: "1E40AF") : Color(hex: "6B7280"))
            
            Spacer()
            
            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    Text("전체")
                        .font(.system(size: 11))
                        .foregroundColor(Color(hex: "6B7280"))
                    Text("\(totalStores)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: "1F2937"))
                }
                
                if directStores > 0 {
                    HStack(spacing: 4) {
                        Text("직영")
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: "10B981"))
                        Text("\(directStores)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "059669"))
                    }
                }
                
                if franchiseStores > 0 {
                    HStack(spacing: 4) {
                        Text("가맹")
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: "7C3AED"))
                        Text("\(franchiseStores)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "6D28D9"))
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isMain ? Color(hex: "EFF6FF") : Color.clear)
        )
    }
}

// MARK: - 비용 컨텐츠
struct CostContent: View {
    let franchise: FranchiseDetailData
    
    var body: some View {
        VStack(spacing: 16) {
            if let costInfo = franchise.costInfo {
                // 초기 투자 비용 카드 (재무 스타일)
                CostYearCard(
                    title: "초기 투자 비용",
                    icon: "dollarsign.circle",
                    items: [
                        CostItem(label: "가입비(가맹비)", value: costInfo.joinFee, color: Color(hex: "10B981")),
                        CostItem(label: "교육비", value: costInfo.educationFee, color: Color(hex: "3B82F6")),
                        CostItem(label: "보증금", value: costInfo.securityDeposit, color: Color(hex: "F59E0B")),
                        CostItem(label: "기타비용", value: costInfo.otherCosts, color: Color(hex: "8B5CF6"))
                    ],
                    totalLabel: "총 초기 비용",
                    totalValue: costInfo.totalInitialCost
                )
                
                // 인테리어 비용 카드 (재무 스타일)
                CostYearCard(
                    title: "인테리어 비용",
                    icon: "hammer",
                    items: [
                        CostItem(label: "기준점포면적", value: "\(costInfo.standardArea)㎡", color: Color(hex: "10B981"), isArea: true),
                        CostItem(label: "단위면적당 비용", value: "\(costInfo.interiorCostPerArea)/3.3㎡", color: Color(hex: "3B82F6"))
                    ],
                    totalLabel: "총 인테리어 비용",
                    totalValue: costInfo.interiorCost
                )
                
                // 보증금 정보 카드 (재무 스타일)
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "1F2937"))
                    
                    VStack(spacing: 20) {
                        // 헤더
                        HStack {
                            HStack(spacing: 8) {
                                Image(systemName: "shield")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "60A5FA"))
                                
                                Text("보증금 정보")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Spacer()
                            
                            // 단위 배지
                            Text("단위: 천원")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(Color(hex: "60A5FA"))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(hex: "1E3A8A").opacity(0.3))
                                )
                        }
                        
                        // 보증금 내용
                        HStack {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: "F59E0B"))
                                    .frame(width: 8, height: 8)
                                
                                Text(costInfo.depositInfo.depositType)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color(hex: "D1D5DB"))
                            }
                            
                            Spacer()
                            
                            Text(formatAmount(costInfo.depositInfo.depositAmount))
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(hex: "374151"))
                        )
                    }
                    .padding(20)
                }
            }
            
            // 계약 조건 카드
            if let contractInfo = franchise.contractInfo {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "1F2937"))
                    
                    VStack(spacing: 20) {
                        // 헤더
                        HStack {
                            HStack(spacing: 8) {
                                Image(systemName: "clock")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "60A5FA"))
                                
                                Text("계약 조건")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Spacer()
                        }
                        
                        // 계약 기간
                        HStack(spacing: 12) {
                            // 최초 계약기간
                            VStack(spacing: 8) {
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(Color(hex: "10B981"))
                                        .frame(width: 8, height: 8)
                                    
                                    Text("최초 계약기간")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color(hex: "D1D5DB"))
                                    
                                    Spacer()
                                }
                                
                                Text("\(contractInfo.initialPeriodYears)년")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, alignment: .center)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(hex: "374151"))
                            )
                            
                            // 연장 계약기간
                            VStack(spacing: 8) {
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(Color(hex: "3B82F6"))
                                        .frame(width: 8, height: 8)
                                    
                                    Text("연장 계약기간")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color(hex: "D1D5DB"))
                                    
                                    Spacer()
                                }
                                
                                Text("\(contractInfo.extensionPeriodYears)년")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, alignment: .center)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(hex: "374151"))
                            )
                        }
                    }
                    .padding(20)
                }
            }
        }
    }
}

// MARK: - 비용 카드 (재무 스타일)
struct CostYearCard: View {
    let title: String
    let icon: String
    let items: [CostItem]
    let totalLabel: String
    let totalValue: String
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "1F2937"))
            
            VStack(spacing: 20) {
                // 헤더
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: icon)
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "60A5FA"))
                        
                        Text(title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    // 단위 배지
                    Text("단위: 천원")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color(hex: "60A5FA"))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(hex: "1E3A8A").opacity(0.3))
                        )
                }
                
                // 비용 항목들
                VStack(spacing: 12) {
                    ForEach(items) { item in
                        CostItemRow(item: item)
                    }
                    
                    // 구분선
                    Divider()
                        .background(Color(hex: "4B5563"))
                        .padding(.vertical, 4)
                    
                    // 총 비용
                    HStack {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "EC4899"))
                                .frame(width: 8, height: 8)
                            
                            Text(totalLabel)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        Text(formatAmount(totalValue))
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "EC4899"))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(hex: "374151"))
                    )
                }
            }
            .padding(20)
        }
    }
}

// MARK: - 비용 항목
struct CostItem: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let color: Color
    var isArea: Bool = false  // 면적 표시용 (천원 안 붙임)
}

// MARK: - 비용 항목 Row
struct CostItemRow: View {
    let item: CostItem
    
    var body: some View {
        HStack {
            // 라벨
            HStack(spacing: 8) {
                Circle()
                    .fill(item.color)
                    .frame(width: 8, height: 8)
                
                Text(item.label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "D1D5DB"))
            }
            
            Spacer()
            
            // 값 (면적이 아니면 formatAmount, 면적이면 그대로)
            Text(item.isArea ? item.value : formatAmount(item.value))
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(hex: "374151"))
        )
    }
}


// MARK: - 정보 카드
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
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "2563EB"))
                
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "1F2937"))
            }
            
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// MARK: - 정보 행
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

// MARK: - 통계 카드
struct StatCard: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "6B7280"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - DetailTab Enum
enum DetailTab: CaseIterable {
    case overview
    case financial
    case stores
    case costs
    
    var displayName: String {
        switch self {
        case .overview: return "개요"
        case .financial: return "재무"
        case .stores: return "매장"
        case .costs: return "비용"
        }
    }
}

