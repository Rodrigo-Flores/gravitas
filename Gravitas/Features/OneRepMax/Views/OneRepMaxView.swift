// MARK: - OneRepMaxView.swift

import SwiftUI

struct OneRepMaxView: View {
    @State private var viewModel = OneRepMaxViewModel()
    @FocusState private var focusedField: Field?
    
    enum Field {
        case weight, reps
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Input Section
                    inputSection
                    
                    // Imprecision Warning
                    if viewModel.showImprecisionWarning {
                        warningBanner
                    }
                    
                    // Formula Selector (with info button)
                    formulaSelector
                    
                    // Result Section
                    if let oneRepMax = viewModel.oneRepMax {
                        resultSection(oneRepMax: oneRepMax)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                    
                    // Percentage Table (3x4 grid)
                    if !viewModel.percentageTable.isEmpty {
                        percentageTableSection
                            .transition(.opacity)
                    }
                }
                .padding()
            }
            .navigationTitle(String(localized: "oneRepMax.title"))
            .background(Color.black)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.oneRepMax)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                    .font(.headline)
                    .foregroundStyle(.cyan)
                }
            }
            .sheet(isPresented: $viewModel.showingFormulaInfo) {
                FormulaInfoView(
                    formula: viewModel.selectedFormula,
                    weight: viewModel.weight,
                    reps: viewModel.reps,
                    result: viewModel.oneRepMax,
                    recommendationReason: viewModel.formulaRecommendationReason
                )
                .presentationDetents([.medium, .large])
            }
        }
    }
    
    // MARK: - Warning Banner
    
    private var warningBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.yellow)
            Text("High reps may reduce accuracy")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.yellow.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    // MARK: - Input Section
    
    private var inputSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // Weight Input
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "oneRepMax.weight"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    HStack {
                        TextField("0", text: $viewModel.weightInput)
                            .keyboardType(.decimalPad)
                            .font(.title2.monospacedDigit())
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .focused($focusedField, equals: .weight)
                        
                        Button {
                            viewModel.toggleInputUnit()
                        } label: {
                            Text(viewModel.inputUnit.symbol.uppercased())
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(.cyan)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.cyan.opacity(0.2))
                                .clipShape(Capsule())
                        }
                    }
                    .padding()
                    .glassBackground()
                }
                
                // Reps Input
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "oneRepMax.reps"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    TextField("0", text: $viewModel.repsInput)
                        .keyboardType(.numberPad)
                        .font(.title2.monospacedDigit())
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .focused($focusedField, equals: .reps)
                        .padding()
                        .glassBackground()
                }
            }
        }
    }
    
    // MARK: - Formula Selector
    
    private var formulaSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Formula")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                if let suggested = viewModel.suggestedFormula,
                   suggested != viewModel.selectedFormula {
                    Button {
                        viewModel.useSuggestedFormula()
                    } label: {
                        Text("Use \(suggested.name)")
                            .font(.caption)
                            .foregroundStyle(.cyan)
                    }
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(OneRepMaxFormula.allCases) { formula in
                        formulaChip(formula)
                    }
                }
            }
        }
    }
    
    private func formulaChip(_ formula: OneRepMaxFormula) -> some View {
        HStack(spacing: 4) {
            Button {
                viewModel.selectedFormula = formula
            } label: {
                Text(formula.name)
                    .font(.subheadline)
                    .fontWeight(viewModel.selectedFormula == formula ? .semibold : .regular)
                    .foregroundStyle(viewModel.selectedFormula == formula ? .white : .secondary)
            }
            
            // Info button (only for selected formula)
            if viewModel.selectedFormula == formula {
                Button {
                    viewModel.showFormulaInfo()
                } label: {
                    Image(systemName: "info.circle")
                        .font(.caption)
                        .foregroundStyle(.cyan)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            viewModel.selectedFormula == formula
                ? Color.cyan.opacity(0.3)
                : Color.white.opacity(0.05)
        )
        .clipShape(Capsule())
    }
    
    // MARK: - Result Section
    
    private func resultSection(oneRepMax: Double) -> some View {
        VStack(spacing: 8) {
            Text("Estimated 1RM")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            // Primary result in KG
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(oneRepMax.weightFormatted)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.cyan)
                
                Text("kg")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            
            // Secondary result in LB
            if let lbFormatted = viewModel.oneRepMaxInLb {
                Text(lbFormatted)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            // Formula indicator
            Text("Using \(viewModel.selectedFormula.name)")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .glassCard()
    }
    
    // MARK: - Percentage Table (3x4 Grid)
    
    private var percentageTableSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Training Zones")
                .font(.headline)
                .foregroundStyle(.white)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(viewModel.percentageTable, id: \.percentage) { item in
                    percentageCell(
                        percentage: item.percentage,
                        weight: item.weight,
                        reps: item.estimatedReps
                    )
                }
            }
        }
        .padding()
        .glassCard()
    }
    
    private func percentageCell(percentage: Int, weight: Double, reps: Int) -> some View {
        VStack(spacing: 4) {
            Text("\(percentage)%")
                .font(.caption)
                .foregroundStyle(.cyan)
            
            Text(weight.weightFormattedClean)
                .font(.title3.monospacedDigit())
                .fontWeight(.medium)
                .foregroundStyle(.white)
            
            Text(reps == 1 ? "1 rep" : "~\(reps) reps")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    OneRepMaxView()
}
