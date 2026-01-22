// MARK: - MathFormulaView.swift

import SwiftUI

/// A reusable view that renders mathematical formulas elegantly using native SwiftUI components
struct MathFormulaView: View {
    let formula: OneRepMaxFormula
    let weight: Double?
    let reps: Int?
    let result: Double?
    
    private let accentColor = Color.cyan
    private let textColor = Color.white
    private let mutedColor = Color.gray
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Formula name header
            Text(formula.name)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(accentColor)
                .textCase(.uppercase)
                .tracking(1.5)
            
            // Mathematical equation
            equationView
                .padding(.vertical, 8)
            
            // Result display
            if let result = result {
                HStack(spacing: 4) {
                    Text("=")
                        .foregroundStyle(mutedColor)
                    Text(result.weightFormatted)
                        .fontWeight(.bold)
                        .foregroundStyle(accentColor)
                    Text("kg")
                        .foregroundStyle(mutedColor)
                }
                .font(.title2)
            }
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    @ViewBuilder
    private var equationView: some View {
        HStack(alignment: .center, spacing: 8) {
            // Left side: 1RM =
            HStack(spacing: 4) {
                Text("1RM")
                    .fontWeight(.semibold)
                Text("=")
            }
            .foregroundStyle(textColor)
            
            // Right side: formula-specific
            switch formula {
            case .epley:
                epleyFormula
            case .brzycki:
                brzyckiFormula
            case .lombardi:
                lombardiFormula
            case .oconner:
                oconnerFormula
            case .wathan:
                wathanFormula
            }
        }
        .font(.title3)
    }
    
    // MARK: - Epley: w(1 + r/30)
    
    private var epleyFormula: some View {
        HStack(alignment: .center, spacing: 4) {
            variableText("w")
            Text("(")
                .foregroundStyle(mutedColor)
            Text("1")
                .foregroundStyle(textColor)
            Text("+")
                .foregroundStyle(mutedColor)
            fractionView(numerator: "r", denominator: "30")
            Text(")")
                .foregroundStyle(mutedColor)
        }
    }
    
    // MARK: - Brzycki: w × 36/(37 - r)
    
    private var brzyckiFormula: some View {
        HStack(alignment: .center, spacing: 4) {
            variableText("w")
            Text("×")
                .foregroundStyle(mutedColor)
            fractionView(
                numerator: "36",
                denominator: "37 - r",
                numeratorIsVariable: false,
                denominatorIsVariable: true
            )
        }
    }
    
    // MARK: - Lombardi: w × r^0.1
    
    private var lombardiFormula: some View {
        HStack(alignment: .center, spacing: 4) {
            variableText("w")
            Text("×")
                .foregroundStyle(mutedColor)
            // r with superscript
            HStack(alignment: .top, spacing: 1) {
                variableText("r")
                Text("0.1")
                    .font(.caption2)
                    .foregroundStyle(accentColor)
                    .offset(y: -4)
            }
        }
    }
    
    // MARK: - O'Conner: w(1 + r/40)
    
    private var oconnerFormula: some View {
        HStack(alignment: .center, spacing: 4) {
            variableText("w")
            Text("(")
                .foregroundStyle(mutedColor)
            Text("1")
                .foregroundStyle(textColor)
            Text("+")
                .foregroundStyle(mutedColor)
            fractionView(numerator: "r", denominator: "40")
            Text(")")
                .foregroundStyle(mutedColor)
        }
    }
    
    // MARK: - Wathan: 100w / (48.8 + 53.8e^(-0.075r))
    
    private var wathanFormula: some View {
        HStack(alignment: .center, spacing: 4) {
            fractionView(
                numerator: "100w",
                denominator: "48.8 + 53.8e",
                numeratorIsVariable: true,
                denominatorIsVariable: false
            )
            // Superscript for exponent
            Text("-0.075r")
                .font(.caption2)
                .foregroundStyle(accentColor)
                .offset(y: -8)
        }
    }
    
    // MARK: - Reusable Components
    
    private func variableText(_ text: String) -> some View {
        Text(text)
            .fontWeight(.medium)
            .italic()
            .foregroundStyle(accentColor)
    }
    
    private func fractionView(
        numerator: String,
        denominator: String,
        numeratorIsVariable: Bool = true,
        denominatorIsVariable: Bool = false
    ) -> some View {
        VStack(spacing: 2) {
            // Numerator
            if numeratorIsVariable {
                variableText(numerator)
                    .font(.subheadline)
            } else {
                Text(numerator)
                    .font(.subheadline)
                    .foregroundStyle(textColor)
            }
            
            // Fraction line
            Rectangle()
                .fill(mutedColor)
                .frame(height: 1)
                .frame(minWidth: 30)
            
            // Denominator
            HStack(spacing: 2) {
                ForEach(parseDenominator(denominator), id: \.text) { part in
                    if part.isVariable {
                        variableText(part.text)
                            .font(.subheadline)
                    } else {
                        Text(part.text)
                            .font(.subheadline)
                            .foregroundStyle(textColor)
                    }
                }
            }
        }
    }
    
    private struct TextPart: Identifiable {
        let text: String
        let isVariable: Bool
        var id: String { text + String(isVariable) }
    }
    
    private func parseDenominator(_ text: String) -> [TextPart] {
        // Simple parser for expressions like "37 - r"
        if text.contains("r") {
            let parts = text.components(separatedBy: "r")
            var result: [TextPart] = []
            if let first = parts.first, !first.isEmpty {
                result.append(TextPart(text: first.trimmingCharacters(in: .whitespaces), isVariable: false))
            }
            result.append(TextPart(text: "r", isVariable: true))
            if parts.count > 1, let last = parts.last, !last.isEmpty {
                result.append(TextPart(text: last.trimmingCharacters(in: .whitespaces), isVariable: false))
            }
            return result
        }
        return [TextPart(text: text, isVariable: false)]
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        MathFormulaView(formula: .epley, weight: 100, reps: 5, result: 116.7)
        MathFormulaView(formula: .brzycki, weight: 100, reps: 5, result: 112.5)
        MathFormulaView(formula: .lombardi, weight: 100, reps: 5, result: 117.5)
        MathFormulaView(formula: .oconner, weight: 100, reps: 5, result: 112.5)
        MathFormulaView(formula: .wathan, weight: 100, reps: 5, result: 115.0)
    }
    .padding()
    .background(Color.black)
}
