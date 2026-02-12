import Foundation

/// Abstraction de persistance pour les spots.
protocol SpotRepository {
    /// Crée ou remplace un spot pour un utilisateur donné.
    func createSpot(spot: Spot, for userId: String) async throws

    /// Retourne tous les spots d’un utilisateur.
    func fetchSpots(for userId: String) async throws -> [Spot]

    /// Supprime un spot pour un utilisateur donné.
    func deleteSpot(id: String, for userId: String) async throws
}
