import Foundation

/// Cas d’usage : calculer un score prédictif pour une session potentielle.
struct CalculateScore {

    private let scoreEngine: ScoreEngine

    init(scoreEngine: ScoreEngine = ScoreEngine()) {
        self.scoreEngine = scoreEngine
    }

    func execute(environmentalData: EnvironmentalData?) -> Score {
        scoreEngine.calculateScore(from: environmentalData)
    }
}

