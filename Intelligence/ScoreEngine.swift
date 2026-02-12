import Foundation

/// Moteur de score – Phase 1 : somme pondérée statique.
/// Cette implémentation respecte les contraintes :
/// - fonctions pures
/// - variables normalisées en entrée (via FeatureExtractor)
/// - fallback déterministe si les données sont incomplètes.
struct ScoreEngine {

    private let weights: ScoringWeights
    private let featureExtractor: FeatureExtractor

    init(weights: ScoringWeights = ScoringWeights(),
         featureExtractor: FeatureExtractor = FeatureExtractor()) {
        self.weights = weights
        self.featureExtractor = featureExtractor
    }

    /// Calcule un score prédictif simple à partir des données environnementales.
    func calculateScore(from data: EnvironmentalData?) -> Score {
        guard let data else {
            // Fallback déterministe : score neutre avec faible confiance.
            return Score(value: 5.0, confidence: 0.1, isFallback: true)
        }

        let features = featureExtractor.extract(from: data)
        let values = features.values

        // On applique les poids dans l’ordre défini dans FeatureExtractor.
        let ws = weights
        let weightVector = [
            ws.waveHeight,
            ws.wavePeriod,
            ws.windSpeed,
            ws.windDirection,
            ws.tideLevel,
            ws.tidePhase,
            ws.pressure,
            ws.temperature,
            ws.moonPhase
        ]

        let totalWeight = weightVector.reduce(0, +)
        guard totalWeight > 0, values.count == weightVector.count else {
            return Score(value: 5.0, confidence: 0.1, isFallback: true)
        }

        var weightedSum: Double = 0
        for (value, weight) in zip(values, weightVector) {
            weightedSum += value * weight
        }

        let normalizedScore0to1 = weightedSum / totalWeight
        let score0to10 = normalizedScore0to1 * 10.0

        // Confiance simple : plus les données sont proches du centre de la plage, plus on est confiant.
        let confidence = max(0.2, min(0.9, 1.0 - abs(normalizedScore0to1 - 0.5)))

        return Score(value: score0to10, confidence: confidence, isFallback: false)
    }
}

