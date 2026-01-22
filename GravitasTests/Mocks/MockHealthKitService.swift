// MARK: - MockHealthKitService.swift

import Foundation
@testable import Gravitas

/// Mock HealthKit service for testing
@MainActor
final class MockHealthKitService: HealthKitService {
    var mockWeight: Double?
    var mockDate: Date?
    var shouldThrowError: Bool = false
    
    override func requestAuthorization() async throws {
        if shouldThrowError {
            throw HealthKitError.notAvailable
        }
        // Do nothing in mock
    }
    
    override func fetchLatestWeight() async throws {
        if shouldThrowError {
            throw HealthKitError.notAvailable
        }
        latestWeight = mockWeight
        weightDate = mockDate
    }
}
