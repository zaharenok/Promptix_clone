import Foundation

struct Prompt: Identifiable, Codable, Hashable {
    var id: String?
    var name: String
    var description: String?
    var template: String
    var hotkey: String?
    var category: PromptCategory
    var isSystem: Bool = false
    var createdAt: Date?
    var updatedAt: Date?

    enum PromptCategory: String, Codable, CaseIterable {
        case translation
        case grammar
        case improvement
        case custom
        case summarization
        case other

        var displayName: String {
            switch self {
            case .translation: return "Translation"
            case .grammar: return "Grammar"
            case .improvement: return "Improvement"
            case .custom: return "Custom"
            case .summarization: return "Summarization"
            case .other: return "Other"
            }
        }
    }

    init(id: String? = nil, name: String, description: String? = nil, template: String, hotkey: String? = nil, category: PromptCategory = .custom) {
        self.id = id ?? UUID().uuidString
        self.name = name
        self.description = description
        self.template = template
        self.hotkey = hotkey
        self.category = category
    }
}

// Default prompts
extension Prompt {
    static let defaultPrompts: [Prompt] = [
        Prompt(
            name: "Translate to English",
            description: "Translate selected text to English",
            template: "Translate the following text to English:\n\n{selected_text}",
            hotkey: "⌘⇧T",
            category: .translation
        ),
        Prompt(
            name: "Fix Grammar",
            description: "Fix grammar and spelling errors",
            template: "Fix all grammar and spelling errors in the following text. Return only the corrected text:\n\n{selected_text}",
            hotkey: "⌘⇧G",
            category: .grammar
        ),
        Prompt(
            name: "Improve Writing",
            description: "Improve and enhance the text",
            template: "Improve and enhance the following text to make it more clear, concise, and professional:\n\n{selected_text}",
            hotkey: "⌘⇧I",
            category: .improvement
        ),
        Prompt(
            name: "Summarize",
            description: "Create a brief summary",
            template: "Summarize the following text in 2-3 sentences:\n\n{selected_text}",
            hotkey: "⌘⇧S",
            category: .summarization
        ),
    ]
}
