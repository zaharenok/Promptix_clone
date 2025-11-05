import Foundation

class APIService {
    static let shared = APIService()

    private var baseURL: String {
        return UserDefaults.standard.string(forKey: "backendURL") ?? "http://localhost:3000"
    }

    private var authToken: String? {
        return UserDefaults.standard.string(forKey: "authToken")
    }

    // MARK: - Auth

    func register(email: String, password: String) async throws -> AuthResponse {
        let url = URL(string: "\(baseURL)/api/auth/register")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["email": email, "password": password]
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        if httpResponse.statusCode != 201 {
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        }

        return try JSONDecoder().decode(AuthResponse.self, from: data)
    }

    func login(email: String, password: String) async throws -> AuthResponse {
        let url = URL(string: "\(baseURL)/api/auth/login")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["email": email, "password": password]
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        if httpResponse.statusCode != 200 {
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        }

        return try JSONDecoder().decode(AuthResponse.self, from: data)
    }

    // MARK: - Prompts

    func executePrompt(promptId: String, selectedText: String, provider: String = "auto", useOwnApiKey: Bool = false, apiKey: String? = nil) async throws -> ExecuteResponse {
        let url = URL(string: "\(baseURL)/api/execute")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body: [String: Any] = [
            "promptId": promptId,
            "selectedText": selectedText,
            "provider": provider,
            "useOwnApiKey": useOwnApiKey
        ]

        if let apiKey = apiKey {
            body["apiKey"] = apiKey
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        if httpResponse.statusCode != 200 {
            let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError.executionError(message: errorResponse?.error ?? "Unknown error")
        }

        return try JSONDecoder().decode(ExecuteResponse.self, from: data)
    }

    func getPrompts() async throws -> [Prompt] {
        let url = URL(string: "\(baseURL)/api/prompts")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(PromptsResponse.self, from: data)
        return response.prompts
    }

    func createPrompt(_ prompt: Prompt) async throws -> Prompt {
        let url = URL(string: "\(baseURL)/api/prompts")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        request.httpBody = try JSONEncoder().encode(prompt)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(PromptResponse.self, from: data)
        return response.prompt
    }

    // MARK: - Usage Stats

    func getUsageStats() async throws -> UsageStats {
        let url = URL(string: "\(baseURL)/api/execute/usage")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(UsageStats.self, from: data)
    }
}

// MARK: - Response Models

struct ExecuteResponse: Codable {
    var success: Bool
    var result: String
    var provider: String
    var model: String
}

struct PromptsResponse: Codable {
    var prompts: [Prompt]
}

struct PromptResponse: Codable {
    var message: String
    var prompt: Prompt
}

struct ErrorResponse: Codable {
    var error: String
}

enum APIError: LocalizedError {
    case invalidResponse
    case serverError(statusCode: Int)
    case executionError(message: String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from server"
        case .serverError(let code):
            return "Server error: \(code)"
        case .executionError(let message):
            return message
        }
    }
}
