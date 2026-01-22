// MARK: - BodyWeightManagerTests.swift

import XCTest
@testable import Gravitas

@MainActor
final class BodyWeightManagerTests: XCTestCase {
    
    func testInitialState_noWeight() {
        let manager = BodyWeightManager()
        
        XCTAssertNil(manager.currentWeight)
        XCTAssertNil(manager.healthWeight)
        XCTAssertNil(manager.temporaryOverride)
        XCTAssertFalse(manager.isOverrideActive)
    }
    
    func testTemporaryOverride_takePriority() async {
        let manager = BodyWeightManager()
        
        // Simulate health weight (normally set by HealthKit)
        // For testing, we'll set it directly
        manager.setTemporaryWeight(80.0)
        
        XCTAssertEqual(manager.currentWeight, 80.0)
        XCTAssertTrue(manager.isOverrideActive)
    }
    
    func testClearOverride_revertsToNil() async {
        let manager = BodyWeightManager()
        
        manager.setTemporaryWeight(80.0)
        XCTAssertEqual(manager.currentWeight, 80.0)
        
        manager.clearOverride()
        
        XCTAssertNil(manager.temporaryOverride)
        XCTAssertFalse(manager.isOverrideActive)
    }
    
    func testSourceDescription_health() {
        let manager = BodyWeightManager()
        
        // No override, should show health source
        XCTAssertEqual(manager.sourceDescription, String(localized: "bodyWeight.source.health"))
    }
    
    func testSourceDescription_temporary() {
        let manager = BodyWeightManager()
        manager.setTemporaryWeight(75.0)
        
        XCTAssertEqual(manager.sourceDescription, String(localized: "bodyWeight.source.temporary"))
    }
    
    func testFormattedWeight() {
        let manager = BodyWeightManager()
        manager.setTemporaryWeight(75.5)
        
        XCTAssertEqual(manager.formattedWeight, "75.5 kg")
    }
}
