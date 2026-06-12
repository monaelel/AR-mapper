import Foundation

/// Represents a user in the app (admin or regular user)
struct User: Codable {
    let username: String
    let password: String
    var points: Int
    var postedPhotoIds: [String] // Array of Experience IDs
    var collectedPhotoIds: [String] // Array of Experience IDs in user's collection
    let isAdmin: Bool
    let createdAt: Date
    
    init(username: String, password: String, isAdmin: Bool = false) {
        self.username = username
        self.password = password
        self.points = 0
        self.postedPhotoIds = []
        self.collectedPhotoIds = []
        self.isAdmin = isAdmin
        self.createdAt = Date()
    }
    
    /// Check if user has already collected a specific photo
    func hasCollected(photoId: String) -> Bool {
        return collectedPhotoIds.contains(photoId)
    }
    
    /// Check if user posted a specific photo
    func hasPosted(photoId: String) -> Bool {
        return postedPhotoIds.contains(photoId)
    }
}
