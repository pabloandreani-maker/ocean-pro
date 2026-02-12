import Foundation
import FirebaseFirestore

/// Helpers minimalistes pour utiliser Firestore avec async/await.

extension DocumentReference {
    func setDataAsync(_ data: [String: Any]) async throws {
        try await withCheckedThrowingContinuation { continuation in
            self.setData(data) { error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    func deleteAsync() async throws {
        try await withCheckedThrowingContinuation { continuation in
            self.delete { error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }
}

extension CollectionReference {
    func getDocumentsAsync() async throws -> QuerySnapshot {
        try await withCheckedThrowingContinuation { continuation in
            self.getDocuments { snapshot, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let snapshot = snapshot {
                    continuation.resume(returning: snapshot)
                } else {
                    continuation.resume(throwing: NSError(domain: "FirestoreAsync", code: -1, userInfo: [NSLocalizedDescriptionKey: "Empty snapshot"]))
                }
            }
        }
    }
}

