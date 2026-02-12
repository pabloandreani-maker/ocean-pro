import Foundation

/// Abstraction de persistance pour les sessions.
protocol SessionRepository {
    /// Crée ou remplace une session pour un utilisateur donné dans Firestore.
    func createSession(session: Session, for userId: String) async throws

    /// Récupère toutes les sessions pour un utilisateur donné.
    func fetchSessions(for userId: String) async throws -> [Session]

    /// Supprime une session pour un utilisateur donné.
    func deleteSession(id: String, for userId: String) async throws
}
