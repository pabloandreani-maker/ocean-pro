import Foundation

/// Score prédictif global sur 0–10.
struct Score: Codable, Hashable {
    /// Valeur normalisée sur 0–10.
    let value: Double

    /// Niveau de confiance (0–1).
    let confidence: Double

    /// Indication pour savoir si ce score est un fallback déterministe.
    let isFallback: Bool

    init(value: Double, confidence: Double, isFallback: Bool = false) {
        self.value = max(0, min(10, value))
        self.confidence = max(0, min(1, confidence))
        self.isFallback = isFallback
    }
}

