import SwiftUI

struct AddSessionView: View {

    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: AddSessionViewModel

    let onSaved: (() -> Void)?

    init(userId: String,
         sessionRepository: SessionRepository,
         spotRepository: SpotRepository,
         onSaved: (() -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: AddSessionViewModel(
            userId: userId,
            spotRepository: spotRepository,
            sessionRepository: sessionRepository
        ))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Spot") {
                    if viewModel.spots.isEmpty {
                        Text("No spots yet")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Spot", selection: $viewModel.selectedSpotId) {
                            ForEach(viewModel.spots, id: \.id) { spot in
                                Text(spot.name).tag(Optional(spot.id))
                            }
                        }
                    }
                }

                Section("Conditions") {
                    TextField("Wave height (m)", value: $viewModel.waveHeight, format: .number)
                        .keyboardType(.decimalPad)
                    TextField("Wave period (s)", value: $viewModel.wavePeriod, format: .number)
                        .keyboardType(.decimalPad)
                    TextField("Wind speed", value: $viewModel.windSpeed, format: .number)
                        .keyboardType(.decimalPad)
                    TextField("Wind direction (°)", value: $viewModel.windDirection, format: .number)
                        .keyboardType(.decimalPad)
                    TextField("Tide level", value: $viewModel.tideLevel, format: .number)
                        .keyboardType(.decimalPad)
                    TextField("Pressure (hPa)", value: $viewModel.pressure, format: .number)
                        .keyboardType(.decimalPad)
                    TextField("Temperature (°C)", value: $viewModel.temperature, format: .number)
                        .keyboardType(.decimalPad)
                    TextField("Moon phase (0–1)", value: $viewModel.moonPhase, format: .number)
                        .keyboardType(.decimalPad)
                }

                Section("Personal rating") {
                    Stepper(value: $viewModel.personalRating, in: 1...10) {
                        Text("Rating: \(viewModel.personalRating)")
                    }
                }

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Add Session")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task {
                            let success = await viewModel.save()
                            if success {
                                onSaved?()
                                dismiss()
                            }
                        }
                    } label: {
                        if viewModel.isSaving {
                            ProgressView()
                        } else {
                            Text("Save")
                        }
                    }
                    .disabled(viewModel.isSaving)
                }
            }
            .task {
                await viewModel.loadSpots()
            }
        }
    }
}

