import SwiftUI

struct ExchangeCalculatorView: View {
    @State private var viewModel: ExchangeCalculatorViewModel

    init(viewModel: ExchangeCalculatorViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .animation(.default, value: viewModel.viewState)
            .task {
                guard viewModel.viewState == .idle else {
                    return
                }

                await viewModel.load()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.viewState {
        case .idle, .loading:
            ZStack {
                Color.bgPrimary
                    .ignoresSafeArea()

                ProgressView {
                    Text("Loading currencies")
                }
                .accessibilityIdentifier("loadingView")
            }

        case .error(let message):
            errorView(message)

        case .loaded:
            ExchangeCalculatorLoadedView(viewModel: viewModel)
                .accessibilityIdentifier("loadedView")
        }
    }

    @ViewBuilder
    private func errorView(
        _ message: String
    ) -> some View {
        ZStack {
            Color.bgPrimary
                .ignoresSafeArea()

            VStack {
                ContentUnavailableView(
                    "Couldn't load currencies",
                    systemImage: "wifi.exclamationmark",
                    description: Text(message)
                )
                .accessibilityIdentifier("errorView")

                Button("Try again") {
                    Task {
                        await viewModel.load()
                    }
                }
                .accessibilityIdentifier("retryButton")
            }
        }
    }
}

#Preview("Loaded State") {
    @Previewable
    var viewModel = ExchangeCalculatorViewModel(
        ratesRepository: FakeRatesRepository(),
        currenciesRepository: FallbackCurrenciesRepository()
    )

    ExchangeCalculatorView(viewModel: viewModel)
}

#if DEBUG

struct FakeRatesRepository: RatesRepository {
    func fetchRates(
        for currencies: [Currency]
    ) async throws -> [ExchangeRate] {
        [
            .init(
                base: .usdc,
                quote: .mxn,
                value: Decimal(18.4097)
            ),
            .init(
                base: .usdc,
                quote: .cop,
                value: Decimal(3720)
            ),
            .init(
                base: .usdc,
                quote: .eurc,
                value: Decimal(0.86)
            )
        ]
    }
}

#endif
