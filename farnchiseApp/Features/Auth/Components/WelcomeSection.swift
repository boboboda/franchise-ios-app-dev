import SwiftUI

struct WelcomeSection: View {
    var body: some View {
        VStack(spacing: 8) {
            // 메인 타이틀
            Text("다시 오신 것을\n환영합니다")
                .font(.largeTitle)
                .fontWeight(.black)
                .foregroundColor(.darkText)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
            
            // 서브 타이틀
            Text("FranchiseHub에 로그인하세요")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(.lightGray)
            
            // 설명 텍스트
            Text("프랜차이즈 투자의 모든 것을 한 곳에서")
                .font(.body)
                .foregroundColor(.lightGray)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
        }
    }
}

// 회원가입용 환영 섹션
struct SignUpWelcomeSection: View {
    var body: some View {
        VStack(spacing: 8) {
            // 앱 이름
            Text("FranchiseHub")
                .font(.title)
                .fontWeight(.black)
                .foregroundColor(.darkText)
            
            // 설명
            Text("프랜차이즈 전문 정보 플랫폼")
                .font(.callout)
                .fontWeight(.medium)
                .foregroundColor(.lightGray)
        }
    }
}

// 프리뷰
struct WelcomeSection_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 40) {
            WelcomeSection()
            
            Divider()
            
            SignUpWelcomeSection()
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
