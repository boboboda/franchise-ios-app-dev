import SwiftUI

struct SignUpView: View {
    // 콜백 함수들
    let onSignup: (SignUpRequest) -> Void
    let onNavigateToLogin: () -> Void
    
    // 로컬 상태들
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var selectedUserType: UserType = .entrepreneur
    @State private var termsAgreed = false
    @State private var marketingAgreed = false
    
    // 로딩 상태 (나중에 ViewModel에서 받아올 예정)
    @State private var isLoading = false
    
    init(
        onSignup: @escaping (SignUpRequest) -> Void,
        onNavigateToLogin: @escaping () -> Void = {}
    ) {
        self.onSignup = onSignup
        self.onNavigateToLogin = onNavigateToLogin
    }
    
    var body: some View {
        ZStack {
            // 메인 컨텐츠
            ScrollView {
                VStack(spacing: 20) {
                    // 뒤로가기 버튼
                    backButton
                    
                    // 앱 로고 (작은 크기)
                    AppLogo(size: 72)
                    
                    // 환영 메시지
                    signUpWelcomeSection
                    
                    // 통계 카드 (로그인과 동일한 것 재사용)
                    StatsCard()
                    
                    // 회원가입 폼
                    signUpForm
                    
                    // 가입 목적 선택
                    UserTypeSelection(selectedUserType: $selectedUserType)
                    
                    // 약관 동의
                    TermsAgreement(
                        termsAgreed: $termsAgreed,
                        marketingAgreed: $marketingAgreed
                    )
                    
                    // 가입 버튼
                    PrimaryButton(
                        title: "계정 생성",
                        isEnabled: isFormValid,
                        isLoading: isLoading
                    ) {
                        handleSignUp()
                    }
                    
                    // 로그인 링크
                    loginLink
                    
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
    
    // MARK: - 뒤로가기 버튼
    private var backButton: some View {
        HStack {
            Button(action: onNavigateToLogin) {
                Image(systemName: "arrow.left")
                    .foregroundColor(.franchiseOrange)
                    .font(.title2)
            }
            
            Spacer()
        }
    }
    
    // MARK: - 환영 메시지
    private var signUpWelcomeSection: some View {
        VStack(spacing: 8) {
            Text("FranchiseHub")
                .font(.title)
                .fontWeight(.black)
                .foregroundColor(.darkText)
            
            Text("프랜차이즈 전문 정보 플랫폼")
                .font(.callout)
                .fontWeight(.medium)
                .foregroundColor(.lightGray)
        }
    }
    
    // MARK: - 회원가입 폼
    private var signUpForm: some View {
        VStack(spacing: 20) {
            CustomTextField(
                text: $name,
                label: "이름",
                placeholder: "실명을 입력해주세요"
            )
            
            CustomTextField(
                text: $email,
                label: "이메일 주소",
                placeholder: "example@company.com",
                keyboardType: .emailAddress
            )
            
            PhoneTextField(
                text: $phone,
                label: "전화번호",
                placeholder: "010-1234-5678"
            )
            
            CustomTextField(
                text: $password,
                label: "비밀번호",
                placeholder: "8자리 이상 영문+숫자",
                isPassword: true,
                showPassword: showPassword,
                onPasswordToggle: { showPassword.toggle() }
            )
            
            CustomTextField(
                text: $confirmPassword,
                label: "비밀번호 확인",
                placeholder: "비밀번호를 다시 입력해주세요",
                isPassword: true,
                showPassword: showConfirmPassword,
                onPasswordToggle: { showConfirmPassword.toggle() }
            )
        }
    }
    
    // MARK: - 로그인 링크
    private var loginLink: some View {
        HStack(spacing: 4) {
            Text("이미 계정이 있으신가요?")
                .font(.callout)
                .foregroundColor(.lightGray)
            
            Button(action: onNavigateToLogin) {
                Text("로그인")
                    .font(.callout)
                    .fontWeight(.bold)
                    .foregroundColor(.franchiseOrange)
            }
        }
    }
    
    // MARK: - 계산된 속성
    private var isFormValid: Bool {
        !name.isEmpty &&
        !email.isEmpty &&
        !phone.isEmpty &&
        !password.isEmpty &&
        confirmPassword == password &&
        termsAgreed
    }
    
    // MARK: - 액션 함수
    private func handleSignUp() {
        let signUpRequest = SignUpRequest(
            email: email,
            password: password,
            name: name,
            phone: phone,
            userType: selectedUserType,  // ← 이 부분 수정
            termsAgreed: termsAgreed,
            marketingAgreed: marketingAgreed
        )
        
        onSignup(signUpRequest)
    }
}

