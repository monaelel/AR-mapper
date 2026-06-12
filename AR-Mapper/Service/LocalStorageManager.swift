import Foundation
import UIKit
import CoreLocation

/// Manages local storage of experiences using FileManager for images and UserDefaults for metadata
class LocalStorageManager {
    static let shared = LocalStorageManager()
    private init() {}
    
    // UserDefaults key for storing experience metadata
    private let experiencesKey = Constants.experiencesStorageKey
    
    // Directory for storing images
    private var imagesDirectory: URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imagesPath = documentsPath.appendingPathComponent(Constants.imagesDirectoryName, isDirectory: true)
        
        // Create directory if it doesn't exist
        if !FileManager.default.fileExists(atPath: imagesPath.path) {
            try? FileManager.default.createDirectory(at: imagesPath, withIntermediateDirectories: true, attributes: nil)
        }
        
        return imagesPath
    }
    
    // MARK: - Save Experience
    
    /// Saves an experience with its image to local storage
    /// - Parameters:
    ///   - experience: The experience to save
    ///   - imageData: The JPEG image data
    ///   - completion: Callback with success status
    func saveExperience(_ experience: Experience, imageData: Data, completion: @escaping (Bool) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            // 1. Save image to disk
            let imageFileName = "\(experience.id.uuidString).jpg"
            let imageURL = self.imagesDirectory.appendingPathComponent(imageFileName)
            
            do {
                try imageData.write(to: imageURL)
                print("✅ Image saved to: \(imageURL.path)")
            } catch {
                print("❌ Error saving image: \(error.localizedDescription)")
                DispatchQueue.main.async { completion(false) }
                return
            }
            
            // 2. Update experience with image filename
            var updatedExperience = experience
            updatedExperience.imageName = imageFileName
            
            // 3. Save experience metadata to UserDefaults
            var experiences = self.fetchAllExperiences()
            experiences.append(updatedExperience)
            
            do {
                let encoder = JSONEncoder()
                let data = try encoder.encode(experiences)
                UserDefaults.standard.set(data, forKey: self.experiencesKey)
                UserDefaults.standard.synchronize()
                
                // 4. Award points to user for posting photo
                let coordinate = CLLocationCoordinate2D(latitude: updatedExperience.latitude, longitude: updatedExperience.longitude)
                let pointsAwarded: Int
                
                // Check if posted in a Photo Spot
                if let photoSpot = self.findNearestPhotoSpot(to: coordinate) {
                    // Calculate rarity based on current photo count (before adding this one)
                    let photoCount = self.getPhotoCount(at: photoSpot.id)
                    let rarity = SpotRarity.calculate(from: photoCount)
                    pointsAwarded = rarity.points
                } else {
                    // Base points for posting outside a spot
                    pointsAwarded = Constants.basePhotoPoints
                }
                
                // Add photo to user's posted collection and award points
                let photoId = updatedExperience.id.uuidString
                _ = self.addPostedPhoto(username: updatedExperience.authorUsername, photoId: photoId, points: pointsAwarded)
                
                print("✅ Experience saved: \(updatedExperience.title) at (\(updatedExperience.latitude), \(updatedExperience.longitude))")
                DispatchQueue.main.async { completion(true) }
            } catch {
                print("❌ Error encoding experiences: \(error.localizedDescription)")
                DispatchQueue.main.async { completion(false) }
            }
        }
    }
    
    // MARK: - Fetch Experiences
    
    /// Fetches all saved experiences from local storage
    /// - Returns: Array of all experiences
    func fetchAllExperiences() -> [Experience] {
        guard let data = UserDefaults.standard.data(forKey: experiencesKey) else {
            print("ℹ️ No saved experiences found")
            return []
        }
        
        do {
            let decoder = JSONDecoder()
            let experiences = try decoder.decode([Experience].self, from: data)
            print("✅ Loaded \(experiences.count) experiences from storage")
            return experiences
        } catch {
            print("❌ Error decoding experiences: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Fetches experiences within a specified radius of a location
    /// - Parameters:
    ///   - location: The center location
    ///   - radiusInMeters: The search radius in meters
    /// - Returns: Array of nearby experiences
    func fetchNearbyExperiences(location: CLLocationCoordinate2D, radiusInMeters: Double = 500) -> [Experience] {
        let allExperiences = fetchAllExperiences()
        let userLocation = CLLocation(latitude: location.latitude, longitude: location.longitude)
        
        let nearbyExperiences = allExperiences.filter { experience in
            let experienceLocation = CLLocation(latitude: experience.latitude, longitude: experience.longitude)
            let distance = userLocation.distance(from: experienceLocation)
            return distance <= radiusInMeters
        }
        
        print("✅ Found \(nearbyExperiences.count) experiences within \(radiusInMeters)m")
        return nearbyExperiences
    }
    
    // MARK: - Load Image
    
    /// Loads an image for a given experience
    /// - Parameter experience: The experience whose image to load
    /// - Returns: The UIImage if found, nil otherwise
    func loadImage(for experience: Experience) -> UIImage? {
        guard let imageName = experience.imageName else {
            print("⚠️ No image name for experience: \(experience.title)")
            return nil
        }
        
        let imageURL = imagesDirectory.appendingPathComponent(imageName)
        
        guard let imageData = try? Data(contentsOf: imageURL),
              let image = UIImage(data: imageData) else {
            print("⚠️ Could not load image: \(imageName)")
            return nil
        }
        
        return image
    }
    
    // MARK: - Delete Experience
    
    /// Deletes an experience and its associated image
    /// - Parameter experienceId: The ID of the experience to delete
    /// - Returns: True if successful, false otherwise
    func deleteExperience(id experienceId: UUID) -> Bool {
        var experiences = fetchAllExperiences()
        
        // Find the experience to delete
        guard let index = experiences.firstIndex(where: { $0.id == experienceId }) else {
            print("⚠️ Experience not found: \(experienceId)")
            return false
        }
        
        let experience = experiences[index]
        
        // Delete image file if it exists
        if let imageName = experience.imageName {
            let imageURL = imagesDirectory.appendingPathComponent(imageName)
            try? FileManager.default.removeItem(at: imageURL)
            print("🗑️ Deleted image: \(imageName)")
        }
        
        // Remove from array
        experiences.remove(at: index)
        
        // Save updated array
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(experiences)
            UserDefaults.standard.set(data, forKey: experiencesKey)
            UserDefaults.standard.synchronize()
            print("✅ Experience deleted: \(experience.title)")
            return true
        } catch {
            print("❌ Error saving after deletion: \(error.localizedDescription)")
            return false
        }
    }
    

    
    // MARK: - Photo Spots Management
    
    /// Save a new photo spot
    func savePhotoSpot(_ spot: PhotoSpot) -> Bool {
        var spots = fetchAllPhotoSpots()
        spots.append(spot)
        
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(spots)
            UserDefaults.standard.set(data, forKey: Constants.photoSpotsStorageKey)
            UserDefaults.standard.synchronize()
            print("✅ Photo spot saved: \(spot.name)")
            return true
        } catch {
            print("❌ Error saving photo spot: \(error.localizedDescription)")
            return false
        }
    }
    
    /// Fetch all photo spots
    func fetchAllPhotoSpots() -> [PhotoSpot] {
        guard let data = UserDefaults.standard.data(forKey: Constants.photoSpotsStorageKey) else {
            return []
        }
        
        do {
            let decoder = JSONDecoder()
            let spots = try decoder.decode([PhotoSpot].self, from: data)
            return spots
        } catch {
            print("❌ Error decoding photo spots: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Delete a photo spot
    func deletePhotoSpot(id spotId: UUID) -> Bool {
        var spots = fetchAllPhotoSpots()
        
        guard let index = spots.firstIndex(where: { $0.id == spotId }) else {
            print("⚠️ Photo spot not found: \(spotId)")
            return false
        }
        
        let spot = spots[index]
        spots.remove(at: index)
        
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(spots)
            UserDefaults.standard.set(data, forKey: Constants.photoSpotsStorageKey)
            UserDefaults.standard.synchronize()
            print("✅ Photo spot deleted: \(spot.name)")
            return true
        } catch {
            print("❌ Error deleting photo spot: \(error.localizedDescription)")
            return false
        }
    }
    
    /// Find the nearest photo spot to a given location
    func findNearestPhotoSpot(to location: CLLocationCoordinate2D) -> PhotoSpot? {
        let spots = fetchAllPhotoSpots()
        let userLocation = CLLocation(latitude: location.latitude, longitude: location.longitude)
        
        var nearestSpot: PhotoSpot?
        var shortestDistance: CLLocationDistance = .infinity
        
        for spot in spots {
            let spotLocation = CLLocation(latitude: spot.latitude, longitude: spot.longitude)
            let distance = userLocation.distance(from: spotLocation)
            
            if distance < shortestDistance && distance <= spot.radius {
                shortestDistance = distance
                nearestSpot = spot
            }
        }
        
        return nearestSpot
    }
    
    /// Get count of photos at a specific photo spot
    func getPhotoCount(at spotId: UUID) -> Int {
        let experiences = fetchAllExperiences()
        return experiences.filter { $0.photoSpotId == spotId && !$0.isExpired }.count
    }
    
    /// Calculate rarity for a photo spot based on current photo count
    func calculateSpotRarity(spotId: UUID) -> SpotRarity {
        let photoCount = getPhotoCount(at: spotId)
        return SpotRarity.calculate(from: photoCount)
    }
    
    // MARK: - User Management
    
    /// Save or update a user
    func saveUser(_ user: User) -> Bool {
        var users = fetchAllUsers()
        
        // Remove existing user with same username if present
        users.removeAll { $0.username == user.username }
        users.append(user)
        
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(users)
            UserDefaults.standard.set(data, forKey: Constants.usersStorageKey)
            UserDefaults.standard.synchronize()
            print("✅ User saved: \(user.username)")
            return true
        } catch {
            print("❌ Error saving user: \(error.localizedDescription)")
            return false
        }
    }
    
    /// Fetch all users
    func fetchAllUsers() -> [User] {
        guard let data = UserDefaults.standard.data(forKey: Constants.usersStorageKey) else {
            return []
        }
        
        do {
            let decoder = JSONDecoder()
            let users = try decoder.decode([User].self, from: data)
            return users
        } catch {
            print("❌ Error decoding users: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Fetch a specific user by username
    func fetchUser(username: String) -> User? {
        let users = fetchAllUsers()
        return users.first { $0.username == username }
    }
    
    /// Authenticate a user
    func authenticateUser(username: String, password: String) -> User? {
        guard let user = fetchUser(username: username) else {
            print("⚠️ User not found: \(username)")
            return nil
        }
        
        guard user.password == password else {
            print("⚠️ Invalid password for user: \(username)")
            return nil
        }
        
        print("✅ User authenticated: \(username)")
        return user
    }
    
    /// Set current logged-in user
    func setCurrentUser(_ user: User) {
        UserDefaults.standard.set(user.username, forKey: Constants.currentUserKey)
        UserDefaults.standard.synchronize()
        print("✅ Current user set: \(user.username)")
    }
    
    /// Get current logged-in user
    func getCurrentUser() -> User? {
        guard let username = UserDefaults.standard.string(forKey: Constants.currentUserKey) else {
            return nil
        }
        return fetchUser(username: username)
    }
    
    /// Logout current user
    func logout() {
        UserDefaults.standard.removeObject(forKey: Constants.currentUserKey)
        UserDefaults.standard.synchronize()
        print("✅ User logged out")
    }
    
    /// Add a collected photo to user's collection
    func addCollectedPhoto(username: String, photoId: String, points: Int) -> Bool {
        guard var user = fetchUser(username: username) else {
            return false
        }
        
        // Check if already collected
        if user.hasCollected(photoId: photoId) {
            print("⚠️ Photo already collected by user: \(username)")
            return false
        }
        
        user.collectedPhotoIds.append(photoId)
        user.points += points
        
        let success = saveUser(user)
        if success {
            print("✅ Photo collected by \(username): +\(points) points")
        }
        return success
    }
    
    /// Add a posted photo to user's record
    func addPostedPhoto(username: String, photoId: String, points: Int) -> Bool {
        guard var user = fetchUser(username: username) else {
            return false
        }
        
        user.postedPhotoIds.append(photoId)
        user.points += points
        
        let success = saveUser(user)
        if success {
            print("✅ Photo posted by \(username): +\(points) points")
        }
        return success
    }
    
    /// Initialize default users (admin and testuser) if they don't exist
    func initializeDefaultUsers() {
        let users = fetchAllUsers()
        
        // Create admin if doesn't exist
        if !users.contains(where: { $0.username == Constants.Auth.adminUsername }) {
            let admin = User(username: Constants.Auth.adminUsername, password: Constants.Auth.adminPassword, isAdmin: true)
            _ = saveUser(admin)
            print("✅ Admin user created")
        }
        
        // Create testuser if doesn't exist
        if !users.contains(where: { $0.username == Constants.Auth.defaultTestUsername }) {
            let testUser = User(username: Constants.Auth.defaultTestUsername, password: Constants.Auth.defaultTestPassword, isAdmin: false)
            _ = saveUser(testUser)
            print("✅ Test user created")
        }
    }
    
    // MARK: - Photo Expiration
    
    /// Delete all expired photos from experiences (but keep in user collections)
    func deleteExpiredPhotos() {
        var experiences = fetchAllExperiences()
        let originalCount = experiences.count
        
        // Remove expired photos and their image files
        let expiredExperiences = experiences.filter { $0.isExpired }
        for experience in expiredExperiences {
            if let imageName = experience.imageName {
                let imageURL = imagesDirectory.appendingPathComponent(imageName)
                try? FileManager.default.removeItem(at: imageURL)
                print("🗑️ Deleted expired image: \(imageName)")
            }
        }
        
        // Keep only non-expired photos
        experiences.removeAll { $0.isExpired }
        
        // Save updated array
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(experiences)
            UserDefaults.standard.set(data, forKey: experiencesKey)
            UserDefaults.standard.synchronize()
            
            let deletedCount = originalCount - experiences.count
            if deletedCount > 0 {
                print("✅ Deleted \(deletedCount) expired photo(s)")
            }
        } catch {
            print("❌ Error saving after expiration cleanup: \(error.localizedDescription)")
        }
    }
}

