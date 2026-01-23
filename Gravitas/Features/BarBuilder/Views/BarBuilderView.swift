// MARK: - BarBuilderView.swift

import SwiftUI

struct BarBuilderView: View {
    @State private var viewModel = BarBuilderViewModel()
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    modeSelector
                    barbellSelector
                    
                    if viewModel.showingCustomBarInput {
                        customBarInputSection
                    }
                    
                    inventoryToggleSection
                    
                    switch viewModel.mode {
                    case .playground:
                        playgroundContent
                    case .recommend:
                        recommendContent
                    }
                    
                    totalDisplay
                    
                    if viewModel.mode == .recommend && viewModel.targetWeight != nil {
                        warmupSection
                    }
                }
                .padding()
            }
            .navigationTitle(String(localized: "barBuilder.title"))
            .background(Color.black)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.mode)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.platesPerSide.count)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.showingCustomBarInput)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.showingInventoryToggles)
            .animation(.easeInOut(duration: Constants.animationDuration), value: viewModel.showingWarmup)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isInputFocused = false
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 8)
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
    
    // MARK: - Inventory Toggle Section
    
    private var inventoryToggleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                viewModel.toggleInventorySection()
            } label: {
                HStack {
                    Text("Available Plates")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    Image(systemName: viewModel.showingInventoryToggles ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            if viewModel.showingInventoryToggles {
                // Unit tabs for inventory display
                HStack(spacing: 0) {
                    inventoryUnitTab(.kilograms)
                    inventoryUnitTab(.pounds)
                }
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(viewModel.platesForInventoryDisplay) { plate in
                        plateToggle(plate)
                    }
                }
            }
        }
        .padding()
        .glassCard()
    }
    
    private func inventoryUnitTab(_ unit: WeightUnit) -> some View {
        Button {
            viewModel.inventoryDisplayUnit = unit
        } label: {
            Text(unit == .kilograms ? "KG" : "LB")
                .font(.caption)
                .fontWeight(viewModel.inventoryDisplayUnit == unit ? .bold : .regular)
                .foregroundStyle(viewModel.inventoryDisplayUnit == unit ? .white : .secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    viewModel.inventoryDisplayUnit == unit
                        ? Color.cyan.opacity(0.3)
                        : Color.clear
                )
        }
    }
    
    private func plateToggle(_ plate: Plate) -> some View {
        let isEnabled = viewModel.isPlateEnabled(plate)
        
        return Button {
            viewModel.togglePlateEnabled(plate)
        } label: {
            VStack(spacing: 4) {
                Circle()
                    .fill(plate.color.swiftUIColor)
                    .frame(width: 20, height: 20)
                    // Accessibility: grayscale + opacity for inactive
                    .grayscale(isEnabled ? 0.0 : 1.0)
                    .opacity(isEnabled ? 1.0 : 0.3)
                
                Text(plate.displayWeight)
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(isEnabled ? .white : .secondary)
                    .opacity(isEnabled ? 1.0 : 0.5)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isEnabled ? Color.white.opacity(0.05) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isEnabled ? Color.clear : Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }
    
    // MARK: - Playground Content
    
    private var playgroundContent: some View {
        VStack(spacing: 16) {
            if !viewModel.platesPerSide.isEmpty {
                currentPlatesView
            }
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
                Text("\(plate.displayWeight)\(plate.unit.symbol)")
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
                ForEach(viewModel.enabledPlatesForAdd) { plate in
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
            
            if let smart = viewModel.smartRecommendations {
                smartRecommendationsView(smart)
            }
        }
    }
    
    private func smartRecommendationsView(_ result: SmartPlateResult) -> some View {
        VStack(spacing: 16) {
            if let exact = result.exact {
                exactMatchView(exact)
            } else if result.needsAlternatives {
                alternativesView(floor: result.floor, ceiling: result.ceiling)
            } else {
                Text("Cannot calculate with available plates")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private func exactMatchView(_ recommendations: [PlateRecommendation]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("Exact match")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            ForEach(recommendations) { rec in
                plateRecommendationRow(rec)
            }
            
            Button {
                viewModel.applyRecommendations(recommendations)
            } label: {
                Text("Apply to Playground")
            }
            .buttonStyle(.primary)
        }
        .padding()
        .glassCard()
    }
    
    private func alternativesView(floor: PlateAlternative?, ceiling: PlateAlternative?) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.yellow)
                Text("Exact weight not possible")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            if let floor = floor {
                alternativeCard(
                    title: "Floor",
                    subtitle: floor.differenceFormatted,
                    weight: floor.formattedWeight,
                    recommendations: floor.recommendations,
                    color: .orange
                )
            }
            
            if let ceiling = ceiling {
                alternativeCard(
                    title: "Ceiling",
                    subtitle: ceiling.differenceFormatted,
                    weight: ceiling.formattedWeight,
                    recommendations: ceiling.recommendations,
                    color: .blue
                )
            }
        }
        .padding()
        .glassCard()
    }
    
    private func alternativeCard(
        title: String,
        subtitle: String,
        weight: String,
        recommendations: [PlateRecommendation],
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(color)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Text(weight)
                    .font(.subheadline)
                    .fontWeight(.bold)
            }
            
            ForEach(recommendations) { rec in
                plateRecommendationRow(rec)
            }
            
            Button {
                viewModel.applyRecommendations(recommendations)
            } label: {
                Text("Use \(title)")
                    .font(.caption)
            }
            .buttonStyle(.secondary)
        }
        .padding()
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    private func plateRecommendationRow(_ rec: PlateRecommendation) -> some View {
        HStack {
            Circle()
                .fill(rec.plate.color.swiftUIColor)
                .frame(width: 10, height: 10)
            
            // Include unit in display
            Text("\(rec.plate.displayWeight)\(rec.plate.unit.symbol)")
                .font(.caption)
            
            Spacer()
            
            Text("x \(rec.countPerSide)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Warm-up Section
    
    private var warmupSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                viewModel.toggleWarmup()
            } label: {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("Warm-up Plan")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Image(systemName: viewModel.showingWarmup ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.white)
            
            if viewModel.showingWarmup {
                ForEach(viewModel.warmupSets) { set in
                    warmupSetRow(set)
                }
            }
        }
        .padding()
        .glassCard()
    }
    
    private func warmupSetRow(_ set: WarmupSet) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(set.percentage == 0 ? "Bar" : "\(set.percentage)%")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.cyan)
                    .frame(width: 40, alignment: .leading)
                
                Text(set.formattedWeight)
                    .font(.subheadline.monospacedDigit())
                    .fontWeight(.medium)
                
                Spacer()
                
                Text(set.rpeLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            if let recs = set.recommendations, !recs.isEmpty {
                HStack(spacing: 6) {
                    ForEach(recs) { rec in
                        HStack(spacing: 2) {
                            Circle()
                                .fill(rec.plate.color.swiftUIColor)
                                .frame(width: 6, height: 6)
                            // Include unit in warm-up display
                            Text("\(rec.plate.displayWeight)\(rec.plate.unit.symbol) x\(rec.countPerSide)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 6))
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
