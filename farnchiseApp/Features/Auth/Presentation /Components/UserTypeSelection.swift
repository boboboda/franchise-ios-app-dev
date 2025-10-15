import SwiftUI



struct UserTypeSelection: View {
    @Binding var selectedUserType: UserType
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("가입 목적")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.lightGray)
            
            HStack(spacing: 12) {
                ForEach(UserType.allCases, id: \.self) { userType in
                    UserTypeButton(
                        userType: userType,
                        isSelected: selectedUserType == userType,
                        onSelect: { selectedUserType = userType }
                    )
                }
            }
        }
    }
}

struct UserTypeButton: View {
    let userType: UserType
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 8) {
                // ✅ Text → Image로 변경
                Image(systemName: userType.icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .franchiseOrange : Color(hex: "6B7280"))
                
                Text(userType.displayName)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(isSelected ? .franchiseOrange : .lightGray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                isSelected ? Color.franchiseOrange.opacity(0.1) : Color.backgroundGray
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Color.franchiseOrange : Color.borderGray,
                        lineWidth: 1
                    )
            )
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// 프리뷰
struct UserTypeSelection_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            UserTypeSelection(selectedUserType: .constant(.entrepreneur))
            
            UserTypeSelection(selectedUserType: .constant(.consultant))
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
