// MARK: - BarBuilderViewModel.swift

import SwiftUI
import Observation

/// Modes for the Bar Builder
enum BarBuilderMode: String, CaseIterable, Identifiable {
    case recommend
    case playground
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .recommend: return String(localized: "barBuilder.mode.recommend")
        case .playground: return String(localized: "barBuilder.mode.playground")
        }
    }
}

@Observable
final class BarBuilderViewModel {
    // MARK: - Properties
    
    var mode: BarBuilderMode = .playground
    var selectedBarbell: Barbell = .olympic
    var displayUnit: WeightUnit = .kilograms
    
    // Playground mode: plates added per side
    var platesPerSide: [Plate] = []
    
    // Recommend mode: target weight input
    var targetWeightInput: String = ""
    
    // Custom bar
    var showingCustomBarInput: Bool = false
    var customBarWeightInput: String = ""
    var customBarUnit: WeightUnit = .kilograms
    
    // MARK: - Computed Properties
    
    var availableBarbells: [Barbell] {
        Barbell.presets
    }
    
    var availablePlates: [Plate] {
        displayUnit == .kilograms ? Plate.standardKgPlates : Plate.standardLbPlates
    }
    
    var targetWeight: Double? {
        Double(targetWeightInput)
    }
    
    var currentResult: BarBuilderResult {
        BarBuilderCalculator.calculateTotal(
            barbell: selectedBarbell,
            platesPerSide: platesPerSide
        )
    }
    
    var totalWeightFormatted: String {
        currentResult.formattedTotal
    }
    
    var recommendations: [PlateRecommendation]? {
        guard let target = targetWeight, target > 0 else { return nil }
        return BarBuilderCalculator.recommendPlates(
            targetWeight: target,
            targetUnit: displayUnit,
            barbell: selectedBarbell,
            availablePlates: availablePlates
        )
    }
    
    var canAchieveTarget: Bool {
        recommendations != nil
    }
    
    // MARK: - Actions
    
    func addPlate(_ plate: Plate) {
        platesPerSide.append(plate)
    }
    
    func removePlate(at index: Int) {
        guard platesPerSide.indices.contains(index) else { return }
        platesPerSide.remove(at: index)
    }
    
    func removeLastPlate() {
        guard !platesPerSide.isEmpty else { return }
        platesPerSide.removeLast()
    }
    
    func clearPlates() {
        platesPerSide.removeAll()
    }
    
    func toggleUnit() {
        displayUnit = displayUnit == .kilograms ? .pounds : .kilograms
    }
    
    func applyRecommendations() {
        guard let recs = recommendations else { return }
        platesPerSide.removeAll()
        for rec in recs {
            for _ in 0..<rec.countPerSide {
                platesPerSide.append(rec.plate)
            }
        }
        mode = .playground
    }
    
    func selectPresetBar(_ barbell: Barbell) {
        selectedBarbell = barbell
        showingCustomBarInput = false
    }
    
    func showCustomBarInput() {
        showingCustomBarInput = true
        customBarWeightInput = ""
    }
    
    func applyCustomBar() {
        guard let weight = Double(customBarWeightInput), weight > 0 else { return }
        selectedBarbell = Barbell.custom(weight: weight, unit: customBarUnit)
        showingCustomBarInput = false
    }
    
    func cancelCustomBar() {
        showingCustomBarInput = false
        customBarWeightInput = ""
    }
}
