// Features/Auth/Domain/Models/User.swift
import Foundation

enum UserType: String, Codable, CaseIterable {
    case consultant = "CONSULTANT"
    case entrepreneur = "ENTREPRENEUR"
    
    var displayName: String {
        switch self {
        case .consultant:
            return "컨설턴트"
        case .entrepreneur:
            return "창업자"
        }
    }
    
    // ✅ 추가: icon 프로퍼티
    var icon: String {
        switch self {
        case .consultant:
            return "person.badge.key.fill"  // 컨설턴트 아이콘
        case .entrepreneur:
            return "person.crop.circle.fill"  // 창업자 아이콘
        }
    }
    
    // ✅ 추가: 색상 프로퍼티 (필요시)
    var color: String {
        switch self {
        case .consultant:
            return "#3B82F6"  // Blue
        case .entrepreneur:
            return "#10B981"  // Green
        }
    }
}

struct User: Codable, Identifiable, Equatable {
    let id: String
    let email: String
    let name: String
    let phone: String
    let role: String
    let userType: UserType
    let fcmToken: String?
    let termsAgreed: Bool
    let marketingAgreed: Bool
    let autoLoginState: Bool
    
    var displayName: String {
        return name.isEmpty ? email : name
    }
    
    static func == (lhs: User, rhs: User) -> Bool {
        return lhs.id == rhs.id
    }
}
