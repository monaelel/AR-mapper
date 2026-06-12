import UIKit
import SceneKit

/// Visual effects and animations for AR experience
class ARVisualEffects {
    static let shared = ARVisualEffects()
    private init() {}
    
    // MARK: - Photo Frame Effect
    
    /// Adds a Polaroid-style frame around an AR photo plane
    static func addPhotoFrame(to planeNode: SCNNode, planeWidth: CGFloat, planeHeight: CGFloat) {
        let frameThickness: CGFloat = 0.05
        let frameDepth: CGFloat = 0.02
        
        // White frame material
        let frameMaterial = SCNMaterial()
        frameMaterial.diffuse.contents = UIColor.white
        frameMaterial.specular.contents = UIColor.white.withAlphaComponent(0.3)
        
        // Top frame
        let topFrame = SCNBox(width: planeWidth + frameThickness * 2, height: frameThickness, length: frameDepth, chamferRadius: 0.005)
        topFrame.materials = [frameMaterial]
        let topNode = SCNNode(geometry: topFrame)
        topNode.position = SCNVector3(0, Float(planeHeight/2 + frameThickness/2), Float(-frameDepth/2))
        planeNode.addChildNode(topNode)
        
        // Bottom frame (slightly thicker for Polaroid effect)
        let bottomThickness: CGFloat = frameThickness * 2
        let bottomFrame = SCNBox(width: planeWidth + frameThickness * 2, height: bottomThickness, length: frameDepth, chamferRadius: 0.005)
        bottomFrame.materials = [frameMaterial]
        let bottomNode = SCNNode(geometry: bottomFrame)
        bottomNode.position = SCNVector3(0, Float(-planeHeight/2 - bottomThickness/2), Float(-frameDepth/2))
        planeNode.addChildNode(bottomNode)
        
        // Left frame
        let leftFrame = SCNBox(width: frameThickness, height: planeHeight + frameThickness + bottomThickness, length: frameDepth, chamferRadius: 0.005)
        leftFrame.materials = [frameMaterial]
        let leftNode = SCNNode(geometry: leftFrame)
        leftNode.position = SCNVector3(Float(-planeWidth/2 - frameThickness/2), Float((bottomThickness - frameThickness)/4), Float(-frameDepth/2))
        planeNode.addChildNode(leftNode)
        
        // Right frame
        let rightFrame = SCNBox(width: frameThickness, height: planeHeight + frameThickness + bottomThickness, length: frameDepth, chamferRadius: 0.005)
        rightFrame.materials = [frameMaterial]
        let rightNode = SCNNode(geometry: rightFrame)
        rightNode.position = SCNVector3(Float(planeWidth/2 + frameThickness/2), Float((bottomThickness - frameThickness)/4), Float(-frameDepth/2))
        planeNode.addChildNode(rightNode)
    }
    
    // MARK: - Particle Effects
    
    /// Adds sparkle particles when a photo loads in AR
    static func addSparkleEffect(to node: SCNNode) {
        let particleSystem = SCNParticleSystem()
        
        // Particle appearance
        particleSystem.birthRate = 20
        particleSystem.particleLifeSpan = 1.0
        particleSystem.particleSize = 0.02
        particleSystem.particleColor = UIColor.systemYellow
        
        // Emission
        particleSystem.emitterShape = .some(SCNSphere(radius: 0.5))
        particleSystem.particleVelocity = 0.2
        particleSystem.spreadingAngle = 360
        
        // Animation
        particleSystem.particleAngularVelocity = 180
        particleSystem.particleColorVariation = SCNVector4(0.2, 0.2, 0.2, 0)
        
        // Add to node temporarily
        let particleNode = SCNNode()
        particleNode.addParticleSystem(particleSystem)
        node.addChildNode(particleNode)
        
        // Remove after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            particleNode.removeFromParentNode()
        }
    }
    
    /// Adds a subtle glow effect to AR photos
    static func addGlowEffect(to planeNode: SCNNode) {
        // Add emission for glow
        if let geometry = planeNode.geometry {
            geometry.firstMaterial?.emission.contents = UIColor.white.withAlphaComponent(0.1)
            geometry.firstMaterial?.emission.intensity = 0.3
        }
    }
    
    // MARK: - Animations
    
    /// Fade-in animation for AR nodes
    static func fadeIn(node: SCNNode, duration: TimeInterval = 0.5) {
        node.opacity = 0
        let fadeIn = SCNAction.fadeIn(duration: duration)
        fadeIn.timingMode = .easeIn
        node.runAction(fadeIn)
    }
    
    // MARK: - Success Animations
    
    /// Shows a success checkmark animation
    static func showSuccessAnimation(in view: UIView, completion: @escaping () -> Void) {
        let checkmarkView = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        checkmarkView.center = view.center
        checkmarkView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.9)
        checkmarkView.layer.cornerRadius = 50
        checkmarkView.alpha = 0
        
        let checkmarkImage = UIImageView(image: UIImage(systemName: "checkmark"))
        checkmarkImage.tintColor = .white
        checkmarkImage.frame = CGRect(x: 25, y: 25, width: 50, height: 50)
        checkmarkView.addSubview(checkmarkImage)
        
        view.addSubview(checkmarkView)
        
        // Animate
        UIView.animate(withDuration: 0.2, animations: {
            checkmarkView.alpha = 1
            checkmarkView.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.2, delay: 0.5, animations: {
                checkmarkView.alpha = 0
                checkmarkView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            }) { _ in
                checkmarkView.removeFromSuperview()
                completion()
            }
        }
        
        // Success haptic
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
