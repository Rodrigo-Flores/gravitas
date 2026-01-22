 // MARK: - HealthKitService.swift

import Foundation
import HealthKit
import Combine

/// Service for reading body weight from Apple Health
@MainActor
final class HealthKitService {
    private let healthStore = HKHealthStore()
    
    var latestWeight: Double?
    var weightDate: Date?
    var authorizationStatus: HKAuthorizationStatus = .notDetermined
    
    private let bodyMassType = HKQuantityType(.bodyMass)
    
    // MARK: - Initialization
    
    init() {}
    
    // MARK: - Authorization
    
    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitError.notAvailable
        }
        
        try await healthStore.requestAuthorization(
            toShare: [],
            read: [bodyMassType]
        )
        
        authorizationStatus = healthStore.authorizationStatus(for: bodyMassType)
    }
    
    // MARK: - Fetch Latest Weight
    
    func fetchLatestWeight() async throws {
        let sortDescriptor = NSSortDescriptor(
            key: HKSampleSortIdentifierEndDate,
            ascending: false
        )
        
        let samples = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKSample], Error>) in
            let query = HKSampleQuery(
                sampleType: bodyMassType,
                predicate: nil,
                limit: 1,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: samples ?? [])
                }
            }
            healthStore.execute(query)
        }
        
        guard let sample = samples.first as? HKQuantitySample else { return }
        
        let weightKg = sample.quantity.doubleValue(for: .gramUnit(with: .kilo))
        self.latestWeight = weightKg
        self.weightDate = sample.endDate
    }
}

// MARK: - HealthKitError

enum HealthKitError: LocalizedError {
    case notAvailable
    case notAuthorized
    
    var errorDescription: String? {
        switch self {
        case .notAvailable: return "Health data is not available on this device"
        case .notAuthorized: return "Health access not authorized"
        }
    }
}
