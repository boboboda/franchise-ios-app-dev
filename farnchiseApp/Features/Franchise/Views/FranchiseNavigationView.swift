// FranchiseNavigationView.swift
import SwiftUI

struct FranchiseNavigationView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject var franchiseViewModel: FranchiseViewModel
    @State private var navigationPath = NavigationPath()
    @State private var navigateToAdmin = false
    
    let diContainer: DIContainer
    
    init(diContainer: DIContainer) {
        self.diContainer = diContainer
        _franchiseViewModel = StateObject(
                    wrappedValue: diContainer.makeFranchiseViewModel()
                )

    }
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            FranchiseListViewWrapper(
                diContainer: diContainer,
                navigationPath: $navigationPath,
                navigateToAdmin: $navigateToAdmin,
                franchiseViewModel: franchiseViewModel
            )
            .environmentObject(authViewModel)
            .environmentObject(franchiseViewModel)
        }
    }
}

@MainActor
private struct FranchiseListViewWrapper: View {
    let diContainer: DIContainer  // ✅ 변경
    @Binding var navigationPath: NavigationPath
    @Binding var navigateToAdmin: Bool
    @EnvironmentObject var authViewModel: AuthViewModel
    @ObservedObject var franchiseViewModel: FranchiseViewModel
    
    
    var body: some View {
        FranchiseTabView(  // ✅ FranchiseListView → FranchiseTabView로 변경
            onCardTap: { franchiseId in
                navigationPath.append(franchiseId)
            },
            onLogout: {
                Task {
                    await authViewModel.logout()
                }
            },
            onNavigateToAdmin: {
                navigateToAdmin = true
            }
        )
        .environmentObject(authViewModel)        // ✅ 추가
        .environmentObject(franchiseViewModel)
        .navigationDestination(for: Int.self) { franchiseId in
            FranchiseDetailView(
                franchiseId: franchiseId,
                onBackClick: {
                    navigationPath.removeLast()
                }
            )
            .environmentObject(franchiseViewModel)
        }
        .navigationDestination(isPresented: $navigateToAdmin) {
            AdminToolsMainView()
                .environmentObject(franchiseViewModel)
        }
    }
}
