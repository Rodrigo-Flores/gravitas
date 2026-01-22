// MARK: - OneRepMaxViewModel.swift

import SwiftUI
import Observation

@Observable
final class OneRepMaxViewModel {
    // MARK: - Input Properties
    
    var weightInput: String = ""
    var repsInput: String = ""
    var selectedFormula: OneRepMaxFormula = .epley
    var inputUnit: WeightUnit = .kilograms
    
    // MARK: - Computed Properties
    
    var weight: Double? {
        Double(weightInput)
    }
    
    var reps: Int? {
        Int(repsInput)
    }
    
    /// Whether we can calculate (allows any positive values)
    var canCalculate: Bool {
        guard let weight = weight, let reps = reps else { return false }
        return weight > 0 && reps > 0
    }
    
    /// Warning for high rep counts
    var showImprecisionWarning: Bool {
        guard let reps = reps else { return false }
        return OneRepMaxCalculator.isRepCountImprecise(reps)
    }
    
    /// Weight normalized to kg for calculations
    private var weightInKg: Double? {
        guard let weight = weight else { return nil }
        return inputUnit.convert(weight, to: .kilograms)
    }
    
    var oneRepMax: Double? {
        guard let weightKg = weightInKg, let reps = reps, canCalculate else { return nil }
        return OneRepMaxCalculator.calculate(weight: weightKg, reps: reps, formula: selectedFormula)
    }
    
    var suggestedFormula: OneRepMaxFormula? {
        guard let reps = reps else { return nil }
        return OneRepMaxCalculator.suggestedFormula(for: reps)
    }
    
    var percentageTable: [(percentage: Int, weight: Double, estimatedReps: Int)] {
        guard let oneRepMax = oneRepMax else { return [] }
        return OneRepMaxCalculator.percentageTable(from: oneRepMax)
    }
    
    var oneRepMaxFormatted: String? {
        guard let oneRepMax = oneRepMax else { return nil }
        return "\(oneRepMax.weightFormatted) kg"
    }
    
    var oneRepMaxInLb: String? {
        guard let oneRepMax = oneRepMax else { return nil }
        let lb = WeightUnit.kilograms.convert(oneRepMax, to: .pounds)
        return "\(lb.weightFormatted) lbs"
    }
    
    /// Current position in training zones
    var currentZonePercentage: Int? {
        guard let weightKg = weightInKg, let reps = reps, let oneRepMax = oneRepMax else { return nil }
        return OneRepMaxCalculator.currentZone(weight: weightKg, reps: reps, oneRepMax: oneRepMax)
    }
    
    // MARK: - Actions
    
    func useSuggestedFormula() {
        if let suggested = suggestedFormula {
            selectedFormula = suggested
        }
    }
    
    func reset() {
        weightInput = ""
        repsInput = ""
    }
    
    /// Toggle input unit and convert existing value
    func toggleInputUnit() {
        guard let currentWeight = weight else {
            inputUnit = inputUnit == .kilograms ? .pounds : .kilograms
            return
        }
        
        let newUnit: WeightUnit = inputUnit == .kilograms ? .pounds : .kilograms
        let convertedValue = inputUnit.convert(currentWeight, to: newUnit)
        
        // Format with one decimal
        weightInput = String(format: "%.1f", convertedValue)
        inputUnit = newUnit
    }
}
