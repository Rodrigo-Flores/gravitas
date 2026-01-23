// MARK: - FormulaInfoView.swift

import SwiftUI

/// Sheet view showing formula details
struct FormulaInfoView: View {
    let formula: OneRepMaxFormula
    let weight: Double?
    let reps: Int?
    let result: Double?
    let recommendationReason: String
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Formula header
                    VStack(spacing: 8) {
                        Text(formula.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text(optimalRangeText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top)
                    
                    // Math formula visualization
                    MathFormulaView(
                        formula: formula,
                        weight: weight,
                        reps: reps,
                        result: result
                    )
                    
                    // About section (single section)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("About")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        Text(descriptionForFormula)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .glassCard()
                    
                    Spacer()
                }
                .padding()
            }
            .background(Color.black)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private var optimalRangeText: String {
        let range = formula.optimalRepRange
        return "Optimal for \(range.lowerBound)-\(range.upperBound) reps"
    }
    
    private var descriptionForFormula: String {
        switch formula {
        case .epley:
            return "The Epley formula is one of the most widely used 1RM prediction equations. It works well for moderate rep ranges (6-10 reps) and is commonly used in strength training programs."
            
        case .brzycki:
            return "The Brzycki formula is most accurate for lower rep ranges (1-6 reps) and is popular in powerlifting communities. It tends to give slightly more conservative estimates."
            
        case .lombardi:
            return "The Lombardi formula uses an exponential approach and works consistently across various rep ranges. It's a good general-purpose formula."
            
        case .oconner:
            return "The O'Conner formula provides estimates similar to Epley but with slightly different coefficients. It's useful as a secondary verification."
            
        case .wathan:
            return "The Wathan formula is specifically designed for higher rep ranges (10-15 reps) where other formulas tend to lose accuracy. Best choice for endurance-focused testing."
        }
    }
}

#Preview {
    FormulaInfoView(
        formula: .brzycki,
        weight: 100,
        reps: 5,
        result: 112.5,
        recommendationReason: "Recommended for sets of fewer than 6 repetitions."
    )
}
