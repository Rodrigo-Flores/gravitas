// MARK: - WeightUnit.swift

import Foundation

/// Represents weight measurement units with conversion capabilities
enum WeightUnit: String, Codable, CaseIterable, Identifiable, Sendable {
    case kilograms = "kg"
    case pounds = "lbs"
    
    var id: String { rawValue }
    
    var symbol: String { rawValue }
    
    /// Conversion ratio: 1 kg = 2.20462 lbs
    static let kgToLbRatio: Double = 2.20462
    
    /// Convert a value from this unit to the target unit
    /// - Parameters:
    ///   - value: The value to convert
    ///   - target: The target unit
    /// - Returns: The converted value
    func convert(_ value: Double, to target: WeightUnit) -> Double {
        if self == target { return value }
        
        switch (self, target) {
        case (.kilograms, .pounds):
            return value * Self.kgToLbRatio
        case (.pounds, .kilograms):
            return value / Self.kgToLbRatio
        default:
            return value
        }
    }
}
