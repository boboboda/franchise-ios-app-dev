// farnchiseApp/App/ContentView.swift
import SwiftUI

struct ContentView: View {
    
    let diContainer: DIContainer
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showAdminTools = false
    
    var body: some View {
        Group {
            switch authViewModel.authState {
            case .initial:
                SplashView()
                
            case .authenticated(let user):
                VStack {
                    FranchiseNavigationView(diContainer: diContainer)
                    
                    // Admin 전용 관리자 도구 버튼 (하단에 표시)
//                    if user.role.lowercased() == "admin" {
//                        Button {
//                            showAdminTools = true
//                        } label: {
//                            HStack {
//                                Image(systemName: "gearshape.2")
//                                Text("관리자 도구")
//                            }
//                            .font(.caption)
//                            .foregroundColor(.white)
//                            .padding(.horizontal, 16)
//                            .padding(.vertical, 8)
//                            .background(Color.blue)
//                            .cornerRadius(20)
//                        }
//                        .padding(.bottom, 10)
//                    }
                }
                
            case .unauthenticated, .error:
                AuthNavigationView()
                
            case .loading:
                LoadingView()
            }
        }
        .animation(.easeInOut, value: authViewModel.authState)
    }
}
