// FrameSense/FrameSense/Models/FrameAnalysis.swift

import CoreImage
import Vision

struct FrameAnalysis {
    let image: CIImage
    let faceObservations: [VNFaceObservation]?
    let saliencyObservations: [VNSaliencyImageObservation]?
    let imageSize: CGSize
    let timestamp: Date
    var subjectPosition: CGPoint?
    var brightness: Float = 0.5
    var contrast: Float = 1.0
    var isStable: Bool = true
    var overallScore: Float = 0.0
}

// MARK: - Scoring
struct Score {
    let value: Float // 0-100
    let confidence: Float // 0-1
    let breakdown: [String: Float] // Component scores
}

// MARK: - Rule Evaluation
struct RuleEvaluation {
    let scoreContribution: Float
    let suggestion: Suggestion?
    let confidence: Float
    let metadata: RuleMetadata?
    
    func metadata<T: RuleMetadata>(as type: T.Type) -> T? {
        return metadata as? T
    }
}

// MARK: - Rule Metadata
protocol RuleMetadata { }

// MARK: - Suggestion
struct Suggestion: Identifiable {
    let id: String
    let title: String
    let message: String
    let priority: Priority
    let category: Category
    
    enum Priority: Int, Comparable {
        case low = 0, medium, high
        
        static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }
    
    enum Category {
        case lighting, composition, stability, technical
    }
}
