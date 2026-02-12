import SwiftUI

struct SessionListView: View {

    @StateObject private var viewModel: SessionListViewModel

    init(userId: String,
         sessionRepository: SessionRepository,
         spotRepository: SpotRepository) {
        _viewModel = StateObject(wrappedValue: SessionListViewModel(
            userId: userId,
            sessionRepository: sessionRepository,
            spotRepository: spotRepository
        ))
    }

    var body: some View {
        List {
            if viewModel.items.isEmpty && !viewModel.isLoading {
                Text("No sessions yet")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                ForEach(viewModel.items) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.spotName)
                            .font(.headline)
                        Text(dateString(item.date))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        if let rating = item.personalRating {
                            Text("Rating: \(rating)")
                                .font(.subheadline)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .overlay {
            if viewModel.isLoading {
                ProgressView()
            }
        }
        .navigationTitle("Sessions")
        .task {
            await viewModel.load()
        }
    }

    private func dateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

