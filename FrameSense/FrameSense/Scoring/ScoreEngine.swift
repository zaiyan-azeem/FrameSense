// FrameSense/FrameSense/Scoring/ScoreEngine.swift

import Foundation

class ScoreEngine: ObservableObject {
    @Published private(set) var currentScore: Score = Score(value: 0, confidence: 0, breakdown: [:])
    private var compositionRules: [CompositionRule] = []
    
    init() {
        setupRules()
    }
    
    private func setupRules() {
        compositionRules = [
            RuleOfThirds()
            // Add more rules here
        ]
    }
    
    func analyze(_ analysis: FrameAnalysis) {
        var totalScore: Float = 0
        var totalWeight: Float = 0
        var breakdown: [String: Float] = [:]
        
        for rule in compositionRules {
            if let evaluation = rule.evaluate(analysis) {
                let weight = Float(rule.priority)
                totalScore += evaluation.scoreContribution * weight
                totalWeight += weight
                breakdown[rule.identifier] = evaluation.scoreContribution
            }
        }
        
        let finalScore = totalWeight > 0 ? (totalScore / totalWeight) * 100 : 0
        let confidence = calculateConfidence(for: analysis)
        
        DispatchQueue.main.async {
            self.currentScore = Score(
                value: finalScore,
                confidence: confidence,
                breakdown: breakdown
            )
        }
    }
    
    private func calculateConfidence(for analysis: FrameAnalysis) -> Float {
        // Simple confidence calculation - can be enhanced
        var confidence: Float = 0.7 // Base confidence
        
        // Increase confidence if we have face detection
        if let faces = analysis.faceObservations, !faces.isEmpty {
            confidence += 0.2
        }
        
        // Adjust based on brightness
        let brightness = analysis.brightness
        if brightness > 0.2 && brightness < 0.8 {
            confidence += 0.1
        }
        
        return min(max(confidence, 0), 1) // Clamp between 0 and 1
    }
}
