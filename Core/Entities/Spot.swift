import Foundation

/// Représente un spot de surf ou de pêche.
struct Spot: Identifiable, Codable, Hashable {
    typealias ID = UUID

    let id: ID
    var name: String
    var latitude: Double
    var longitude: Double
    var type: SpotType
    var createdAt: Date
    var updatedAt: Date
}

enum SpotType: String, Codable {
    case surf
    case fishing
    case both
}

