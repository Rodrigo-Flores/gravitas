// MARK: - BarBuilderCalculator.swift

import Foundation

/// Result of a bar weight calculation
struct BarBuilderResult: Sendable {
    let totalKg: Double
    let totalLb: Double
    let barbellWeight: Double
    let platesWeight: Double
    let unit: WeightUnit
    
    var formattedTotal: String {
        let kgStr = totalKg.weightFormatted
        let lbStr = totalLb.weightFormatted
        return "\(kgStr) kg / \(lbStr) lbs"
    }
}

/// Recommendation for plate selection
struct PlateRecommendation: Identifiable, Sendable {
    let id = UUID()
    let plate: Plate
    let countPerSide: Int
    
    var totalCount: Int { countPerSide * 2 }
}

/// Calculator for bar weight and plate recommendations
enum BarBuilderCalculator {
    
    // MARK: - Total Weight Calculation
    
    /// Calculates total weight from barbell and plates (handles mixed units)
    /// - Parameters:
    ///   - barbell: The selected barbell
    ///   - platesPerSide: Array of plates on one side (will be doubled)
    /// - Returns: BarBuilderResult with normalized weights
    static func calculateTotal(
        barbell: Barbell,
        platesPerSide: [Plate]
    ) -> BarBuilderResult {
        // Normalize everything to kg first
        let barbellKg = barbell.weightInKg
        
        // Sum plates (one side only, then double)
        let platesKgOneSide = platesPerSide.reduce(0.0) { $0 + $1.weightInKg }
        let totalPlatesKg = platesKgOneSide * 2
        
        let totalKg = barbellKg + totalPlatesKg
        let totalLb = WeightUnit.kilograms.convert(totalKg, to: .pounds)
        
        return BarBuilderResult(
            totalKg: totalKg,
            totalLb: totalLb,
            barbellWeight: barbellKg,
            platesWeight: totalPlatesKg,
            unit: .kilograms
        )
    }
    
    // MARK: - Plate Recommendation
    
    /// Recommends plates to achieve target weight
    /// - Parameters:
    ///   - targetWeight: Desired total weight
    ///   - targetUnit: Unit of target weight
    ///   - barbell: Selected barbell
    ///   - availablePlates: Plates in inventory (sorted descending by weight)
    ///   - inventory: Optional inventory constraints [Plate: maxCount]
    /// - Returns: Array of plate recommendations, or nil if impossible
    static func recommendPlates(
        targetWeight: Double,
        targetUnit: WeightUnit,
        barbell: Barbell,
        availablePlates: [Plate],
        inventory: [Plate: Int]? = nil
    ) -> [PlateRecommendation]? {
        // Convert target to kg
        let targetKg = targetUnit.convert(targetWeight, to: .kilograms)
        let barbellKg = barbell.weightInKg
        
        // Weight needed from plates (both sides total)
        let neededPlatesKg = targetKg - barbellKg
        
        guard neededPlatesKg >= 0 else { return nil }
        
        // Weight needed per side
        let neededPerSideKg = neededPlatesKg / 2
        
        // Greedy algorithm: use largest plates first
        var recommendations: [PlateRecommendation] = []
        var remainingKg = neededPerSideKg
        
        // Sort plates by weight descending
        let sortedPlates = availablePlates.sorted { $0.weightInKg > $1.weightInKg }
        
        for plate in sortedPlates {
            guard remainingKg > 0 else { break }
            
            let plateKg = plate.weightInKg
            guard plateKg <= remainingKg else { continue }
            
            // Calculate how many we need
            var countNeeded = Int(remainingKg / plateKg)
            
            // Check inventory constraints
            if let maxAvailable = inventory?[plate] {
                // Available per side is half of total (rounded down)
                let maxPerSide = maxAvailable / 2
                countNeeded = min(countNeeded, maxPerSide)
            }
            
            if countNeeded > 0 {
                recommendations.append(PlateRecommendation(
                    plate: plate,
                    countPerSide: countNeeded
                ))
                remainingKg -= Double(countNeeded) * plateKg
            }
        }
        
        // Check if we achieved exact weight (within tolerance)
        guard abs(remainingKg) < Constants.weightTolerance else {
            return nil // Cannot achieve exact weight with available plates
        }
        
        return recommendations
    }
}
