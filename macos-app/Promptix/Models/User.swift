import Foundation

struct User: Codable {
    var id: String
    var email: String
    var tier: UserTier
    var preferences: UserPreferences
    var hasApiKeys: APIKeyStatus

    enum UserTier: String, Codable {
        case free
        case pro

        var displayName: String {
            switch self {
            case .free: return "Free"
            case .pro: return "Pro"
            }
        }
    }

    struct UserPreferences: Codable {
        var defaultModel: String
        var selectedProvider: String

        init(defaultModel: String = "auto", selectedProvider: String = "auto") {
            self.defaultModel = defaultModel
            self.selectedProvider = selectedProvider
        }
    }

    struct APIKeyStatus: Codable {
        var openai: Bool
        var grok: Bool
        var deepseek: Bool

        init(openai: Bool = false, grok: Bool = false, deepseek: Bool = false) {
            self.openai = openai
            self.grok = grok
            self.deepseek = deepseek
        }
    }
}

struct AuthResponse: Codable {
    var message: String
    var token: String
    var user: UserInfo

    struct UserInfo: Codable {
        var id: String
        var email: String
        var tier: User.UserTier
    }
}

struct UsageStats: Codable {
    var daily: DailyUsage
    var history: [UsageHistory]

    struct DailyUsage: Codable {
        var limit: Int
        var used: Int
        var remaining: Int
    }

    struct UsageHistory: Codable {
        var date: Date
        var provider: String
        var count: Int
        var tokensUsed: Int
    }
}
