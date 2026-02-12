import Foundation

/// Représente une session de surf ou de pêche enregistrée par l’utilisateur.
struct Session: Identifiable, Codable, Hashable {
    typealias ID = UUID

    let id: ID
    let userId: User.ID
    let spotId: Spot.ID
    var startedAt: Date
    var endedAt: Date?

    /// Données environnementales associées à la session (météo, océan, lune, etc.).
    var environmentalData: EnvironmentalData

    /// Note personnelle de l’utilisateur (1–10).
    var personalRating: Int?
}

