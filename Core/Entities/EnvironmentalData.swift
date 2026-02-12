import Foundation

/// Données environnementales brutes associées à une session.
struct EnvironmentalData: Codable, Hashable {
    var waveHeight: Double      // mètres
    var wavePeriod: Double      // secondes
    var windSpeed: Double       // noeuds ou m/s (à documenter)
    var windDirection: Double   // degrés 0-360
    var tideLevel: Double       // m ou niveau normalisé (à documenter)
    var tidePhase: TidePhase
    var pressure: Double        // hPa
    var temperature: Double     // °C
    var moonPhase: Double       // 0-1
}

enum TidePhase: String, Codable {
    case rising
    case falling
    case high
    case low
}

