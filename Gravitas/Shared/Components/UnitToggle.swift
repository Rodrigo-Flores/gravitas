// MARK: - UnitToggle.swift

import SwiftUI

/// A toggle button to switch between weight units
struct UnitToggle: View {
    @Binding var unit: WeightUnit
    
    var body: some View {
        Button {
            withAnimation {
                unit = unit == .kilograms ? .pounds : .kilograms
            }
        } label: {
            HStack(spacing: 0) {
                unitLabel(.kilograms)
                unitLabel(.pounds)
            }
            .background(Color.white.opacity(0.05))
            .clipShape(Capsule())
        }
    }
    
    private func unitLabel(_ targetUnit: WeightUnit) -> some View {
        Text(targetUnit.symbol.uppercased())
            .font(.caption)
            .fontWeight(unit == targetUnit ? .bold : .regular)
            .foregroundStyle(unit == targetUnit ? .white : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                unit == targetUnit
                    ? Color.cyan.opacity(0.3)
                    : Color.clear
            )
            .clipShape(Capsule())
    }
}

#Preview {
    UnitToggle(unit: .constant(.kilograms))
        .padding()
        .background(Color.black)
}
