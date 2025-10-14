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
            // 스키마 버전 (기존 1 → 2로 변경)
            schemaVersion: 2,  // ✅ 여기 수정!
            
            // 마이그레이션 블록
            migrationBlock: { migration, oldSchemaVersion in
                print("🔄 Realm 마이그레이션 실행: \(oldSchemaVersion) → 2")
                
                // 버전 1에서 2로 마이그레이션 (기존 User 모델)
                if oldSchemaVersion < 1 {
                    migration.enumerateObjects(ofType: UserRealmModel.className()) { oldObject, newObject in
                        // 필요시 데이터 변환 로직 추가
                    }
                }
                
                // ✅ 버전 2: Franchise 모델 추가
                if oldSchemaVersion < 2 {
                    print("📦 새 모델 추가: FranchiseRealmModel, SyncMetadataRealmModel")
                    // 새로운 모델이 추가되는 경우는 별도 마이그레이션 불필요
                    // Realm이 자동으로 처리함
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
            
            // ✅ 스키마 정보 출력 (디버깅용)
            print("📊 등록된 스키마:")
            for objectSchema in testRealm.schema.objectSchema {
                print("   - \(objectSchema.className)")
            }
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
        schemaVersion: UInt64 = 2,  // ✅ 기본값도 2로 변경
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
