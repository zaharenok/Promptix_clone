import SwiftUI
import Charts

struct UsageView: View {
    @EnvironmentObject var appState: AppState
    @State private var isLoading = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Usage Statistics")
                    .font(.title)

                if let stats = appState.usageStats {
                    DailyUsageCard(usage: stats.daily)

                    if !stats.history.isEmpty {
                        UsageHistoryChart(history: stats.history)
                    }
                } else {
                    if isLoading {
                        ProgressView("Loading usage statistics...")
                    } else {
                        Text("No usage data available")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
        }
        .frame(minWidth: 500, minHeight: 400)
        .onAppear {
            Task {
                await loadUsageStats()
            }
        }
    }

    private func loadUsageStats() async {
        isLoading = true
        do {
            let stats = try await APIService.shared.getUsageStats()
            await MainActor.run {
                appState.usageStats = stats
                isLoading = false
            }
        } catch {
            print("Error loading usage stats: \(error)")
            await MainActor.run {
                isLoading = false
            }
        }
    }
}

struct DailyUsageCard: View {
    let usage: UsageStats.DailyUsage

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Usage")
                .font(.headline)

            HStack(spacing: 20) {
                StatItem(title: "Used", value: "\(usage.used)")
                StatItem(title: "Limit", value: "\(usage.limit)")
                StatItem(title: "Remaining", value: "\(usage.remaining)")
            }

            ProgressView(value: Double(usage.used), total: Double(usage.limit))
                .progressViewStyle(.linear)

            Text("\(Int((Double(usage.used) / Double(usage.limit)) * 100))% used")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

struct StatItem: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.title2)
                .fontWeight(.semibold)
        }
    }
}

struct UsageHistoryChart: View {
    let history: [UsageStats.UsageHistory]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Usage History (Last 30 Days)")
                .font(.headline)

            // Note: Charts API requires iOS 16+ / macOS 13+
            // This is a simplified version
            VStack(alignment: .leading, spacing: 8) {
                ForEach(history.prefix(10), id: \.date) { item in
                    HStack {
                        Text(formatDate(item.date))
                            .font(.caption)
                            .frame(width: 100, alignment: .leading)

                        Text(item.provider)
                            .font(.caption)
                            .frame(width: 80, alignment: .leading)

                        Text("\(item.count) requests")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Spacer()

                        Text("\(item.tokensUsed) tokens")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(8)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd"
        return formatter.string(from: date)
    }
}

#Preview {
    UsageView()
        .environmentObject(AppState())
}
