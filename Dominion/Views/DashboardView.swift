//
//  DashboardView.swift
//  Dominion
//
//  Main dashboard with financial trading aesthetic
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @ObservedObject var viewModel: FocusViewModel
    @Query(sort: \FocusSession.startTime, order: .reverse) private var sessions: [FocusSession]

    private var totalAssets: Int {
        sessions.reduce(0) { $0 + $1.earnedAsset }
    }

    private var todaySessions: [FocusSession] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return sessions.filter { calendar.startOfDay(for: $0.startTime) == today }
    }

    private var todayEarnings: Int {
        todaySessions.reduce(0) { $0 + $1.earnedAsset }
    }

    private var successRate: Double {
        guard !sessions.isEmpty else { return 0 }
        let completed = sessions.filter { $0.status == .completed }.count
        return Double(completed) / Double(sessions.count) * 100
    }

    private var streak: Int {
        var count = 0
        for session in sessions {
            if session.status == .completed {
                count += 1
            } else {
                break
            }
        }
        return count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Total Assets Header
                    totalAssetsCard

                    // Quick Stats Row
                    HStack(spacing: 12) {
                        StatCard(
                            title: "TODAY",
                            value: "+\(todayEarnings)",
                            subtitle: "\(todaySessions.count) sessions",
                            color: todayEarnings > 0 ? DominionColors.accentGreen : DominionColors.textSecondary
                        )

                        StatCard(
                            title: "SUCCESS RATE",
                            value: String(format: "%.1f%%", successRate),
                            subtitle: "All time",
                            color: successRate >= 70 ? DominionColors.accentGreen : DominionColors.accentRed
                        )
                    }

                    HStack(spacing: 12) {
                        StatCard(
                            title: "STREAK",
                            value: "\(streak)",
                            subtitle: "Consecutive",
                            color: DominionColors.accentYellow
                        )

                        StatCard(
                            title: "SESSIONS",
                            value: "\(sessions.count)",
                            subtitle: "Total",
                            color: DominionColors.accentBlue
                        )
                    }

                    // Mini Chart Preview
                    miniChartCard

                    // Recent Activity
                    recentActivityCard
                }
                .padding()
            }
            .background(DominionColors.backgroundDark)
            .navigationTitle("DOMINION")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Total Assets Card
    private var totalAssetsCard: some View {
        VStack(spacing: 8) {
            HStack {
                Text("TOTAL ASSETS")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(DominionColors.textSecondary)
                    .tracking(2)

                Spacer()

                // Live indicator
                HStack(spacing: 4) {
                    Circle()
                        .fill(DominionColors.accentGreen)
                        .frame(width: 6, height: 6)
                    Text("LIVE")
                        .font(.caption2)
                        .foregroundColor(DominionColors.accentGreen)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(totalAssets)")
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(DominionColors.textPrimary)

                Text("DOM")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(DominionColors.textSecondary)

                Spacer()
            }

            // Change indicator
            HStack {
                if viewModel.lastSessionFailed {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down.right")
                        Text("CRASH DETECTED")
                    }
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(DominionColors.accentRed)
                } else if todayEarnings > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right")
                        Text("+\(todayEarnings) today")
                    }
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(DominionColors.accentGreen)
                } else {
                    Text("No activity today")
                        .font(.caption)
                        .foregroundColor(DominionColors.textMuted)
                }

                Spacer()
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DominionColors.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            viewModel.lastSessionFailed ? DominionColors.accentRed.opacity(0.5) : DominionColors.accentGreen.opacity(0.2),
                            lineWidth: 1
                        )
                )
        )
    }

    // MARK: - Mini Chart Card
    private var miniChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("7-DAY PERFORMANCE")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(DominionColors.textSecondary)
                    .tracking(1)

                Spacer()

                NavigationLink(destination: StatsView()) {
                    Text("VIEW ALL")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(DominionColors.accentGreen)
                }
            }

            MiniChartView(sessions: Array(sessions.prefix(30)))
                .frame(height: 80)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DominionColors.backgroundCard)
        )
    }

    // MARK: - Recent Activity Card
    private var recentActivityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("RECENT ACTIVITY")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(DominionColors.textSecondary)
                .tracking(1)

            if sessions.isEmpty {
                Text("No sessions yet. Start your first focus session!")
                    .font(.subheadline)
                    .foregroundColor(DominionColors.textMuted)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                ForEach(Array(sessions.prefix(5)), id: \.id) { session in
                    SessionRowView(session: session)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DominionColors.backgroundCard)
        )
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(DominionColors.textSecondary)
                .tracking(1)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .fontDesign(.monospaced)
                .foregroundColor(color)

            Text(subtitle)
                .font(.caption2)
                .foregroundColor(DominionColors.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DominionColors.backgroundCard)
        )
    }
}

// MARK: - Session Row View
struct SessionRowView: View {
    let session: FocusSession

    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }

    var body: some View {
        HStack {
            // Status indicator
            Rectangle()
                .fill(session.status == .completed ? DominionColors.accentGreen : DominionColors.accentRed)
                .frame(width: 3)
                .cornerRadius(2)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(session.durationMinutes) min • \(session.tag.rawValue)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(DominionColors.textPrimary)

                Text(timeFormatter.string(from: session.startTime))
                    .font(.caption)
                    .foregroundColor(DominionColors.textMuted)
            }

            Spacer()

            if session.status == .completed {
                Text("+\(session.earnedAsset)")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .fontDesign(.monospaced)
                    .foregroundColor(DominionColors.accentGreen)
            } else {
                Text("FAILED")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(DominionColors.accentRed)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Mini Chart View
struct MiniChartView: View {
    let sessions: [FocusSession]

    private var last7DaysData: [(date: Date, earned: Int, failed: Int)] {
        let calendar = Calendar.current
        var data: [(Date, Int, Int)] = []

        for dayOffset in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) else { continue }
            let dayStart = calendar.startOfDay(for: date)

            let daySessions = sessions.filter {
                calendar.startOfDay(for: $0.startTime) == dayStart
            }

            let earned = daySessions.filter { $0.status == .completed }.reduce(0) { $0 + $1.earnedAsset }
            let failed = daySessions.filter { $0.status == .failed }.count * 50 // Visual weight for failures

            data.append((dayStart, earned, failed))
        }

        return data
    }

    private var maxValue: Int {
        max(last7DaysData.map { max($0.earned, $0.failed) }.max() ?? 100, 100)
    }

    var body: some View {
        GeometryReader { geometry in
            let barWidth = (geometry.size.width - CGFloat(6 * 4)) / 7

            HStack(alignment: .bottom, spacing: 4) {
                ForEach(Array(last7DaysData.enumerated()), id: \.offset) { index, data in
                    VStack(spacing: 2) {
                        // Success bar
                        if data.earned > 0 {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(DominionColors.accentGreen)
                                .frame(
                                    width: barWidth,
                                    height: max(4, CGFloat(data.earned) / CGFloat(maxValue) * geometry.size.height * 0.8)
                                )
                        }

                        // Failure bar (shown below)
                        if data.failed > 0 {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(DominionColors.accentRed.opacity(0.7))
                                .frame(
                                    width: barWidth,
                                    height: max(4, CGFloat(data.failed) / CGFloat(maxValue) * geometry.size.height * 0.3)
                                )
                        }

                        // Empty state
                        if data.earned == 0 && data.failed == 0 {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(DominionColors.backgroundElevated)
                                .frame(width: barWidth, height: 4)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    DashboardView(viewModel: FocusViewModel())
        .modelContainer(for: FocusSession.self, inMemory: true)
}
