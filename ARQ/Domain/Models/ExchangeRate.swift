import Foundation

struct ExchangeRate: Equatable, Sendable {
    let base: Currency
    let quote: Currency
    let value: Decimal
}
