import SwiftUI

struct TermsAgreement: View {
    @Binding var termsAgreed: Bool
    @Binding var marketingAgreed: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            // 필수 약관 동의
            TermsCheckbox(
                isChecked: $termsAgreed,
                title: "이용약관 및 개인정보처리방침에 동의합니다 (필수)",
                isRequired: true
            )
            
            // 선택 약관 동의
            VStack(alignment: .leading, spacing: 4) {
                TermsCheckbox(
                    isChecked: $marketingAgreed,
                    title: "마케팅 정보 수신 동의 (선택)",
                    isRequired: false
                )
                
                Text("프랜차이즈 투자 정보, 이벤트 소식 등")
                    .font(.caption)
                    .foregroundColor(.lightGray.opacity(0.7))
                    .padding(.leading, 32)
            }
        }
    }
}

struct TermsCheckbox: View {
    @Binding var isChecked: Bool
    let title: String
    let isRequired: Bool
    
    var body: some View {
        Button(action: { isChecked.toggle() }) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                    .foregroundColor(isChecked ? .franchiseOrange : .lightGray)
                    .font(.system(size: 16))
                
                Text(title)
                    .font(.callout)
                    .foregroundColor(.lightGray)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer()
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// 프리뷰
struct TermsAgreement_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            TermsAgreement(
                termsAgreed: .constant(true),
                marketingAgreed: .constant(false)
            )
            
            TermsAgreement(
                termsAgreed: .constant(false),
                marketingAgreed: .constant(true)
            )
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
