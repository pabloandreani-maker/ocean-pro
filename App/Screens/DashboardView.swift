import SwiftUI

struct DashboardView: View {

    @StateObject private var viewModel: DashboardViewModel

    private let userId: String
    private let sessionRepository: SessionRepository
    private let spotRepository: SpotRepository

    @State private var isPresentingAddSession: Bool = false

    init(userId: String,
         sessionRepository: SessionRepository,
         spotRepository: SpotRepository) {
        self.userId = userId
        self.sessionRepository = sessionRepository
        self.spotRepository = spotRepository
        _viewModel = StateObject(wrappedValue: DashboardViewModel(
            userId: userId,
            sessionRepository: sessionRepository
        ))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Ocean Pro")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        NavigationLink {
                            SessionListView(
                                userId: userId,
                                sessionRepository: sessionRepository,
                                spotRepository: spotRepository
                            )
                        } label: {
                            Text("Sessions")
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            isPresentingAddSession = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
        }
        .sheet(isPresented: $isPresentingAddSession) {
            AddSessionView(
                userId: userId,
                sessionRepository: sessionRepository,
                spotRepository: spotRepository
            ) {
                Task {
                    await viewModel.loadLatestSession()
                }
            }
        }
        .task {
            await viewModel.loadLatestSession()
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let prediction = viewModel.currentPrediction {
                    scoreCard(prediction: prediction)
                    explanation(prediction: prediction)
                } else if viewModel.isLoading {
                    ProgressView("Calcul du score…")
                } else {
                    Text("Aucune prédiction disponible.")
                        .foregroundStyle(.secondary)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            .padding()
        }
        .background(Color(.systemBackground))
    }

    // MARK: - Subviews

    private func scoreCard(prediction: Prediction) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Score prédictif")
                .font(.headline)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(String(format: "%.1f", prediction.score.value))
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                Text("/ 10")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: prediction.score.value / 10.0)
                .tint(.blue)

            Text(String(format: "Confiance : %.0f%%", prediction.score.confidence * 100))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func explanation(prediction: Prediction) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recommandation")
                .font(.headline)

            if let start = prediction.recommendedStart,
               let end = prediction.recommendedEnd {
                HStack {
                    Image(systemName: "clock")
                    Text(timeRangeString(start: start, end: end))
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Text(prediction.explanation)
                .font(.subheadline)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Helpers

    private func timeRangeString(start: Date, end: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
    }
}


