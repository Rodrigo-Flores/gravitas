// MARK: - View+Glassmorphism.swift

import SwiftUI

extension View {
    /// Apply glassmorphism effect to a view
    func glassCard(cornerRadius: CGFloat = 16) -> some View {
        self
            .padding(20)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
    
    /// Apply subtle glass background
    func glassBackground(cornerRadius: CGFloat = 12) -> some View {
        self
            .background(.ultraThinMaterial.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}
