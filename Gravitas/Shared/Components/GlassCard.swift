// MARK: - GlassCard.swift

import SwiftUI

/// A reusable glass-effect card container
struct GlassCard<Content: View>: View {
    let content: Content
    let cornerRadius: CGFloat
    
    init(cornerRadius: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(20)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

#Preview {
    GlassCard {
        Text("Glass Card Content")
            .foregroundStyle(.white)
    }
    .padding()
    .background(Color.black)
}
