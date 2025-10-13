// Features/Auth/Data/Repositories/AuthLocalDataSource.swift
import Foundation

class AuthLocalDataSource {
    private let realmManager = RealmManager.shared
    
    // MARK: - User CRUD
    
    func saveUser(_ user: User) {
        // 기존 사용자 전부 삭제 후 저장
        realmManager.deleteAll(UserRealmModel.self)
        let realmModel = UserRealmModel(from: user)
        realmManager.save(realmModel)
    }
    
    func getUser() -> User? {
        let users = realmManager.fetchAll(UserRealmModel.self)
        return users.first?.toDomainModel()
    }
    
    func getUserById(_ id: String) -> User? {
        let realmModel = realmManager.fetchById(UserRealmModel.self, id: id)
        return realmModel?.toDomainModel()
    }
    
    func deleteAllUser() {
        realmManager.deleteAll(UserRealmModel.self)
    }
    
    func deleteUserById(_ id: String) {
        realmManager.deleteById(UserRealmModel.self, id: id)
    }
    
    func updateUser(_ user: User) {
            realmManager.update(UserRealmModel.self, primaryKey: user.id) { realmModel in
                realmModel.email = user.email
                realmModel.name = user.name
                realmModel.phone = user.phone
                realmModel.role = user.role
                realmModel.fcmToken = user.fcmToken
                realmModel.updatedAt = Date()
            }
        }
        
        // 또는 save로 upsert (없으면 생성, 있으면 수정)
        func saveOrUpdateUser(_ user: User) {
            let realmModel = UserRealmModel(from: user)
            realmManager.save(realmModel, update: .modified)  // 자동으로 update
        }
}
