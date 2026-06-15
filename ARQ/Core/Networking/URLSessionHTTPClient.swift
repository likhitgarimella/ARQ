import Foundation

enum NetworkError: Error {
    case invalidResponse
    case http(code: Int)
}

actor URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func get(request: URLRequest) async throws -> Data {
        let (data, response) = try await session.data(for: request)
        try validate(response: response)
        return data
    }

    private func validate(response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse
        else {
            throw NetworkError
                .invalidResponse
        }

        guard 200..<300 ~= http.statusCode
        else {
            throw NetworkError.http(
                code: http.statusCode
            )
        }
    }
}
