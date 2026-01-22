// MARK: - Plate.swift

import Foundation
import SwiftUI

/// Represents a weight plate
struct Plate: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let weight: Double
    let unit: WeightUnit
    let color: PlateColor
    
    init(id: UUID = UUID(), weight: Double, unit: WeightUnit = .kilograms, color: PlateColor? = nil) {
        self.id = id
        self.weight = weight
        self.unit = unit
        self.color = color ?? PlateColor.forWeight(weight, unit: unit)
    }
    
    /// Weight normalized to kilograms
    var weightInKg: Double {
        unit.convert(weight, to: .kilograms)
    }
    
    /// Weight normalized to pounds
    var weightInLb: Double {
        unit.convert(weight, to: .pounds)
    }
    
    /// Display weight with clean formatting
    var displayWeight: String {
        weight.weightFormattedClean
    }
    
    // MARK: - Standard Plates (KG)
    
    static let kg25 = Plate(weight: 25, unit: .kilograms)
    static let kg20 = Plate(weight: 20, unit: .kilograms)
    static let kg15 = Plate(weight: 15, unit: .kilograms)
    static let kg10 = Plate(weight: 10, unit: .kilograms)
    static let kg5 = Plate(weight: 5, unit: .kilograms)
    static let kg2_5 = Plate(weight: 2.5, unit: .kilograms)
    static let kg1_25 = Plate(weight: 1.25, unit: .kilograms)
    
    static let standardKgPlates: [Plate] = [
        .kg25, .kg20, .kg15, .kg10, .kg5, .kg2_5, .kg1_25
    ]
    
    // MARK: - Standard Plates (LB)
    
    static let lb55 = Plate(weight: 55, unit: .pounds, color: .red)
    static let lb45 = Plate(weight: 45, unit: .pounds)
    static let lb35 = Plate(weight: 35, unit: .pounds)
    static let lb25 = Plate(weight: 25, unit: .pounds)
    static let lb10 = Plate(weight: 10, unit: .pounds)
    static let lb5 = Plate(weight: 5, unit: .pounds)
    static let lb2_5 = Plate(weight: 2.5, unit: .pounds)
    
    static let standardLbPlates: [Plate] = [
        .lb55, .lb45, .lb35, .lb25, .lb10, .lb5, .lb2_5
    ]
}

// MARK: - PlateColor

/// Olympic plate colors
enum PlateColor: String, Codable, Sendable {
    case red        // 25kg / 55lb
    case blue       // 20kg / 45lb
    case yellow     // 15kg / 35lb
    case green      // 10kg / 25lb
    case white      // 5kg
    case black      // 2.5kg, 1.25kg
    case silver     // Small change plates
    
    var swiftUIColor: Color {
        switch self {
        case .red: return Color(red: 0.8, green: 0.1, blue: 0.1)
        case .blue: return Color(red: 0.1, green: 0.3, blue: 0.8)
        case .yellow: return Color(red: 0.9, green: 0.75, blue: 0.1)
        case .green: return Color(red: 0.2, green: 0.7, blue: 0.3)
        case .white: return Color.white
        case .black: return Color(white: 0.2)
        case .silver: return Color(white: 0.6)
        }
    }
    
    static func forWeight(_ weight: Double, unit: WeightUnit) -> PlateColor {
        let kgWeight = unit.convert(weight, to: .kilograms)
        
        switch kgWeight {
        case 25...: return .red
        case 20..<25: return .blue
        case 15..<20: return .yellow
        case 10..<15: return .green
        case 5..<10: return .white
        case 2..<5: return .black
        default: return .silver
        }
    }
}
