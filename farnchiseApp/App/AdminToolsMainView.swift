// AdminToolsMainView.swift
import SwiftUI
import RealmSwift

struct AdminToolsMainView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var users: [UserRealmModel] = []
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // 탭 선택
            Picker("", selection: $selectedTab) {
                Text("사용자").tag(0)
                Text("프랜차이즈").tag(1)
                Text("데이터베이스").tag(2)
            }
            .pickerStyle(.segmented)
            .padding()
            
            // 탭 내용
            TabView(selection: $selectedTab) {
                // 탭 1: 사용자 목록
                userListTab
                    .tag(0)
                
                // 탭 2: 프랜차이즈 데이터
                franchiseDataTab
                    .tag(1)
                
                // 탭 3: 데이터베이스 관리
                databaseTab
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .navigationTitle("관리자 도구")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadUsers()
        }
    }
    
    // 사용자 목록 탭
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
    
    // 프랜차이즈 데이터 탭
    private var franchiseDataTab: some View {
        List {
            Section(header: Text("로컬 저장 데이터")) {
                // 나중에 Realm에서 프랜차이즈 데이터 읽어오면 됨
                Text("프랜차이즈 데이터가 여기 표시됩니다")
                    .foregroundColor(.gray)
                
                // 예시 데이터
                ForEach(FranchiseData.mockData.prefix(5), id: \.id) { franchise in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(franchise.name)
                            .font(.headline)
                        Text("\(franchise.category) · \(franchise.totalStores)개 매장")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
    
    // 데이터베이스 관리 탭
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
            }
            
            Section(header: Text("위험 구역")) {
                Button("모든 데이터 삭제", role: .destructive) {
                    clearAllData()
                }
            }
        }
    }
    
    // 데이터 로드
    private func loadUsers() {
        do {
            let realm = try Realm()
            users = Array(realm.objects(UserRealmModel.self))
            print("✅ 사용자 \(users.count)명 로드")
        } catch {
            print("❌ 로드 실패: \(error)")
        }
    }
    
    private func copyRealmPath() {
        do {
            let realm = try Realm()
            if let path = realm.configuration.fileURL?.path {
                UIPasteboard.general.string = path
                print("📋 복사됨: \(path)")
            }
        } catch {
            print("❌ 실패")
        }
    }
    
    private func clearAllData() {
        
        Task {
            await authViewModel.deleteAllUser()
            loadUsers()
        }
       
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}
