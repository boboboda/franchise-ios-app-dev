// ProfileDetailView.swift
import SwiftUI

struct ProfileDetailView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var currentUser: User? {
        if case .authenticated(let user) = authViewModel.authState {
            return user
        }
        return nil
    }
    
    var body: some View {
        NavigationView {
            List {
                if let user = currentUser {
                    // 기본 정보
                    Section(header: Text("기본 정보")) {
                        ProfileInfoRow(title: "이름", value: user.name)
                        ProfileInfoRow(title: "이메일", value: user.email)
                        ProfileInfoRow(title: "전화번호", value: user.phone)
                    }
                    
                    // 계정 정보
                    Section(header: Text("계정 정보")) {
                        ProfileInfoRow(
                            title: "사용자 유형",
                            value: user.userType == .entrepreneur ? "창업자" : "컨설턴트"
                        )
                        
                        HStack {
                            Text("권한")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(user.role)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    user.role.lowercased() == "admin"
                                        ? Color.red
                                        : Color.blue
                                )
                                .cornerRadius(4)
                        }
                        
                        ProfileInfoRow(
                            title: "자동 로그인",
                            value: user.autoLoginState ? "활성화" : "비활성화"
                        )
                    }
                    
                    // 약관 동의
                    Section(header: Text("약관 동의")) {
                        ProfileInfoRow(
                            title: "서비스 이용약관",
                            value: user.termsAgreed ? "동의" : "미동의"
                        )
                        ProfileInfoRow(
                            title: "마케팅 수신",
                            value: user.marketingAgreed ? "동의" : "미동의"
                        )
                    }
                }
            }
            .navigationTitle("내 정보")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("완료") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// 정보 표시 Row
struct ProfileInfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}
