import Foundation
import FirebaseFirestore

/// Implémentation Firestore pour les spots.
/// Aucune logique métier ici : uniquement mapping <-> Firestore.
final class FirebaseSpotRepository: SpotRepository {

    private let db: Firestore

    init(db: Firestore = Firestore.firestore()) {
        self.db = db
    }

    // MARK: - SpotRepository

    func createSpot(spot: Spot, for userId: String) async throws {
        let docRef = db
            .collection("users")
            .document(userId)
            .collection("spots")
            .document(spot.id.uuidString)

        var data: [String: Any] = [
            "name": spot.name,
            "latitude": spot.latitude,
            "longitude": spot.longitude,
            "type": spot.type.rawValue,
            "createdAt": Timestamp(date: spot.createdAt)
        ]

        // Champs supplémentaires du schéma Firestore.
        data["difficultyLevel"] = "unknown"
        data["seabedType"] = "unknown"

        try await docRef.setDataAsync(data)
    }

    func fetchSpots(for userId: String) async throws -> [Spot] {
        let collection = db
            .collection("users")
            .document(userId)
            .collection("spots")

        let snapshot = try await collection.getDocumentsAsync()

        var result: [Spot] = []

        for document in snapshot.documents {
            let data = document.data()

            guard
                let name = data["name"] as? String,
                let latitude = data["latitude"] as? Double,
                let longitude = data["longitude"] as? Double,
                let typeString = data["type"] as? String
            else {
                continue
            }

            let type = SpotType(rawValue: typeString) ?? .surf

            let createdAt: Date
            if let ts = data["createdAt"] as? Timestamp {
                createdAt = ts.dateValue()
            } else {
                createdAt = Date()
            }

            let spot = Spot(
                id: UUID(uuidString: document.documentID) ?? UUID(),
                name: name,
                latitude: latitude,
                longitude: longitude,
                type: type,
                createdAt: createdAt,
                updatedAt: createdAt
            )

            result.append(spot)
        }

        return result
    }

    func deleteSpot(id: String, for userId: String) async throws {
        let docRef = db
            .collection("users")
            .document(userId)
            .collection("spots")
            .document(id)

        try await docRef.deleteAsync()
    }
}

