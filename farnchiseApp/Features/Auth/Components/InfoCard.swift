import SwiftUI

// 통합 정보 카드 컴포넌트
struct InfoCard: View {
    let items: [InfoItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(items, id: \.id) { item in
                InfoItemView(item: item)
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
}

// 정보 아이템 타입
enum InfoItemType {
    case stat(number: String, label: String)
    case benefit(icon: String, text: String)
}

struct InfoItem {
    let id = UUID()
    let type: InfoItemType
}

struct InfoItemView: View {
    let item: InfoItem
    
    var body: some View {
        switch item.type {
        case .stat(let number, let label):
            StatItemView(number: number, label: label)
        case .benefit(let icon, let text):
            BenefitItemView(icon: icon, text: text)
        }
    }
}

// 통계 아이템 뷰
struct StatItemView: View {
    let number: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(number)
                .font(.title2)
                .fontWeight(.black)
                .foregroundColor(.franchiseOrange)
            
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.lightGray)
        }
        .frame(maxWidth: .infinity)
    }
}

// 혜택 아이템 뷰
struct BenefitItemView: View {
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

// MARK: - 편의 생성자들

extension InfoCard {
    // 로그인용 통계 카드
    static func statsCard() -> InfoCard {
        let items = [
            InfoItem(type: .stat(number: "1,200+", label: "브랜드 정보")),
            InfoItem(type: .stat(number: "15,000+", label: "실제 매출 데이터"))
        ]
        return InfoCard(items: items)
    }
    
    // 회원가입용 혜택 카드
    static func benefitsCard() -> InfoCard {
        let items = [
            InfoItem(type: .benefit(icon: "📊", text: "1,000+ 브랜드 상세 분석 데이터")),
            InfoItem(type: .benefit(icon: "💰", text: "실제 매출 정보 & ROI 분석")),
            InfoItem(type: .benefit(icon: "🎯", text: "개인 맞춤 추천 서비스"))
        ]
        return InfoCard(items: items)
    }
}



// 프리뷰
struct InfoCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            InfoCard.statsCard()
            
            InfoCard.benefitsCard()
            
            // 기존 컴포넌트들도 여전히 작동
            StatsCard()
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
