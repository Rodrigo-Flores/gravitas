// MARK: - OneRepMaxFormulaTests.swift

import XCTest
@testable import Gravitas

final class OneRepMaxFormulaTests: XCTestCase {
    
    // MARK: - Epley Formula: 1RM = w(1 + r/30)
    
    func testEpleyFormula_100kgFor5Reps() {
        let result = OneRepMaxCalculator.calculate(
            weight: 100,
            reps: 5,
            formula: .epley
        )
        // 100 × (1 + 5/30) = 100 × 1.1667 = 116.67
        XCTAssertEqual(result, 116.67, accuracy: 0.01)
    }
    
    func testEpleyFormula_singleRep_returnsWeight() {
        let result = OneRepMaxCalculator.calculate(
            weight: 100,
            reps: 1,
            formula: .epley
        )
        // 1 rep = actual 1RM
        XCTAssertEqual(result, 100, accuracy: 0.01)
    }
    
    func testEpleyFormula_zeroReps_returnsWeight() {
        let result = OneRepMaxCalculator.calculate(
            weight: 100,
            reps: 0,
            formula: .epley
        )
        XCTAssertEqual(result, 100, accuracy: 0.01)
    }
    
    // MARK: - Brzycki Formula: 1RM = w × 36/(37 - r)
    
    func testBrzyckiFormula_100kgFor5Reps() {
        let result = OneRepMaxCalculator.calculate(
            weight: 100,
            reps: 5,
            formula: .brzycki
        )
        // 100 × 36/(37-5) = 100 × 36/32 = 112.5
        XCTAssertEqual(result, 112.5, accuracy: 0.01)
    }
    
    func testBrzyckiFormula_10Reps() {
        let result = OneRepMaxCalculator.calculate(
            weight: 80,
            reps: 10,
            formula: .brzycki
        )
        // 80 × 36/(37-10) = 80 × 36/27 = 106.67
        XCTAssertEqual(result, 106.67, accuracy: 0.01)
    }
    
    // MARK: - Lombardi Formula: 1RM = w × r^0.1
    
    func testLombardiFormula_100kgFor5Reps() {
        let result = OneRepMaxCalculator.calculate(
            weight: 100,
            reps: 5,
            formula: .lombardi
        )
        // 100 × 5^0.1 = 100 × 1.175 = 117.5
        XCTAssertEqual(result, 117.46, accuracy: 0.1)
    }
    
    // MARK: - O'Conner Formula: 1RM = w(1 + r/40)
    
    func testOConnerFormula_100kgFor5Reps() {
        let result = OneRepMaxCalculator.calculate(
            weight: 100,
            reps: 5,
            formula: .oconner
        )
        // 100 × (1 + 5/40) = 100 × 1.125 = 112.5
        XCTAssertEqual(result, 112.5, accuracy: 0.01)
    }
    
    // MARK: - Formula Suggestion
    
    func testSuggestedFormula_lowReps() {
        let suggested = OneRepMaxCalculator.suggestedFormula(for: 3)
        XCTAssertEqual(suggested, .brzycki)
    }
    
    func testSuggestedFormula_moderateReps() {
        let suggested = OneRepMaxCalculator.suggestedFormula(for: 8)
        XCTAssertEqual(suggested, .epley)
    }
    
    // MARK: - Percentage Table
    
    func testPercentageTable_generatesCorrectValues() {
        let table = OneRepMaxCalculator.percentageTable(from: 100)
        
        XCTAssertEqual(table.count, 11)
        XCTAssertEqual(table.first?.percentage, 100)
        XCTAssertEqual(table.first?.weight, 100)
        XCTAssertEqual(table.last?.percentage, 50)
        XCTAssertEqual(table.last?.weight, 50)
    }
}
