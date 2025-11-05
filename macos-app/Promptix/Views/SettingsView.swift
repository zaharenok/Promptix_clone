import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingLogin = false

    var body: some View {
        Form {
            Section("Account") {
                if appState.isAuthenticated {
                    if let user = appState.currentUser {
                        HStack {
                            Text("Email:")
                            Text(user.email)
                                .foregroundColor(.secondary)
                        }

                        HStack {
                            Text("Tier:")
                            Text(user.tier.displayName)
                                .foregroundColor(.secondary)
                        }

                        Button("Logout") {
                            appState.logout()
                        }
                    }
                } else {
                    Button("Login / Register") {
                        showingLogin.toggle()
                    }

                    Text("Login to sync prompts and use backend API")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Section("API Configuration") {
                Toggle("Use Backend API", isOn: $appState.settings.useBackendAPI)
                    .onChange(of: appState.settings.useBackendAPI) { _ in
                        appState.saveSettings()
                    }

                if appState.settings.useBackendAPI {
                    TextField("Backend URL", text: $appState.settings.backendURL)
                        .onChange(of: appState.settings.backendURL) { _ in
                            appState.saveSettings()
                        }
                } else {
                    Toggle("Use Own API Key", isOn: $appState.settings.useOwnAPIKey)
                        .onChange(of: appState.settings.useOwnAPIKey) { _ in
                            appState.saveSettings()
                        }

                    if appState.settings.useOwnAPIKey {
                        APIKeysSection()
                    }
                }
            }

            Section("About") {
                HStack {
                    Text("Version:")
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }

                Link("Visit Website", destination: URL(string: "https://promptix.app")!)
                Link("GitHub", destination: URL(string: "https://github.com")!)
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 500, minHeight: 400)
        .sheet(isPresented: $showingLogin) {
            LoginView()
        }
    }
}

struct APIKeysSection: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("API Keys")
                .font(.headline)

            SecureField("OpenAI API Key", text: $appState.settings.apiKeys.openai)
                .onChange(of: appState.settings.apiKeys.openai) { _ in
                    appState.saveSettings()
                }

            SecureField("Grok API Key", text: $appState.settings.apiKeys.grok)
                .onChange(of: appState.settings.apiKeys.grok) { _ in
                    appState.saveSettings()
                }

            SecureField("DeepSeek API Key", text: $appState.settings.apiKeys.deepseek)
                .onChange(of: appState.settings.apiKeys.deepseek) { _ in
                    appState.saveSettings()
                }

            Text("Your API keys are stored locally and never sent to our servers")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var isLogin = true
    @State private var errorMessage = ""
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 20) {
            Text(isLogin ? "Login" : "Register")
                .font(.title)

            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }

            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder)
                .textContentType(.emailAddress)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)
                .textContentType(.password)

            Button(isLogin ? "Login" : "Register") {
                Task {
                    await authenticate()
                }
            }
            .disabled(email.isEmpty || password.isEmpty || isLoading)
            .buttonStyle(.borderedProminent)

            Button(isLogin ? "Need an account? Register" : "Have an account? Login") {
                isLogin.toggle()
                errorMessage = ""
            }
            .buttonStyle(.plain)

            Button("Cancel") {
                dismiss()
            }
            .buttonStyle(.plain)
        }
        .padding()
        .frame(width: 350, height: 300)
    }

    private func authenticate() async {
        isLoading = true
        errorMessage = ""

        do {
            let response: AuthResponse
            if isLogin {
                response = try await APIService.shared.login(email: email, password: password)
            } else {
                response = try await APIService.shared.register(email: email, password: password)
            }

            let user = User(
                id: response.user.id,
                email: response.user.email,
                tier: response.user.tier,
                preferences: User.UserPreferences(),
                hasApiKeys: User.APIKeyStatus()
            )

            await MainActor.run {
                appState.login(token: response.token, user: user)
                dismiss()
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
