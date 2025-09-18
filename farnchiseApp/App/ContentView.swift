import SwiftUI

struct ContentView: View {
    // 임시로 인증 상태 관리 (나중에 AuthViewModel로 대체)
    @State private var isAuthenticated = true
    
    var body: some View {
        Group {
            if isAuthenticated {
                // 인증된 상태: 프랜차이즈 화면
                FranchiseMainView()
            } else {
                // 미인증 상태: 로그인 화면
                AuthMainView()
            }
        }
    }
}

// 인증 화면 컨테이너
struct AuthMainView: View {
    @State private var showSignUp = false
    
    var body: some View {
        NavigationView {
            if showSignUp {
                // 회원가입 화면
                SignUpView(
                    onSignup: { request in
                        print("회원가입 시도: \(request.name), \(request.email)")
                        // TODO: 실제 회원가입 로직 구현
                        showSignUp = false  // 임시로 로그인 화면으로 돌아감
                    },
                    onNavigateToLogin: {
                        showSignUp = false
                    }
                )
            } else {
                // 로그인 화면
                LoginView(
                    onLogin: { email, password, autoLogin in
                        print("로그인 시도: \(email), 자동로그인: \(autoLogin)")
                        // TODO: 실제 로그인 로직 구현
                    },
                    onNavigateToSignup: {
                        showSignUp = true
                    },
                    onForgotPassword: {
                        print("비밀번호 찾기")
                        // TODO: 비밀번호 찾기 화면으로 이동
                    }
                )
            }
        }
    }
}

// 임시 프랜차이즈 화면 컨테이너
struct FranchiseMainView: View {
    var body: some View {
        FranchiseListView(
            onCardTap: { franchiseId in
                print("프랜차이즈 카드 클릭: \(franchiseId)")
                // TODO: 상세 화면으로 이동
            },
            onLogout: {
                print("로그아웃")
                // TODO: 로그아웃 처리
            }
        )
    }
}

// 프리뷰
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
