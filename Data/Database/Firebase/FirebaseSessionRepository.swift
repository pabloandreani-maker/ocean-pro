import Foundation
import FirebaseFirestore

/// Implémentation Firestore pour les sessions.
/// Aucune logique métier ici : uniquement mapping <-> Firestore.
final class FirebaseSessionRepository: SessionRepository {

    private let db: Firestore

    init(db: Firestore = Firestore.firestore()) {
        self.db = db
    }

    // MARK: - SessionRepository

    func createSession(session: Session, for userId: String) async throws {
        let docRef = db
            .collection("users")
            .document(userId)
            .collection("sessions")
            .document(session.id.uuidString)

        let env = session.environmentalData

        var envRaw: [String: Any] = [
            "waveHeight": env.waveHeight,
            "wavePeriod": env.wavePeriod,
            "windSpeed": env.windSpeed,
            "windDirection": env.windDirection,
            "tideLevel": env.tideLevel,
            "pressure": env.pressure,
            "temperature": env.temperature,
            "moonPhase": env.moonPhase
        ]

        // Extension légère du schéma pour ne pas perdre tidePhase (encodage string).
        envRaw["tidePhase"] = env.tidePhase.rawValue

        var data: [String: Any] = [
            "spotId": session.spotId.uuidString,
            "mode": "unknown", // le mode réel pourra être géré plus tard au niveau domaine.
            "createdAt": Timestamp(date: session.startedAt),
            "envRaw": envRaw,
            "scoreV1": 0.0,
            "confidenceV1": 0.0,
            "schemaVersion": 1,
            "modelVersion": 1
        ]

        if let rating = session.personalRating {
            data["personalRating"] = rating
        }

        try await docRef.setDataAsync(data)
    }

    func fetchSessions(for userId: String) async throws -> [Session] {
        let collection = db
            .collection("users")
            .document(userId)
            .collection("sessions")

        let snapshot = try await collection.getDocumentsAsync()

        var result: [Session] = []
        for document in snapshot.documents {
            guard
                let spotIdString = document.data()["spotId"] as? String,
                let spotUUID = UUID(uuidString: spotIdString)
            else {
                continue
            }

            let data = document.data()

            let createdAt: Date
            if let ts = data["createdAt"] as? Timestamp {
                createdAt = ts.dateValue()
            } else {
                createdAt = Date()
            }

            let personalRating = data["personalRating"] as? Int

            let envDict = data["envRaw"] as? [String: Any] ?? [:]

            let waveHeight = envDict["waveHeight"] as? Double ?? 0
            let wavePeriod = envDict["wavePeriod"] as? Double ?? 0
            let windSpeed = envDict["windSpeed"] as? Double ?? 0
            let windDirection = envDict["windDirection"] as? Double ?? 0
            let tideLevel = envDict["tideLevel"] as? Double ?? 0
            let pressure = envDict["pressure"] as? Double ?? 0
            let temperature = envDict["temperature"] as? Double ?? 0
            let moonPhase = envDict["moonPhase"] as? Double ?? 0

            let tidePhaseString = envDict["tidePhase"] as? String
            let tidePhase = TidePhase(rawValue: tidePhaseString ?? "") ?? .rising

            let env = EnvironmentalData(
                waveHeight: waveHeight,
                wavePeriod: wavePeriod,
                windSpeed: windSpeed,
                windDirection: windDirection,
                tideLevel: tideLevel,
                tidePhase: tidePhase,
                pressure: pressure,
                temperature: temperature,
                moonPhase: moonPhase
            )

            let session = Session(
                id: UUID(uuidString: document.documentID) ?? UUID(),
                userId: userId,
                spotId: spotUUID,
                startedAt: createdAt,
                endedAt: nil,
                environmentalData: env,
                personalRating: personalRating
            )

            result.append(session)
        }

        return result
    }

    func deleteSession(id: String, for userId: String) async throws {
        let docRef = db
            .collection("users")
            .document(userId)
            .collection("sessions")
            .document(id)

        try await docRef.deleteAsync()
    }
}

