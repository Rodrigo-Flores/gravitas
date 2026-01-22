// MARK: - Double+Formatting.swift

import Foundation

extension Double {
    /// Format as weight with 1 decimal place
    var weightFormatted: String {
        String(format: "%.1f", self)
    }
    
    /// Format as weight with no decimal if whole number
    var weightFormattedClean: String {
        if self.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", self)
        }
        return String(format: "%.1f", self)
    }
    
    /// Format as percentage
    var percentageFormatted: String {
        String(format: "%.0f%%", self)
    }
}
