// FrameSense/FrameSense/Vision/VisionManager.swift

import Vision
import CoreImage

final class VisionManager: ObservableObject {
    private let sequenceHandler = VNSequenceRequestHandler()
    private let visionQueue = DispatchQueue(label: "com.framesense.vision", qos: .userInitiated)
    
    // Individual requests as properties
    private lazy var faceRequest = VNDetectFaceRectanglesRequest()
    private lazy var saliencyRequest = VNGenerateAttentionBasedSaliencyImageRequest()
    
    // Composite requests array
    private lazy var requests: [VNRequest] = {
        return [faceRequest, saliencyRequest]
    }()
    
    // State
    @Published private(set) var currentAnalysis: FrameAnalysis?
    @Published private(set) var ruleOfThirdsEvaluation: RuleEvaluation?
    
    // Smoothing
    private var lastSubjectPosition: CGPoint?
    private let smoothingFactor: CGFloat = 0.2
    
    func processFrame(_ pixelBuffer: CVPixelBuffer) {
        visionQueue.async { [weak self] in
            guard let self = self else { return }
            
            let imageRequestHandler = VNImageRequestHandler(
                cvPixelBuffer: pixelBuffer,
                orientation: .up,
                options: [:]
            )
            
            do {
                try imageRequestHandler.perform(self.requests)
                
                // Process results using named properties
                let faceObservations = self.faceRequest.results as? [VNFaceObservation] ?? []
                let saliencyObservations = self.saliencyRequest.results as? [VNSaliencyImageObservation] ?? []
                
                // Get image dimensions for analysis
                let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
                let imageSize = ciImage.extent.size
                
                // Create frame analysis
                let analysis = FrameAnalysis(
                    image: ciImage,
                    faceObservations: faceObservations,
                    saliencyObservations: saliencyObservations,
                    imageSize: imageSize,
                    timestamp: Date()
                )
                
                // Apply temporal smoothing to subject position
                if let subjectCenter = self.findSubjectCenter(in: analysis) {
                    let smoothedPosition: CGPoint
                    if let lastPosition = self.lastSubjectPosition {
                        // Apply exponential moving average
                        smoothedPosition = CGPoint(
                            x: lastPosition.x * (1 - self.smoothingFactor) + subjectCenter.x * self.smoothingFactor,
                            y: lastPosition.y * (1 - self.smoothingFactor) + subjectCenter.y * self.smoothingFactor
                        )
                    } else {
                        smoothedPosition = subjectCenter
                    }
                    self.lastSubjectPosition = smoothedPosition
                    
                    // Create a new analysis with smoothed position
                    var smoothedAnalysis = analysis
                    smoothedAnalysis.subjectPosition = smoothedPosition
                    
                    // Evaluate rules with smoothed analysis
                    let rule = RuleOfThirds()
                    let evaluation = rule.evaluate(smoothedAnalysis)
                    
                    DispatchQueue.main.async {
                        self.currentAnalysis = smoothedAnalysis
                        self.ruleOfThirdsEvaluation = evaluation
                    }
                }
                
            } catch {
                print("Vision request failed: \(error)")
            }
        }
    }
    
    private func findSubjectCenter(in analysis: FrameAnalysis) -> CGPoint? {
        // First try to use face detection
        if let face = analysis.faceObservations?.first {
            // Convert from normalized coordinates to image coordinates
            let boundingBox = face.boundingBox
            let x = boundingBox.midX * analysis.imageSize.width
            let y = (1 - boundingBox.midY) * analysis.imageSize.height
            return CGPoint(x: x, y: y)
        }
        
        // Fall back to saliency
        if let saliency = analysis.saliencyObservations?.first,
           let salientObject = saliency.salientObjects?.first {
            let boundingBox = salientObject.boundingBox
            let x = boundingBox.midX * analysis.imageSize.width
            let y = (1 - boundingBox.midY) * analysis.imageSize.height
            return CGPoint(x: x, y: y)
        }
        
        return nil
    }
}
