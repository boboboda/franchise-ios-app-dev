import UIKit
import RealmSwift

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        print("🚀 앱 시작")
        
        #if DEBUG
        // 🧹 테스트용: 앱 시작 시 로컬 데이터 자동 삭제
//        deleteAllLocalData()
        #endif
        
        return true
    }
    
    
}


#if DEBUG
    private func deleteAllLocalData() {
        print("🧹 [AppDelegate] === 로컬 데이터 전체 삭제 시작 ===")
        
        do {
            let realm = try Realm()
            
            try realm.write {
                // 프랜차이즈 삭제
                let franchises = realm.objects(FranchiseRealmModel.self)
                print("   🗑️ 프랜차이즈 \(franchises.count)개 삭제")
                realm.delete(franchises)
                
                // 메타데이터 삭제
                let metadata = realm.objects(SyncMetadataRealmModel.self)
                print("   🗑️ 메타데이터 \(metadata.count)개 삭제")
                realm.delete(metadata)
            }
            
            print("✅ [AppDelegate] === 로컬 데이터 전체 삭제 완료 ===")
            
        } catch {
            print("❌ [AppDelegate] 삭제 실패: \(error)")
        }
    }
    #endif

