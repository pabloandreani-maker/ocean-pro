import Foundation

/// Détecte des patterns de conditions optimales à partir de l’historique.
/// Version simplifiée : calcule des moyennes conditionnelles sur les meilleures sessions.
struct PatternDetector {

    struct ConditionPattern: Codable, Hashable {
        let averageWaveHeight: Double
        let averageWavePeriod: Double
        let averageWindSpeed: Double
        let averageTideLevel: Double
        let averageTemperature: Double
        let averageMoonPhase: Double
        let minRating: Int
    }

    /// Retourne un pattern basique basé sur les sessions dont la note >= `minRating`.
    func detectBestConditions(from sessions: [Session], minRating: Int = 8) -> ConditionPattern? {
        let filtered = sessions.filter { ($0.personalRating ?? 0) >= minRating }
        guard !filtered.isEmpty else { return nil }

        let count = Double(filtered.count)

        let sumWaveHeight = filtered.reduce(0.0) { $0 + $1.environmentalData.waveHeight }
        let sumWavePeriod = filtered.reduce(0.0) { $0 + $1.environmentalData.wavePeriod }
        let sumWindSpeed = filtered.reduce(0.0) { $0 + $1.environmentalData.windSpeed }
        let sumTideLevel = filtered.reduce(0.0) { $0 + $1.environmentalData.tideLevel }
        let sumTemperature = filtered.reduce(0.0) { $0 + $1.environmentalData.temperature }
        let sumMoonPhase = filtered.reduce(0.0) { $0 + $1.environmentalData.moonPhase }

        return ConditionPattern(
            averageWaveHeight: sumWaveHeight / count,
            averageWavePeriod: sumWavePeriod / count,
            averageWindSpeed: sumWindSpeed / count,
            averageTideLevel: sumTideLevel / count,
            averageTemperature: sumTemperature / count,
            averageMoonPhase: sumMoonPhase / count,
            minRating: minRating
        )
    }
}

