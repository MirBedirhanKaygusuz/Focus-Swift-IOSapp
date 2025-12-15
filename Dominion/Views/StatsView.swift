//
//  StatsView.swift
//  Dominion
//
//  Analytics dashboard with SwiftCharts
//

import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query(sort: \FocusSession.startTime, order: .reverse) private var sessions: [FocusSession]

    private var last7DaysData: [DailyStats] {
        let calendar = Calendar.current
        var data: [DailyStats] = []

        for dayOffset in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) else { continue }
            let dayStart = calendar.startOfDay(for: date)

            let daySessions = sessions.filter {
                calendar.startOfDay(for: $0.startTime) == dayStart
            }

            let completedSessions = daySessions.filter { $0.status == .completed }
            let failedSessions = daySessions.filter { $0.status == .failed }

            let earned = completedSessions.reduce(0) { $0 + $1.earnedAsset }
            let completedMinutes = completedSessions.reduce(0) { $0 + $1.durationMinutes }
            let failedMinutes = failedSessions.reduce(0) { $0 + $1.durationMinutes }

            data.append(DailyStats(
                date: dayStart,
                earned: earned,
                completedMinutes: completedMinutes,
                failedMinutes: failedMinutes,
                completedSessions: completedSessions.count,
                failedSessions: failedSessions.count
            ))
        }

        return data
    }

    private var weeklyTotal: Int {
        last7DaysData.reduce(0) { $0 + $1.earned }
    }

    private var weeklyCompletedMinutes: Int {
        last7DaysData.reduce(0) { $0 + $1.completedMinutes }
    }

    private var weeklyFailedMinutes: Int {
        last7DaysData.reduce(0) { $0 + $1.failedMinutes }
    }

    private var weeklySuccessRate: Double {
        let total = last7DaysData.reduce(0) { $0 + $1.completedSessions + $1.failedSessions }
        let completed = last7DaysData.reduce(0) { $0 + $1.completedSessions }
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total) * 100
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Weekly Summary
                    weeklySummaryCard

                    // Earnings Chart
                    earningsChartCard

                    // Time Distribution Chart
                    timeDistributionCard

                    // Session Breakdown
                    sessionBreakdownCard

                    // All Sessions History
                    allSessionsCard
                }
                .padding()
            }
            .background(DominionColors.backgroundDark)
            .navigationTitle("ANALYTICS")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Weekly Summary Card
    private var weeklySummaryCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("7-DAY SUMMARY")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(DominionColors.textSecondary)
                    .tracking(2)
                Spacer()
            }

            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("EARNED")
                        .font(.caption2)
                        .foregroundColor(DominionColors.textMuted)

                    Text("+\(weeklyTotal)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .fontDesign(.monospaced)
                        .foregroundColor(DominionColors.accentGreen)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("SUCCESS RATE")
                        .font(.caption2)
                        .foregroundColor(DominionColors.textMuted)

                    Text(String(format: "%.0f%%", weeklySuccessRate))
                        .font(.title2)
                        .fontWeight(.bold)
                        .fontDesign(.monospaced)
                        .foregroundColor(weeklySuccessRate >= 70 ? DominionColors.accentGreen : DominionColors.accentRed)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DominionColors.backgroundCard)
        )
    }

    // MARK: - Earnings Chart Card
    private var earningsChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("DAILY EARNINGS")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(DominionColors.textSecondary)
                .tracking(2)

            Chart {
                ForEach(last7DaysData) { stat in
                    BarMark(
                        x: .value("Day", stat.date, unit: .day),
                        y: .value("Earned", stat.earned)
                    )
                    .foregroundStyle(DominionColors.accentGreen.gradient)
                    .cornerRadius(4)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { value in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                        .foregroundStyle(DominionColors.textSecondary)
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                        .foregroundStyle(DominionColors.chartGrid)
                    AxisValueLabel()
                        .foregroundStyle(DominionColors.textSecondary)
                }
            }
            .frame(height: 200)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DominionColors.backgroundCard)
        )
    }

    // MARK: - Time Distribution Card
    private var timeDistributionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("TIME DISTRIBUTION")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(DominionColors.textSecondary)
                .tracking(2)

            Chart {
                ForEach(last7DaysData) { stat in
                    // Completed (positive - green)
                    BarMark(
                        x: .value("Day", stat.date, unit: .day),
                        y: .value("Minutes", stat.completedMinutes)
                    )
                    .foregroundStyle(DominionColors.accentGreen.gradient)
                    .cornerRadius(4)

                    // Failed (negative visualization - red)
                    BarMark(
                        x: .value("Day", stat.date, unit: .day),
                        y: .value("Minutes", -stat.failedMinutes)
                    )
                    .foregroundStyle(DominionColors.accentRed.gradient)
                    .cornerRadius(4)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { value in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                        .foregroundStyle(DominionColors.textSecondary)
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                        .foregroundStyle(DominionColors.chartGrid)
                    AxisValueLabel()
                        .foregroundStyle(DominionColors.textSecondary)
                }
            }
            .frame(height: 180)

            // Legend
            HStack(spacing: 20) {
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(DominionColors.accentGreen)
                        .frame(width: 12, height: 12)
                    Text("Completed (\(weeklyCompletedMinutes) min)")
                        .font(.caption)
                        .foregroundColor(DominionColors.textSecondary)
                }

                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(DominionColors.accentRed)
                        .frame(width: 12, height: 12)
                    Text("Failed (\(weeklyFailedMinutes) min)")
                        .font(.caption)
                        .foregroundColor(DominionColors.textSecondary)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DominionColors.backgroundCard)
        )
    }

    // MARK: - Session Breakdown Card
    private var sessionBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("SESSION BREAKDOWN")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(DominionColors.textSecondary)
                .tracking(2)

            let totalCompleted = last7DaysData.reduce(0) { $0 + $1.completedSessions }
            let totalFailed = last7DaysData.reduce(0) { $0 + $1.failedSessions }
            let total = totalCompleted + totalFailed

            HStack(spacing: 16) {
                // Completed
                VStack(spacing: 8) {
                    Text("\(totalCompleted)")
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(DominionColors.accentGreen)

                    Text("COMPLETED")
                        .font(.caption2)
                        .foregroundColor(DominionColors.textMuted)
                        .tracking(1)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(DominionColors.accentGreen.opacity(0.1))
                )

                // Failed
                VStack(spacing: 8) {
                    Text("\(totalFailed)")
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(DominionColors.accentRed)

                    Text("FAILED")
                        .font(.caption2)
                        .foregroundColor(DominionColors.textMuted)
                        .tracking(1)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(DominionColors.accentRed.opacity(0.1))
                )
            }

            // Progress bar
            if total > 0 {
                GeometryReader { geometry in
                    HStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(DominionColors.accentGreen)
                            .frame(width: geometry.size.width * CGFloat(totalCompleted) / CGFloat(total))

                        RoundedRectangle(cornerRadius: 4)
                            .fill(DominionColors.accentRed)
                            .frame(width: geometry.size.width * CGFloat(totalFailed) / CGFloat(total))
                    }
                }
                .frame(height: 8)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DominionColors.backgroundCard)
        )
    }

    // MARK: - All Sessions Card
    private var allSessionsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("SESSION HISTORY")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(DominionColors.textSecondary)
                    .tracking(2)

                Spacer()

                Text("\(sessions.count) total")
                    .font(.caption)
                    .foregroundColor(DominionColors.textMuted)
            }

            if sessions.isEmpty {
                Text("No sessions recorded yet.")
                    .font(.subheadline)
                    .foregroundColor(DominionColors.textMuted)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                ForEach(Array(sessions.prefix(20)), id: \.id) { session in
                    DetailedSessionRow(session: session)
                    if session.id != sessions.prefix(20).last?.id {
                        Divider()
                            .background(DominionColors.backgroundElevated)
                    }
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

// MARK: - Daily Stats Model
struct DailyStats: Identifiable {
    let id = UUID()
    let date: Date
    let earned: Int
    let completedMinutes: Int
    let failedMinutes: Int
    let completedSessions: Int
    let failedSessions: Int
}

// MARK: - Detailed Session Row
struct DetailedSessionRow: View {
    let session: FocusSession

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, HH:mm"
        return formatter
    }

    var body: some View {
        HStack(spacing: 12) {
            // Status indicator
            Circle()
                .fill(session.status == .completed ? DominionColors.accentGreen : DominionColors.accentRed)
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("\(session.durationMinutes) minutes")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(DominionColors.textPrimary)

                    Text("•")
                        .foregroundColor(DominionColors.textMuted)

                    Text(session.tag.rawValue)
                        .font(.caption)
                        .foregroundColor(DominionColors.textSecondary)
                }

                Text(dateFormatter.string(from: session.startTime))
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
                VStack(alignment: .trailing, spacing: 2) {
                    Text("FAILED")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(DominionColors.accentRed)

                    Text("0 DOM")
                        .font(.caption)
                        .foregroundColor(DominionColors.textMuted)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    StatsView()
        .modelContainer(for: FocusSession.self, inMemory: true)
}
