import SwiftUI

// MARK: - 사이드 메뉴
struct CategorySideMenu: View {
    let categories: [CategoryData]
    let selectedCategory: String
    let onCategorySelected: (String) -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                // 메뉴 헤더
                HStack {
                    Text("카테고리")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Color(hex: "1F2937"))
                    
                    Spacer()
                    
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "6B7280"))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                Divider()
                
                // 카테고리 목록
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(categories, id: \.name) { category in  // 명시적으로 name을 ID로 지정
                            CategoryMenuItem(
                                title: category.name,
                                count: category.count,
                                isSelected: selectedCategory == category.name
                            ) {
                                onCategorySelected(category.name)
                            }
                        }
                    }
                }
                
                Spacer()
            }
            .frame(width: 280)
            .background(Color.white)
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 5, y: 0)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct CategoryMenuItem: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(title)
                    .font(.callout)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? Color(hex: "1F2937") : Color(hex: "6B7280"))
                
                Spacer()
                
                Text("\(count)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color(hex: "9CA3AF"))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(isSelected ? Color(hex: "F3F4F6") : Color.clear)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
