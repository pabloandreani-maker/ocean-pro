import Foundation

/// Point d’extension pour connecter un modèle ML (Core ML, service externe…).
/// Version actuelle : simple façade sans implémentation concrète (Phase 3 du roadmap).
protocol ModelAdapter {
    /// Retourne un score prédit à partir d’un vecteur de features.
    func predictScore(features: [Double]) -> Score
}

