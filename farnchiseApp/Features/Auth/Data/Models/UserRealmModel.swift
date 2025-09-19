// Features/Auth/Data/Local/RealmModels/UserRealmModel.swift
import Foundation
import RealmSwift

class UserRealmModel: Object {
    @Persisted var id: String = ""
    @Persisted var email: String = ""
    @Persisted var name: String = ""
    @Persisted var phone: String = ""
    @Persisted var role: String = ""
    @Persisted var userType: String = ""
    @Persisted var fcmToken: String?
    @Persisted var termsAgreed: Bool = false
    @Persisted var marketingAgreed: Bool = false
    @Persisted var autoLoginState: Bool = false
    @Persisted var createdAt: Date = Date()
    @Persisted var updatedAt: Date = Date()
    
    // Primary Key 설정
    override static func primaryKey() -> String? {
        return "id"
    }
    
    // User 도메인 모델에서 생성
    convenience init(from user: User) {
        self.init()
        self.id = user.id
        self.email = user.email
        self.name = user.name
        self.phone = user.phone
        self.role = user.role
        self.userType = user.userType.rawValue
        self.fcmToken = user.fcmToken
        self.termsAgreed = user.termsAgreed
        self.marketingAgreed = user.marketingAgreed
        self.autoLoginState = user.autoLoginState
        self.updatedAt = Date()
    }
    
    // User 도메인 모델로 변환
    func toDomainModel() -> User {
        return User(
            id: id,
            email: email,
            name: name,
            phone: phone,
            role: role,
            userType: UserType(rawValue: userType) ?? .entrepreneur,
            fcmToken: fcmToken,
            termsAgreed: termsAgreed,
            marketingAgreed: marketingAgreed,
            autoLoginState: autoLoginState
        )
    }
}
