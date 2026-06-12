// MapViewController.swift

import UIKit
import MapKit
import CoreLocation

class MapViewController: UIViewController, MKMapViewDelegate, CLLocationManagerDelegate {
    
    @IBOutlet weak var addExperienceButton: UIButton!
    @IBOutlet weak var mapView: MKMapView!
    let locationManager = CLLocationManager()
    private var didCenterOnUser = false
    
    // Admin controls
    private var addSpotButton: UIButton?
    private var isAdmin = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Add gradient background
        addGradientBackground()
        
        // Check admin status
        if let currentUser = LocalStorageManager.shared.getCurrentUser() {
            isAdmin = currentUser.isAdmin
        }
        
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.startUpdatingLocation()
        mapView.showsUserLocation = true
        mapView.delegate = self
        
        // Navigation bar buttons
        if navigationController != nil {
            print("✓ NavigationController is available")
            navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "camera.fill"), style: .plain, target: self, action: #selector(onARButtonTapped))
            
            // Profile button on right
            navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "person.circle.fill"), style: .plain, target: self, action: #selector(showProfile))
            print("✓ Bar buttons set: left=camera, right=profile")
        } else {
            print("✗ ERROR: navigationController is nil - buttons cannot appear!")
        }
        
        mapView.isZoomEnabled = true
        mapView.isScrollEnabled = true
        mapView.isRotateEnabled = true
        
        // Add long press gesture for admin spot creation
        if isAdmin {
            setupAdminControls()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadExperiences()
        loadPhotoSpots()
    }
    
    // MARK: - Admin Controls
    
    private func setupAdminControls() {
        // Floating "+" button for adding photo spots
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
        button.tintColor = Constants.Colors.gold
        button.backgroundColor = UIColor.white
        button.layer.cornerRadius = 30
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 10
        button.layer.shadowOpacity = 0.3
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(addPhotoSpotTapped), for: .touchUpInside)
        
        view.addSubview(button)
        self.addSpotButton = button
        
        NSLayoutConstraint.activate([
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            button.widthAnchor.constraint(equalToConstant: 60),
            button.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        // Long-press gesture for map
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        mapView.addGestureRecognizer(longPress)
    }
    
    @objc private func addPhotoSpotTapped() {
        // Add spot at map center
        let coordinate = mapView.centerCoordinate
        showCreateSpotAlert(at: coordinate)
    }
    
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        
        let touchPoint = gesture.location(in: mapView)
        let coordinate = mapView.convert(touchPoint, toCoordinateFrom: mapView)
        
        showCreateSpotAlert(at: coordinate)
    }
    
    private func showCreateSpotAlert(at coordinate: CLLocationCoordinate2D) {
        let alert = UIAlertController(title: "Create Photo Spot", message: "Enter a name for this photo spot", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "e.g., Central Park Fountain"
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Create", style: .default) { [weak self] _ in
            guard let spotName = alert.textFields?[0].text, !spotName.isEmpty else {
                return
            }
            
            guard let currentUser = LocalStorageManager.shared.getCurrentUser() else {
                return
            }
            
            let newSpot = PhotoSpot(
                name: spotName,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                createdBy: currentUser.username
            )
            
            if LocalStorageManager.shared.savePhotoSpot(newSpot) {
                // Haptic feedback
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
                
                self?.loadPhotoSpots()
                print("✅ Photo spot created: \(spotName)")
            }
        })
        
        present(alert, animated: true)
    }    
    // MARK: - Profile
    
    @objc private func showProfile() {
        let profileVC = ProfileViewController()
        navigationController?.pushViewController(profileVC, animated: true)
    }

    // MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.startUpdatingLocation()
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }

        // Auto-center and zoom in the first time we get a location so nearby places are easier to see
        if !didCenterOnUser {
            didCenterOnUser = true
            let region = MKCoordinateRegion(center: loc.coordinate, latitudinalMeters: Constants.mapZoomRadius, longitudinalMeters: Constants.mapZoomRadius)
            mapView.setRegion(region, animated: true)
        }
    }

    @objc func addExperienceFromCenter() {
        // Use the map center coordinate as the location for the new experience
        let selectedLocation = mapView.centerCoordinate
        placeTemporaryPin(at: selectedLocation)
        presentCreateExperience(with: selectedLocation)
    }
    
    func loadExperiences() {
        // Load from local storage instead of Firebase
        let experiences = LocalStorageManager.shared.fetchAllExperiences()
        
        // Remove old experience annotations (keep user location and photo spots)
        let existingAnnotations = mapView.annotations.filter {
            !($0 is MKUserLocation) && !($0 is PhotoSpotAnnotation)
        }
        mapView.removeAnnotations(existingAnnotations)
        
        // Add new annotations for non-expired photos
        for experience in experiences where !experience.isExpired {
            let annotation = MKPointAnnotation()
            annotation.title = experience.title
            annotation.subtitle = experience.description
            annotation.coordinate = experience.coordinate
            mapView.addAnnotation(annotation)
        }
        
        print("📍 Loaded \(experiences.count) experiences on map")
    }
    
    func loadPhotoSpots() {
        // Load all photo spots
        let spots = LocalStorageManager.shared.fetchAllPhotoSpots()
        
        // Remove old spot annotations
        let existingSpots = mapView.annotations.compactMap { $0 as? PhotoSpotAnnotation }
        mapView.removeAnnotations(existingSpots)
        
        // Add new spot annotations
        for spot in spots {
            let annotation = PhotoSpotAnnotation(photoSpot: spot)
            mapView.addAnnotation(annotation)
            
            // Add circle overlay to show spot radius
            let circle = MKCircle(center: spot.coordinate, radius: spot.radius)
            mapView.addOverlay(circle)
        }
        
        print("🎯 Loaded \(spots.count) photo spots on map")
    }
    
    @IBAction func didTapAddButton(_ sender: Any) {
        // wire the storyboard add button to the same flow
        addExperienceFromCenter()
    }

    func presentCreateExperience(with coordinate: CLLocationCoordinate2D) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        if let createVC = storyboard.instantiateViewController(withIdentifier: "CreateExperienceViewController") as? CreateExperienceViewController {
            
            createVC.currentSelectedLocation = coordinate
            
            let navigationController = UINavigationController(rootViewController: createVC)
            
            self.present(navigationController, animated: true, completion: nil)
        }
    }
    
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        if annotation is MKUserLocation {
            return nil
        }
        
        // Handle PhotoSpot annotations differently
        if let spotAnnotation = annotation as? PhotoSpotAnnotation {
            let identifier = "PhotoSpotPin"
            var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView
            
            if annotationView == nil {
                annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                annotationView?.canShowCallout = true
            } else {
                annotationView?.annotation = annotation
            }
            
            // Calculate rarity and set color
            let photoCount = LocalStorageManager.shared.getPhotoCount(at: spotAnnotation.photoSpot.id)
            let rarity = SpotRarity.calculate(from: photoCount)
            annotationView?.markerTintColor = rarity.color
            annotationView?.glyphText = "\(photoCount)"
            
            // Add delete button for admin
            if isAdmin {
                let deleteBtn = UIButton(type: .system)
                deleteBtn.setImage(UIImage(systemName: "trash.fill"), for: .normal)
                deleteBtn.tintColor = .red
                deleteBtn.tag = spotAnnotation.photoSpot.id.hashValue
                annotationView?.leftCalloutAccessoryView = deleteBtn
            }
            
            return annotationView
        }
        
        // Regular experience pins
        let identifier = "ExperiencePin"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView
        
        if annotationView == nil {
            annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            annotationView?.canShowCallout = true
            
            // Add "Enter AR" button
            let btn = UIButton(type: .detailDisclosure)
            btn.setImage(UIImage(systemName: "camera.fill"), for: .normal)
            annotationView?.rightCalloutAccessoryView = btn
        } else {
            annotationView?.annotation = annotation
        }
        
        annotationView?.markerTintColor = Constants.Colors.teal
        
        return annotationView
    }
    
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let circle = overlay as? MKCircle {
            let renderer = MKCircleRenderer(circle: circle)
            renderer.fillColor = Constants.Colors.primary.withAlphaComponent(0.1)
            renderer.strokeColor = Constants.Colors.primary.withAlphaComponent(0.5)
            renderer.lineWidth = 2
            return renderer
        }
        return MKOverlayRenderer(overlay: overlay)
    }
    
    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
        // Handle delete button for photo spots (left accessory)
        if let spotAnnotation = view.annotation as? PhotoSpotAnnotation, control == view.leftCalloutAccessoryView {
            let alert = UIAlertController(
                title: "Delete Photo Spot",
                message: "Are you sure you want to delete \(spotAnnotation.photoSpot.name)?",
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
                if LocalStorageManager.shared.deletePhotoSpot(id: spotAnnotation.photoSpot.id) {
                    self?.loadPhotoSpots()
                    
                    // Haptic feedback
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                }
            })
            
            present(alert, animated: true)
            return
        }
        
        // Handle AR entry for experience pins (right accessory)
        guard let annotation = view.annotation, control == view.rightCalloutAccessoryView else { return }
        
        // Check distance
        guard let userLoc = locationManager.location else {
            print("User location unknown")
            return
        }
        
        let pinLoc = CLLocation(latitude: annotation.coordinate.latitude, longitude: annotation.coordinate.longitude)
        let distance = userLoc.distance(from: pinLoc)
        
        if distance <= Constants.maxAREntryDistance {
            // Enter AR
            showARView(for: annotation)
        } else {
            // Show Alert
            let alert = UIAlertController(title: "Too Far", message: "You must be within \(Int(Constants.maxAREntryDistance)) meters to view this experience in AR. Current distance: \(Int(distance))m", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
        }
    }
    
    func showARView(for annotation: MKAnnotation) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        if let arVC = storyboard.instantiateViewController(withIdentifier: "ARViewController") as? ARViewController {
            
            arVC.userLocation = locationManager.location
            arVC.targetCoordinate = annotation.coordinate
            arVC.targetTitle = annotation.title ?? "Experience"
            
            self.navigationController?.pushViewController(arVC, animated: true)
        }
    }

    @objc func onARButtonTapped() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let arVC = storyboard.instantiateViewController(withIdentifier: "ARViewController") as? ARViewController {
            arVC.userLocation = locationManager.location
            // If we have a valid current device location, set the AR target to the exact current coordinate
            if let current = locationManager.location?.coordinate {
                arVC.targetCoordinate = current
                arVC.targetTitle = "You are here"
            }
            self.navigationController?.pushViewController(arVC, animated: true)
        }
    }


    // Map taps removed: users only add experiences via the + button (map center)
    
    func placeTemporaryPin(at coordinate: CLLocationCoordinate2D) {
        let tempAnnotations = mapView.annotations.filter { $0.title == "New Experience Location" }
        mapView.removeAnnotations(tempAnnotations)
        
        let annotation = MKPointAnnotation()
        annotation.title = "New Experience Location"
        annotation.coordinate = coordinate
        mapView.addAnnotation(annotation)
        // center the map slightly on the pinned point for clarity
        let region = MKCoordinateRegion(center: coordinate, latitudinalMeters: Constants.tempPinZoomRadius, longitudinalMeters: Constants.tempPinZoomRadius)
        mapView.setRegion(region, animated: true)
    }

    // Removed: addHereTapped and clearPendingSelection (no longer used)
    
    private func addGradientBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            Constants.Colors.gradientStart.cgColor,
            Constants.Colors.gradientMiddle.cgColor,
            UIColor.white.cgColor
        ]
        gradientLayer.locations = [0, 0.5, 1]
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
}

// MARK: - Photo Spot Annotation

class PhotoSpotAnnotation: NSObject, MKAnnotation {
    let photoSpot: PhotoSpot
    var coordinate: CLLocationCoordinate2D {
        return photoSpot.coordinate
    }
    
    var title: String? {
        return photoSpot.name
    }
    
    var subtitle: String? {
        let photoCount = LocalStorageManager.shared.getPhotoCount(at: photoSpot.id)
        let rarity = SpotRarity.calculate(from: photoCount)
        return "\(rarity.displayName) - \(photoCount) photos"
    }
    
    init(photoSpot: PhotoSpot) {
        self.photoSpot = photoSpot
        super.init()
    }
}
