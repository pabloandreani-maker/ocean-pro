import Foundation

/// Construit le dataset d’entraînement à partir des sessions passées.
/// X = conditions environnementales (features normalisées)
/// Y = note personnelle (personalRating).
struct TrainingDataBuilder {

    struct Sample: Codable, Hashable {
        let features: [Double]
        let label: Double
    }

    private let featureExtractor: FeatureExtractor

    init(featureExtractor: FeatureExtractor = FeatureExtractor()) {
        self.featureExtractor = featureExtractor
    }

    /// Construit un ensemble de samples à partir d’un tableau de sessions.
    func buildSamples(from sessions: [Session]) -> [Sample] {
        sessions.compactMap { session in
            guard
                let rating = session.personalRating,
                rating >= 1, rating <= 10
            else {
                return nil
            }

            let features = featureExtractor.extract(from: session.environmentalData)
            return Sample(features: features.values, label: Double(rating))
        }
    }
}

