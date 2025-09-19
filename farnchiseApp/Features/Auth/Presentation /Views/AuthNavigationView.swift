
import SwiftUI

struct AuthNavigationView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showSignUp = false
    
    var body: some View {
        NavigationView {
            if showSignUp {
                // 기존 SignUpView를 콜백으로 연결
                SignUpView(
                    onSignup: { signUpRequest in
                        Task {
                            await authViewModel.signUp(request: signUpRequest)
                        }
                    },
                    onNavigateToLogin: {
                        showSignUp = false
                    }
                )
                // AuthViewModel의 상태를 SignUpView에 반영
                .overlay(
                    Group {
                        if authViewModel.authState == .loading {
                            LoadingOverlay()
                        }
                    }
                )
                
            } else {
                // 기존 LoginView를 콜백으로 연결
                LoginView(
                    onLogin: { email, password, autoLogin in
                        Task {
                            await authViewModel.login(
                                email: email,
                                password: password,
                                autoLogin: autoLogin
                            )
                        }
                    },
                    onNavigateToSignup: {
                        showSignUp = true
                    },
                    onForgotPassword: {
                        // 비밀번호 찾기 로직
                        print("비밀번호 찾기")
                    }
                )
                // AuthViewModel의 상태를 LoginView에 반영
                .overlay(
                    Group {
                        if authViewModel.authState == .loading {
                            LoadingOverlay()
                        }
                    }
                )
            }
        }
        // 에러 처리
        .alert("오류", isPresented: .constant(authViewModel.authState.hasError)) {
            Button("확인") {
                authViewModel.clearError()
            }
        } message: {
            if case .error(let message) = authViewModel.authState {
                Text(message)
            }
        }
    }
}
