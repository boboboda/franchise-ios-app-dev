import SwiftUI

struct AppLogo: View {
    let size: CGFloat
    
    init(size: CGFloat = 80) {
        self.size = size
    }
    
    var body: some View {
        ZStack {
            // 그라데이션 배경
            LinearGradient.franchiseGold
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.25))
            
            // 이모지 아이콘
            Text("🏪")
                .font(.system(size: size * 0.45))
        }
        .shadow(color: Color.franchiseOrange.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

// 작은 사이즈 로고 (회원가입용)
struct SmallAppLogo: View {
    var body: some View {
        AppLogo(size: 72)
    }
}

// 프리뷰
struct AppLogo_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 30) {
            AppLogo()  // 기본 크기 (80)
            
            AppLogo(size: 120)  // 큰 크기
            
            SmallAppLogo()  // 작은 크기 (72)
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}//
//  AppLogo.swift
//  farnchiseApp
//
//  Created by Jun uk Kim on 9/16/25.
//

