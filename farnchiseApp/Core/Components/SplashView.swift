// SplashView.swift
import SwiftUI

struct SplashView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "building.2")
                .font(.system(size: 64))
                .foregroundColor(.blue)
            
            Text("FranchiseHub")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("프랜차이즈 전문 정보 플랫폼")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            ProgressView()
                .scaleEffect(1.5)
                .padding(.top)
        }
    }
}

// LoadingView.swift
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("로딩 중...")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
    }
}
