// MARK: - BodyWeightManager.swift

import Foundation
import Observation

/// Manages body weight from Apple Health with optional temporary override
@Observable
@MainActor
final class BodyWeightManager {
    private var healthService: HealthKitService?
    
    /// Weight from Apple Health (read-only)
    private(set) var healthWeight: Double?
    private(set) var healthWeightDate: Date?
    
    /// Temporary override weight (user-defined, not persisted)
    var temporaryOverride: Double?
    
    /// Whether override is currently active
    var isOverrideActive: Bool {
        temporaryOverride != nil
    }
    
    /// Current effective weight (override if set, otherwise health)
    var currentWeight: Double? {
        temporaryOverride ?? healthWeight
    }
    
    /// Source description for UI
    var sourceDescription: String {
        if temporaryOverride != nil {
            return String(localized: "bodyWeight.source.temporary")
        }
        return String(localized: "bodyWeight.source.health")
    }
    
    /// Formatted weight display
    var formattedWeight: String? {
        guard let weight = currentWeight else { return nil }
        return "\(weight.weightFormatted) kg"
    }
    
    // MARK: - Initialization
    
    init() {
        // Health service will be created lazily when needed
    }
    
    // MARK: - Actions
    
    func requestHealthAccess() async throws {
        if healthService == nil {
            healthService = HealthKitService()
        }
        try await healthService?.requestAuthorization()
    }
    
    func refreshFromHealth() async throws {
        if healthService == nil {
            healthService = HealthKitService()
        }
        try await healthService?.fetchLatestWeight()
        healthWeight = healthService?.latestWeight
        healthWeightDate = healthService?.weightDate
    }
    
    /// Set temporary override for testing different body weights
    /// Pass nil to clear and revert to Health data
    func setTemporaryWeight(_ weight: Double?) {
        temporaryOverride = weight
    }
    
    func clearOverride() {
        temporaryOverride = nil
    }
}
