import SwiftUI

struct LoginView: View {
    // 콜백 함수들
    let onLogin: (String, String, Bool) -> Void
    let onNavigateToSignup: () -> Void
    let onForgotPassword: () -> Void
    
    // 로컬 상태들
    @State private var email = ""
    @State private var password = ""
    @State private var rememberMe = true
    @State private var showPassword = false
    
    // 로딩 상태 (나중에 ViewModel에서 받아올 예정)
    @State private var isLoading = false
    
    init(
        onLogin: @escaping (String, String, Bool) -> Void,
        onNavigateToSignup: @escaping () -> Void = {},
        onForgotPassword: @escaping () -> Void = {}
    ) {
        self.onLogin = onLogin
        self.onNavigateToSignup = onNavigateToSignup
        self.onForgotPassword = onForgotPassword
    }
    
    var body: some View {
        ZStack {
            // 메인 컨텐츠
            ScrollView {
                VStack(spacing: 24) {
                    Spacer()
                        .frame(height: 40)
                    
                    // 앱 로고
                    AppLogo()
                    
                    // 환영 메시지
                    AuthWelcomeSection()
                    
                    // 통계 카드
                    AuthStatsCard()
                    
                    // 로그인 폼
                    loginForm
                    
                    // 로그인 옵션
                    loginOptions
                    
                    // 로그인 버튼
                    PrimaryButton(
                        title: "로그인",
                        isEnabled: isFormValid,
                        isLoading: isLoading
                    ) {
                        onLogin(email, password, rememberMe)
                    }
                    
                    // 회원가입 링크
                    signupLink
                    
                    Spacer()
                }
                .padding(.horizontal, 32)
            }
            .background(Color.white)
            
            // 로딩 오버레이
            if isLoading {
                LoadingOverlay()
            }
        }
    }
    
    // MARK: - 로그인 폼
    private var loginForm: some View {
        VStack(spacing: 20) {
            CustomTextField(
                text: $email,
                label: "이메일 또는 전화번호",
                placeholder: "계정 정보를 입력하세요",
                keyboardType: .emailAddress
            )
            
            CustomTextField(
                text: $password,
                label: "비밀번호",
                placeholder: "비밀번호를 입력하세요",
                isPassword: true,
                showPassword: showPassword,
                onPasswordToggle: { showPassword.toggle() }
            )
        }
    }
    
    // MARK: - 로그인 옵션
    private var loginOptions: some View {
        HStack {
            // 로그인 상태 유지 체크박스
            Button(action: { rememberMe.toggle() }) {
                HStack(spacing: 8) {
                    Image(systemName: rememberMe ? "checkmark.square.fill" : "square")
                        .foregroundColor(rememberMe ? .franchiseOrange : .lightGray)
                        .font(.system(size: 16))
                    
                    Text("로그인 상태 유지")
                        .font(.system(size: 15))
                        .foregroundColor(.lightGray)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            // 비밀번호 찾기
            Button(action: onForgotPassword) {
                Text("비밀번호 찾기")
                    .font(.system(size: 15))
                    .fontWeight(.semibold)
                    .foregroundColor(.franchiseOrange)
            }
        }
    }
    
    // MARK: - 회원가입 링크
    private var signupLink: some View {
        VStack(spacing: 8) {
            Text("프랜차이즈 정보가 처음이신가요?")
                .font(.callout)
                .foregroundColor(.lightGray)
            
            Button(action: onNavigateToSignup) {
                Text("회원가입")
                    .font(.callout)
                    .fontWeight(.bold)
                    .foregroundColor(.franchiseOrange)
            }
        }
    }
    
    // MARK: - 계산된 속성
    private var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty
    }
}

// MARK: - Auth 전용 컴포넌트들

struct AuthWelcomeSection: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("다시 오신 것을\n환영합니다")
                .font(.largeTitle)
                .fontWeight(.black)
                .foregroundColor(.darkText)
                .multilineTextAlignment(.center)
            
            Text("FranchiseHub에 로그인하세요")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(.lightGray)
            
            Text("프랜차이즈 투자의 모든 것을 한 곳에서")
                .font(.body)
                .foregroundColor(.lightGray)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
        }
    }
}

struct AuthStatsCard: View {
    var body: some View {
        HStack(spacing: 0) {
            StatItem(number: "1,200+", label: "브랜드 정보")
            Spacer()
            StatItem(number: "15,000+", label: "실제 매출 데이터")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(Color.backgroundGray)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.borderGray, lineWidth: 1)
        )
        .cornerRadius(16)
    }
}


struct LoadingOverlay: View {
    var body: some View {
        Color.black.opacity(0.5)
            .ignoresSafeArea()
            .overlay(
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.2)
            )
    }
}

// MARK: - 프리뷰
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView(
            onLogin: { email, password, autoLogin in
                print("로그인: \(email), 자동로그인: \(autoLogin)")
            },
            onNavigateToSignup: {
                print("회원가입으로 이동")
            },
            onForgotPassword: {
                print("비밀번호 찾기")
            }
        )
    }
}
