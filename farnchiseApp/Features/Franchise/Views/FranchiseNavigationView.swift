// FranchiseNavigationView.swift - 수정된 버전
import SwiftUI

struct FranchiseNavigationView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var navigationPath = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            // 기존 FranchiseListView를 콜백으로 연결
            FranchiseListView(
                onCardTap: { franchiseId in
                    // 상세 화면으로 네비게이션
                    navigationPath.append(franchiseId)
                },
                onLogout: {
                    Task {
                        await authViewModel.logout()
                    }
                }
            )
            .navigationDestination(for: Int.self) { franchiseId in
                // 기존 FranchiseDetailView 사용 (만들어져 있다면)
                FranchiseDetailView(
                    franchiseId: franchiseId,
                    onBackClick: {
                        navigationPath.removeLast()
                    }
                )
            }
        }
    }
}
