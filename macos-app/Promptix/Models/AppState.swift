import Foundation
import SwiftUI

class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    @Published var prompts: [Prompt] = []
    @Published var selectedPrompt: Prompt?
    @Published var usageStats: UsageStats?
    @Published var settings: Settings = Settings()

    init() {
        loadSettings()
        loadLocalPrompts()
        checkAuthentication()
    }

    func loadSettings() {
        if let data = UserDefaults.standard.data(forKey: "settings"),
           let settings = try? JSONDecoder().decode(Settings.self, from: data) {
            self.settings = settings
        }
    }

    func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: "settings")
        }
    }

    func loadLocalPrompts() {
        if let data = UserDefaults.standard.data(forKey: "prompts"),
           let prompts = try? JSONDecoder().decode([Prompt].self, from: data) {
            self.prompts = prompts
        } else {
            // Load default prompts
            self.prompts = Prompt.defaultPrompts
            saveLocalPrompts()
        }
    }

    func saveLocalPrompts() {
        if let data = try? JSONEncoder().encode(prompts) {
            UserDefaults.standard.set(data, forKey: "prompts")
        }
    }

    func checkAuthentication() {
        if let token = UserDefaults.standard.string(forKey: "authToken") {
            isAuthenticated = true
            // Fetch user profile
            Task {
                await fetchUserProfile()
            }
        }
    }

    func login(token: String, user: User) {
        UserDefaults.standard.set(token, forKey: "authToken")
        self.isAuthenticated = true
        self.currentUser = user
    }

    func logout() {
        UserDefaults.standard.removeObject(forKey: "authToken")
        self.isAuthenticated = false
        self.currentUser = nil
    }

    func fetchUserProfile() async {
        // Implement API call
    }

    func addPrompt(_ prompt: Prompt) {
        prompts.append(prompt)
        saveLocalPrompts()
    }

    func updatePrompt(_ prompt: Prompt) {
        if let index = prompts.firstIndex(where: { $0.id == prompt.id }) {
            prompts[index] = prompt
            saveLocalPrompts()
        }
    }

    func deletePrompt(_ prompt: Prompt) {
        prompts.removeAll(where: { $0.id == prompt.id })
        saveLocalPrompts()
    }
}

struct Settings: Codable {
    var useBackendAPI: Bool = false
    var backendURL: String = "http://localhost:3000"
    var apiKeys: APIKeys = APIKeys()
    var useOwnAPIKey: Bool = false

    struct APIKeys: Codable {
        var openai: String = ""
        var grok: String = ""
        var deepseek: String = ""
    }
}
