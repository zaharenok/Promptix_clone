import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            PromptsView()
                .tabItem {
                    Label("Prompts", systemImage: "text.bubble")
                }
                .tag(0)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(1)

            if appState.isAuthenticated {
                UsageView()
                    .tabItem {
                        Label("Usage", systemImage: "chart.bar")
                    }
                    .tag(2)
            }
        }
        .frame(minWidth: 600, minHeight: 400)
    }
}

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            if appState.prompts.isEmpty {
                Text("No prompts available")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ForEach(appState.prompts.prefix(10)) { prompt in
                    Button(action: {
                        TextService.shared.executePromptOnSelectedText(prompt, appState: appState)
                    }) {
                        HStack {
                            Text(prompt.name)
                            Spacer()
                            if let hotkey = prompt.hotkey {
                                Text(hotkey)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            Divider()

            Button("Settings") {
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 250)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
