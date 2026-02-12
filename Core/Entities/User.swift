import Foundation

/// Représente un utilisateur Ocean Pro (surfeur / pêcheur).
struct User: Identifiable, Codable, Hashable {
    /// Identifiant aligné sur l’UID Firebase Auth.
    let id: String
    var displayName: String
    var preferredSpots: [Spot.ID]
    var createdAt: Date
    var updatedAt: Date
}

