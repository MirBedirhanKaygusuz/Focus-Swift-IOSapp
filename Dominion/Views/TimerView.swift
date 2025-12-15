//
//  TimerView.swift
//  Dominion
//
//  Focus timer with ScenePhase monitoring for failure detection
//

import SwiftUI

struct TimerView: View {
    @ObservedObject var viewModel: FocusViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ZStack {
                DominionColors.backgroundDark
                    .ignoresSafeArea()

                if viewModel.showFailureAnimation {
                    failureOverlay
                } else if viewModel.showSuccessAnimation {
                    successOverlay
                } else if viewModel.isSessionActive {
                    activeTimerView
                } else {
                    setupView
                }
            }
            .navigationTitle("FOCUS")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .background && viewModel.isSessionActive {
                viewModel.handleBackgroundTransition()
            }
        }
    }

    // MARK: - Setup View
    private var setupView: some View {
        VStack(spacing: 40) {
            Spacer()

            // Duration Selector
            VStack(spacing: 16) {
                Text("SELECT DURATION")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(DominionColors.textSecondary)
                    .tracking(2)

                // Duration Grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(viewModel.durationOptions, id: \.self) { duration in
                        DurationButton(
                            minutes: duration,
                            isSelected: viewModel.selectedDuration == duration
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                viewModel.selectedDuration = duration
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)

            // Tag Selector
            VStack(spacing: 16) {
                Text("SESSION TYPE")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(DominionColors.textSecondary)
                    .tracking(2)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(SessionTag.allCases, id: \.self) { tag in
                            TagButton(
                                tag: tag,
                                isSelected: viewModel.currentSessionTag == tag
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    viewModel.currentSessionTag = tag
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }

            // Potential Earnings Preview
            VStack(spacing: 8) {
                Text("POTENTIAL EARNINGS")
                    .font(.caption2)
                    .foregroundColor(DominionColors.textMuted)
                    .tracking(1)

                Text("+\(FocusSession.calculateEarnings(minutes: viewModel.selectedDuration, tag: viewModel.currentSessionTag))")
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
                    .foregroundColor(DominionColors.accentGreen)

                Text("DOM")
                    .font(.caption)
                    .foregroundColor(DominionColors.textSecondary)
            }

            Spacer()

            // Warning
            warningCard

            // Start Button
            startButton
        }
        .padding(.bottom, 40)
    }

    // MARK: - Active Timer View
    private var activeTimerView: some View {
        VStack(spacing: 40) {
            Spacer()

            // Timer Circle
            ZStack {
                // Background track
                Circle()
                    .stroke(DominionColors.backgroundElevated, lineWidth: 8)
                    .frame(width: 280, height: 280)

                // Progress arc
                Circle()
                    .trim(from: 0, to: viewModel.progress)
                    .stroke(
                        DominionColors.accentGreen,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 280, height: 280)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: viewModel.progress)

                // Time Display
                VStack(spacing: 8) {
                    Text(viewModel.timeString)
                        .font(.system(size: 64, weight: .bold, design: .monospaced))
                        .foregroundColor(DominionColors.textPrimary)

                    Text("REMAINING")
                        .font(.caption)
                        .foregroundColor(DominionColors.textSecondary)
                        .tracking(2)
                }
            }

            // Potential Earnings (at stake)
            VStack(spacing: 4) {
                Text("AT STAKE")
                    .font(.caption2)
                    .foregroundColor(DominionColors.textMuted)
                    .tracking(1)

                Text(viewModel.formattedPotentialEarnings)
                    .font(.title)
                    .fontWeight(.bold)
                    .fontDesign(.monospaced)
                    .foregroundColor(DominionColors.accentYellow)
            }

            Spacer()

            // Warning Message
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(DominionColors.accentRed)
                Text("Leaving this screen will FAIL your session")
                    .font(.caption)
                    .foregroundColor(DominionColors.accentRed)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(DominionColors.accentRed.opacity(0.1))
            )

            // Cancel Button
            Button(action: {
                viewModel.cancelSession()
            }) {
                Text("ABANDON SESSION")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(DominionColors.accentRed)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 24)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(DominionColors.accentRed.opacity(0.5), lineWidth: 1)
                    )
            }
            .padding(.bottom, 40)
        }
    }

    // MARK: - Warning Card
    private var warningCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .font(.title2)
                .foregroundColor(DominionColors.accentYellow)

            VStack(alignment: .leading, spacing: 4) {
                Text("FOCUS LOCK ENABLED")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(DominionColors.accentYellow)

                Text("Leaving the app will result in immediate session failure and zero earnings.")
                    .font(.caption2)
                    .foregroundColor(DominionColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DominionColors.accentYellow.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(DominionColors.accentYellow.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal, 20)
    }

    // MARK: - Start Button
    private var startButton: some View {
        Button(action: {
            viewModel.startSession()
        }) {
            HStack(spacing: 12) {
                Image(systemName: "play.fill")
                Text("BEGIN FOCUS")
                    .fontWeight(.bold)
            }
            .font(.headline)
            .foregroundColor(DominionColors.backgroundDark)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(DominionColors.accentGreen)
            )
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Failure Overlay
    private var failureOverlay: some View {
        ZStack {
            DominionColors.accentRed.opacity(0.15)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Crash Icon
                ZStack {
                    Circle()
                        .fill(DominionColors.accentRed.opacity(0.2))
                        .frame(width: 120, height: 120)

                    Image(systemName: "chart.line.downtrend.xyaxis")
                        .font(.system(size: 50))
                        .foregroundColor(DominionColors.accentRed)
                }
                .modifier(ShakeEffect(animatableData: 1))

                Text("SESSION FAILED")
                    .font(.title)
                    .fontWeight(.black)
                    .foregroundColor(DominionColors.accentRed)
                    .tracking(2)

                Text("MARKET CRASH")
                    .font(.headline)
                    .foregroundColor(DominionColors.accentRed.opacity(0.8))

                VStack(spacing: 8) {
                    Text("EARNINGS LIQUIDATED")
                        .font(.caption)
                        .foregroundColor(DominionColors.textSecondary)
                        .tracking(1)

                    Text("-\(viewModel.selectedDuration * 10)")
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundColor(DominionColors.accentRed)

                    Text("DOM LOST")
                        .font(.caption)
                        .foregroundColor(DominionColors.textMuted)
                }

                Text("You left the app before completion.")
                    .font(.subheadline)
                    .foregroundColor(DominionColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    // MARK: - Success Overlay
    private var successOverlay: some View {
        ZStack {
            DominionColors.accentGreen.opacity(0.1)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Success Icon
                ZStack {
                    Circle()
                        .fill(DominionColors.accentGreen.opacity(0.2))
                        .frame(width: 120, height: 120)

                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 50))
                        .foregroundColor(DominionColors.accentGreen)
                }

                Text("SESSION COMPLETE")
                    .font(.title)
                    .fontWeight(.black)
                    .foregroundColor(DominionColors.accentGreen)
                    .tracking(2)

                Text("PROFIT SECURED")
                    .font(.headline)
                    .foregroundColor(DominionColors.accentGreen.opacity(0.8))

                VStack(spacing: 8) {
                    Text("EARNINGS DEPOSITED")
                        .font(.caption)
                        .foregroundColor(DominionColors.textSecondary)
                        .tracking(1)

                    Text("+\(viewModel.potentialEarnings)")
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundColor(DominionColors.accentGreen)

                    Text("DOM EARNED")
                        .font(.caption)
                        .foregroundColor(DominionColors.textMuted)
                }

                Text("Excellent discipline. Your portfolio grows.")
                    .font(.subheadline)
                    .foregroundColor(DominionColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

// MARK: - Duration Button
struct DurationButton: View {
    let minutes: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(minutes)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .fontDesign(.monospaced)

                Text("MIN")
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? DominionColors.backgroundDark : DominionColors.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? DominionColors.accentGreen : DominionColors.backgroundCard)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Color.clear : DominionColors.backgroundElevated,
                        lineWidth: 1
                    )
            )
        }
    }
}

// MARK: - Tag Button
struct TagButton: View {
    let tag: SessionTag
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(tag.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)

                Text("\(tag.multiplier, specifier: "%.1f")x")
                    .font(.caption2)
                    .fontDesign(.monospaced)
            }
            .foregroundColor(isSelected ? DominionColors.backgroundDark : DominionColors.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? DominionColors.accentGreen : DominionColors.backgroundCard)
            )
        }
    }
}

// MARK: - Shake Effect
struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let shake = sin(animatableData * .pi * 6) * 10
        return ProjectionTransform(CGAffineTransform(translationX: shake, y: 0))
    }
}

#Preview {
    TimerView(viewModel: FocusViewModel())
}
