import SwiftUI

// 공통 통계 아이템 컴포넌트 - 모든 화면에서 사용 가능
struct StatItem: View {
    let icon: String?
    let value: String
    let label: String
    let iconColor: Color
    let layout: StatLayout
    let size: StatSize
    
    enum StatLayout {
        case horizontal  // 아이콘 + 텍스트 가로 배치
        case vertical    // 숫자 + 라벨 세로 배치
    }
    
    enum StatSize {
        case small   // 카드 내부용
        case medium  // 통계 카드용
        case large   // 강조용
    }
    
    // 1. 프랜차이즈 카드용 (가로, 아이콘 있음)
    init(
        icon: String,
        value: String,
        label: String,
        iconColor: Color = .blue,
        size: StatSize = .small
    ) {
        self.icon = icon
        self.value = value
        self.label = label
        self.iconColor = iconColor
        self.layout = .horizontal
        self.size = size
    }
    
    // 2. 통계 카드용 (세로, 숫자 강조)
    init(
        number: String,
        label: String,
        color: Color = .franchiseOrange,
        size: StatSize = .medium
    ) {
        self.icon = nil
        self.value = number
        self.label = label
        self.iconColor = color
        self.layout = .vertical
        self.size = size
    }
    
    // 3. 매장 상태용 (세로, 컴팩트)
    init(
        count: Int,
        label: String,
        color: Color,
        size: StatSize = .small
    ) {
        self.icon = nil
        self.value = "\(count)"
        self.label = label
        self.iconColor = color
        self.layout = .vertical
        self.size = size
    }
    
    var body: some View {
        switch layout {
        case .horizontal:
            horizontalLayout
        case .vertical:
            verticalLayout
        }
    }
    
    // 가로 레이아웃
    private var horizontalLayout: some View {
        HStack(spacing: iconSpacing) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(iconFont)
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(valueFont)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(hex: "1F2937"))
                
                Text(label)
                    .font(labelFont)
                    .foregroundColor(Color(hex: "6B7280"))
            }
        }
    }
    
    // 세로 레이아웃
    private var verticalLayout: some View {
        VStack(spacing: verticalSpacing) {
            Text(value)
                .font(valueFont)
                .fontWeight(valueWeight)
                .foregroundColor(iconColor)
            
            Text(label)
                .font(labelFont)
                .fontWeight(labelWeight)
                .foregroundColor(labelColor)
        }
        .frame(maxWidth: shouldExpandWidth ? .infinity : nil)
    }
    
    // MARK: - 계산된 속성들
    private var iconSpacing: CGFloat {
        switch size {
        case .small: return 6
        case .medium: return 8
        case .large: return 10
        }
    }
    
    private var verticalSpacing: CGFloat {
        switch size {
        case .small: return 2
        case .medium: return 4
        case .large: return 6
        }
    }
    
    private var iconFont: Font {
        switch size {
        case .small: return .caption2
        case .medium: return .caption
        case .large: return .body
        }
    }
    
    private var valueFont: Font {
        switch (layout, size) {
        case (.horizontal, .small): return .caption
        case (.horizontal, .medium): return .callout
        case (.horizontal, .large): return .body
        case (.vertical, .small): return .callout
        case (.vertical, .medium): return .title2
        case (.vertical, .large): return .title
        }
    }
    
    private var labelFont: Font {
        switch size {
        case .small: return .caption2
        case .medium: return .caption
        case .large: return .callout
        }
    }
    
    private var valueWeight: Font.Weight {
        switch (layout, size) {
        case (.horizontal, _): return .semibold
        case (.vertical, .small): return .semibold
        case (.vertical, .medium): return .black
        case (.vertical, .large): return .black
        }
    }
    
    private var labelWeight: Font.Weight {
        switch size {
        case .small: return .medium
        case .medium: return .semibold
        case .large: return .semibold
        }
    }
    
    private var labelColor: Color {
        switch layout {
        case .horizontal: return Color(hex: "6B7280")
        case .vertical: return .lightGray
        }
    }
    
    private var shouldExpandWidth: Bool {
        layout == .vertical && size == .medium
    }
}

// MARK: - Color Extension (중복 제거)
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
    }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - 프리뷰
struct StatItem_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            // 가로 레이아웃 (프랜차이즈 카드용)
            StatItem(
                icon: "person.2",
                value: "450",
                label: "전체 매장",
                iconColor: .blue
            )
            
            // 세로 레이아웃 (통계 카드용)
            StatItem(
                number: "1,200+",
                label: "브랜드 정보"
            )
            
            HStack(spacing: 20) {
                StatItem(number: "1,200+", label: "브랜드 정보")
                StatItem(number: "15,000+", label: "실제 매출 데이터")
            }
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
