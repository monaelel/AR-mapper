import UIKit

class ProfileViewController: UIViewController {
    
    // MARK: - Properties
    
    private var currentUser: User?
    
    // MARK: - UI Elements
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 28)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let adminBadge: UILabel = {
        let label = UILabel()
        label.text = "ADMIN"
        label.font = UIFont.boldSystemFont(ofSize: 12)
        label.textColor = .white
        label.backgroundColor = Constants.Colors.gold
        label.layer.cornerRadius = 8
        label.layer.masksToBounds = true
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        view.layer.cornerRadius = 15
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let pointsLabel: UILabel = {
        let label = UILabel()
        label.text = "0"
        label.font = UIFont.boldSystemFont(ofSize: 48)
        label.textColor = Constants.Colors.gold
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let pointsTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Total Points"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let postedCountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 32)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let postedTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Photos Posted"
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = UIColor.white.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let collectedCountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 32)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let collectedTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Photos Collected"
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = UIColor.white.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let logoutButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Logout", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        button.backgroundColor = UIColor.systemRed.withAlphaComponent(0.8)
        button.layer.cornerRadius = 10
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowOpacity = 0.3
        button.layer.shadowRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let collectionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "My Collection"
        label.font = UIFont.boldSystemFont(ofSize: 22)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let collectionGridView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(PhotoCollectionCell.self, forCellWithReuseIdentifier: "PhotoCell")
        return collectionView
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Profile"
        
        setupUI()
        loadUserData()
        setupCollectionView()
        
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadUserData()
        collectionGridView.reloadData()
        
        // Debug: Print user stats
        if let user = currentUser {
            print("📊 Profile Stats - Username: \(user.username), Points: \(user.points), Posted: \(user.postedPhotoIds.count), Collected: \(user.collectedPhotoIds.count)")
        }
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        addGradientBackground()
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(usernameLabel)
        contentView.addSubview(adminBadge)
        contentView.addSubview(statsContainerView)
        statsContainerView.addSubview(pointsLabel)
        statsContainerView.addSubview(pointsTitleLabel)
        
        // Stats grid
        let statsStack = UIStackView(arrangedSubviews: [
            createStatView(valueLabel: postedCountLabel, titleLabel: postedTitleLabel),
            createStatView(valueLabel: collectedCountLabel, titleLabel: collectedTitleLabel)
        ])
        statsStack.axis = .horizontal
        statsStack.distribution = .fillEqually
        statsStack.spacing = 15
        statsStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(statsStack)
        
        contentView.addSubview(logoutButton)
        contentView.addSubview(collectionTitleLabel)
        contentView.addSubview(collectionGridView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            usernameLabel.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 20),
            usernameLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            adminBadge.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 8),
            adminBadge.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            adminBadge.widthAnchor.constraint(equalToConstant: 60),
            adminBadge.heightAnchor.constraint(equalToConstant: 24),
            
            statsContainerView.topAnchor.constraint(equalTo: adminBadge.bottomAnchor, constant: 25),
            statsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            statsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            pointsLabel.topAnchor.constraint(equalTo: statsContainerView.topAnchor, constant: 20),
            pointsLabel.centerXAnchor.constraint(equalTo: statsContainerView.centerXAnchor),
            
            pointsTitleLabel.topAnchor.constraint(equalTo: pointsLabel.bottomAnchor, constant: 5),
            pointsTitleLabel.centerXAnchor.constraint(equalTo: statsContainerView.centerXAnchor),
            pointsTitleLabel.bottomAnchor.constraint(equalTo: statsContainerView.bottomAnchor, constant: -20),
            
            statsStack.topAnchor.constraint(equalTo: statsContainerView.bottomAnchor, constant: 15),
            statsStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            statsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            statsStack.heightAnchor.constraint(equalToConstant: 80),
            
            logoutButton.topAnchor.constraint(equalTo: statsStack.bottomAnchor, constant: 25),
            logoutButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            logoutButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            logoutButton.heightAnchor.constraint(equalToConstant: 50),
            
            collectionTitleLabel.topAnchor.constraint(equalTo: logoutButton.bottomAnchor, constant: 30),
            collectionTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            
            collectionGridView.topAnchor.constraint(equalTo: collectionTitleLabel.bottomAnchor, constant: 15),
            collectionGridView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            collectionGridView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            collectionGridView.heightAnchor.constraint(equalToConstant: 300),
            collectionGridView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func createStatView(valueLabel: UILabel, titleLabel: UILabel) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        container.layer.cornerRadius = 10
        
        container.addSubview(valueLabel)
        container.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            valueLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            valueLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 15),
            
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 5),
            titleLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -15)
        ])
        
        return container
    }
    
    private func addGradientBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            Constants.Colors.gradientStart.cgColor,
            Constants.Colors.gradientMiddle.cgColor,
            Constants.Colors.primary.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupCollectionView() {
        collectionGridView.delegate = self
        collectionGridView.dataSource = self
    }
    
    // MARK: - Data Loading
    
    private func loadUserData() {
        currentUser = LocalStorageManager.shared.getCurrentUser()
        
        guard let user = currentUser else {
            return
        }
        
        usernameLabel.text = user.username
        adminBadge.isHidden = !user.isAdmin
        
        // Animate points counter
        animateCounter(label: pointsLabel, to: user.points)
        
        postedCountLabel.text = "\(user.postedPhotoIds.count)"
        collectedCountLabel.text = "\(user.collectedPhotoIds.count)"
    }
    
    private func animateCounter(label: UILabel, to finalValue: Int) {
        let duration: TimeInterval = 1.0
        let steps = 30
        let increment = Double(finalValue) / Double(steps)
        var currentValue = 0.0
        
        Timer.scheduledTimer(withTimeInterval: duration / Double(steps), repeats: true) { timer in
            currentValue += increment
            if currentValue >= Double(finalValue) {
                label.text = "\(finalValue)"
                timer.invalidate()
            } else {
                label.text = "\(Int(currentValue))"
            }
        }
    }
    
    // MARK: - Actions
    
    @objc private func logoutTapped() {
        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { [weak self] _ in
            LocalStorageManager.shared.logout()
            
            // Haptic feedback
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            // Navigate back to login screen
            self?.navigateToLogin()
        })
        
        present(alert, animated: true)
    }
    
    private func navigateToLogin() {
        // Create login screen
        let loginVC = LoginViewController()
        
        // Set as root view controller with transition
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = loginVC
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {}, completion: nil)
        }
    }
}

// MARK: - UICollectionView Delegate & DataSource

extension ProfileViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return currentUser?.collectedPhotoIds.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PhotoCell", for: indexPath) as! PhotoCollectionCell
        
        if let photoId = currentUser?.collectedPhotoIds[indexPath.item] {
            // Find the experience
            let experiences = LocalStorageManager.shared.fetchAllExperiences()
            if let experience = experiences.first(where: { $0.id.uuidString == photoId }) {
                if let image = LocalStorageManager.shared.loadImage(for: experience) {
                    cell.configure(with: image)
                }
            }
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.bounds.width - 20) / 3 // 3 columns
        return CGSize(width: width, height: width)
    }
}

// MARK: - Photo Collection Cell

class PhotoCollectionCell: UICollectionViewCell {
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with image: UIImage) {
        imageView.image = image
    }
}
