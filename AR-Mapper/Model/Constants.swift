import Foundation
import UIKit
import CoreLocation

/// Central configuration for all app constants
struct Constants {
    
    // MARK: - Location & Distance
    
    /// Maximum distance (in meters) to enter AR view from a pin
    static let maxAREntryDistance: CLLocationDistance = 50.0
    
    /// Radius (in meters) for fetching nearby places from Google
    static let googlePlacesRadius: Int = 300
    
    /// Radius (in meters) for fetching nearby user experiences in AR
    static let userExperiencesRadius: Double = 300.0
    
    /// Minimum distance for AR node placement (prevents nodes too close)
    static let minARNodeDistance: Float = 2.0
    
    /// Maximum distance for AR node placement (prevents nodes too far)
    static let maxARNodeDistance: Float = 100.0
    
    /// Map zoom radius (in meters) when centering on user
    static let mapZoomRadius: CLLocationDistance = 500.0
    
    /// Map zoom radius (in meters) when placing temporary pin
    static let tempPinZoomRadius: CLLocationDistance = 200.0
    
    // MARK: - Photo Spot & Gamification
    
    /// Photo spot radius (in meters) - must be within this distance to post/collect with bonus
    static let photoSpotRadius: Double = 50.0
    
    /// Photo expiration time (in days) - photos removed from spots after this period
    static let photoExpirationDays: Int = 2
    
    /// Base points for posting photo outside a spot
    static let basePhotoPoints: Int = 5
    
    // MARK: - Rarity Thresholds
    
    struct RarityThresholds {
        static let rare: Int = 10      // ≤10 photos = rare
        static let uncommon: Int = 29   // 11-29 photos = uncommon
        static let common: Int = 49     // 30-49 photos = common
        // ≥50 photos = crowded (implicit)
    }
    
    // MARK: - Point Values
    
    struct Points {
        static let rare: Int = 50       // Points for rare spot actions
        static let uncommon: Int = 25   // Points for uncommon spot actions
        static let common: Int = 10     // Points for common spot actions
        static let crowded: Int = 5     // Points for crowded spot actions
    }
    
    // MARK: - Authentication
    
    struct Auth {
        static let adminUsername = "admin"
        static let adminPassword = "password123"
        static let defaultTestUsername = "testuser"
        static let defaultTestPassword = "password123"
    }
    
    // MARK: - AR Configuration
    
    /// AR photo plane width (in meters)
    static let arPlaneWidth: CGFloat = 0.8
    
    /// AR photo plane height (in meters)
    static let arPlaneHeight: CGFloat = 0.6
    
    /// AR photo plane vertical position (height from ground)
    static let arPlaneYPosition: Float = 0.3
    
    /// AR fallback sphere radius (when no image available)
    static let arFallbackSphereRadius: CGFloat = 0.15
    
    // MARK: - UI Dimensions
    
    /// Capture button size in AR view
    static let captureButtonSize: CGFloat = 70.0
    
    /// Capture button corner radius (half of size for circle)
    static let captureButtonCornerRadius: CGFloat = 35.0
    
    /// Capture button distance from bottom of screen
    static let captureButtonBottomMargin: CGFloat = 100.0
    
    /// Capture button border width
    static let captureButtonBorderWidth: CGFloat = 4.0
    
    /// Standard corner radius for buttons
    static let buttonCornerRadius: CGFloat = 10.0
    
    /// Photo button height in CreateExperience
    static let photoButtonHeight: CGFloat = 50.0
    
    /// Spacing between photo buttons
    static let photoButtonSpacing: CGFloat = 12.0
    
    /// Spacing below photo buttons before save button
    static let saveButtonTopSpacing: CGFloat = 40.0
    
    /// Save button height
    static let saveButtonHeight: CGFloat = 50.0
    
    /// Standard horizontal margin for UI elements
    static let standardHorizontalMargin: CGFloat = 20.0
    
    /// Standard vertical spacing between UI elements
    static let standardVerticalSpacing: CGFloat = 8.0
    
    /// Image view border width
    static let imageViewBorderWidth: CGFloat = 2.0
    
    /// Image view corner radius
    static let imageViewCornerRadius: CGFloat = 12.0
    
    // MARK: - Image Processing
    
    /// JPEG compression quality for saving images (0.0 - 1.0)
    static let imageCompressionQuality: CGFloat = 1.0
    
    /// Google Places photo max width for thumbnail
    static let googlePlacesPhotoWidth: Int = 400
    
    /// Google Places photo max width for fullscreen
    static let googlePlacesPhotoFullscreenWidth: Int = 1024
    
    // MARK: - Storage
    
    /// Directory name for storing experience images
    static let imagesDirectoryName = "ExperienceImages"
    
    /// UserDefaults key for saved experiences
    static let experiencesStorageKey = "savedExperiences"
    
    /// UserDefaults key for photo spots
    static let photoSpotsStorageKey = "photoSpots"
    
    /// UserDefaults key for users
    static let usersStorageKey = "users"
    
    /// UserDefaults key for current logged-in user
    static let currentUserKey = "currentUser"
    
    // MARK: - Colors
    
    struct Colors {
        // Gamification Colors
        static let rare = UIColor(red: 34/255, green: 197/255, blue: 94/255, alpha: 1.0) // Green
        static let uncommon = UIColor(red: 245/255, green: 158/255, blue: 11/255, alpha: 1.0) // Gold/Yellow
        static let common = UIColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 1.0) // Red
        static let crowded = UIColor.systemGray // Gray
        
        // Primary Theme Colors
        static let primary = UIColor(red: 107/255, green: 70/255, blue: 193/255, alpha: 1.0) // Deep Purple #6B46C1
        static let gold = UIColor(red: 245/255, green: 158/255, blue: 11/255, alpha: 1.0) // Gold #F59E0B
        static let teal = UIColor(red: 20/255, green: 184/255, blue: 166/255, alpha: 1.0) // Teal #14B8A6
        
        // Gradient Colors
        static let gradientStart = UIColor(red: 30/255, green: 58/255, blue: 138/255, alpha: 1.0) // Navy
        static let gradientMiddle = UIColor(red: 91/255, green: 33/255, blue: 182/255, alpha: 1.0) // Purple
        static let gradientEnd = UIColor.white
    }
    
    /// Primary action button color
    static let primaryButtonColor = UIColor.systemBlue
    
    /// Secondary action button color
    static let secondaryButtonColor = UIColor.systemGreen
    
    /// Error/destructive action color
    static let errorColor = UIColor.systemRed
    
    /// Background color for image placeholders
    static let imagePlaceholderColor = UIColor.systemGray5
    
    /// Border color for UI elements
    static let borderColor = UIColor.systemGray4
    
    // MARK: - Storyboard Identifiers
    
    struct StoryboardID {
        static let main = "Main"
        static let arViewController = "ARViewController"
        static let mapViewController = "MapViewController"
        static let createExperienceViewController = "CreateExperienceViewController"
    }
    
    // MARK: - Animation Durations
    
    /// Standard animation duration (in seconds)
    static let standardAnimationDuration: TimeInterval = 0.3
    
    /// Quick animation duration (in seconds)
    static let quickAnimationDuration: TimeInterval = 0.1
    
    /// Button press animation scale factor
    static let buttonPressScale: CGFloat = 0.9
    
    // MARK: - Text & Fonts
    
    /// Default font size for labels
    static let labelFontSize: CGFloat = 16.0
    
    /// Bold label font size
    static let boldLabelFontSize: CGFloat = 16.0
    
    /// Button font size
    static let buttonFontSize: CGFloat = 15.0
    
    /// Large button font size
    static let largeButtonFontSize: CGFloat = 16.0
    
    // MARK: - Helpers
    
    /// Returns meters as CLLocationDistance
    static func meters(_ value: Double) -> CLLocationDistance {
        return value
    }
    
    /// Returns meters as Float for AR calculations
    static func metersFloat(_ value: Double) -> Float {
        return Float(value)
    }
}
