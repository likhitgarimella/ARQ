protocol RatesRepository: Sendable {
    func fetchRates(for currencies: [Currency]) async throws -> [ExchangeRate]
}
