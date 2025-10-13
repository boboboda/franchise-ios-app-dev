// Core/Data/Local/RealmManager.swift
import Foundation
import RealmSwift

class RealmManager {
    static let shared = RealmManager()
    
    private init() {}
    
    // MARK: - Realm 인스턴스
    
    private func getRealm() throws -> Realm {
        return try Realm()
    }
    
    // MARK: - 공통 CRUD (제네릭)
    
    /// 객체 저장
    func save<T: Object>(_ object: T, update: Realm.UpdatePolicy = .modified) {
        do {
            let realm = try getRealm()
            try realm.write {
                realm.add(object, update: update)
            }
            print("✅ [\(T.self)] 저장 성공")
        } catch {
            print("❌ [\(T.self)] 저장 실패: \(error)")
        }
    }
    
    /// 객체 목록 저장
    func saveAll<T: Object>(_ objects: [T], update: Realm.UpdatePolicy = .modified) {
        do {
            let realm = try getRealm()
            try realm.write {
                realm.add(objects, update: update)
            }
            print("✅ [\(T.self)] \(objects.count)개 저장 성공")
        } catch {
            print("❌ [\(T.self)] 목록 저장 실패: \(error)")
        }
    }
    
    /// 전체 조회
    func fetchAll<T: Object>(_ type: T.Type) -> [T] {
        do {
            let realm = try getRealm()
            return Array(realm.objects(type))
        } catch {
            print("❌ [\(T.self)] 조회 실패: \(error)")
            return []
        }
    }
    
    /// Primary Key로 조회
    func fetchById<T: Object, KeyType>(_ type: T.Type, id: KeyType) -> T? {
        do {
            let realm = try getRealm()
            return realm.object(ofType: type, forPrimaryKey: id)
        } catch {
            print("❌ [\(T.self)] ID 조회 실패: \(error)")
            return nil
        }
    }
    
    /// 조건부 조회
    func fetch<T: Object>(_ type: T.Type, filter: String, args: Any...) -> [T] {
        do {
            let realm = try getRealm()
            let results = realm.objects(type).filter(filter, args)
            return Array(results)
        } catch {
            print("❌ [\(T.self)] 필터 조회 실패: \(error)")
            return []
        }
    }
    
    /// 객체 삭제
    func delete<T: Object>(_ object: T) {
        do {
            let realm = try getRealm()
            try realm.write {
                realm.delete(object)
            }
            print("✅ [\(T.self)] 삭제 성공")
        } catch {
            print("❌ [\(T.self)] 삭제 실패: \(error)")
        }
    }
    
    /// Primary Key로 삭제
    func deleteById<T: Object, KeyType>(_ type: T.Type, id: KeyType) {
        do {
            let realm = try getRealm()
            guard let object = realm.object(ofType: type, forPrimaryKey: id) else {
                print("⚠️ [\(T.self)] 삭제할 객체 없음: \(id)")
                return
            }
            
            try realm.write {
                realm.delete(object)
            }
            print("✅ [\(T.self)] 삭제 성공: \(id)")
        } catch {
            print("❌ [\(T.self)] 삭제 실패: \(error)")
        }
    }
    
    /// 전체 삭제
    func deleteAll<T: Object>(_ type: T.Type) {
        do {
            let realm = try getRealm()
            try realm.write {
                let objects = realm.objects(type)
                realm.delete(objects)
            }
            print("✅ [\(T.self)] 전체 삭제 성공")
        } catch {
            print("❌ [\(T.self)] 전체 삭제 실패: \(error)")
        }
    }
    
    /// ✅ 객체 업데이트 (Primary Key 기반)
        func update<T: Object>(_ type: T.Type, primaryKey: Any, updateBlock: @escaping (T) -> Void) {
            do {
                let realm = try getRealm()
                guard let object = realm.object(ofType: type, forPrimaryKey: primaryKey) else {
                    print("⚠️ [\(T.self)] 업데이트할 객체 없음: \(primaryKey)")
                    return
                }
                
                try realm.write {
                    updateBlock(object)
                }
                print("✅ [\(T.self)] 업데이트 성공: \(primaryKey)")
            } catch {
                print("❌ [\(T.self)] 업데이트 실패: \(error)")
            }
        }
        
        /// ✅ 객체 직접 업데이트 (객체 전달)
        func updateObject<T: Object>(_ object: T, updateBlock: @escaping (T) -> Void) {
            do {
                let realm = try getRealm()
                
                // object가 현재 Realm에 속하는지 확인
                guard let managedObject = realm.resolve(ThreadSafeReference(to: object)) else {
                    print("⚠️ [\(T.self)] 관리되지 않는 객체")
                    return
                }
                
                try realm.write {
                    updateBlock(managedObject)
                }
                print("✅ [\(T.self)] 직접 업데이트 성공")
            } catch {
                print("❌ [\(T.self)] 직접 업데이트 실패: \(error)")
            }
        }
    
    // MARK: - 디버그
    
    func printDatabaseInfo() {
        do {
            let realm = try getRealm()
            print("📊 === Realm Database Info ===")
            print("📁 경로: \(realm.configuration.fileURL?.path ?? "Unknown")")
            print("💾 크기: \(getDatabaseSize())")
            print("=============================")
        } catch {
            print("❌ DB 정보 조회 실패: \(error)")
        }
    }
    
    private func getDatabaseSize() -> String {
        do {
            let realm = try getRealm()
            guard let url = realm.configuration.fileURL else { return "Unknown" }
            
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? Int64 {
                return ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
            }
        } catch {
            print("파일 크기 조회 실패: \(error)")
        }
        return "Unknown"
    }
}
