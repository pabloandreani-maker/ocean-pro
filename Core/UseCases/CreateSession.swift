import Foundation

/// Cas d’usage : créer une nouvelle session pour un utilisateur.
struct CreateSession {

    func execute(userId: User.ID,
                 spotId: Spot.ID,
                 environmentalData: EnvironmentalData,
                 startedAt: Date = Date()) -> Session {
        Session(
            id: UUID(),
            userId: userId,
            spotId: spotId,
            startedAt: startedAt,
            endedAt: nil,
            environmentalData: environmentalData,
            personalRating: nil
        )
    }
}

