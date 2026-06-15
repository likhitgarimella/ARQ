import Foundation

enum RatesRepositoryError: Error {
    case decoding(Error)
    case noValidRates
}

struct RemoteRatesRepository: RatesRepository {
    private let httpClient: HTTPClient
    private let mapper: TickerMapper

    private let decoder = JSONDecoder()

    init(
        httpClient: HTTPClient,
        mapper: TickerMapper
    ) {
        self.httpClient = httpClient
        self.mapper = mapper
    }

    func fetchRates(
        for currencies: [Currency]
    ) async throws -> [ExchangeRate] {
        let currencyCodes =
            currencies
                .map(\.code)
                .joined(separator: ",")

        let request =
            APIEndpoint
                .tickers(
                    currencies: currencyCodes
                )
                .urlRequest

        let data =
            try await httpClient.get(
                request: request
            )

        do {
            let tickerDTOs =
                try decoder.decode(
                    [TickerDTO].self,
                    from: data
                )

            let rates =
                tickerDTOs.compactMap { dto in
                    try? mapper.convert(
                        dto: dto
                    )
                }

            guard !rates.isEmpty else {
                throw RatesRepositoryError.noValidRates
            }

            return rates
        } catch {
            throw RatesRepositoryError
                .decoding(error)
        }
    }
}
