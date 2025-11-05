import SwiftUI

struct PromptsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingAddPrompt = false
    @State private var selectedPrompt: Prompt?
    @State private var showingImport = false
    @State private var showingExport = false

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedPrompt) {
                ForEach(appState.prompts) { prompt in
                    PromptListItem(prompt: prompt)
                        .tag(prompt)
                }
                .onDelete(perform: deletePrompts)
            }
            .navigationTitle("Prompts")
            .toolbar {
                ToolbarItemGroup {
                    Button(action: { showingImport.toggle() }) {
                        Label("Import", systemImage: "square.and.arrow.down")
                    }

                    Button(action: { showingExport.toggle() }) {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }

                    Button(action: { showingAddPrompt.toggle() }) {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
        } detail: {
            if let prompt = selectedPrompt {
                PromptDetailView(prompt: prompt)
            } else {
                Text("Select a prompt")
                    .foregroundColor(.secondary)
            }
        }
        .sheet(isPresented: $showingAddPrompt) {
            PromptEditorView(prompt: nil)
        }
        .sheet(isPresented: $showingImport) {
            ImportPromptsView()
        }
        .sheet(isPresented: $showingExport) {
            ExportPromptsView()
        }
    }

    private func deletePrompts(at offsets: IndexSet) {
        for index in offsets {
            let prompt = appState.prompts[index]
            appState.deletePrompt(prompt)
        }
    }
}

struct PromptListItem: View {
    let prompt: Prompt

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(prompt.name)
                    .font(.headline)

                if let description = prompt.description {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            if let hotkey = prompt.hotkey {
                Text(hotkey)
                    .font(.caption)
                    .padding(4)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(4)
            }
        }
        .padding(.vertical, 4)
    }
}

struct PromptDetailView: View {
    let prompt: Prompt
    @EnvironmentObject var appState: AppState
    @State private var showingEdit = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(prompt.name)
                    .font(.title)

                Spacer()

                Button("Edit") {
                    showingEdit.toggle()
                }
            }

            if let description = prompt.description {
                Text(description)
                    .foregroundColor(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Template")
                    .font(.headline)

                TextEditor(text: .constant(prompt.template))
                    .font(.body)
                    .disabled(true)
                    .frame(minHeight: 150)
                    .border(Color.gray.opacity(0.3))
            }

            HStack {
                Text("Category:")
                    .font(.subheadline)
                Text(prompt.category.displayName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Spacer()

                if let hotkey = prompt.hotkey {
                    Text("Hotkey:")
                        .font(.subheadline)
                    Text(hotkey)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Button("Test Prompt") {
                // Test with sample text
                testPrompt()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .sheet(isPresented: $showingEdit) {
            PromptEditorView(prompt: prompt)
        }
    }

    private func testPrompt() {
        // Implement test functionality
        print("Testing prompt: \(prompt.name)")
    }
}

struct PromptEditorView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    let prompt: Prompt?

    @State private var name: String
    @State private var description: String
    @State private var template: String
    @State private var hotkey: String
    @State private var category: Prompt.PromptCategory

    init(prompt: Prompt?) {
        self.prompt = prompt
        _name = State(initialValue: prompt?.name ?? "")
        _description = State(initialValue: prompt?.description ?? "")
        _template = State(initialValue: prompt?.template ?? "")
        _hotkey = State(initialValue: prompt?.hotkey ?? "")
        _category = State(initialValue: prompt?.category ?? .custom)
    }

    var body: some View {
        Form {
            Section("Basic Information") {
                TextField("Name", text: $name)
                TextField("Description", text: $description)
            }

            Section("Template") {
                TextEditor(text: $template)
                    .frame(minHeight: 150)
                    .font(.body)

                Text("Use {selected_text} as placeholder for selected text")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("Configuration") {
                Picker("Category", selection: $category) {
                    ForEach(Prompt.PromptCategory.allCases, id: \.self) { cat in
                        Text(cat.displayName).tag(cat)
                    }
                }

                TextField("Hotkey (optional)", text: $hotkey)
                    .help("Example: ⌘⇧T")
            }

            HStack {
                Button("Cancel") {
                    dismiss()
                }

                Spacer()

                Button(prompt == nil ? "Create" : "Save") {
                    savePrompt()
                }
                .disabled(name.isEmpty || template.isEmpty)
            }
        }
        .padding()
        .frame(width: 500, height: 500)
    }

    private func savePrompt() {
        let newPrompt = Prompt(
            id: prompt?.id,
            name: name,
            description: description.isEmpty ? nil : description,
            template: template,
            hotkey: hotkey.isEmpty ? nil : hotkey,
            category: category
        )

        if prompt == nil {
            appState.addPrompt(newPrompt)
        } else {
            appState.updatePrompt(newPrompt)
        }

        dismiss()
    }
}

struct ImportPromptsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var importText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Import Prompts")
                .font(.title)

            Text("Paste JSON with prompts")
                .foregroundColor(.secondary)

            TextEditor(text: $importText)
                .font(.system(.body, design: .monospaced))
                .border(Color.gray.opacity(0.3))

            HStack {
                Button("Cancel") {
                    dismiss()
                }

                Spacer()

                Button("Import") {
                    importPrompts()
                }
                .disabled(importText.isEmpty)
            }
        }
        .padding()
        .frame(width: 500, height: 400)
    }

    private func importPrompts() {
        guard let data = importText.data(using: .utf8),
              let prompts = try? JSONDecoder().decode([Prompt].self, from: data) else {
            return
        }

        for prompt in prompts {
            appState.addPrompt(prompt)
        }

        dismiss()
    }
}

struct ExportPromptsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var exportText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Export Prompts")
                .font(.title)

            Text("Copy this JSON")
                .foregroundColor(.secondary)

            TextEditor(text: .constant(exportText))
                .font(.system(.body, design: .monospaced))
                .border(Color.gray.opacity(0.3))

            HStack {
                Spacer()

                Button("Copy to Clipboard") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(exportText, forType: .string)
                }

                Button("Done") {
                    dismiss()
                }
            }
        }
        .padding()
        .frame(width: 500, height: 400)
        .onAppear {
            if let data = try? JSONEncoder().encode(appState.prompts),
               let json = String(data: data, encoding: .utf8) {
                exportText = json
            }
        }
    }
}

#Preview {
    PromptsView()
        .environmentObject(AppState())
}
