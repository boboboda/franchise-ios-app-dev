// Features/Auth/Data/Local/RealmManager.swift (더 간단해짐)
import Foundation
import RealmSwift

class RealmManager {
    
    private let realm: Realm
    
    init() {
        do {
            // 전역 설정이 이미 완료되어 있으므로 바로 Realm 인스턴스 생성
            self.realm = try Realm()
            print("✅ RealmManager 생성 및 Realm 연결 성공")
        } catch {
            print("❌ RealmManager 초기화 실패: \(error)")
            fatalError("RealmManager 초기화 실패")
        }
    }
    
    // MARK: - User 관리 메서드
    
    /// 사용자 저장 (기존 모든 사용자 삭제 후 저장)
    func saveUser(_ user: User) {
        do {
            try realm.write {
                // 기존 모든 사용자 삭제
                let existingUsers = realm.objects(UserRealmModel.self)
                realm.delete(existingUsers)
                
                // 새 사용자 저장
                let userRealmModel = UserRealmModel(from: user)
                realm.add(userRealmModel)
            }
            print("✅ 사용자 저장 성공: \(user.email)")
        } catch {
            print("❌ 사용자 저장 실패: \(error)")
        }
    }
    
    /// 현재 사용자 조회
    func getUser() -> User? {
        let userRealmModels = realm.objects(UserRealmModel.self)
        return userRealmModels.first?.toDomainModel()
    }
    
    /// ID로 사용자 조회
    func getUserById(_ id: String) -> User? {
        let userRealmModel = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id)
        return userRealmModel?.toDomainModel()
    }
    
    /// 사용자 정보 업데이트
    func updateUser(_ user: User) {
        guard let userRealmModel = realm.object(ofType: UserRealmModel.self, forPrimaryKey: user.id) else {
            // 존재하지 않으면 새로 저장
            saveUser(user)
            return
        }
        
        do {
            try realm.write {
                userRealmModel.email = user.email
                userRealmModel.name = user.name
                userRealmModel.phone = user.phone
                userRealmModel.role = user.role
                userRealmModel.userType = user.userType.rawValue
                userRealmModel.fcmToken = user.fcmToken
                userRealmModel.termsAgreed = user.termsAgreed
                userRealmModel.marketingAgreed = user.marketingAgreed
                userRealmModel.autoLoginState = user.autoLoginState
                userRealmModel.updatedAt = Date()
            }
            print("✅ 사용자 업데이트 성공: \(user.email)")
        } catch {
            print("❌ 사용자 업데이트 실패: \(error)")
        }
    }
    
    /// 특정 사용자 삭제
    func deleteUser(withId id: String) {
        guard let userRealmModel = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id) else {
            print("⚠️ 삭제할 사용자를 찾을 수 없음: \(id)")
            return
        }
        
        do {
            try realm.write {
                realm.delete(userRealmModel)
            }
            print("✅ 사용자 삭제 성공: \(id)")
        } catch {
            print("❌ 사용자 삭제 실패: \(error)")
        }
    }
    
    /// 모든 사용자 삭제
    func clearAllUsers() {
        do {
            try realm.write {
                let allUsers = realm.objects(UserRealmModel.self)
                realm.delete(allUsers)
            }
            print("✅ 모든 사용자 삭제 성공")
        } catch {
            print("❌ 모든 사용자 삭제 실패: \(error)")
        }
    }
    
    // MARK: - 일반 Realm 작업
    
    func save<T: Object>(_ object: T) {
        do {
            try realm.write {
                realm.add(object, update: .modified)
            }
        } catch {
            print("❌ Realm 저장 실패: \(error)")
        }
    }
    
    func fetch<T: Object>(_ type: T.Type) -> Results<T> {
        return realm.objects(type)
    }
    
    func delete<T: Object>(_ object: T) {
        do {
            try realm.write {
                realm.delete(object)
            }
        } catch {
            print("❌ Realm 삭제 실패: \(error)")
        }
    }
    
    // MARK: - 디버그 정보
    
    func printDatabaseInfo() {
        print("📊 === Realm Database Info ===")
        print("📁 파일 경로: \(realm.configuration.fileURL?.absoluteString ?? "Unknown")")
        print("📦 저장된 사용자 수: \(realm.objects(UserRealmModel.self).count)")
        print("💾 데이터베이스 크기: \(getDatabaseSize())")
        
        // 저장된 사용자 정보 출력 (개발용)
        #if DEBUG
        let users = realm.objects(UserRealmModel.self)
        for user in users {
            print("👤 사용자: \(user.email) (\(user.userType))")
        }
        #endif
        
        print("=============================")
    }
    
    private func getDatabaseSize() -> String {
        guard let url = realm.configuration.fileURL else { return "Unknown" }
        
        do {
            let fileAttributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = fileAttributes[FileAttributeKey.size] as? Int64 {
                return ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
            }
        } catch {
            print("파일 크기 조회 실패: \(error)")
        }
        
        return "Unknown"
    }
}
