import SwiftUI

struct StatsCard: View {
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



// 회원가입용 혜택 카드
struct BenefitsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(benefits, id: \.id) { benefit in
                BenefitItem(icon: benefit.icon, text: benefit.text)
            }
        }
        .padding(16)
        .background(Color.backgroundGray)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.borderGray, lineWidth: 1)
        )
        .cornerRadius(12)
    }
    
    private let benefits = [
        Benefit(id: 1, icon: "📊", text: "1,000+ 브랜드 상세 분석 데이터"),
        Benefit(id: 2, icon: "💰", text: "실제 매출 정보 & ROI 분석"),
        Benefit(id: 3, icon: "🎯", text: "개인 맞춤 추천 서비스")
    ]
}

struct BenefitItem: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(icon)
                .font(.system(size: 16))
            
            Text(text)
                .font(.callout)
                .foregroundColor(.darkText)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
    }
}

// 혜택 데이터 모델
struct Benefit {
    let id: Int
    let icon: String
    let text: String
}

// 프리뷰
struct StatsCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            StatsCard()
            
            BenefitsCard()
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
