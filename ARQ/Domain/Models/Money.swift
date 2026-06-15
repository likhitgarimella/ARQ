import Foundation

struct Money: Equatable, Sendable {
    let amount: Decimal
    let currency: Currency
}
