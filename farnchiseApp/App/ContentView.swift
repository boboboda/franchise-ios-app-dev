import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            switch authViewModel.authState {
            case .initial:
                SplashView()
                
            case .authenticated:
                FranchiseNavigationView()
                
            case .unauthenticated, .error:
                AuthNavigationView()
                
            case .loading:
                LoadingView()
            }
        }
        .animation(.easeInOut, value: authViewModel.authState)
    }
}
