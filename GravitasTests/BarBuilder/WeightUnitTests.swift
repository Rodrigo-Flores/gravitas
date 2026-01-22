// MARK: - WeightUnitTests.swift

import XCTest
@testable import Gravitas

final class WeightUnitTests: XCTestCase {
    
    func testKgToLb_conversion() {
        let kg = 100.0
        let lb = WeightUnit.kilograms.convert(kg, to: .pounds)
        XCTAssertEqual(lb, 220.462, accuracy: 0.001)
    }
    
    func testLbToKg_conversion() {
        let lb = 225.0
        let kg = WeightUnit.pounds.convert(lb, to: .kilograms)
        XCTAssertEqual(kg, 102.058, accuracy: 0.001)
    }
    
    func testSameUnit_noConversion() {
        let value = 100.0
        let result = WeightUnit.kilograms.convert(value, to: .kilograms)
        XCTAssertEqual(result, value)
    }
    
    func testRoundTrip_preservesPrecision() {
        let original = 100.0
        let converted = WeightUnit.kilograms.convert(original, to: .pounds)
        let backToKg = WeightUnit.pounds.convert(converted, to: .kilograms)
        XCTAssertEqual(original, backToKg, accuracy: 0.0001)
    }
    
    func testSymbol() {
        XCTAssertEqual(WeightUnit.kilograms.symbol, "kg")
        XCTAssertEqual(WeightUnit.pounds.symbol, "lbs")
    }
}
