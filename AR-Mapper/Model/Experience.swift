import CoreLocation
import Foundation

struct Experience: Codable {
    let id: UUID
    let title: String
    let description: String
    let latitude: Double
    let longitude: Double
    var imageName: String? // Filename of the locally stored image
    let createdAt: Date
    let authorUsername: String // Username of who posted this photo
    var photoSpotId: UUID? // ID of PhotoSpot if posted within a spot
    let expirationDate: Date // When this photo will be removed from spots (but stays in collections)
    let cameraHeading: Double? // Device heading when photo was captured (degrees, 0-360)
    
    var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    /// Check if this photo has expired (should be removed from spots)
    var isExpired: Bool {
        return Date() > expirationDate
    }
    
    init(id: UUID = UUID(), title: String, description: String, latitude: Double, longitude: Double, imageName: String? = nil, authorUsername: String, photoSpotId: UUID? = nil, cameraHeading: Double? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.latitude = latitude
        self.longitude = longitude
        self.imageName = imageName
        self.createdAt = Date()
        self.authorUsername = authorUsername
        self.photoSpotId = photoSpotId
        self.expirationDate = Date().addingTimeInterval(TimeInterval(Constants.photoExpirationDays * 24 * 60 * 60))
        self.cameraHeading = cameraHeading
    }
}
