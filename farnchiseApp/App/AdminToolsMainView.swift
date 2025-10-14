// AdminToolsMainView.swift
import SwiftUI
import RealmSwift

struct AdminToolsMainView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var franchiseViewModel: FranchiseViewModel
    
    @State private var users: [UserRealmModel] = []
    @State private var selectedTab = 0
    @State private var showDeleteFranchiseAlert = false
//    @State private var updateTimer: Timer?  // ✅ Timer 추가
    
    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $selectedTab) {
                Text("사용자").tag(0)
                Text("프랜차이즈").tag(1)
                Text("데이터베이스").tag(2)
            }
            .pickerStyle(.segmented)
            .padding()
            
            TabView(selection: $selectedTab) {
                userListTab.tag(0)
                franchiseDataTab.tag(1)
                databaseTab.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .navigationTitle("관리자 도구")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadUsers()
            franchiseViewModel.updateLocalStats()
//            startTimerIfNeeded()  // ✅ Timer 시작
        }
//        .onDisappear {
//            stopTimer()  // ✅ Timer 정지
//        }
//        .onChange(of: franchiseViewModel.isSyncing) { oldValue, newValue in
//            // 동기화 상태 변경 시 Timer 제어
//            if newValue {
//                startTimerIfNeeded()
//            } else {
//                stopTimer()
//            }
//        }
    }
    
    // MARK: - 사용자 목록 탭
    
    private var userListTab: some View {
        List {
            Section(header: Text("전체 사용자 (\(users.count)명)")) {
                ForEach(users, id: \.id) { user in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(user.name)
                                .font(.headline)
                            Spacer()
                            Text(user.role)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(user.role.lowercased() == "admin" ? Color.red : Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(4)
                        }
                        Text(user.email)
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text("가입: \(formatDate(user.createdAt))")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
    
    // MARK: - 프랜차이즈 데이터 탭
    private var franchiseDataTab: some View {
        List {
            // ✅ 통합된 하나의 섹션
            Section(header: Text("📊 동기화 & 데이터 현황")) {
                // 동기화 상태
                HStack {
                    Text("동기화 상태")
                    Spacer()
                    if franchiseViewModel.isSyncing {
                        HStack(spacing: 8) {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("진행 중")
                                .foregroundColor(.blue)
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                    } else {
                        HStack(spacing: 4) {
                            Image(systemName: franchiseViewModel.isFullySynced ? "checkmark.circle.fill" : "clock.fill")
                                .foregroundColor(franchiseViewModel.isFullySynced ? .green : .gray)
                            Text(franchiseViewModel.isFullySynced ? "완료" : "대기 중")
                                .foregroundColor(franchiseViewModel.isFullySynced ? .green : .gray)
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                    }
                }
                
                // 진행률 바 (진행 중일 때만)
                if franchiseViewModel.isSyncing {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("진행률")
                            Spacer()
                            Text("\(franchiseViewModel.syncProgress)%")
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                        
                        ProgressView(value: Double(franchiseViewModel.syncProgress), total: 100)
                            .progressViewStyle(.linear)
                            .tint(.blue)
                        
                        // 페이지 정보
                        if let metadata = franchiseViewModel.getMetadata() {
                            Text("페이지 \(metadata.syncedPages) / \(metadata.totalPages)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Divider()
                    .padding(.vertical, 4)
                
                // 데이터 개수
                HStack {
                    Text("화면 표시")
                    Spacer()
                    Text("\(franchiseViewModel.franchises.count)개")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("로컬 데이터")
                    Spacer()
                    HStack(spacing: 4) {
                        Text("\(franchiseViewModel.localTotalCount)")
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        Text("/ \(franchiseViewModel.totalElements)개")
                            .foregroundColor(.secondary)
                    }
                }
                
//                // 완료율
//                if franchiseViewModel.totalElements > 0 {
//                    HStack {
//                        Text("다운로드 완료")
//                        Spacer()
//                        let percentage = Int((Double(franchiseViewModel.localTotalCount) / Double(franchiseViewModel.totalElements)) * 100)
//                        HStack(spacing: 4) {
//                            Text("\(percentage)%")
//                                .fontWeight(.bold)
//                                .foregroundColor(percentage >= 99 ? .green : .blue)
//                            
//                            if percentage >= 99 {
//                                Image(systemName: "checkmark.circle.fill")
//                                    .foregroundColor(.green)
//                                    .font(.caption)
//                            }
//                        }
//                    }
//                }
            }
            
            // 관리 도구
            Section(header: Text("🔧 관리 도구")) {
                Button(action: {
                    franchiseViewModel.updateLocalStats()
                }) {
                    HStack {
                        Image(systemName: "chart.bar.fill")
                        Text("통계 업데이트")
                        Spacer()
                    }
                }
                
                Button(action: {
                    printDetailedState()
                }) {
                    HStack {
                        Image(systemName: "info.circle")
                        Text("상세 상태 출력 (콘솔)")
                        Spacer()
                    }
                }
                
                Button(action: {
                    Task {
                        await franchiseViewModel.loadInitialData()
                        franchiseViewModel.updateLocalStats()
                    }
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("데이터 새로고침")
                        Spacer()
                    }
                }
                .disabled(franchiseViewModel.isSyncing)
            }
            
            // 위험 구역
            Section(header: Text("⚠️ 위험 구역")) {
                Button(role: .destructive, action: {
                    showDeleteFranchiseAlert = true
                }) {
                    HStack {
                        Image(systemName: "trash")
                        Text("프랜차이즈 데이터 삭제")
                        Spacer()
                    }
                }
            }
            
            // 로컬 데이터 미리보기
            if !franchiseViewModel.franchises.isEmpty {
                Section(header: Text("📋 로컬 데이터 미리보기 (최근 10개)")) {
                    ForEach(franchiseViewModel.franchises.prefix(10), id: \.id) { franchise in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(franchise.name)
                                .font(.headline)
                            Text("\(franchise.category) · ID: \(franchise.id)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
        }
        .onAppear {
            franchiseViewModel.updateLocalStats()
        }
        .alert("⚠️ 프랜차이즈 데이터 삭제", isPresented: $showDeleteFranchiseAlert) {
            Button("취소", role: .cancel) { }
            Button("삭제", role: .destructive) {
                Task {
                    print("🧹 [Admin] 프랜차이즈 데이터 삭제 요청")
                    // TODO: 실제 삭제 로직 구현
                }
            }
        } message: {
            Text("모든 프랜차이즈 로컬 데이터가 삭제됩니다.\n\n앱을 재시작하면 초기 동기화가 진행됩니다.")
        }
    }
    
    // MARK: - 데이터베이스 관리 탭
    
    private var databaseTab: some View {
        List {
            Section(header: Text("데이터베이스 정보")) {
                Button("Realm 경로 복사") {
                    copyRealmPath()
                }
                Button("데이터 새로고침") {
                    loadUsers()
                }
            }
            
            Section(header: Text("통계")) {
                HStack {
                    Text("등록된 사용자")
                    Spacer()
                    Text("\(users.count)명")
                }
                HStack {
                    Text("로컬 프랜차이즈")
                    Spacer()
                    Text("\(franchiseViewModel.localTotalCount)개")
                }
            }
            
            Section(header: Text("⚠️ 위험 구역")) {
                Button("모든 데이터 삭제 (사용자 + 프랜차이즈)", role: .destructive) {
                    clearAllData()
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func loadUsers() {
        do {
            let realm = try Realm()
            users = Array(realm.objects(UserRealmModel.self))
            print("✅ 사용자 \(users.count)명 로드")
        } catch {
            print("❌ 사용자 로드 실패: \(error)")
        }
    }
    
    private func copyRealmPath() {
        do {
            let realm = try Realm()
            if let path = realm.configuration.fileURL?.path {
                UIPasteboard.general.string = path
                print("📋 Realm 경로 복사됨: \(path)")
            }
        } catch {
            print("❌ Realm 경로 복사 실패: \(error)")
        }
    }
    
    private func clearAllData() {
        Task {
            print("🧹 [Admin] 모든 데이터 삭제 시작")
            await authViewModel.deleteAllUser()
            loadUsers()
            print("✅ [Admin] 모든 데이터 삭제 완료")
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
    
    private func printDetailedState() {
        print("📊 [Admin] ========== 프랜차이즈 상세 상태 ==========")
        print("   🔄 동기화 중: \(franchiseViewModel.isSyncing)")
        print("   📊 진행률: \(franchiseViewModel.syncProgress)%")
        print("   ✅ 전체 동기화 완료: \(franchiseViewModel.isFullySynced)")
        print("   📦 화면 표시: \(franchiseViewModel.franchises.count)개")
        print("   💾 로컬 저장: \(franchiseViewModel.localTotalCount)개")
        print("   🌐 서버 전체: \(franchiseViewModel.totalElements)개")
        print("   📄 페이지: \(franchiseViewModel.currentPage)/\(franchiseViewModel.totalPages)")
        print("   🔢 카테고리: \(franchiseViewModel.categories.count)개")
        print("   ⚠️ 에러: \(franchiseViewModel.errorMessage ?? "없음")")
        print("=====================================================")
    }
    
    // MARK: - Timer Methods (✅ 추가)
    
//    /// Timer 시작 (동기화 중일 때만)
//    private func startTimerIfNeeded() {
//        guard updateTimer == nil else { return }
//        guard franchiseViewModel.isSyncing else { return }
//        
//        print("⏰ [AdminTools] Timer 시작 - 1초마다 업데이트")
//        
//        updateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
//            franchiseViewModel.updateLocalStats()
//        }
//    }
//    
//    /// Timer 정지
//    private func stopTimer() {
//        guard updateTimer != nil else { return }
//        
//        print("⏹️ [AdminTools] Timer 정지")
//        updateTimer?.invalidate()
//        updateTimer = nil
//    }
}
