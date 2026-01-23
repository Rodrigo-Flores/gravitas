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
    
    // Formula info sheet
    var showingFormulaInfo: Bool = false
    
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
    
    /// Formula recommendation reason (localized)
    var formulaRecommendationReason: String {
        guard let reps = reps else {
            return String(localized: "formula.reason.default")
        }
        
        switch reps {
        case 1...6:
            return String(localized: "formula.reason.lowReps")
        case 7...10:
            return String(localized: "formula.reason.moderateReps")
        case 11...15:
            return String(localized: "formula.reason.highReps")
        default:
            return String(localized: "formula.reason.veryHighReps")
        }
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
    
    /// Toggle input unit WITHOUT converting existing value
    /// Just changes the semantic meaning of the number
    func toggleInputUnit() {
        inputUnit = inputUnit == .kilograms ? .pounds : .kilograms
    }
    
    func showFormulaInfo() {
        showingFormulaInfo = true
    }
}
