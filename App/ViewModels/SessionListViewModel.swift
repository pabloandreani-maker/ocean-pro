import Foundation

@MainActor
final class SessionListViewModel: ObservableObject {

    struct Item: Identifiable {
        let id: UUID
        let spotName: String
        let date: Date
        let personalRating: Int?
    }

    @Published var items: [Item] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let userId: String
    private let sessionRepository: SessionRepository
    private let spotRepository: SpotRepository

    init(userId: String,
         sessionRepository: SessionRepository,
         spotRepository: SpotRepository) {
        self.userId = userId
        self.sessionRepository = sessionRepository
        self.spotRepository = spotRepository
    }

    func load() async {
        isLoading = true
        errorMessage = nil

        do {
            async let sessionsTask = sessionRepository.fetchSessions(for: userId)
            async let spotsTask = spotRepository.fetchSpots(for: userId)

            let (sessions, spots) = try await (sessionsTask, spotsTask)

            let spotById = Dictionary(uniqueKeysWithValues: spots.map { ($0.id, $0) })

            let mapped: [Item] = sessions.map { session in
                let spotName = spotById[session.spotId]?.name ?? "Unknown spot"
                return Item(
                    id: session.id,
                    spotName: spotName,
                    date: session.startedAt,
                    personalRating: session.personalRating
                )
            }
            .sorted { $0.date > $1.date }

            items = mapped
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
}

