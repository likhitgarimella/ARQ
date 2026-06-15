import Foundation

enum CurrenciesRepositoryError: Error {
    case decoding(Error)
}

struct RemoteCurrenciesRepository: CurrenciesRepository {
    private let httpClient: HTTPClient

    private let decoder = JSONDecoder()

    init(
        httpClient: HTTPClient
    ) {
        self.httpClient = httpClient
    }

    func fetchCurrencies() async throws -> [Currency] {
        let data =
            try await httpClient.get(
                request: APIEndpoint
                    .currencies
                    .urlRequest
            )

        do {
            let currencyCodes =
                try decoder.decode(
                    [String].self,
                    from: data
                )

            return currencyCodes.map {
                Currency(code: $0)
            }
        } catch {
            throw CurrenciesRepositoryError
                .decoding(error)
        }
    }
}
