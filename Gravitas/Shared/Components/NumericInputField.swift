// MARK: - NumericInputField.swift

import SwiftUI

/// A styled numeric input field for weight and rep entries
struct NumericInputField: View {
    let title: String
    @Binding var value: String
    let unit: String?
    let keyboardType: UIKeyboardType
    
    init(
        title: String,
        value: Binding<String>,
        unit: String? = nil,
        keyboardType: UIKeyboardType = .decimalPad
    ) {
        self.title = title
        self._value = value
        self.unit = unit
        self.keyboardType = keyboardType
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            HStack {
                TextField("0", text: $value)
                    .keyboardType(keyboardType)
                    .font(.title2.monospacedDigit())
                    .multilineTextAlignment(.center)
                
                if let unit = unit {
                    Text(unit)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .glassBackground()
        }
    }
}

#Preview {
    VStack {
        NumericInputField(title: "Weight", value: .constant("100"), unit: "kg")
        NumericInputField(title: "Reps", value: .constant("5"))
    }
    .padding()
    .background(Color.black)
}
