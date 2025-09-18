import SwiftUI

struct SearchBar: View {
    @Binding var searchText: String
    let placeholder: String
    
    init(
        searchText: Binding<String>,
        placeholder: String = "프랜차이즈 이름으로 검색..."
    ) {
        self._searchText = searchText
        self.placeholder = placeholder
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // 검색 아이콘
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color(hex: "9CA3AF"))
                .font(.system(size: 16))
            
            // 텍스트 필드
            TextField(placeholder, text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
                .foregroundColor(Color(hex: "1F2937"))
            
            // 클리어 버튼
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color(hex: "9CA3AF"))
                        .font(.system(size: 16))
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(hex: "E5E7EB"), lineWidth: 1)
        )
        .cornerRadius(12)
        .animation(.easeInOut(duration: 0.2), value: searchText.isEmpty)
    }
}

// 프리뷰
struct SearchBar_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            SearchBar(searchText: .constant(""))
            
            SearchBar(searchText: .constant("맥도날드"))
        }
        .padding()
        .background(Color(UIColor.systemGroupedBackground))
        .previewLayout(.sizeThatFits)
    }
}
