// MARK: - OneRepMaxFormula.swift

import Foundation

/// Represents a 1RM calculation formula
enum OneRepMaxFormula: String, CaseIterable, Identifiable, Sendable {
    case epley
    case brzycki
    case lombardi
    case oconner
    case wathan
    
    var id: String { rawValue }
    
    var name: String {
        switch self {
        case .epley: return "Epley"
        case .brzycki: return "Brzycki"
        case .lombardi: return "Lombardi"
        case .oconner: return "O'Conner"
        case .wathan: return "Wathan"
        }
    }
    
    /// Recommended rep range for this formula's accuracy
    var optimalRepRange: ClosedRange<Int> {
        switch self {
        case .epley: return 1...10
        case .brzycki: return 1...10
        case .lombardi: return 1...10
        case .oconner: return 1...10
        case .wathan: return 1...15
        }
    }
    
    /// Calculate 1RM using this formula
    /// - Parameters:
    ///   - weight: Weight lifted
    ///   - reps: Number of repetitions performed
    /// - Returns: Estimated 1RM
    func calculate(weight: Double, reps: Int) -> Double {
        guard reps > 0 else { return weight }
        guard reps > 1 else { return weight } // 1 rep = actual 1RM
        
        let r = Double(reps)
        
        switch self {
        case .epley:
            // 1RM = w(1 + r/30)
            return weight * (1 + r / 30)
            
        case .brzycki:
            // 1RM = w × 36/(37 - r)
            guard reps < 37 else { return weight }
            return weight * (36 / (37 - r))
            
        case .lombardi:
            // 1RM = w × r^0.1
            return weight * pow(r, 0.1)
            
        case .oconner:
            // 1RM = w(1 + r/40)
            return weight * (1 + r / 40)
            
        case .wathan:
            // 1RM = 100 × w / (48.8 + 53.8 × e^(-0.075 × r))
            let exponent = -0.075 * r
            return 100 * weight / (48.8 + 53.8 * exp(exponent))
        }
    }
}

// MARK: - OneRepMaxCalculator

/// Calculator for 1RM with automatic formula selection
enum OneRepMaxCalculator {
    /// Maximum reps considered accurate
    static let maxAccurateReps = 12
    
    /// Calculate 1RM with a specific formula
    static func calculate(weight: Double, reps: Int, formula: OneRepMaxFormula) -> Double {
        formula.calculate(weight: weight, reps: reps)
    }
    
    /// Suggest the best formula based on rep count
    static func suggestedFormula(for reps: Int) -> OneRepMaxFormula {
        switch reps {
        case 1...6:
            return .brzycki // Most accurate for low reps
        case 7...10:
            return .epley   // Good for moderate reps
        case 11...15:
            return .wathan  // Better for higher reps
        default:
            return .wathan  // Fallback for very high reps
        }
    }
    
    /// Check if rep count may produce imprecise results
    static func isRepCountImprecise(_ reps: Int) -> Bool {
        reps > maxAccurateReps
    }
    
    /// Estimate reps for a given percentage of 1RM (using Epley inverse)
    static func estimatedReps(forPercentage percentage: Int) -> Int {
        guard percentage < 100 && percentage > 0 else { return 1 }
        // From Epley: 1RM = w(1 + r/30), solving for r when w = percentage% of 1RM
        // r = 30 × (100/percentage - 1)
        let reps = 30.0 * (100.0 / Double(percentage) - 1.0)
        return max(1, Int(round(reps)))
    }
    
    /// Generate percentage table from a 1RM value with estimated reps
    static func percentageTable(from oneRepMax: Double) -> [(percentage: Int, weight: Double, estimatedReps: Int)] {
        // 12 cells for 3x4 grid: 100% down to 45%
        let percentages = [100, 95, 90, 85, 80, 75, 70, 65, 60, 55, 50, 45]
        return percentages.map { percentage in
            let weight = oneRepMax * Double(percentage) / 100
            let reps = estimatedReps(forPercentage: percentage)
            return (percentage, weight, reps)
        }
    }
    
    /// Find which percentage zone the current lift falls into
    static func currentZone(weight: Double, reps: Int, oneRepMax: Double) -> Int? {
        guard oneRepMax > 0 else { return nil }
        let percentage = Int(round(weight / oneRepMax * 100))
        return min(100, max(0, percentage))
    }
}
