import Foundation

/// Prédiction retournée par le moteur d’IA pour une fenêtre temporelle donnée.
struct Prediction: Codable, Hashable {
    /// Score prédictif global.
    let score: Score

    /// Créneau recommandé (optionnel) pour la session.
    let recommendedStart: Date?
    let recommendedEnd: Date?

    /// Explication textuelle destinée à l’UI (pas de logique ici).
    let explanation: String
}

