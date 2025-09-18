import SwiftUI

struct CustomTextField: View {
    @Binding var text: String
    let label: String
    let placeholder: String
    let keyboardType: UIKeyboardType
    let isPassword: Bool
    let showPassword: Bool
    let onPasswordToggle: (() -> Void)?
    let isEnabled: Bool
    
    init(
        text: Binding<String>,
        label: String,
        placeholder: String,
        keyboardType: UIKeyboardType = .default,
        isPassword: Bool = false,
        showPassword: Bool = false,
        onPasswordToggle: (() -> Void)? = nil,
        isEnabled: Bool = true
    ) {
        self._text = text
        self.label = label
        self.placeholder = placeholder
        self.keyboardType = keyboardType
        self.isPassword = isPassword
        self.showPassword = showPassword
        self.onPasswordToggle = onPasswordToggle
        self.isEnabled = isEnabled
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 라벨
            Text(label.uppercased())
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.lightGray)
            
            // 입력 필드
            HStack {
                Group {
                    if isPassword && !showPassword {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                            .keyboardType(keyboardType)
                    }
                }
                .textFieldStyle(PlainTextFieldStyle())
                .foregroundColor(.darkText)
                
                // 비밀번호 토글 버튼
                if isPassword, let toggle = onPasswordToggle {
                    Button(action: toggle) {
                        Image(systemName: showPassword ? "eye" : "eye.slash")
                            .foregroundColor(.lightGray)
                            .frame(width: 24, height: 24)
                    }
                }
            }
            .padding()
            .background(Color.backgroundGray)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.borderGray, lineWidth: 1)
            )
            .cornerRadius(12)
            .disabled(!isEnabled)
        }
    }
}

// 전화번호 전용 TextField
struct PhoneTextField: View {
    @Binding var text: String
    let label: String
    let placeholder: String
    let isEnabled: Bool
    
    // 전화번호 포맷팅 바인딩
    private var phoneBinding: Binding<String> {
        Binding(
            get: { text },
            set: { newValue in
                text = formatPhoneNumber(newValue)
            }
        )
    }
    
    init(
        text: Binding<String>,
        label: String = "전화번호",
        placeholder: String = "010-1234-5678",
        isEnabled: Bool = true
    ) {
        self._text = text
        self.label = label
        self.placeholder = placeholder
        self.isEnabled = isEnabled
    }
    
    var body: some View {
        CustomTextField(
            text: phoneBinding,
            label: label,
            placeholder: placeholder,
            keyboardType: .phonePad,
            isEnabled: isEnabled
        )
    }
    
    // 전화번호 포맷팅 함수
    private func formatPhoneNumber(_ input: String) -> String {
        let digits = input.filter { $0.isNumber }
        let limitedDigits = String(digits.prefix(11)) // 11자리 제한
        
        var formatted = ""
        for (index, digit) in limitedDigits.enumerated() {
            if index == 3 && limitedDigits.count > 3 {
                formatted += "-"
            } else if index == 7 && limitedDigits.count > 7 {
                formatted += "-"
            }
            formatted += String(digit)
        }
        
        return formatted
    }
}

// 프리뷰
struct CustomTextField_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            CustomTextField(
                text: .constant("test@example.com"),
                label: "이메일 또는 전화번호",
                placeholder: "계정 정보를 입력하세요",
                keyboardType: .emailAddress
            )
            
            CustomTextField(
                text: .constant(""),
                label: "비밀번호",
                placeholder: "비밀번호를 입력하세요",
                isPassword: true,
                showPassword: false,
                onPasswordToggle: { print("Toggle password") }
            )
            
            PhoneTextField(
                text: .constant("010-1234-5678"),
                label: "전화번호",
                placeholder: "010-1234-5678"
            )
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
