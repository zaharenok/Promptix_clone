import AppKit
import ApplicationServices

class TextService {
    static let shared = TextService()

    /// Get selected text from the frontmost application
    func getSelectedText() -> String? {
        // Save current pasteboard contents
        let pasteboard = NSPasteboard.general
        let oldPasteboardContents = pasteboard.string(forType: .string)

        // Clear pasteboard
        pasteboard.clearContents()

        // Simulate Command+C to copy selected text
        let source = CGEventSource(stateID: .hidSystemState)

        // Press Command+C
        let cmdCDown = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: true) // C key
        cmdCDown?.flags = .maskCommand
        let cmdCUp = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: false)
        cmdCUp?.flags = .maskCommand

        cmdCDown?.post(tap: .cghidEventTap)
        cmdCUp?.post(tap: .cghidEventTap)

        // Wait for pasteboard to update
        Thread.sleep(forTimeInterval: 0.1)

        // Get copied text
        let copiedText = pasteboard.string(forType: .string)

        // Restore old pasteboard contents
        if let oldContents = oldPasteboardContents {
            pasteboard.clearContents()
            pasteboard.setString(oldContents, forType: .string)
        }

        return copiedText
    }

    /// Replace selected text with new text
    func replaceSelectedText(with newText: String) {
        let pasteboard = NSPasteboard.general
        let oldPasteboardContents = pasteboard.string(forType: .string)

        // Copy new text to pasteboard
        pasteboard.clearContents()
        pasteboard.setString(newText, forType: .string)

        // Simulate Command+V to paste
        let source = CGEventSource(stateID: .hidSystemState)

        let cmdVDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true) // V key
        cmdVDown?.flags = .maskCommand
        let cmdVUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)
        cmdVUp?.flags = .maskCommand

        cmdVDown?.post(tap: .cghidEventTap)
        cmdVUp?.post(tap: .cghidEventTap)

        // Wait for paste to complete
        Thread.sleep(forTimeInterval: 0.1)

        // Restore old pasteboard contents
        if let oldContents = oldPasteboardContents {
            pasteboard.clearContents()
            pasteboard.setString(oldContents, forType: .string)
        }
    }

    /// Execute prompt on selected text
    func executePromptOnSelectedText(_ prompt: Prompt, appState: AppState) {
        guard let selectedText = getSelectedText(), !selectedText.isEmpty else {
            print("No text selected")
            return
        }

        Task {
            do {
                let settings = appState.settings

                let response: ExecuteResponse

                if settings.useBackendAPI {
                    // Use backend API
                    response = try await APIService.shared.executePrompt(
                        promptId: prompt.id ?? "",
                        selectedText: selectedText,
                        provider: "auto",
                        useOwnApiKey: false
                    )
                } else if settings.useOwnAPIKey {
                    // Use own API key
                    let apiKey = getAPIKey(for: "openai", settings: settings)
                    guard !apiKey.isEmpty else {
                        print("No API key configured")
                        return
                    }

                    response = try await APIService.shared.executePrompt(
                        promptId: prompt.id ?? "",
                        selectedText: selectedText,
                        provider: "openai",
                        useOwnApiKey: true,
                        apiKey: apiKey
                    )
                } else {
                    // Direct API call with user's key
                    let result = try await executeDirectAICall(
                        prompt: prompt,
                        selectedText: selectedText,
                        settings: settings
                    )
                    response = ExecuteResponse(
                        success: true,
                        result: result,
                        provider: "openai",
                        model: "gpt-3.5-turbo"
                    )
                }

                // Replace selected text with result
                DispatchQueue.main.async {
                    self.replaceSelectedText(with: response.result)
                }
            } catch {
                print("Error executing prompt: \(error)")
            }
        }
    }

    private func getAPIKey(for provider: String, settings: Settings) -> String {
        switch provider {
        case "openai": return settings.apiKeys.openai
        case "grok": return settings.apiKeys.grok
        case "deepseek": return settings.apiKeys.deepseek
        default: return ""
        }
    }

    private func executeDirectAICall(prompt: Prompt, selectedText: String, settings: Settings) async throws -> String {
        let apiKey = settings.apiKeys.openai
        guard !apiKey.isEmpty else {
            throw APIError.executionError(message: "No API key configured")
        }

        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let fullPrompt = prompt.template.replacingOccurrences(of: "{selected_text}", with: selectedText)

        let body: [String: Any] = [
            "model": "gpt-3.5-turbo",
            "messages": [
                ["role": "user", "content": fullPrompt]
            ],
            "temperature": 0.7,
            "max_tokens": 2000
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(OpenAIResponse.self, from: data)

        guard let content = response.choices.first?.message.content else {
            throw APIError.executionError(message: "No response from AI")
        }

        return content
    }
}

struct OpenAIResponse: Codable {
    struct Choice: Codable {
        struct Message: Codable {
            var content: String
        }
        var message: Message
    }
    var choices: [Choice]
}
