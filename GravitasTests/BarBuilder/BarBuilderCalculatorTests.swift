// MARK: - BarBuilderCalculatorTests.swift

import XCTest
@testable import Gravitas

final class BarBuilderCalculatorTests: XCTestCase {
    
    // MARK: - Total Calculation Tests
    
    func testCalculateTotal_olympicBarOnly() {
        let result = BarBuilderCalculator.calculateTotal(
            barbell: .olympic,
            platesPerSide: []
        )
        XCTAssertEqual(result.totalKg, 20.0)
        XCTAssertEqual(result.totalLb, 44.0924, accuracy: 0.01)
    }
    
    func testCalculateTotal_olympicBarWith20kgPlates() {
        let result = BarBuilderCalculator.calculateTotal(
            barbell: .olympic,
            platesPerSide: [.kg20, .kg20] // 40kg per side
        )
        // 20kg bar + (40kg × 2 sides) = 100kg
        XCTAssertEqual(result.totalKg, 100.0)
    }
    
    func testCalculateTotal_singlePlate() {
        let result = BarBuilderCalculator.calculateTotal(
            barbell: .olympic,
            platesPerSide: [.kg25]
        )
        // 20kg bar + (25kg × 2 sides) = 70kg
        XCTAssertEqual(result.totalKg, 70.0)
    }
    
    func testCalculateTotal_mixedPlates() {
        let result = BarBuilderCalculator.calculateTotal(
            barbell: .olympic,
            platesPerSide: [.kg20, .kg10, .kg5, .kg2_5]
        )
        // 20kg bar + (37.5kg × 2 sides) = 95kg
        XCTAssertEqual(result.totalKg, 95.0)
    }
    
    func testCalculateTotal_mixedUnits() {
        // Olympic bar (20kg) + 45lb plates
        let result = BarBuilderCalculator.calculateTotal(
            barbell: .olympic,
            platesPerSide: [.lb45]
        )
        // 20kg + (45lb × 2) = 20 + 40.82 = 60.82kg
        XCTAssertEqual(result.totalKg, 60.82, accuracy: 0.1)
    }
    
    func testFormattedTotal() {
        let result = BarBuilderCalculator.calculateTotal(
            barbell: .olympic,
            platesPerSide: [.kg20, .kg20]
        )
        XCTAssertTrue(result.formattedTotal.contains("100"))
        XCTAssertTrue(result.formattedTotal.contains("kg"))
        XCTAssertTrue(result.formattedTotal.contains("lbs"))
    }
    
    // MARK: - Plate Recommendation Tests
    
    func testRecommendPlates_exactMatch() {
        let recommendations = BarBuilderCalculator.recommendPlates(
            targetWeight: 100,
            targetUnit: .kilograms,
            barbell: .olympic,
            availablePlates: Plate.standardKgPlates
        )
        
        XCTAssertNotNil(recommendations)
        
        // 100kg - 20kg bar = 80kg plates = 40kg per side
        let totalPerSide = recommendations?.reduce(0.0) {
            $0 + ($1.plate.weightInKg * Double($1.countPerSide))
        }
        XCTAssertEqual(totalPerSide, 40.0, accuracy: 0.01)
    }
    
    func testRecommendPlates_targetLessThanBar_returnsNil() {
        let recommendations = BarBuilderCalculator.recommendPlates(
            targetWeight: 15, // Less than 20kg bar
            targetUnit: .kilograms,
            barbell: .olympic,
            availablePlates: Plate.standardKgPlates
        )
        XCTAssertNil(recommendations)
    }
    
    func testRecommendPlates_impossibleWeight_returnsNil() {
        let recommendations = BarBuilderCalculator.recommendPlates(
            targetWeight: 21.3, // Not achievable with standard plates
            targetUnit: .kilograms,
            barbell: .olympic,
            availablePlates: Plate.standardKgPlates
        )
        XCTAssertNil(recommendations)
    }
    
    func testRecommendPlates_barWeightOnly() {
        let recommendations = BarBuilderCalculator.recommendPlates(
            targetWeight: 20,
            targetUnit: .kilograms,
            barbell: .olympic,
            availablePlates: Plate.standardKgPlates
        )
        
        XCTAssertNotNil(recommendations)
        XCTAssertTrue(recommendations?.isEmpty == true)
    }
}
