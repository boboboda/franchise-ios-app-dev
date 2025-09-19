// Features/Auth/Presentation/ViewModels/AuthState.swift
import Foundation

enum AuthState: Equatable {
    case initial
    case loading
    case unauthenticated
    case authenticated(User)
    case error(String)
    
    static func == (lhs: AuthState, rhs: AuthState) -> Bool {
        switch (lhs, rhs) {
        case (.initial, .initial):
            return true
        case (.loading, .loading):
            return true
        case (.unauthenticated, .unauthenticated):
            return true
        case (.authenticated(let lhsUser), .authenticated(let rhsUser)):
            return lhsUser == rhsUser
        case (.error(let lhsMessage), .error(let rhsMessage)):
            return lhsMessage == rhsMessage
        default:
            return false
        }
    }
    
    // MARK: - 편의 속성들
    
    var isLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }
    
    var isAuthenticated: Bool {
        if case .authenticated = self {
            return true
        }
        return false
    }
    
    var user: User? {
        if case .authenticated(let user) = self {
            return user
        }
        return nil
    }
    
    var errorMessage: String? {
        if case .error(let message) = self {
            return message
        }
        return nil
    }
    
    var hasError: Bool {
        if case .error = self {
            return true
        }
        return false
    }
}
