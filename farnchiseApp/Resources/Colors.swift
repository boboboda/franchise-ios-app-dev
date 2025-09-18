import SwiftUI

// Android 프로젝트의 색상들을 SwiftUI Color로 변환
extension Color {
    // 프랜차이즈 브랜드 컬러
    static let franchiseOrange = Color(red: 1.0, green: 0.42, blue: 0.21)        // #FF6B35
    static let franchiseYellow = Color(red: 0.97, green: 0.58, blue: 0.12)       // #F7931E
    static let franchiseGold = Color(red: 1.0, green: 0.82, blue: 0.25)          // #FFD23F
    
    // 텍스트 및 UI 컬러
    static let lightGray = Color(red: 0.53, green: 0.53, blue: 0.55)             // #86868B
    static let darkText = Color(red: 0.11, green: 0.11, blue: 0.12)              // #1D1D1F
    static let backgroundGray = Color(red: 0.96, green: 0.96, blue: 0.97)        // #F5F5F7
    static let borderGray = Color(red: 0.82, green: 0.82, blue: 0.84)            // #D2D2D7
}

// 그라데이션 정의
extension LinearGradient {
    static let franchisePrimary = LinearGradient(
        colors: [Color.franchiseOrange, Color.franchiseYellow],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let franchiseGold = LinearGradient(
        colors: [Color.franchiseOrange, Color.franchiseYellow, Color.franchiseGold],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
