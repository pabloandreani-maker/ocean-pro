import Foundation

/// Cas d’usage : fournir une prédiction lisible par l’UI (score + créneau + explication).
struct GetRecommendations {

    private let calculateScore: CalculateScore

    init(calculateScore: CalculateScore = CalculateScore()) {
        self.calculateScore = calculateScore
    }

    func execute(for data: EnvironmentalData?, in window: DateInterval?) -> Prediction {
        let score = calculateScore.execute(environmentalData: data)

        let explanation = buildExplanation(score: score, data: data, window: window)

        return Prediction(
            score: score,
            recommendedStart: window?.start,
            recommendedEnd: window?.end,
            explanation: explanation
        )
    }

    // MARK: - Private

    private func buildExplanation(score: Score,
                                  data: EnvironmentalData?,
                                  window: DateInterval?) -> String {
        guard let data else {
            return "Conditions incomplètes : affichage d’un score par défaut. Ajoutez plus de données pour obtenir une recommandation personnalisée."
        }

        var parts: [String] = []
        parts.append(String(format: "Score prédictif %.1f/10 (confiance %.0f%%).", score.value, score.confidence * 100))

        if let window {
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            formatter.dateStyle = .none
            let start = formatter.string(from: window.start)
            let end = formatter.string(from: window.end)
            parts.append("Créneau recommandé : \(start)–\(end).")
        }

        // Explication simple basée sur quelques variables clés.
        if data.waveHeight >= 1.0 {
            parts.append("La hauteur de vague est intéressante pour une bonne session.")
        }
        if data.windSpeed <= 15 {
            parts.append("Le vent est modéré, ce qui favorise des conditions plus propres.")
        }

        if parts.count == 1 {
            parts.append("Les conditions sont équilibrées sans facteur dominant particulier.")
        }

        return parts.joined(separator: " ")
    }
}

