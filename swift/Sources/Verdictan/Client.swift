import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

private final class NoRedirect: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}

public struct Client: Sendable {
    private let base: String
    private let token: String
    private let session: URLSession

    public init(base: String, token: String) throws {
        guard var url = URLComponents(string: base), ["https", "http"].contains(url.scheme),
              url.host != nil, url.user == nil, url.password == nil, url.query == nil,
              url.fragment == nil, ["", "/", "/v1", "/v1/"].contains(url.path),
              token.rangeOfCharacter(from: .newlines) == nil else { throw URLError(.badURL) }
        url.path = "/v1/"
        guard let prefix = url.string else { throw URLError(.badURL) }
        self.base = prefix
        self.token = token
        let config = URLSessionConfiguration.ephemeral
        config.httpShouldSetCookies = false
        config.urlCache = nil
        self.session = URLSession(configuration: config)
    }

    public struct Response: Sendable {
        public let status: Int
        public let body: String
    }

    public func request(_ method: String, _ path: String, _ body: String? = nil) async throws -> Response {
        guard let url = URL(string: base + path) else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = Data(body.utf8)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await session.data(for: request, delegate: NoRedirect())
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        return Response(status: http.statusCode, body: String(decoding: data, as: UTF8.self))
    }

    public func agents() async throws -> Response {
        try await request("GET", "agents")
    }

    public func gateways() async throws -> Response {
        try await request("GET", "gateways")
    }

    public func teams() async throws -> Response {
        try await request("GET", "teams")
    }

    public func policies() async throws -> Response {
        try await request("GET", "policies")
    }

    public func models() async throws -> Response {
        try await request("GET", "models")
    }

    public func chat(_ body: String) async throws -> Response {
        try await request("POST", "chat/completions", body)
    }

    public func responses(_ body: String) async throws -> Response {
        try await request("POST", "responses", body)
    }
}
