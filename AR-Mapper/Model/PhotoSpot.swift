import CoreLocation
import Foundation
import UIKit

/// Represents a designated photo spot where users can post and collect photos for bonus points
struct PhotoSpot: Codable {
    let id: UUID
    let name: String
    let latitude: Double
    let longitude: Double
    let radius: Double
    let createdBy: String // Username of admin who created this spot
    let createdAt: Date
    
    var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    init(id: UUID = UUID(), name: String, latitude: Double, longitude: Double, radius: Double = Constants.photoSpotRadius, createdBy: String) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.createdBy = createdBy
        self.createdAt = Date()
    }
}

/// Rarity level for a photo spot based on crowd density
enum SpotRarity {
    case rare       // ≤10 photos
    case uncommon   // 11-29 photos
    case common     // 30-49 photos
    case crowded    // ≥50 photos
    
    var color: UIColor {
        switch self {
        case .rare: return Constants.Colors.rare
        case .uncommon: return Constants.Colors.uncommon
        case .common: return Constants.Colors.common
        case .crowded: return Constants.Colors.crowded
        }
    }
    
    var points: Int {
        switch self {
        case .rare: return Constants.Points.rare
        case .uncommon: return Constants.Points.uncommon
        case .common: return Constants.Points.common
        case .crowded: return Constants.Points.crowded
        }
    }
    
    var displayName: String {
        switch self {
        case .rare: return "Rare"
        case .uncommon: return "Uncommon"
        case .common: return "Common"
        case .crowded: return "Crowded"
        }
    }
    
    /// Calculate rarity based on photo count at a spot
    static func calculate(from photoCount: Int) -> SpotRarity {
        if photoCount <= Constants.RarityThresholds.rare {
            return .rare
        } else if photoCount <= Constants.RarityThresholds.uncommon {
            return .uncommon
        } else if photoCount <= Constants.RarityThresholds.common {
            return .common
        } else {
            return .crowded
        }
    }
}
