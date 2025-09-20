// farnchiseApp/App/AdminToolsView.swift
import SwiftUI
import RealmSwift

struct AdminToolsView: View {
    @State private var users: [UserRealmModel] = []
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            List {
                Section("시스템 상태") {
                    HStack {
                        Text("등록된 사용자")
                        Spacer()
                        Text("\(users.count)명")
                            .foregroundColor(.blue)
                    }
                    
                    if let currentUser = getCurrentUser() {
                        HStack {
                            Text("현재 관리자")
                            Spacer()
                            Text(currentUser.name)
                                .foregroundColor(.green)
                        }
                    }
                    
                    Button("데이터 새로고침") {
                        loadUsers()
                    }
                }
                
                if !users.isEmpty {
                    Section("사용자 관리") {
                        ForEach(users, id: \.id) { user in
                            UserRowView(user: user) {
                                loadUsers()
                            }
                        }
                    }
                }
                
                Section("데이터베이스 관리") {
                    Button("Realm 파일 경로 복사") {
                        copyRealmPath()
                    }
                    
                    Button("전체 데이터 내보내기") {
                        exportAllData()
                    }
                    
                    Button("데이터베이스 초기화") {
                        clearAllData()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("관리자 도구")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("완료") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                loadUsers()
            }
        }
    }
    
    private func getCurrentUser() -> User? {
        if case .authenticated(let user) = authViewModel.authState {
            return user
        }
        return nil
    }
    
    private func loadUsers() {
        do {
            let realm = try Realm()
            users = Array(realm.objects(UserRealmModel.self))
        } catch {
            print("❌ 사용자 데이터 로드 실패: \(error)")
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
            print("❌ 경로 복사 실패")
        }
    }
    
    private func exportAllData() {
        let csvData = "email,name,role,userType,phone,createdAt\n" +
                     users.map { "\($0.email),\($0.name),\($0.role),\($0.userType),\($0.phone),\($0.createdAt)" }
                          .joined(separator: "\n")
        UIPasteboard.general.string = csvData
        print("📋 전체 사용자 데이터 CSV로 복사됨 (\(users.count)명)")
    }
    
    private func clearAllData() {
        RealmManager.shared.clearAllUsers()
        loadUsers()
        print("🗑️ 모든 데이터 삭제됨")
    }
}

private struct UserRowView: View {
    let user: UserRealmModel
    let onUpdate: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(user.email)
                .font(.headline)
            
            HStack {
                Text(user.name)
                    .font(.caption)
                Spacer()
                Text(user.role)
                    .font(.caption)
                    .foregroundColor(user.role.lowercased() == "admin" ? .red : .blue)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(4)
            }
            
            Text("가입: \(formatDate(user.createdAt))")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
