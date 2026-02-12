import Foundation

/// ViewModel SwiftUI pour le dashboard principal.
@MainActor
final class DashboardViewModel: ObservableObject {

    @Published var currentPrediction: Prediction?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let userId: String
    private let sessionRepository: SessionRepository
    private let getRecommendations: GetRecommendations

    init(userId: String,
         sessionRepository: SessionRepository,
         getRecommendations: GetRecommendations = GetRecommendations()) {
        self.userId = userId
        self.sessionRepository = sessionRepository
        self.getRecommendations = getRecommendations
    }

    /// Charge les sessions et met à jour le score à partir de la dernière session.
    func loadLatestSession() async {
        isLoading = true
        errorMessage = nil

        do {
            let sessions = try await sessionRepository.fetchSessions(for: userId)
            guard let latest = sessions.sorted(by: { $0.startedAt > $1.startedAt }).first else {
                currentPrediction = defaultPrediction(noSessions: true)
                isLoading = false
                return
            }

            let prediction = getRecommendations.execute(for: latest.environmentalData, in: nil)
            currentPrediction = prediction
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            currentPrediction = defaultPrediction(noSessions: true)
            isLoading = false
        }
    }

    private func defaultPrediction(noSessions: Bool) -> Prediction {
        let score = Score(value: 5.0, confidence: 0.1, isFallback: true)
        let explanation: String
        if noSessions {
            explanation = "No sessions yet. Add your first surf session to get a personalized prediction."
        } else {
            explanation = "Default score shown due to an error while loading data."
        }
        return Prediction(score: score, recommendedStart: nil, recommendedEnd: nil, explanation: explanation)
    }
}

