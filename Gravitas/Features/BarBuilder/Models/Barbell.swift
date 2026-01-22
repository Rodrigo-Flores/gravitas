// MARK: - Barbell.swift

import Foundation

/// Represents a barbell with weight and type
struct Barbell: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let name: String
    let weight: Double
    let unit: WeightUnit
    let isCustom: Bool
    
    init(id: UUID = UUID(), name: String, weight: Double, unit: WeightUnit = .kilograms, isCustom: Bool = false) {
        self.id = id
        self.name = name
        self.weight = weight
        self.unit = unit
        self.isCustom = isCustom
    }
    
    /// Create a custom barbell with user-specified weight
    static func custom(weight: Double, unit: WeightUnit) -> Barbell {
        Barbell(
            name: "Custom",
            weight: weight,
            unit: unit,
            isCustom: true
        )
    }
    
    /// Weight normalized to kilograms
    var weightInKg: Double {
        unit.convert(weight, to: .kilograms)
    }
    
    /// Weight normalized to pounds
    var weightInLb: Double {
        unit.convert(weight, to: .pounds)
    }
    
    /// Display string with unit
    var displayWeight: String {
        "\(weight.weightFormattedClean) \(unit.symbol)"
    }
    
    // MARK: - Presets
    
    static let olympic = Barbell(name: "Olympic", weight: 20, unit: .kilograms)
    static let womenOlympic = Barbell(name: "Women's Olympic", weight: 15, unit: .kilograms)
    static let ezCurl = Barbell(name: "EZ Curl", weight: 10, unit: .kilograms)
    static let wBar = Barbell(name: "W Bar", weight: 6, unit: .kilograms)
    static let trapBar = Barbell(name: "Trap Bar", weight: 25, unit: .kilograms)
    static let standardBar = Barbell(name: "Standard (45lb)", weight: 45, unit: .pounds)
    
    static let presets: [Barbell] = [
        .olympic,
        .womenOlympic,
        .ezCurl,
        .wBar,
        .trapBar,
        .standardBar
    ]
}
