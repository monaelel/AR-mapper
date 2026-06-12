import UIKit
import ARKit
import CoreLocation
import SceneKit

class ARViewController: UIViewController, ARSCNViewDelegate {

    var sceneView: ARSCNView!

    // Location Context
    var userLocation: CLLocation?
    var targetCoordinate: CLLocationCoordinate2D?
    var targetTitle: String?

    // Places
    private var places: [PlaceSimple] = []
    
    // Capture button
    private var captureButton: UIButton!
    
    // Spot info panel
    private var spotInfoPanel: UIView?
    private var spotNameLabel: UILabel?
    private var spotRarityLabel: UILabel?
    private var spotPhotoCountLabel: UILabel?

    override func viewDidLoad() {
        super.viewDidLoad()

        sceneView = ARSCNView(frame: view.bounds)
        sceneView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sceneView.delegate = self
        view.addSubview(sceneView)
        
        // Spot info panel (at top)
        setupSpotInfoPanel()
        
        // Capture button (camera icon in AR)
        setupCaptureButton()
        
        // Navigation bar styling
        navigationController?.navigationBar.isHidden = false

        // Tap to select nodes
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        sceneView.addGestureRecognizer(tap)
    }
    
    private func setupSpotInfoPanel() {
        // Glassmorphic container
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        let panelView = UIVisualEffectView(effect: blurEffect)
        panelView.translatesAutoresizingMaskIntoConstraints = false
        panelView.layer.cornerRadius = 15
        panelView.clipsToBounds = true
        
        // Spot name label
        let nameLabel = UILabel()
        nameLabel.text = "No Photo Spot Nearby"
        nameLabel.font = UIFont.boldSystemFont(ofSize: 18)
        nameLabel.textColor = .white
        nameLabel.textAlignment = .center
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Rarity badge
        let rarityLabel = UILabel()
        rarityLabel.text = ""
        rarityLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        rarityLabel.textColor = .white
        rarityLabel.textAlignment = .center
        rarityLabel.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        rarityLabel.layer.cornerRadius = 10
        rarityLabel.layer.masksToBounds = true
        rarityLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Photo count label
        let photoCountLabel = UILabel()
        photoCountLabel.text = ""
        photoCountLabel.font = UIFont.systemFont(ofSize: 14)
        photoCountLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        photoCountLabel.textAlignment = .center
        photoCountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        panelView.contentView.addSubview(nameLabel)
        panelView.contentView.addSubview(rarityLabel)
        panelView.contentView.addSubview(photoCountLabel)
        
        view.addSubview(panelView)
        
        NSLayoutConstraint.activate([
            panelView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            panelView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panelView.widthAnchor.constraint(equalToConstant: 300),
            panelView.heightAnchor.constraint(equalToConstant: 80),
            
            nameLabel.topAnchor.constraint(equalTo: panelView.contentView.topAnchor, constant: 10),
            nameLabel.leadingAnchor.constraint(equalTo: panelView.contentView.leadingAnchor, constant: 10),
            nameLabel.trailingAnchor.constraint(equalTo: panelView.contentView.trailingAnchor, constant: -10),
            
            rarityLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            rarityLabel.leadingAnchor.constraint(equalTo: panelView.contentView.leadingAnchor, constant: 10),
            rarityLabel.widthAnchor.constraint(equalToConstant: 100),
            rarityLabel.heightAnchor.constraint(equalToConstant: 24),
            
            photoCountLabel.centerYAnchor.constraint(equalTo: rarityLabel.centerYAnchor),
            photoCountLabel.leadingAnchor.constraint(equalTo: rarityLabel.trailingAnchor, constant: 10),
            photoCountLabel.trailingAnchor.constraint(equalTo: panelView.contentView.trailingAnchor, constant: -10)
        ])
        
        self.spotInfoPanel = panelView
        self.spotNameLabel = nameLabel
        self.spotRarityLabel = rarityLabel
        self.spotPhotoCountLabel = photoCountLabel
        
        // Update on timer
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.updateSpotInfo()
        }
    }
    
    private func updateSpotInfo() {
        guard let currentLocation = userLocation else { return }
        
        // First check for Photo Spots (admin-created special zones)
        if let nearestSpot = LocalStorageManager.shared.findNearestPhotoSpot(to: currentLocation.coordinate) {
            let photoCount = LocalStorageManager.shared.getPhotoCount(at: nearestSpot.id)
            let rarity = SpotRarity.calculate(from: photoCount)
            
            spotNameLabel?.text = nearestSpot.name
            spotRarityLabel?.text = rarity.displayName
            spotRarityLabel?.backgroundColor = rarity.color.withAlphaComponent(0.8)
            spotPhotoCountLabel?.text = "\(photoCount) photos · +\(rarity.points) pts"
            spotRarityLabel?.isHidden = false
            spotPhotoCountLabel?.isHidden = false
            return
        }
        
        // If no Photo Spot nearby, check for any nearby user photos
        let nearbyPhotos = LocalStorageManager.shared.fetchNearbyExperiences(
            location: currentLocation.coordinate,
            radiusInMeters: 100 // Check within 100m
        )
        
        if !nearbyPhotos.isEmpty {
            let nonExpiredPhotos = nearbyPhotos.filter { !$0.isExpired }
            if !nonExpiredPhotos.isEmpty {
                spotNameLabel?.text = "\(nonExpiredPhotos.count) Photo\(nonExpiredPhotos.count == 1 ? "" : "s") Nearby"
                spotRarityLabel?.text = "No Spot"
                spotRarityLabel?.backgroundColor = UIColor.systemGray.withAlphaComponent(0.6)
                spotPhotoCountLabel?.text = "Post here: +5 pts"
                spotRarityLabel?.isHidden = false
                spotPhotoCountLabel?.isHidden = false
                return
            }
        }
        
        // No spots or photos nearby
        spotNameLabel?.text = "No Photo Spot Nearby"
        spotRarityLabel?.isHidden = true
        spotPhotoCountLabel?.isHidden = true
    }
    
    private func setupCaptureButton() {
        // Glassmorphism background
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterialLight)
        let blurView = UIVisualEffectView(effect: blurEffect)
        blurView.frame = CGRect(x: 0, y: 0, width: Constants.captureButtonSize, height: Constants.captureButtonSize)
        blurView.center = CGPoint(x: view.bounds.width / 2, y: view.bounds.height - Constants.captureButtonBottomMargin)
        blurView.layer.cornerRadius = Constants.captureButtonCornerRadius
        blurView.clipsToBounds = true
        blurView.isUserInteractionEnabled = false
        
        captureButton = UIButton(type: .system)
        captureButton.frame = blurView.frame
        captureButton.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        captureButton.layer.cornerRadius = Constants.captureButtonCornerRadius
        captureButton.layer.borderWidth = Constants.captureButtonBorderWidth
        captureButton.layer.borderColor = Constants.primaryButtonColor.cgColor
        
        // Camera icon with glow effect
        let cameraConfig = UIImage.SymbolConfiguration(pointSize: 30, weight: .bold)
        let cameraImage = UIImage(systemName: "camera.fill", withConfiguration: cameraConfig)
        captureButton.setImage(cameraImage, for: .normal)
        captureButton.tintColor = Constants.primaryButtonColor
        
        captureButton.addTarget(self, action: #selector(captureARPhoto), for: .touchUpInside)
        
        // Enhanced shadow for depth
        captureButton.layer.shadowColor = UIColor.black.cgColor
        captureButton.layer.shadowOffset = CGSize(width: 0, height: 8)
        captureButton.layer.shadowRadius = 16
        captureButton.layer.shadowOpacity = 0.4
        
        view.addSubview(blurView)
        view.addSubview(captureButton)
    }
    
    @objc private func captureARPhoto() {
        guard let currentLocation = userLocation else {
            showAlert(title: "Location Required", message: "Unable to determine your location.")
            return
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        // Animate button press with spring
        UIView.animate(withDuration: Constants.quickAnimationDuration, animations: {
            self.captureButton.transform = CGAffineTransform(scaleX: Constants.buttonPressScale, y: Constants.buttonPressScale)
        }) { _ in
            UIView.animate(withDuration: Constants.quickAnimationDuration, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.8, options: []) {
                self.captureButton.transform = .identity
            }
        }
        
        // Capture the AR view as an image and crop to square
        let fullImage = sceneView.snapshot()
        let squareImage = cropToSquare(image: fullImage)
        
        // Show preview and save dialog
        presentCapturePreview(image: squareImage, location: currentLocation.coordinate)
    }
    
    private func cropToSquare(image: UIImage) -> UIImage {
        let originalWidth = image.size.width
        let originalHeight = image.size.height
        let squareSize = min(originalWidth, originalHeight)
        
        let x = (originalWidth - squareSize) / 2
        let y = (originalHeight - squareSize) / 2
        
        let cropRect = CGRect(x: x, y: y, width: squareSize, height: squareSize)
        
        guard let cgImage = image.cgImage?.cropping(to: cropRect) else {
            return image
        }
        
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
    
    private func presentCapturePreview(image: UIImage, location: CLLocationCoordinate2D) {
        let alert = UIAlertController(
            title: "📸 Save AR Photo",
            message: "Add a title and description for this experience",
            preferredStyle: .alert
        )
        
        alert.addTextField { textField in
            textField.placeholder = "Title (e.g., Amazing AR view)"
            textField.autocapitalizationType = .words
        }
        
        alert.addTextField { textField in
            textField.placeholder = "Description (optional)"
            textField.autocapitalizationType = .sentences
        }
        
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self = self,
                  let title = alert.textFields?[0].text, !title.isEmpty else {
                self?.showAlert(title: "Error", message: "Please enter a title")
                return
            }
            
            let description = alert.textFields?[1].text ?? "Captured in AR"
            self.saveARCapture(image: image, title: title, description: description, location: location)
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func saveARCapture(image: UIImage, title: String, description: String, location: CLLocationCoordinate2D) {
        // Show loading indicator
        let loadingAlert = UIAlertController(title: nil, message: "Saving...", preferredStyle: .alert)
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimating()
        loadingAlert.view.addSubview(spinner)
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: loadingAlert.view.centerXAnchor),
            spinner.topAnchor.constraint(equalTo: loadingAlert.view.topAnchor, constant: 50)
        ])
        present(loadingAlert, animated: true)
        
        // Compress image
        guard let imageData = image.jpegData(compressionQuality: Constants.imageCompressionQuality) else {
            loadingAlert.dismiss(animated: true) {
                self.showAlert(title: "Error", message: "Failed to process image")
            }
            return
        }
        
        // Get current user
        guard let currentUser = LocalStorageManager.shared.getCurrentUser() else {
            loadingAlert.dismiss(animated: true) {
                self.showAlert(title: "Error", message: "Please log in to save photos")
            }
            return
        }
        
        // Get camera heading from AR camera
        let cameraHeading = getCameraHeading()
        
        // Create experience
        let experience = Experience(
            id: UUID(),
            title: title,
            description: description,
            latitude: location.latitude,
            longitude: location.longitude,
            authorUsername: currentUser.username,
            cameraHeading: cameraHeading
        )
        
        // Save to local storage
        LocalStorageManager.shared.saveExperience(experience, imageData: imageData) { [weak self] success in
            DispatchQueue.main.async {
                loadingAlert.dismiss(animated: true) {
                    if success {
                        // Show success animation
                        if let view = self?.view {
                            ARVisualEffects.showSuccessAnimation(in: view) {
                                self?.showAlert(title: "Success! 🎉", message: "Your AR photo has been saved at this location")
                                // Refresh AR view to show the new experience
                                self?.fetchNearbyPlacesAndAddNodes()
                            }
                        }
                    } else {
                        self?.showAlert(title: "Error", message: "Failed to save photo. Please try again.")
                    }
                }
            }
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        let configuration = ARWorldTrackingConfiguration()
        configuration.worldAlignment = .gravityAndHeading
        
        // Enable plane detection for better stability
        configuration.planeDetection = [.horizontal]
        
        // Reset tracking for fresh start
        sceneView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])

        fetchNearbyPlacesAndAddNodes()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        sceneView.session.pause()
    }



    private func fetchNearbyPlacesAndAddNodes() {
        guard let userLoc = userLocation else {
            print("User location not available for nearby places")
            return
        }

        // Fetch Google Places (blue nodes)
        PlacesService.shared.nearbyPlaces(location: userLoc.coordinate, radius: Constants.googlePlacesRadius) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .failure(let err):
                    if case PlacesError.missingAPIKey = err {
                        let alert = UIAlertController(title: "Missing API Key", message: "Please add `GOOGLE_PLACES_API_KEY` to Info.plist to enable nearby places.", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                        self?.present(alert, animated: true, completion: nil)
                    } else {
                        print("Places error: \(err)")
                    }
                case .success(let results):
                    self?.places = results
                    self?.addPlaceNodes(places: results, userLocation: userLoc)
                    
                    // Also add user-created experiences (yellow/gold nodes)
                    self?.addUserExperienceNodes(userLocation: userLoc)
                }
            }
        }
    }
    
    private func addUserExperienceNodes(userLocation: CLLocation) {
        // Fetch user-created experiences from local storage
        let experiences = LocalStorageManager.shared.fetchNearbyExperiences(
            location: userLocation.coordinate,
            radiusInMeters: Constants.userExperiencesRadius
        )
        
        print("🎨 Adding \(experiences.count) user experiences to AR")
        
        for experience in experiences {
            let expCoord = experience.coordinate
            let bearing = calculateBearing(from: userLocation.coordinate, to: expCoord)
            
            let expLoc = CLLocation(latitude: expCoord.latitude, longitude: expCoord.longitude)
            let actualDistance = Float(min(max(userLocation.distance(from: expLoc), Double(Constants.minARNodeDistance)), Double(Constants.maxARNodeDistance)))
            
            // If experience has saved camera heading, use it to adjust positioning
            var adjustedBearing = bearing
            if let savedHeading = experience.cameraHeading {
                // Calculate relative bearing: where the photo location is relative to where camera was facing
                adjustedBearing = bearing - savedHeading
                if adjustedBearing < 0 { adjustedBearing += 360 }
            }
            
            let bearingRadians = GLKMathDegreesToRadians(Float(adjustedBearing))
            let x = actualDistance * sin(bearingRadians)
            let z = -actualDistance * cos(bearingRadians)
            
            // Create node for user experience
            let node = SCNNode()
            node.position = SCNVector3(x, 0.0, z)
            node.name = "user_\(experience.id.uuidString)" // Prefix to distinguish from places
            
            // Load image and create plane (same style as Google Places)
            if let image = LocalStorageManager.shared.loadImage(for: experience) {
                // Use square plane for user photos
                let planeSize: CGFloat = 1.2 // Square size in meters
                
                let plane = SCNPlane(width: planeSize, height: planeSize)
                plane.firstMaterial?.diffuse.contents = image
                plane.firstMaterial?.isDoubleSided = true
                
                let planeNode = SCNNode(geometry: plane)
                planeNode.position = SCNVector3(0, Constants.arPlaneYPosition, 0)
                
                // Make plane face the user (billboard effect)
                let constraint = SCNBillboardConstraint()
                constraint.freeAxes = [.Y] // Only rotate on Y axis (keep upright)
                planeNode.constraints = [constraint]
                
                node.addChildNode(planeNode)
                
                // Add visual effects
                ARVisualEffects.addPhotoFrame(to: planeNode, planeWidth: planeSize, planeHeight: planeSize)
                ARVisualEffects.addGlowEffect(to: planeNode)
                ARVisualEffects.fadeIn(node: node)
                ARVisualEffects.addSparkleEffect(to: node)
            } else {
                // Fallback if image couldn't be loaded
                let sphere = SCNSphere(radius: 0.15)
                sphere.firstMaterial?.diffuse.contents = UIColor.systemRed
                let sphereNode = SCNNode(geometry: sphere)
                node.addChildNode(sphereNode)
            }
            
            // Pin node to world position using anchor
            let worldPosition = SCNVector3(x, 0, z)
            let anchor = ARAnchor(transform: matrix_float4x4(
                SIMD4<Float>(1, 0, 0, 0),
                SIMD4<Float>(0, 1, 0, 0),
                SIMD4<Float>(0, 0, 1, 0),
                SIMD4<Float>(worldPosition.x, worldPosition.y, worldPosition.z, 1)
            ))
            sceneView.session.add(anchor: anchor)
            node.name = "user_\(experience.id.uuidString)_anchor_\(anchor.identifier.uuidString)"
            
            sceneView.scene.rootNode.addChildNode(node)
        }
    }

    private func addPlaceNodes(places: [PlaceSimple], userLocation: CLLocation) {
        // Clear previous
        sceneView.scene.rootNode.enumerateChildNodes { node, _ in
            node.removeFromParentNode()
        }

        for (index, place) in places.enumerated() {
            let lat = place.geometry.location.lat
            let lng = place.geometry.location.lng
            let placeCoord = CLLocationCoordinate2D(latitude: lat, longitude: lng)

            let bearing = calculateBearing(from: userLocation.coordinate, to: placeCoord)

            // Distance: use actual distance but clamp to reasonable AR distance
            let placeLoc = CLLocation(latitude: lat, longitude: lng)
            let actualDistance = Float(min(max(userLocation.distance(from: placeLoc), Double(Constants.minARNodeDistance)), Double(Constants.maxARNodeDistance)))

            let bearingRadians = GLKMathDegreesToRadians(Float(bearing))
            let x = actualDistance * sin(bearingRadians)
            let z = -actualDistance * cos(bearingRadians)

            // Create a plane for the image (or a sphere if no photo)
            let node = SCNNode()
            node.position = SCNVector3(x, 0.0, z)
            node.name = place.place_id

            if let photo = place.photos?.first, let photoURL = PlacesService.shared.photoURL(from: photo.photo_reference, maxWidth: 400) {
                // create plane with placeholder
                let plane = SCNPlane(width: Constants.arPlaneWidth, height: Constants.arPlaneHeight)
                plane.firstMaterial?.diffuse.contents = Constants.imagePlaceholderColor
                plane.firstMaterial?.isDoubleSided = true
                let planeNode = SCNNode(geometry: plane)
                planeNode.position = SCNVector3(0, Constants.arPlaneYPosition, 0)
                
                // Make plane face the user (billboard effect)
                let constraint = SCNBillboardConstraint()
                constraint.freeAxes = [.Y] // Only rotate on Y axis (keep upright)
                planeNode.constraints = [constraint]
                
                node.addChildNode(planeNode)

                // download image
                PlacesService.shared.downloadImage(from: photoURL) { data in
                    guard let data = data, let image = UIImage(data: data) else { return }
                    DispatchQueue.main.async {
                        // Update plane size based on actual image aspect ratio
                        let imageAspectRatio = image.size.width / image.size.height
                        let planeHeight: CGFloat = 1.2 // Fixed height in meters
                        let planeWidth = planeHeight * imageAspectRatio
                        
                        // Update plane geometry
                        plane.width = planeWidth
                        plane.height = planeHeight
                        plane.firstMaterial?.diffuse.contents = image
                        
                        // Add visual effects
                        ARVisualEffects.addPhotoFrame(to: planeNode, planeWidth: planeWidth, planeHeight: planeHeight)
                        ARVisualEffects.addGlowEffect(to: planeNode)
                        ARVisualEffects.fadeIn(node: node)
                        ARVisualEffects.addSparkleEffect(to: node)
                    }
                }
            } else {
                // fallback node (sphere + text)
                let sphere = SCNSphere(radius: 0.15)
                sphere.firstMaterial?.diffuse.contents = UIColor.systemRed
                let sphereNode = SCNNode(geometry: sphere)
                let text = SCNText(string: place.name, extrusionDepth: 0.02)
                text.firstMaterial?.diffuse.contents = UIColor.white
                let textNode = SCNNode(geometry: text)
                textNode.scale = SCNVector3(0.01, 0.01, 0.01)
                textNode.position = SCNVector3(-0.3, 0.3, 0)

                node.addChildNode(sphereNode)
                node.addChildNode(textNode)
            }

            // Pin node to world position using anchor
            let worldPosition = SCNVector3(x, 0, z)
            let anchor = ARAnchor(transform: matrix_float4x4(
                SIMD4<Float>(1, 0, 0, 0),
                SIMD4<Float>(0, 1, 0, 0),
                SIMD4<Float>(0, 0, 1, 0),
                SIMD4<Float>(worldPosition.x, worldPosition.y, worldPosition.z, 1)
            ))
            sceneView.session.add(anchor: anchor)
            node.name = "\(place.place_id)_anchor_\(anchor.identifier.uuidString)"
            
            sceneView.scene.rootNode.addChildNode(node)
        }
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: sceneView)
        let hits = sceneView.hitTest(point, options: nil)
        guard let hit = hits.first else { return }

        // climb up to first node with a name
        var node: SCNNode? = hit.node
        while node != nil && node?.name == nil {
            node = node?.parent
        }
        guard let tappedNode = node, let nodeName = tappedNode.name else { return }

        // Check if it's a user experience (prefixed with "user_")
        if nodeName.hasPrefix("user_") {
            handleUserExperienceTap(nodeName: nodeName)
            return
        }
        
        // Otherwise it's a Google Place
        handleGooglePlaceTap(placeId: nodeName)
    }
    
    private func handleUserExperienceTap(nodeName: String) {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        // Extract UUID from node name (format: "user_UUID_anchor_ANCHORUUID")
        let components = nodeName.components(separatedBy: "_anchor_")
        guard let firstPart = components.first else { return }
        let uuidString = firstPart.replacingOccurrences(of: "user_", with: "")
        guard let uuid = UUID(uuidString: uuidString) else { return }
        
        // Find the experience
        let allExperiences = LocalStorageManager.shared.fetchAllExperiences()
        guard let experience = allExperiences.first(where: { $0.id == uuid }) else { return }
        
        // Load and show the image with collect option
        if let image = LocalStorageManager.shared.loadImage(for: experience) {
            let viewer = PhotoViewerViewController()
            viewer.image = image
            viewer.experience = experience // Pass experience for collection
            viewer.modalPresentationStyle = .fullScreen
            present(viewer, animated: true)
        } else {
            let alert = UIAlertController(
                title: experience.title,
                message: experience.description,
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
    
    private func handleGooglePlaceTap(placeId: String) {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        // Extract place ID (format: "placeId_anchor_ANCHORUUID")
        let components = placeId.components(separatedBy: "_anchor_")
        let actualPlaceId = components.first ?? placeId
        
        // Find the Google Place
        guard let place = places.first(where: { $0.place_id == actualPlaceId }) else { return }

        // if photo available, download and present
        if let photo = place.photos?.first, let url = PlacesService.shared.photoURL(from: photo.photo_reference, maxWidth: Constants.googlePlacesPhotoFullscreenWidth) {
            PlacesService.shared.downloadImage(from: url) { data in
                DispatchQueue.main.async {
                    let viewer = PhotoViewerViewController()
                    if let data = data, let img = UIImage(data: data) {
                        viewer.image = img
                    }
                    viewer.modalPresentationStyle = .fullScreen
                    self.present(viewer, animated: true)
                }
            }
        } else {
            let alert = UIAlertController(title: place.name, message: "No photo available for this place.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }

    // Calculate bearing between two coordinates in degrees (0-360)
    func calculateBearing(from source: CLLocationCoordinate2D, to destination: CLLocationCoordinate2D) -> Double {
        let lat1 = source.latitude.toRadians
        let lon1 = source.longitude.toRadians
        let lat2 = destination.latitude.toRadians
        let lon2 = destination.longitude.toRadians

        let dLon = lon2 - lon1

        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)

        let radiansBearing = atan2(y, x)

        var degrees = radiansBearing.toDegrees
        if degrees < 0 { degrees += 360 }
        return degrees
    }
    
    // Get the current camera heading from AR camera transform
    func getCameraHeading() -> Double {
        guard let camera = sceneView.pointOfView else { return 0 }
        
        // Get camera transform
        let transform = camera.transform
        
        // Extract forward direction (negative Z in camera space)
        let forward = SCNVector3(-transform.m31, -transform.m32, -transform.m33)
        
        // Calculate heading (angle from north)
        let heading = atan2(Double(forward.x), Double(forward.z))
        var degrees = heading.toDegrees
        if degrees < 0 { degrees += 360 }
        
        return degrees
    }
}

extension Double {
    var toRadians: Double { return self * .pi / 180 }
    var toDegrees: Double { return self * 180 / .pi }
}
