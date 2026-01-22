// MARK: - BarBuilderView.swift

import SwiftUI

struct BarBuilderView: View {
    @State private var viewModel = BarBuilderViewModel()
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Mode Selector
                    modeSelector
                    
                    // Barbell Selector
                    barbellSelector
                    
                    // Custom bar input sheet
                    if viewModel.showingCustomBarInput {
                        customBarInputSection
                    }
                    
                    // Mode-specific content
                    switch viewModel.mode {
                    case .playground:
                        playgroundContent
                    case .recommend:
                        recommendContent
                    }
                    
                    // Total Display
                    totalDisplay
                }
                .padding()
            }
            .navigationTitle(String(localized: "barBuilder.title"))
            .background(Color.black)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.mode)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.platesPerSide.count)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.showingCustomBarInput)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isInputFocused = false
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    // MARK: - Mode Selector
    
    private var modeSelector: some View {
        HStack(spacing: 0) {
            ForEach(BarBuilderMode.allCases) { mode in
                Button {
                    viewModel.mode = mode
                } label: {
                    Text(mode.title)
                        .font(.subheadline)
                        .fontWeight(viewModel.mode == mode ? .semibold : .regular)
                        .foregroundStyle(viewModel.mode == mode ? .white : .secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            viewModel.mode == mode
                                ? Color.cyan.opacity(0.3)
                                : Color.clear
                        )
                }
            }
        }
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Barbell Selector
    
    private var barbellSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Barbell")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.availableBarbells) { barbell in
                        barbellChip(barbell)
                    }
                    
                    // Custom bar button
                    customBarButton
                }
            }
        }
    }
    
    private func barbellChip(_ barbell: Barbell) -> some View {
        Button {
            viewModel.selectPresetBar(barbell)
        } label: {
            VStack(spacing: 4) {
                Text(barbell.name)
                    .font(.caption)
                    .lineLimit(1)
                Text(barbell.displayWeight)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                viewModel.selectedBarbell.id == barbell.id && !viewModel.selectedBarbell.isCustom
                    ? Color.cyan.opacity(0.3)
                    : Color.white.opacity(0.05)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .foregroundStyle(viewModel.selectedBarbell.id == barbell.id ? .white : .secondary)
    }
    
    private var customBarButton: some View {
        Button {
            viewModel.showCustomBarInput()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "plus")
                    .font(.caption)
                Text("Custom")
                    .font(.caption2)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                viewModel.selectedBarbell.isCustom
                    ? Color.cyan.opacity(0.3)
                    : Color.white.opacity(0.05)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .foregroundStyle(viewModel.selectedBarbell.isCustom ? .white : .secondary)
    }
    
    // MARK: - Custom Bar Input
    
    private var customBarInputSection: some View {
        VStack(spacing: 12) {
            Text("Custom Bar Weight")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 12) {
                TextField("0", text: $viewModel.customBarWeightInput)
                    .keyboardType(.decimalPad)
                    .font(.title3.monospacedDigit())
                    .multilineTextAlignment(.center)
                    .focused($isInputFocused)
                    .padding()
                    .glassBackground()
                
                Picker("Unit", selection: $viewModel.customBarUnit) {
                    Text("KG").tag(WeightUnit.kilograms)
                    Text("LB").tag(WeightUnit.pounds)
                }
                .pickerStyle(.segmented)
                .frame(width: 100)
            }
            
            HStack(spacing: 12) {
                Button("Cancel") {
                    viewModel.cancelCustomBar()
                }
                .buttonStyle(.secondary)
                
                Button("Apply") {
                    viewModel.applyCustomBar()
                }
                .buttonStyle(.primary)
            }
        }
        .padding()
        .glassCard()
    }
    
    // MARK: - Playground Content
    
    private var playgroundContent: some View {
        VStack(spacing: 16) {
            // Current plates display
            if !viewModel.platesPerSide.isEmpty {
                currentPlatesView
            }
            
            // Plate picker
            platePicker
        }
    }
    
    private var currentPlatesView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Plates per side")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Button {
                    viewModel.clearPlates()
                } label: {
                    Text("Clear")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(viewModel.platesPerSide.enumerated()), id: \.offset) { index, plate in
                        plateTag(plate, index: index)
                    }
                }
            }
        }
        .padding()
        .glassCard()
    }
    
    private func plateTag(_ plate: Plate, index: Int) -> some View {
        Button {
            viewModel.removePlate(at: index)
        } label: {
            HStack(spacing: 4) {
                Circle()
                    .fill(plate.color.swiftUIColor)
                    .frame(width: 8, height: 8)
                Text("\(plate.displayWeight) \(plate.unit.symbol)")
                    .font(.caption)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.1))
            .clipShape(Capsule())
        }
        .foregroundStyle(.white)
    }
    
    private var platePicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Add plates")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Button {
                    viewModel.toggleUnit()
                } label: {
                    Text(viewModel.displayUnit == .kilograms ? "KG" : "LB")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.cyan)
                }
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(viewModel.availablePlates) { plate in
                    plateButton(plate)
                }
            }
        }
    }
    
    private func plateButton(_ plate: Plate) -> some View {
        Button {
            viewModel.addPlate(plate)
        } label: {
            VStack(spacing: 4) {
                Circle()
                    .fill(plate.color.swiftUIColor)
                    .frame(width: 24, height: 24)
                Text(plate.displayWeight)
                    .font(.subheadline.monospacedDigit())
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .foregroundStyle(.white)
    }
    
    // MARK: - Recommend Content
    
    private var recommendContent: some View {
        VStack(spacing: 16) {
            // Target weight input
            HStack {
                TextField("Target weight", text: $viewModel.targetWeightInput)
                    .keyboardType(.decimalPad)
                    .font(.title2.monospacedDigit())
                    .multilineTextAlignment(.center)
                    .focused($isInputFocused)
                
                Button {
                    viewModel.toggleUnit()
                } label: {
                    Text(viewModel.displayUnit.symbol)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(.cyan)
                }
            }
            .padding()
            .glassBackground()
            
            // Recommendations
            if let recs = viewModel.recommendations {
                recommendationsView(recs)
            } else if viewModel.targetWeight != nil {
                Text("Cannot achieve exact weight with available plates")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
    }
    
    private func recommendationsView(_ recommendations: [PlateRecommendation]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Load per side")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            ForEach(recommendations) { rec in
                HStack {
                    Circle()
                        .fill(rec.plate.color.swiftUIColor)
                        .frame(width: 12, height: 12)
                    
                    Text("\(rec.plate.displayWeight) \(rec.plate.unit.symbol)")
                        .font(.subheadline)
                    
                    Spacer()
                    
                    Text("× \(rec.countPerSide)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            
            Button {
                viewModel.applyRecommendations()
            } label: {
                Text("Apply to Playground")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.cyan.opacity(0.3))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .foregroundStyle(.white)
        }
        .padding()
        .glassCard()
    }
    
    // MARK: - Total Display
    
    private var totalDisplay: some View {
        VStack(spacing: 8) {
            Text("Total Weight")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Text(viewModel.totalWeightFormatted)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.cyan)
            
            // Show current bar
            Text(viewModel.selectedBarbell.isCustom 
                ? "Custom bar: \(viewModel.selectedBarbell.displayWeight)"
                : viewModel.selectedBarbell.name)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .glassCard()
    }
}

#Preview {
    BarBuilderView()
}
