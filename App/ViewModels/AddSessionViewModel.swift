import Foundation

@MainActor
final class AddSessionViewModel: ObservableObject {

    @Published var spots: [Spot] = []
    @Published var selectedSpotId: Spot.ID?

    @Published var waveHeight: Double = 1.5
    @Published var wavePeriod: Double = 10
    @Published var windSpeed: Double = 8
    @Published var windDirection: Double = 220
    @Published var tideLevel: Double = 0.5
    @Published var pressure: Double = 1015
    @Published var temperature: Double = 18
    @Published var moonPhase: Double = 0.5
    @Published var personalRating: Int = 7

    @Published var isSaving: Bool = false
    @Published var errorMessage: String?

    private let userId: String
    private let spotRepository: SpotRepository
    private let sessionRepository: SessionRepository
    private let createSessionUseCase: CreateSession

    init(userId: String,
         spotRepository: SpotRepository,
         sessionRepository: SessionRepository,
         createSessionUseCase: CreateSession = CreateSession()) {
        self.userId = userId
        self.spotRepository = spotRepository
        self.sessionRepository = sessionRepository
        self.createSessionUseCase = createSessionUseCase
    }

    func loadSpots() async {
        do {
            let loaded = try await spotRepository.fetchSpots(for: userId)
            spots = loaded
            if selectedSpotId == nil {
                selectedSpotId = spots.first?.id
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Retourne true si la sauvegarde a réussi.
    func save() async -> Bool {
        guard let spotId = selectedSpotId else {
            errorMessage = "Veuillez sélectionner un spot."
            return false
        }

        isSaving = true
        errorMessage = nil

        let env = EnvironmentalData(
            waveHeight: waveHeight,
            wavePeriod: wavePeriod,
            windSpeed: windSpeed,
            windDirection: windDirection,
            tideLevel: tideLevel,
            tidePhase: .rising, // surf uniquement pour l’instant, simplification.
            pressure: pressure,
            temperature: temperature,
            moonPhase: max(0, min(1, moonPhase))
        )

        var session = createSessionUseCase.execute(
            userId: userId,
            spotId: spotId,
            environmentalData: env,
            startedAt: Date()
        )
        session.personalRating = personalRating

        do {
            try await sessionRepository.createSession(session: session, for: userId)
            isSaving = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isSaving = false
            return false
        }
    }
}

