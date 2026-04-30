// FrameSense/FrameSense/Coaching/Coach.swift

import Foundation

class Coach: ObservableObject {
    @Published private(set) var currentSuggestion: Suggestion?
    private var previousSuggestions: Set<String> = []
    private let suggestionCooldown: TimeInterval = 10 // seconds
    
    func provideSuggestion(basedOn analysis: FrameAnalysis) {
        // In a real implementation, this would evaluate multiple rules
        // and select the most important suggestion
        // For now, we'll just use the Rule of Thirds suggestion if available
        
        // This would be replaced with actual rule evaluation
        let rule = RuleOfThirds()
        if let evaluation = rule.evaluate(analysis),
           let suggestion = evaluation.suggestion,
           !previousSuggestions.contains(suggestion.id) {
            
            previousSuggestions.insert(suggestion.id)
            currentSuggestion = suggestion
            
            // Remove from previous suggestions after cooldown
            DispatchQueue.main.asyncAfter(deadline: .now() + suggestionCooldown) { [weak self] in
                self?.previousSuggestions.remove(suggestion.id)
            }
        }
    }
}
