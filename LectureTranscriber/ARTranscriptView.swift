import SwiftUI
import RealityKit
import ARKit

struct ARTranscriptView: UIViewRepresentable {
    @Binding var transcriptText: String
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config)
        
        context.coordinator.arView = arView
        context.coordinator.setupTextAnchor(in: arView)
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.updateText(transcriptText)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var arView: ARView?
        var textEntity: ModelEntity?
        var anchorEntity: AnchorEntity?
        
        func setupTextAnchor(in arView: ARView) {
            // Position text 1.5m in front, 0.6m below eye level
            anchorEntity = AnchorEntity(world: [0, -0.6, -1.5])
            arView.scene.addAnchor(anchorEntity!)
        }
        
        func updateText(_ text: String) {
            guard let anchorEntity = anchorEntity else { return }
            
            // Remove old text entity and background
            textEntity?.removeFromParent()
            anchorEntity.children.removeAll()
            
            // Only show last 150 characters to prevent overflow
            let displayText = String(text.suffix(150))
            
            // Create text mesh
            let mesh = MeshResource.generateText(
                displayText,
                extrusionDepth: 0.005,
                font: .systemFont(ofSize: 0.05, weight: .bold),
                containerFrame: CGRect(x: -0.5, y: -0.3, width: 1.0, height: 0.6),
                alignment: .left,
                lineBreakMode: .byWordWrapping
            )
            
            // Create brighter text material with emission
            let textMaterial = UnlitMaterial(color: .white)
            textEntity = ModelEntity(mesh: mesh, materials: [textMaterial])

            // Create dark background panel
            let backgroundMesh = MeshResource.generatePlane(width: 1.0, depth: 0.6)
            let backgroundMaterial = SimpleMaterial(color: UIColor(white: 0, alpha: 0.9), isMetallic: false)
            let backgroundEntity = ModelEntity(mesh: backgroundMesh, materials: [backgroundMaterial])

            // Rotate background to face user (90 degrees around X axis)
            backgroundEntity.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])

            // Position background slightly behind text
            backgroundEntity.position = [0, 0, 0.01]

            // Add both to scene
            anchorEntity.addChild(backgroundEntity)
            anchorEntity.addChild(textEntity!)
        }
    }
}
