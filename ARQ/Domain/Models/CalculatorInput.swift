import Foundation

enum ConversionSide: Equatable, Sendable {
    case base
    case quote
}

struct CalculatorInput: Equatable, Sendable {
    let amount: Decimal
    let side: ConversionSide
}
