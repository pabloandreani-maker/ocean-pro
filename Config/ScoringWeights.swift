import Foundation

/// Poids utilisés par la version 1 du moteur de score (somme pondérée statique).
/// Cette configuration pourra être rendue dynamique par utilisateur à mesure que l’IA évolue.
struct ScoringWeights {
    var waveHeight: Double = 0.15
    var wavePeriod: Double = 0.15
    var windSpeed: Double = 0.10
    var windDirection: Double = 0.10
    var tideLevel: Double = 0.10
    var tidePhase: Double = 0.10
    var pressure: Double = 0.10
    var temperature: Double = 0.10
    var moonPhase: Double = 0.10
}

