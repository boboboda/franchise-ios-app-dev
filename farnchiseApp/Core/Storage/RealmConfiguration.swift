// Core/Storage/RealmConfiguration.swift
import Foundation
import RealmSwift

class RealmConfiguration {
    static let shared = RealmConfiguration()
    
    private init() {}
    
    /// Realm 전역 설정 초기화
    func configure() {
        print("🔧 Realm 전역 설정 시작...")
        
        let config = Realm.Configuration(
            // 스키마 버전
            schemaVersion: 1,
            
            // 마이그레이션 블록
            migrationBlock: { migration, oldSchemaVersion in
                print("🔄 Realm 마이그레이션 실행: \(oldSchemaVersion) → 1")
                
                // 마이그레이션 로직
                if oldSchemaVersion < 1 {
                    // 새로운 속성 추가 등의 작업
                    migration.enumerateObjects(ofType: UserRealmModel.className()) { oldObject, newObject in
                        // 필요시 데이터 변환 로직 추가
                    }
                }
            },
            
            // 삭제 시 자동 마이그레이션 (개발 중에만 사용)
            deleteRealmIfMigrationNeeded: isDevelopment()
        )
        
        // 기본 설정으로 지정
        Realm.Configuration.defaultConfiguration = config
        
        // 설정 검증
        validateConfiguration()
        
        print("✅ Realm 전역 설정 완료")
    }
    
    /// 설정 검증 - Realm 인스턴스 생성 테스트
    private func validateConfiguration() {
        do {
            let testRealm = try Realm()
            print("✅ Realm 설정 검증 성공")
            print("📁 Realm 파일 경로: \(testRealm.configuration.fileURL?.absoluteString ?? "Unknown")")
        } catch {
            print("❌ Realm 설정 검증 실패: \(error)")
            fatalError("Realm 설정이 올바르지 않습니다")
        }
    }
    
    /// 개발 환경 여부 확인
    private func isDevelopment() -> Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
    
    /// 커스텀 Realm Configuration 생성 (필요시)
    static func createCustomConfiguration(
        schemaVersion: UInt64 = 1,
        migrationBlock: MigrationBlock? = nil
    ) -> Realm.Configuration {
        return Realm.Configuration(
            schemaVersion: schemaVersion,
            migrationBlock: migrationBlock ?? { _, _ in }
        )
    }
    
    /// 인메모리 Realm Configuration (테스트용)
    static func createInMemoryConfiguration() -> Realm.Configuration {
        return Realm.Configuration(
            inMemoryIdentifier: "test-realm"
        )
    }
}
