// MARK: - BarBuilderCalculator.swift

import Foundation

/// Result of a bar weight calculation
struct BarBuilderResult: Sendable, Equatable {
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
struct PlateRecommendation: Identifiable, Sendable, Equatable {
    let id: UUID
    let plate: Plate
    let countPerSide: Int
    
    init(plate: Plate, countPerSide: Int) {
        self.id = UUID()
        self.plate = plate
        self.countPerSide = countPerSide
    }
    
    var totalCount: Int { countPerSide * 2 }
    
    static func == (lhs: PlateRecommendation, rhs: PlateRecommendation) -> Bool {
        lhs.plate == rhs.plate && lhs.countPerSide == rhs.countPerSide
    }
}

/// Result when exact weight is not possible - provides floor and ceiling alternatives
struct SmartPlateResult: Sendable {
    let exact: [PlateRecommendation]?
    let floor: PlateAlternative?
    let ceiling: PlateAlternative?
    
    var hasExact: Bool { exact != nil }
    var needsAlternatives: Bool { exact == nil && (floor != nil || ceiling != nil) }
}

/// An alternative plate combination
struct PlateAlternative: Identifiable, Sendable {
    let id = UUID()
    let totalWeightKg: Double
    let recommendations: [PlateRecommendation]
    let difference: Double // Positive = over target, Negative = under target
    
    var formattedWeight: String {
        "\(totalWeightKg.weightFormatted) kg"
    }
    
    var differenceFormatted: String {
        let sign = difference >= 0 ? "+" : ""
        return "\(sign)\(difference.weightFormatted) kg"
    }
}

/// Warm-up set for approach series
struct WarmupSet: Identifiable, Sendable {
    let id = UUID()
    let percentage: Int
    let weightKg: Double
    let rpeLabel: String
    let recommendations: [PlateRecommendation]?
    
    var formattedWeight: String {
        "\(weightKg.weightFormatted) kg"
    }
}

/// Calculator for bar weight and plate recommendations
enum BarBuilderCalculator {
    
    // MARK: - Total Weight Calculation
    
    /// Calculates total weight from barbell and plates (handles mixed units)
    static func calculateTotal(
        barbell: Barbell,
        platesPerSide: [Plate]
    ) -> BarBuilderResult {
        let barbellKg = barbell.weightInKg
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
    
    // MARK: - Smart Plate Recommendation (Floor/Ceiling)
    
    /// Recommends plates with floor/ceiling alternatives if exact match not possible
    static func smartRecommendPlates(
        targetWeight: Double,
        targetUnit: WeightUnit,
        barbell: Barbell,
        availablePlates: [Plate]
    ) -> SmartPlateResult {
        let targetKg = targetUnit.convert(targetWeight, to: .kilograms)
        
        // Try exact match first
        if let exact = recommendPlatesInternal(
            targetKg: targetKg,
            barbell: barbell,
            availablePlates: availablePlates
        ) {
            return SmartPlateResult(exact: exact.recommendations, floor: nil, ceiling: nil)
        }
        
        // Find floor (closest below)
        let floor = findClosestBelow(
            targetKg: targetKg,
            barbell: barbell,
            availablePlates: availablePlates
        )
        
        // Find ceiling (closest above)
        let ceiling = findClosestAbove(
            targetKg: targetKg,
            barbell: barbell,
            availablePlates: availablePlates
        )
        
        return SmartPlateResult(exact: nil, floor: floor, ceiling: ceiling)
    }
    
    /// Original exact-match recommendation (kept for compatibility)
    static func recommendPlates(
        targetWeight: Double,
        targetUnit: WeightUnit,
        barbell: Barbell,
        availablePlates: [Plate],
        inventory: [Plate: Int]? = nil
    ) -> [PlateRecommendation]? {
        let targetKg = targetUnit.convert(targetWeight, to: .kilograms)
        return recommendPlatesInternal(targetKg: targetKg, barbell: barbell, availablePlates: availablePlates)?.recommendations
    }
    
    // MARK: - Warm-up Generator
    
    /// Generates warm-up sets based on target weight
    static func generateWarmup(
        targetWeight: Double,
        targetUnit: WeightUnit,
        barbell: Barbell,
        availablePlates: [Plate]
    ) -> [WarmupSet] {
        let targetKg = targetUnit.convert(targetWeight, to: .kilograms)
        let barbellKg = barbell.weightInKg
        
        let warmupPercentages: [(percentage: Int, rpe: String)] = [
            (0, "Empty Bar"),
            (50, "RPE 3 - Very Easy"),
            (70, "RPE 5 - Easy"),
            (90, "RPE 7 - Approach")
        ]
        
        return warmupPercentages.map { item in
            let weightKg: Double
            if item.percentage == 0 {
                weightKg = barbellKg
            } else {
                weightKg = targetKg * Double(item.percentage) / 100
            }
            
            // Get plate recommendations for this weight
            let recs = recommendPlatesInternal(
                targetKg: weightKg,
                barbell: barbell,
                availablePlates: availablePlates
            )?.recommendations
            
            // If exact not possible, find floor
            let finalRecs: [PlateRecommendation]?
            if recs == nil && item.percentage > 0 {
                finalRecs = findClosestBelow(
                    targetKg: weightKg,
                    barbell: barbell,
                    availablePlates: availablePlates
                )?.recommendations
            } else {
                finalRecs = recs
            }
            
            // Calculate actual weight from recommendations
            let actualWeight: Double
            if let finalRecs = finalRecs {
                let platesKg = finalRecs.reduce(0.0) { $0 + $1.plate.weightInKg * Double($1.countPerSide) * 2 }
                actualWeight = barbellKg + platesKg
            } else {
                actualWeight = barbellKg
            }
            
            return WarmupSet(
                percentage: item.percentage,
                weightKg: actualWeight,
                rpeLabel: item.rpe,
                recommendations: finalRecs
            )
        }
    }
    
    // MARK: - Private Helpers
    
    private struct InternalResult {
        let recommendations: [PlateRecommendation]
        let achievedKg: Double
    }
    
    private static func recommendPlatesInternal(
        targetKg: Double,
        barbell: Barbell,
        availablePlates: [Plate]
    ) -> InternalResult? {
        let barbellKg = barbell.weightInKg
        let neededPlatesKg = targetKg - barbellKg
        
        guard neededPlatesKg >= 0 else { return nil }
        
        let neededPerSideKg = neededPlatesKg / 2
        
        var recommendations: [PlateRecommendation] = []
        var remainingKg = neededPerSideKg
        
        let sortedPlates = availablePlates.sorted { $0.weightInKg > $1.weightInKg }
        
        for plate in sortedPlates {
            guard remainingKg > 0 else { break }
            
            let plateKg = plate.weightInKg
            guard plateKg <= remainingKg else { continue }
            
            let countNeeded = Int(remainingKg / plateKg)
            
            if countNeeded > 0 {
                recommendations.append(PlateRecommendation(
                    plate: plate,
                    countPerSide: countNeeded
                ))
                remainingKg -= Double(countNeeded) * plateKg
            }
        }
        
        guard abs(remainingKg) < Constants.weightTolerance else {
            return nil
        }
        
        let achievedPerSide = recommendations.reduce(0.0) { $0 + $1.plate.weightInKg * Double($1.countPerSide) }
        let achievedKg = barbellKg + achievedPerSide * 2
        
        return InternalResult(recommendations: recommendations, achievedKg: achievedKg)
    }
    
    private static func findClosestBelow(
        targetKg: Double,
        barbell: Barbell,
        availablePlates: [Plate]
    ) -> PlateAlternative? {
        let barbellKg = barbell.weightInKg
        let sortedPlates = availablePlates.sorted { $0.weightInKg > $1.weightInKg }
        
        // Greedy approach: fill as much as we can without going over
        var recommendations: [PlateRecommendation] = []
        var remainingKg = (targetKg - barbellKg) / 2
        
        for plate in sortedPlates {
            guard remainingKg > 0 else { break }
            
            let plateKg = plate.weightInKg
            let countNeeded = Int(remainingKg / plateKg)
            
            if countNeeded > 0 {
                recommendations.append(PlateRecommendation(
                    plate: plate,
                    countPerSide: countNeeded
                ))
                remainingKg -= Double(countNeeded) * plateKg
            }
        }
        
        guard !recommendations.isEmpty else {
            // Only bar
            return PlateAlternative(
                totalWeightKg: barbellKg,
                recommendations: [],
                difference: barbellKg - targetKg
            )
        }
        
        let achievedPerSide = recommendations.reduce(0.0) { $0 + $1.plate.weightInKg * Double($1.countPerSide) }
        let totalKg = barbellKg + achievedPerSide * 2
        
        return PlateAlternative(
            totalWeightKg: totalKg,
            recommendations: recommendations,
            difference: totalKg - targetKg
        )
    }
    
    private static func findClosestAbove(
        targetKg: Double,
        barbell: Barbell,
        availablePlates: [Plate]
    ) -> PlateAlternative? {
        let barbellKg = barbell.weightInKg
        let sortedPlates = availablePlates.sorted { $0.weightInKg > $1.weightInKg }
        let smallestPlate = sortedPlates.last
        
        guard let smallest = smallestPlate else { return nil }
        
        // Start with floor, then add smallest plate to go over
        guard let floor = findClosestBelow(targetKg: targetKg, barbell: barbell, availablePlates: availablePlates) else {
            return nil
        }
        
        // If floor is already at or above target, no ceiling needed
        if floor.totalWeightKg >= targetKg - Constants.weightTolerance {
            return nil
        }
        
        // Add one more of the smallest plate to each side
        var newRecs = floor.recommendations
        
        if let existingIndex = newRecs.firstIndex(where: { $0.plate == smallest }) {
            let existing = newRecs[existingIndex]
            newRecs[existingIndex] = PlateRecommendation(
                plate: smallest,
                countPerSide: existing.countPerSide + 1
            )
        } else {
            newRecs.append(PlateRecommendation(plate: smallest, countPerSide: 1))
        }
        
        let achievedPerSide = newRecs.reduce(0.0) { $0 + $1.plate.weightInKg * Double($1.countPerSide) }
        let totalKg = barbellKg + achievedPerSide * 2
        
        return PlateAlternative(
            totalWeightKg: totalKg,
            recommendations: newRecs,
            difference: totalKg - targetKg
        )
    }
}
