import Foundation

/// Transforme les données environnementales brutes en vecteur de features normalisées.
/// Les normalisations sont simples et déterministes pour rester ML-ready.
struct FeatureExtractor {

    struct Features {
        /// Vecteur de features normalisées (0–1 ou proche).
        let values: [Double]
    }

    /// Extrait un vecteur de features à partir des données environnementales.
    /// Toutes les fonctions IA doivent être **pures** : pas d’effets de bord.
    func extract(from data: EnvironmentalData) -> Features {
        let waveHeight = normalize(value: data.waveHeight, min: 0.0, max: 5.0)
        let wavePeriod = normalize(value: data.wavePeriod, min: 3.0, max: 20.0)
        let windSpeed = normalize(value: data.windSpeed, min: 0.0, max: 40.0)
        let windDirection = normalizeDirection(degrees: data.windDirection)
        let tideLevel = normalize(value: data.tideLevel, min: -2.0, max: 2.0)
        let tidePhase = encodeTidePhase(data.tidePhase)
        let pressure = normalize(value: data.pressure, min: 980.0, max: 1035.0)
        let temperature = normalize(value: data.temperature, min: 5.0, max: 30.0)
        let moonPhase = clamp01(data.moonPhase)

        let values = [
            waveHeight,
            wavePeriod,
            windSpeed,
            windDirection,
            tideLevel,
            tidePhase,
            pressure,
            temperature,
            moonPhase
        ]

        return Features(values: values)
    }

    // MARK: - Normalisation helpers

    private func normalize(value: Double, min: Double, max: Double) -> Double {
        guard max > min else { return 0.5 }
        let clamped = max(min, min(value, max))
        return (clamped - min) / (max - min)
    }

    private func normalizeDirection(degrees: Double) -> Double {
        // 0–360 → 0–1 circulaire
        let normalized = degrees.truncatingRemainder(dividingBy: 360)
        return (normalized < 0 ? normalized + 360 : normalized) / 360.0
    }

    private func encodeTidePhase(_ phase: TidePhase) -> Double {
        switch phase {
        case .rising: return 0.25
        case .high: return 0.5
        case .falling: return 0.75
        case .low: return 1.0
        }
    }

    private func clamp01(_ value: Double) -> Double {
        return max(0, min(1, value))
    }
}

