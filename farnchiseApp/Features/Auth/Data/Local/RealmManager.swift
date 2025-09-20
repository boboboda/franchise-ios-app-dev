// Features/Auth/Data/Local/RealmManager.swift - 실무 표준 방식
import Foundation
import RealmSwift

class RealmManager {
    static let shared = RealmManager()
    
    private init() {}
    
    // MARK: - 실무 표준: 필요할 때마다 새 인스턴스 생성
    
    private func getRealm() throws -> Realm {
        return try Realm()
    }
    
    // MARK: - User 관리 메서드
    
    /// 사용자 저장 (기존 모든 사용자 삭제 후 저장)
    func saveUser(_ user: User) {
        do {
            let realm = try getRealm()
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
        do {
            let realm = try getRealm()
            let userRealmModels = realm.objects(UserRealmModel.self)
            return userRealmModels.first?.toDomainModel()
        } catch {
            print("❌ 사용자 조회 실패: \(error)")
            return nil
        }
    }
    
    /// ID로 사용자 조회
    func getUserById(_ id: String) -> User? {
        do {
            let realm = try getRealm()
            let userRealmModel = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id)
            return userRealmModel?.toDomainModel()
        } catch {
            print("❌ 사용자 조회 실패: \(error)")
            return nil
        }
    }
    
    /// 사용자 정보 업데이트
    func updateUser(_ user: User) {
        do {
            let realm = try getRealm()
            guard let userRealmModel = realm.object(ofType: UserRealmModel.self, forPrimaryKey: user.id) else {
                // 존재하지 않으면 새로 저장
                saveUser(user)
                return
            }
            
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
        do {
            let realm = try getRealm()
            guard let userRealmModel = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id) else {
                print("⚠️ 삭제할 사용자를 찾을 수 없음: \(id)")
                return
            }
            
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
            let realm = try getRealm()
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
            let realm = try getRealm()
            try realm.write {
                realm.add(object, update: .modified)
            }
        } catch {
            print("❌ Realm 저장 실패: \(error)")
        }
    }
    
    func fetch<T: Object>(_ type: T.Type) -> Results<T>? {
        do {
            let realm = try getRealm()
            return realm.objects(type)
        } catch {
            print("❌ Realm 조회 실패: \(error)")
            return nil
        }
    }
    
    func delete<T: Object>(_ object: T) {
        do {
            let realm = try getRealm()
            try realm.write {
                realm.delete(object)
            }
        } catch {
            print("❌ Realm 삭제 실패: \(error)")
        }
    }
    
    // MARK: - 디버그 정보
    
    func printDatabaseInfo() {
        do {
            let realm = try getRealm()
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
        } catch {
            print("❌ 데이터베이스 정보 조회 실패: \(error)")
        }
    }
    
    private func getDatabaseSize() -> String {
        do {
            let realm = try getRealm()
            guard let url = realm.configuration.fileURL else { return "Unknown" }
            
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

// MARK: - Extension: Results 안전 변환
extension Results where Element: Object {
    /// Results를 Array로 안전하게 변환 (다른 스레드에서 사용 가능)
    func toArray() -> [Element] {
        return Array(self)
    }
    
    /// Results를 Domain Model Array로 변환
    func toDomainArray<T>(_ transform: (Element) -> T) -> [T] {
        return self.map(transform)
    }
}
