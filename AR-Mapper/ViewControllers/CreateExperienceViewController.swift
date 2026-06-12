import UIKit
import CoreLocation

class CreateExperienceViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet var titleTextField: UITextField!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var selectedImageView: UIImageView!
    
    var currentSelectedLocation: CLLocationCoordinate2D?
    
    @IBOutlet weak var saveButton: UIButton!
    
    // Labels for better UX
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private var buttonStack: UIStackView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Add gradient background
        addGradientBackground()
        
        // Configure image view to be more square-like
        selectedImageView.backgroundColor = Constants.imagePlaceholderColor
        selectedImageView.contentMode = .scaleAspectFill
        selectedImageView.clipsToBounds = true
        selectedImageView.layer.cornerRadius = Constants.imageViewCornerRadius
        selectedImageView.layer.borderWidth = Constants.imageViewBorderWidth
        selectedImageView.layer.borderColor = Constants.borderColor.cgColor
        
        // Make image view more square (adjust height constraint if exists)
        selectedImageView.translatesAutoresizingMaskIntoConstraints = false
        for constraint in selectedImageView.constraints {
            if constraint.firstAttribute == .height {
                constraint.isActive = false
            }
        }
        // Add aspect ratio constraint to make it square
        NSLayoutConstraint.activate([
            selectedImageView.heightAnchor.constraint(equalTo: selectedImageView.widthAnchor, multiplier: 1.0)
        ])
        
        // Add tap gesture
        let imageTap = UITapGestureRecognizer(target: self, action: #selector(imageViewTapped))
        selectedImageView.addGestureRecognizer(imageTap)
        selectedImageView.isUserInteractionEnabled = true
        
        // Setup UI with proper ordering to prevent overlaps
        setupPlaceholders()
        setupLabels()
        setupPhotoButtons()
        adjustSaveButtonPosition()
        
        // Add title for navigation bar
        self.title = "Create Experience"
        
        // Configure save button if it exists
        if let saveBtn = saveButton {
            saveBtn.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
            saveBtn.layer.cornerRadius = 10
            saveBtn.backgroundColor = UIColor.systemBlue
            saveBtn.setTitleColor(.white, for: .normal)
            
            // Add shadow for depth
            saveBtn.layer.shadowColor = UIColor.black.cgColor
            saveBtn.layer.shadowOffset = CGSize(width: 0, height: 4)
            saveBtn.layer.shadowRadius = 8
            saveBtn.layer.shadowOpacity = 0.25
        }
        
        // Add border to text views for better visibility
        titleTextField.borderStyle = .roundedRect
        descriptionTextView.layer.borderWidth = 1
        descriptionTextView.layer.borderColor = Constants.borderColor.cgColor
        descriptionTextView.layer.cornerRadius = 5
    }
    
    private func adjustSaveButtonPosition() {
        // Move save button down to prevent overlap with photo buttons
        guard let saveBtn = saveButton, let buttonStack = self.buttonStack else { return }
        
        saveBtn.translatesAutoresizingMaskIntoConstraints = false
        
        // Remove any existing constraints that might conflict
        for constraint in saveBtn.superview?.constraints ?? [] {
            if constraint.firstItem as? UIButton == saveBtn || constraint.secondItem as? UIButton == saveBtn {
                if constraint.firstAttribute == .top || constraint.firstAttribute == .bottom {
                    constraint.isActive = false
                }
            }
        }
        
        // Add new constraint: position save button well below the photo buttons
        if let superview = saveBtn.superview {
            NSLayoutConstraint.activate([
                saveBtn.topAnchor.constraint(greaterThanOrEqualTo: buttonStack.bottomAnchor, constant: Constants.saveButtonTopSpacing),
                saveBtn.heightAnchor.constraint(equalToConstant: Constants.saveButtonHeight),
                saveBtn.bottomAnchor.constraint(lessThanOrEqualTo: superview.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.standardHorizontalMargin)
            ])
        }
    }
    
    private func setupLabels() {
        // Title Label
        titleLabel.text = "📝 Title"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        // Description Label
        descriptionLabel.text = "💬 Description"
        descriptionLabel.font = UIFont.boldSystemFont(ofSize: 16)
        descriptionLabel.textColor = .label
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            // Title label above title text field (with safe spacing)
            titleLabel.leadingAnchor.constraint(equalTo: titleTextField.leadingAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: titleTextField.topAnchor, constant: -8),
            
            // Description label above description text view (with safe spacing)
            descriptionLabel.leadingAnchor.constraint(equalTo: descriptionTextView.leadingAnchor),
            descriptionLabel.bottomAnchor.constraint(equalTo: descriptionTextView.topAnchor, constant: -8)
        ])
    }
    
    private func setupPhotoButtons() {
        // Container for buttons with safe spacing
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        self.buttonStack = stack
        
        // Take Photo Button (Camera)
        let takePhotoButton = UIButton(type: .system)
        takePhotoButton.setTitle("📸 Take Photo", for: .normal)
        takePhotoButton.titleLabel?.font = UIFont.systemFont(ofSize: Constants.buttonFontSize, weight: .semibold)
        takePhotoButton.backgroundColor = Constants.primaryButtonColor
        takePhotoButton.setTitleColor(.white, for: .normal)
        takePhotoButton.layer.cornerRadius = Constants.buttonCornerRadius
        
        // Shadow for depth
        takePhotoButton.layer.shadowColor = UIColor.black.cgColor
        takePhotoButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        takePhotoButton.layer.shadowRadius = 8
        takePhotoButton.layer.shadowOpacity = 0.25
        
        takePhotoButton.addTarget(self, action: #selector(takePhotoTapped), for: .touchUpInside)
        
        // Select Photo Button (Gallery)
        let selectPhotoButton = UIButton(type: .system)
        selectPhotoButton.setTitle("🖼️ Gallery", for: .normal)
        selectPhotoButton.titleLabel?.font = UIFont.systemFont(ofSize: Constants.buttonFontSize, weight: .semibold)
        selectPhotoButton.backgroundColor = Constants.secondaryButtonColor
        selectPhotoButton.setTitleColor(.white, for: .normal)
        selectPhotoButton.layer.cornerRadius = Constants.buttonCornerRadius
        
        // Shadow for depth
        selectPhotoButton.layer.shadowColor = UIColor.black.cgColor
        selectPhotoButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        selectPhotoButton.layer.shadowRadius = 8
        selectPhotoButton.layer.shadowOpacity = 0.25
        
        selectPhotoButton.addTarget(self, action: #selector(selectPhotoTapped), for: .touchUpInside)
        
        stack.addArrangedSubview(takePhotoButton)
        stack.addArrangedSubview(selectPhotoButton)
        
        // Position below image view with safe margins to prevent overlap
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: selectedImageView.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: selectedImageView.trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: selectedImageView.bottomAnchor, constant: Constants.standardHorizontalMargin),
            stack.heightAnchor.constraint(equalToConstant: Constants.photoButtonHeight)
        ])
    }
    
    private func setupPlaceholders() {
        // Title placeholder - more concise
        titleTextField.placeholder = "e.g., Beautiful sunset at the park"
        titleTextField.font = UIFont.systemFont(ofSize: 16)
        
        // Description placeholder with better text
        descriptionTextView.text = "Share what makes this place special..."
        descriptionTextView.textColor = UIColor.placeholderText
        descriptionTextView.font = UIFont.systemFont(ofSize: 16)
        descriptionTextView.delegate = self
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        
        // Add instruction label if we have safe area access
        if let safeAreaTop = view.window?.safeAreaInsets.top, safeAreaTop > 0 {
            addInstructionLabel()
        } else {
            // Delay slightly to ensure view hierarchy is ready
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.addInstructionLabel()
            }
        }
    }
    
    private func addInstructionLabel() {
        // Add a subtle instruction at the top
        let instructionLabel = UILabel()
        instructionLabel.text = "📍 Location: \(formatLocation())"
        instructionLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        instructionLabel.textColor = .secondaryLabel
        instructionLabel.textAlignment = .center
        instructionLabel.numberOfLines = 2
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(instructionLabel)
        
        // Position at top with safe area
        NSLayoutConstraint.activate([
            instructionLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }
    
    private func formatLocation() -> String {
        guard let coord = currentSelectedLocation else {
            return "Current location will be saved"
        }
        return String(format: "%.4f, %.4f", coord.latitude, coord.longitude)
    }
    
    @objc func imageViewTapped() {
        // Show action sheet to choose
        let alert = UIAlertController(title: "Add Photo", message: "Choose a photo source", preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Take Photo", style: .default) { _ in
            self.takePhotoTapped()
        })
        
        alert.addAction(UIAlertAction(title: "Select from Gallery", style: .default) { _ in
            self.selectPhotoTapped()
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    @objc func takePhotoTapped() {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            let alert = UIAlertController(title: "Camera Not Available", message: "Camera is not available on this device or simulator.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .camera
        imagePicker.allowsEditing = true
        present(imagePicker, animated: true)
    }
    
    @objc func selectPhotoTapped() {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .photoLibrary
        imagePicker.allowsEditing = true
        present(imagePicker, animated: true)
    }
    
    // MARK: - UIImagePickerControllerDelegate
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        let image: UIImage?
        if let editedImage = info[.editedImage] as? UIImage {
            image = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            image = originalImage
        } else {
            image = nil
        }
        
        // Smooth fade-in animation
        if let img = image {
            selectedImageView.alpha = 0
            selectedImageView.image = img
            UIView.animate(withDuration: 0.3) {
                self.selectedImageView.alpha = 1.0
            }
            
            // Success haptic
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
        
        dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true)
    }
    
    
    func processImageForUpload(image: UIImage, completion: @escaping (Data?) -> Void) {
        // 1. Try to compress the image into JPEG data.
        // Setting compressionQuality to 0.7 (70%) is usually a good balance of size vs quality.
        guard let imageData = image.jpegData(compressionQuality: Constants.imageCompressionQuality) else {
            print("Error: Could not convert image to JPEG data.")
            completion(nil)
            return
        }
        completion(imageData)
    }
    
    @objc func saveTapped() {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        // 0. Check if user is logged in
        guard let currentUser = LocalStorageManager.shared.getCurrentUser() else {
            showAlert(title: "Not Logged In", message: "Please log in to post photos.")
            return
        }
        
        // 1. Validation
        guard let location = currentSelectedLocation else {
            showAlert(title: "Location Required", message: "Unable to determine your location. Please try again.")
            return
        }
        
        guard let image = selectedImageView.image else {
            showAlert(title: "Photo Required", message: "Please select or take a photo for this experience.")
            return
        }
        
        guard let title = titleTextField.text, !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            showAlert(title: "Title Required", message: "Please enter a title for your experience.")
            return
        }
        
        // Show Spinner
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.center = view.center
        spinner.startAnimating()
        view.addSubview(spinner)
        saveButton.isEnabled = false
        
        // 2. Prepare Data for Upload
        processImageForUpload(image: image) { [weak self] imageData in
            guard let self = self, let data = imageData else {
                spinner.stopAnimating()
                spinner.removeFromSuperview()
                self?.saveButton.isEnabled = true
                return
            }
            
            // 3. Check if within a photo spot
            let nearestSpot = LocalStorageManager.shared.findNearestPhotoSpot(to: location)
            var pointsAwarded = Constants.basePhotoPoints
            var spotMessage = ""
            
            if let spot = nearestSpot {
                // Within a spot - calculate rarity and award bonus points
                let rarity = LocalStorageManager.shared.calculateSpotRarity(spotId: spot.id)
                pointsAwarded = rarity.points
                spotMessage = " at \(spot.name) (\(rarity.displayName) - +\(pointsAwarded) pts)"
            } else {
                spotMessage = " (+\(pointsAwarded) pts)"
            }
            
            // 4. Create the Experience object with location metadata
            let title = self.titleTextField.text ?? "New AR Marker"
            let description = (self.descriptionTextView.textColor == UIColor.placeholderText) ? "" : (self.descriptionTextView.text ?? "")
            
            let newExperience = Experience(
                id: UUID(),
                title: title,
                description: description.isEmpty ? "No description." : description,
                latitude: location.latitude,
                longitude: location.longitude,
                imageName: nil, // Placeholder: will be set after upload
                authorUsername: currentUser.username,
                photoSpotId: nearestSpot?.id
            )
            
            print("📍 Saving experience at location: \(location.latitude), \(location.longitude)")
            if let spot = nearestSpot {
                print("🎯 Within photo spot: \(spot.name) - \(pointsAwarded) points")
            }
            
            // 5. Save to Local Storage (FREE!)
            LocalStorageManager.shared.saveExperience(newExperience, imageData: data) { success in
                DispatchQueue.main.async {
                    spinner.stopAnimating()
                    spinner.removeFromSuperview()
                    self.saveButton.isEnabled = true
                    
                    if success {
                        // Award points to user
                        let pointSuccess = LocalStorageManager.shared.addPostedPhoto(
                            username: currentUser.username,
                            photoId: newExperience.id.uuidString,
                            points: pointsAwarded
                        )
                        
                        if pointSuccess {
                            print("✅ Experience saved locally! +\(pointsAwarded) points")
                            
                            // Success haptic
                            let notificationGenerator = UINotificationFeedbackGenerator()
                            notificationGenerator.notificationOccurred(.success)
                            
                            let alert = UIAlertController(
                                title: "Success! 🎉",
                                message: "Photo posted\(spotMessage)!",
                                preferredStyle: .alert
                            )
                            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                                self.dismiss(animated: true, completion: nil)
                            })
                            self.present(alert, animated: true)
                        } else {
                            print("❌ Error saving experience locally")
                            self.showAlert(title: "Save Failed", message: "Unable to save your experience. Please try again.")
                        }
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
    
    private func addGradientBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            UIColor.systemBlue.withAlphaComponent(0.05).cgColor,
            UIColor.systemGreen.withAlphaComponent(0.03).cgColor,
            UIColor.white.cgColor
        ]
        gradientLayer.locations = [0, 0.5, 1]
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
}

// MARK: - UITextViewDelegate for placeholder behavior
extension CreateExperienceViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == UIColor.placeholderText {
            textView.text = ""
            textView.textColor = UIColor.label
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.trimmingCharacters(in: .whitespaces).isEmpty {
            textView.text = "Describe your experience here..."
            textView.textColor = UIColor.placeholderText
        }
    }
}
