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

/// Manages plate inventory toggles with AppStorage persistence
/// Stores both KG and LB plates independently
@Observable
final class PlateInventoryManager {
    private let kgKey = "enabledKgPlates"
    private let lbKey = "enabledLbPlates"
    
    private var enabledKgPlateWeights: Set<Double>
    private var enabledLbPlateWeights: Set<Double>
    
    init() {
        if let kgString = UserDefaults.standard.string(forKey: kgKey) {
            enabledKgPlateWeights = Set(kgString.split(separator: ",").compactMap { Double($0) })
        } else {
            enabledKgPlateWeights = Set(Plate.standardKgPlates.map { $0.weight })
        }
        
        if let lbString = UserDefaults.standard.string(forKey: lbKey) {
            enabledLbPlateWeights = Set(lbString.split(separator: ",").compactMap { Double($0) })
        } else {
            enabledLbPlateWeights = Set(Plate.standardLbPlates.map { $0.weight })
        }
    }
    
    func isEnabled(_ plate: Plate) -> Bool {
        if plate.unit == .kilograms {
            return enabledKgPlateWeights.contains(plate.weight)
        } else {
            return enabledLbPlateWeights.contains(plate.weight)
        }
    }
    
    func toggle(_ plate: Plate) {
        if plate.unit == .kilograms {
            if enabledKgPlateWeights.contains(plate.weight) {
                enabledKgPlateWeights.remove(plate.weight)
            } else {
                enabledKgPlateWeights.insert(plate.weight)
            }
            save(enabledKgPlateWeights, forKey: kgKey)
        } else {
            if enabledLbPlateWeights.contains(plate.weight) {
                enabledLbPlateWeights.remove(plate.weight)
            } else {
                enabledLbPlateWeights.insert(plate.weight)
            }
            save(enabledLbPlateWeights, forKey: lbKey)
        }
    }
    
    /// Returns plates for display (filtered by unit)
    func platesForDisplay(unit: WeightUnit) -> [Plate] {
        unit == .kilograms ? Plate.standardKgPlates : Plate.standardLbPlates
    }
    
    /// Returns ALL enabled plates (both KG and LB) for calculations
    /// This ensures mixed-unit inventory works correctly
    func allEnabledPlates() -> [Plate] {
        var result: [Plate] = []
        
        // Add enabled KG plates
        for plate in Plate.standardKgPlates {
            if enabledKgPlateWeights.contains(plate.weight) {
                result.append(plate)
            }
        }
        
        // Add enabled LB plates
        for plate in Plate.standardLbPlates {
            if enabledLbPlateWeights.contains(plate.weight) {
                result.append(plate)
            }
        }
        
        return result
    }
    
    /// Returns enabled plates filtered by specific unit (for playground add)
    func enabledPlates(for unit: WeightUnit) -> [Plate] {
        let allPlates = unit == .kilograms ? Plate.standardKgPlates : Plate.standardLbPlates
        return allPlates.filter { isEnabled($0) }
    }
    
    private func save(_ weights: Set<Double>, forKey key: String) {
        let string = weights.map { String($0) }.joined(separator: ",")
        UserDefaults.standard.set(string, forKey: key)
    }
}

@Observable
final class BarBuilderViewModel {
    // MARK: - Properties
    
    var mode: BarBuilderMode = .playground
    var selectedBarbell: Barbell = .olympic
    var displayUnit: WeightUnit = .kilograms
    
    let inventoryManager = PlateInventoryManager()
    
    var platesPerSide: [Plate] = []
    var targetWeightInput: String = ""
    
    var showingCustomBarInput: Bool = false
    var customBarWeightInput: String = ""
    var customBarUnit: WeightUnit = .kilograms
    
    var showingWarmup: Bool = false
    var showingInventoryToggles: Bool = false
    
    // Track which unit set is being displayed in inventory section
    var inventoryDisplayUnit: WeightUnit = .kilograms
    
    // MARK: - Computed Properties
    
    var availableBarbells: [Barbell] {
        Barbell.presets
    }
    
    /// Plates to display in inventory toggles (filtered by inventoryDisplayUnit)
    var platesForInventoryDisplay: [Plate] {
        inventoryManager.platesForDisplay(unit: inventoryDisplayUnit)
    }
    
    /// Plates for adding in playground (filtered by displayUnit, only enabled)
    var enabledPlatesForAdd: [Plate] {
        inventoryManager.enabledPlates(for: displayUnit)
    }
    
    /// ALL enabled plates for calculations (both KG and LB)
    var allEnabledPlatesForCalculation: [Plate] {
        inventoryManager.allEnabledPlates()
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
    
    /// Smart recommendations using ALL enabled plates (mixed units)
    var smartRecommendations: SmartPlateResult? {
        guard let target = targetWeight, target > 0 else { return nil }
        return BarBuilderCalculator.smartRecommendPlates(
            targetWeight: target,
            targetUnit: displayUnit,
            barbell: selectedBarbell,
            availablePlates: allEnabledPlatesForCalculation
        )
    }
    
    var warmupSets: [WarmupSet] {
        guard let target = targetWeight, target > 0 else { return [] }
        return BarBuilderCalculator.generateWarmup(
            targetWeight: target,
            targetUnit: displayUnit,
            barbell: selectedBarbell,
            availablePlates: allEnabledPlatesForCalculation
        )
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
    
    func toggleInventoryDisplayUnit() {
        inventoryDisplayUnit = inventoryDisplayUnit == .kilograms ? .pounds : .kilograms
    }
    
    func togglePlateEnabled(_ plate: Plate) {
        inventoryManager.toggle(plate)
    }
    
    func isPlateEnabled(_ plate: Plate) -> Bool {
        inventoryManager.isEnabled(plate)
    }
    
    func applyRecommendations(_ recommendations: [PlateRecommendation]) {
        platesPerSide.removeAll()
        for rec in recommendations {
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
    
    func toggleWarmup() {
        showingWarmup.toggle()
    }
    
    func toggleInventorySection() {
        showingInventoryToggles.toggle()
    }
}
