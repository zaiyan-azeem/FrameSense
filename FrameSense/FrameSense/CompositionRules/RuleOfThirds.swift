// FrameSense/FrameSense/CompositionRules/RuleOfThirds.swift

import Vision
import CoreImage

struct RuleOfThirds: CompositionRule {
    let identifier = "ruleOfThirds"
    let priority = 10
    
    // Scoring parameters
    private let minimumScore: Float = 0.75
    private let distanceThreshold: CGFloat = 0.15
    
    func evaluate(_ analysis: FrameAnalysis) -> RuleEvaluation? {
        guard let subjectCenter = analysis.subjectPosition else {
            return nil
        }
        
        // Calculate third lines
        let thirdX = analysis.imageSize.width / 3
        let twoThirdsX = thirdX * 2
        let thirdY = analysis.imageSize.height / 3
        let twoThirdsY = thirdY * 2
        
        // Define intersection points
        let intersections = [
            CGPoint(x: thirdX, y: thirdY),
            CGPoint(x: twoThirdsX, y: thirdY),
            CGPoint(x: thirdX, y: twoThirdsY),
            CGPoint(x: twoThirdsX, y: twoThirdsY)
        ]
        
        // Find nearest intersection
        let (nearestIntersection, distance) = findNearestIntersection(
            to: subjectCenter,
            intersections: intersections
        )
        
        // Calculate score
        let maxDistance = hypot(thirdX, thirdY)
        let normalizedDistance = min(distance / maxDistance, 1.0)
        let score = 1.0 - Float(normalizedDistance)
        
        // Create suggestion if needed
        let suggestion: Suggestion? = score < minimumScore ?
            Suggestion(
                id: "rule-of-thirds-suggestion",
                title: "Consider Rule of Thirds",
                message: "Try placing the main subject at one of the intersection points for better composition.",
                priority: .medium,
                category: .composition
            ) : nil
        
        return RuleEvaluation(
            scoreContribution: score,
            suggestion: suggestion,
            confidence: 0.9,
            metadata: RuleOfThirdsMetadata(
                subjectPosition: subjectCenter,
                nearestIntersection: nearestIntersection,
                imageSize: analysis.imageSize
            )
        )
    }
    
    private func findNearestIntersection(to point: CGPoint, intersections: [CGPoint]) -> (point: CGPoint, distance: CGFloat) {
        var minDistance = CGFloat.greatestFiniteMagnitude
        var nearestIntersection = CGPoint.zero
        
        for intersection in intersections {
            let distance = hypot(point.x - intersection.x, point.y - intersection.y)
            if distance < minDistance {
                minDistance = distance
                nearestIntersection = intersection
            }
        }
        
        return (nearestIntersection, minDistance)
    }
}

// MARK: - Metadata
struct RuleOfThirdsMetadata: RuleMetadata {
    let subjectPosition: CGPoint
    let nearestIntersection: CGPoint
    let imageSize: CGSize
}


//  FrameSense/FrameSense/CompositionRules/CompositionRule.swift

import Foundation

protocol CompositionRule {
    var identifier: String { get }
    var priority: Int { get }
    func evaluate(_ analysis: FrameAnalysis) -> RuleEvaluation?
}
