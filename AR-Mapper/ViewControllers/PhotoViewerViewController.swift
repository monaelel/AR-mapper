import UIKit

class PhotoViewerViewController: UIViewController {
    private let imageView = UIImageView()
    var image: UIImage?
    var experience: Experience? // The experience being viewed (for collection)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        imageView.contentMode = .scaleAspectFit
        imageView.frame = view.bounds
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(imageView)

        imageView.image = image

        let close = UIButton(type: .system)
        close.setTitle("Close", for: .normal)
        close.setTitleColor(.white, for: .normal)
        close.backgroundColor = UIColor(white: 0.0, alpha: 0.4)
        close.layer.cornerRadius = 6
        close.frame = CGRect(x: 20, y: 40, width: 70, height: 36)
        close.addTarget(self, action: #selector(dismissSelf), for: .touchUpInside)
        view.addSubview(close)
        
        // Add collect button if experience is set
        if let exp = experience {
            setupCollectButton(for: exp)
        }
    }
    
    private func setupCollectButton(for experience: Experience) {
        guard let currentUser = LocalStorageManager.shared.getCurrentUser() else { return }
        
        // Don't show collect button if it's user's own photo
        if currentUser.username == experience.authorUsername {
            return
        }
        
        // Don't show if already collected
        if currentUser.hasCollected(photoId: experience.id.uuidString) {
            showAlreadyCollectedLabel()
            return
        }
        
        // Calculate points
        var points = Constants.basePhotoPoints
        var rarityText = ""
        if let spotId = experience.photoSpotId {
            let rarity = LocalStorageManager.shared.calculateSpotRarity(spotId: spotId)
            points = rarity.points
            rarityText = " (\(rarity.displayName))"
        }
        
        let collectButton = UIButton(type: .system)
        collectButton.setTitle("Collect +\(points) pts\(rarityText)", for: .normal)
        collectButton.setTitleColor(.white, for: .normal)
        collectButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        collectButton.backgroundColor = Constants.Colors.gold
        collectButton.layer.cornerRadius = 25
        collectButton.layer.shadowColor = UIColor.black.cgColor
        collectButton.layer.shadowOffset = CGSize(width: 0, height: 8)
        collectButton.layer.shadowRadius = 16
        collectButton.layer.shadowOpacity = 0.4
        collectButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(collectButton)
        
        NSLayoutConstraint.activate([
            collectButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            collectButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            collectButton.widthAnchor.constraint(equalToConstant: 250),
            collectButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        collectButton.addTarget(self, action: #selector(collectTapped), for: .touchUpInside)
    }
    
    private func showAlreadyCollectedLabel() {
        let label = UILabel()
        label.text = "✓ Already Collected"
        label.textColor = Constants.Colors.rare
        label.font = UIFont.boldSystemFont(ofSize: 16)
        label.backgroundColor = UIColor(white: 0.0, alpha: 0.6)
        label.textAlignment = .center
        label.layer.cornerRadius = 20
        label.layer.masksToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            label.widthAnchor.constraint(equalToConstant: 200),
            label.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    @objc private func collectTapped() {
        guard let exp = experience else { return }
        guard let currentUser = LocalStorageManager.shared.getCurrentUser() else { return }
        
        // Calculate points
        var points = Constants.basePhotoPoints
        if let spotId = exp.photoSpotId {
            let rarity = LocalStorageManager.shared.calculateSpotRarity(spotId: spotId)
            points = rarity.points
        }
        
        // Add to collection
        let success = LocalStorageManager.shared.addCollectedPhoto(
            username: currentUser.username,
            photoId: exp.id.uuidString,
            points: points
        )
        
        if success {
            // Success haptic
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            // Show floating "+X pts" animation
            showPointsAnimation(points: points)
            
            // Dismiss after short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.dismiss(animated: true)
            }
        }
    }
    
    private func showPointsAnimation(points: Int) {
        let pointsLabel = UILabel()
        pointsLabel.text = "+\(points) pts"
        pointsLabel.font = UIFont.boldSystemFont(ofSize: 48)
        pointsLabel.textColor = Constants.Colors.gold
        pointsLabel.textAlignment = .center
        pointsLabel.alpha = 0
        pointsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(pointsLabel)
        
        NSLayoutConstraint.activate([
            pointsLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pointsLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        // Animate: fade in, scale up, float up, fade out
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut) {
            pointsLabel.alpha = 1
            pointsLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        } completion: { _ in
            UIView.animate(withDuration: 1.0, delay: 0, options: .curveEaseInOut) {
                pointsLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2).translatedBy(x: 0, y: -100)
                pointsLabel.alpha = 0
            }
        }
        
        // Add visual sparkle feedback
        addSparkleView(at: CGPoint(x: view.bounds.midX, y: view.bounds.midY))
    }
    
    private func addSparkleView(at point: CGPoint) {
        // Create simple sparkle animation for UIKit
        let sparkleView = UIView(frame: CGRect(x: point.x - 25, y: point.y - 25, width: 50, height: 50))
        sparkleView.backgroundColor = .clear
        
        // Add star label
        let starLabel = UILabel(frame: sparkleView.bounds)
        starLabel.text = "✨"
        starLabel.font = UIFont.systemFont(ofSize: 40)
        starLabel.textAlignment = .center
        starLabel.alpha = 0
        sparkleView.addSubview(starLabel)
        
        view.addSubview(sparkleView)
        
        // Animate sparkle
        UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseOut) {
            starLabel.alpha = 1
            starLabel.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
        } completion: { _ in
            UIView.animate(withDuration: 0.5, delay: 0.2, options: .curveEaseIn) {
                starLabel.alpha = 0
                starLabel.transform = CGAffineTransform(scaleX: 2.0, y: 2.0)
            } completion: { _ in
                sparkleView.removeFromSuperview()
            }
        }
    }

    @objc func dismissSelf() {
        dismiss(animated: true, completion: nil)
    }
}
