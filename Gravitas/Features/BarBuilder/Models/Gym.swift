// MARK: - Gym.swift

import Foundation
import SwiftData

/// Represents a gym location with its equipment inventory.
/// Scalable to support additional gym-specific settings in the future.
@Model
final class Gym {
    var id: UUID
    var name: String
    var createdAt: Date
    var plateInventoryData: Data
    var barbellsData: Data
    
    init(name: String, plates: [Plate: Int] = [:], barbells: [Barbell] = Barbell.presets) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.plateInventoryData = (try? JSONEncoder().encode(
            plates.map { PlateCount(plate: $0.key, count: $0.value) }
        )) ?? Data()
        self.barbellsData = (try? JSONEncoder().encode(barbells)) ?? Data()
    }
    
    // MARK: - Computed Properties
    
    var plateInventory: [Plate: Int] {
        get {
            guard let decoded = try? JSONDecoder().decode([PlateCount].self, from: plateInventoryData) else {
                return [:]
            }
            return Dictionary(uniqueKeysWithValues: decoded.map { ($0.plate, $0.count) })
        }
        set {
            plateInventoryData = (try? JSONEncoder().encode(
                newValue.map { PlateCount(plate: $0.key, count: $0.value) }
            )) ?? Data()
        }
    }
    
    var barbells: [Barbell] {
        get {
            (try? JSONDecoder().decode([Barbell].self, from: barbellsData)) ?? []
        }
        set {
            barbellsData = (try? JSONEncoder().encode(newValue)) ?? Data()
        }
    }
}

// MARK: - Helper for encoding dictionary

private struct PlateCount: Codable {
    let plate: Plate
    let count: Int
}
