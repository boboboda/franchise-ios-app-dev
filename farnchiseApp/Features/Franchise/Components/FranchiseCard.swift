import SwiftUI

struct FranchiseCard: View {
    let franchise: FranchiseData
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                // 이미지 섹션
                imageSection
                
                // 콘텐츠 섹션
                contentSection
            }
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 이미지 섹션
    private var imageSection: some View {
        ZStack {
            // 플레이스홀더 이미지
            LinearGradient(
                colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 200)
            .overlay(
                Image(systemName: "building.2")
                    .font(.system(size: 48))
                    .foregroundColor(.blue)
            )
            
            // 상태 배지 (좌상단)
            VStack {
                HStack {
                    StatusBadge(status: franchise.status)
                    Spacer()
                }
                Spacer()
            }
            .padding(16)
            
            // 카테고리 배지 (우상단)
            VStack {
                HStack {
                    Spacer()
                    CategoryBadge(category: franchise.category)
                }
                Spacer()
            }
            .padding(16)
        }
    }
    
    // MARK: - 콘텐츠 섹션
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 헤더 정보
            headerInfo
            
            // 통계 정보
            statsGrid
            
            // 매장 상태
            storeStatus
            
            // 액션 버튼
            actionButton
        }
        .padding(20)
    }
    
    // MARK: - 헤더 정보
    private var headerInfo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(franchise.name)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(Color(hex: "1F2937"))
            
            HStack {
                Image(systemName: "location")
                    .font(.caption)
                    .foregroundColor(Color(hex: "6B7280"))
                
                Text(extractLocation(from: franchise.address))
                    .font(.caption)
                    .foregroundColor(Color(hex: "6B7280"))
                
                Spacer()
                
                Image(systemName: "calendar")
                    .font(.caption)
                    .foregroundColor(Color(hex: "6B7280"))
                
                Text(franchise.establishedDate)
                    .font(.caption)
                    .foregroundColor(Color(hex: "6B7280"))
            }
        }
    }
    
    // MARK: - 통계 그리드
    private var statsGrid: some View {
        HStack(spacing: 12) {
            StatItem(
                icon: "storefront",
                value: "\(franchise.totalStores)",
                label: "전체 매장",
                iconColor: Color(hex: "3B82F6")
            )
            
            Spacer()
            
            StatItem(
                icon: "chart.line.uptrend.xyaxis",
                value: "미공개",
                label: "매출액",
                iconColor: Color(hex: "10B981")
            )
        }
    }
    
    // MARK: - 매장 상태
    private var storeStatus: some View {
        HStack(spacing: 16) {
            StatItem(
                count: franchise.directStores,
                label: "직영점",
                color: Color(hex: "2563EB")
            )
            
            StatItem(
                count: franchise.franchiseStores,
                label: "가맹점",
                color: Color(hex: "7C3AED")
            )
        }
    }
    
    // MARK: - 액션 버튼
    private var actionButton: some View {
        HStack {
            Text("자세히 보기")
                .font(.callout)
                .foregroundColor(Color(hex: "6B7280"))
            
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: statusColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 40, height: 40)
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.white)
                    .font(.system(size: 16))
            }
        }
    }
    
    // MARK: - 계산된 속성
    private var statusColors: [Color] {
        franchise.status.colors.map { Color(hex: $0) }
    }
    
    // MARK: - 유틸리티 함수
    private func extractLocation(from address: String) -> String {
        // 1. 우편번호 제거 (extractCleanAddress 사용)
        let cleanAddress = address.extractCleanAddress()
        
        // 2. 시/도 + 구/군만 추출
        let components = cleanAddress.components(separatedBy: " ")
        let location = components.prefix(2).joined(separator: " ")
        
        return location.isEmpty ? "주소 정보 없음" : location
    }
}

// MARK: - 하위 컴포넌트들

struct StatusBadge: View {
    let status: FranchiseStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.caption)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                LinearGradient(
                    colors: status.colors.map { Color(hex: $0) },
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
    }
}

struct CategoryBadge: View {
    let category: String
    
    var body: some View {
        Text(category)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.black.opacity(0.6))
            .cornerRadius(8)
    }
}

// Core의 StatItem 사용

// StoreStatusItem은 Core의 StatItem으로 대체됨

// Color extension은 Core/Components/StatItem.swift에 정의됨

// MARK: - 프리뷰
struct FranchiseCard_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            FranchiseCard(franchise: FranchiseData.mockData[0]) {
                print("Card tapped")
            }
            
            FranchiseCard(franchise: FranchiseData.mockData[1]) {
                print("Card tapped")
            }
        }
        .padding()
        .background(Color(UIColor.systemGroupedBackground))
        .previewLayout(.sizeThatFits)
    }
}
