import Foundation

protocol TickerRateCalculator: Sendable {
    func calculateRate(
        ask: Decimal,
        bid: Decimal
    ) -> Decimal
}

struct MidRateCalculator: TickerRateCalculator {
    func calculateRate(
        ask: Decimal,
        bid: Decimal
    ) -> Decimal {
        (ask + bid) / 2
    }
}
