// App.swift - 수정된 버전
import SwiftUI

@main
struct FranchiseHubApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // DIContainer 인스턴스
    private let diContainer = DIContainer(environment: AppEnvironment.current)
    
    // AuthViewModel을 lazy하게 생성하는 State wrapper
    @State private var authViewModel: AuthViewModel?
    
    init() {
        // DIContainer 설정
        diContainer.setup()
    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                if let authViewModel = authViewModel {
                    ContentView(diContainer: diContainer)
                        .environmentObject(authViewModel)
                } else {
                    // AuthViewModel이 생성되기 전까지 로딩 표시
                    ProgressView("앱 초기화 중...")
                        .task {
                            // MainActor에서 AuthViewModel 생성
                            await MainActor.run {
                                self.authViewModel = diContainer.makeAuthViewModel()
                            }
                        }
                }
            }
        }
    }
}
