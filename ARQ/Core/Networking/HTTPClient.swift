import Foundation

protocol HTTPClient: Sendable {
    func get(request: URLRequest) async throws -> Data
}
