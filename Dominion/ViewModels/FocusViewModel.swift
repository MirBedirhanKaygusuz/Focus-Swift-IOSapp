//
//  FocusViewModel.swift
//  Dominion
//
//  Timer management and session logic
//

import Foundation
import SwiftUI
import SwiftData
import Combine

@MainActor
class FocusViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var selectedDuration: Int = 25 // minutes
    @Published var remainingSeconds: Int = 0
    @Published var isSessionActive: Bool = false
    @Published var currentSessionTag: SessionTag = .highROI
    @Published var showFailureAnimation: Bool = false
    @Published var showSuccessAnimation: Bool = false
    @Published var potentialEarnings: Int = 0
    @Published var lastSessionFailed: Bool = false

    // MARK: - Private Properties
    private var modelContext: ModelContext?
    private var timer: Timer?
    private var sessionStartTime: Date?
    private var cancellables = Set<AnyCancellable>()

    // Available duration options
    let durationOptions = [5, 10, 15, 25, 30, 45, 60, 90, 120]

    // MARK: - Computed Properties
    var progress: Double {
        guard selectedDuration > 0 else { return 0 }
        let totalSeconds = selectedDuration * 60
        return Double(totalSeconds - remainingSeconds) / Double(totalSeconds)
    }

    var timeString: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var formattedPotentialEarnings: String {
        return "+\(potentialEarnings)"
    }

    // MARK: - Public Methods
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    func startSession() {
        guard !isSessionActive else { return }

        isSessionActive = true
        sessionStartTime = Date()
        remainingSeconds = selectedDuration * 60
        potentialEarnings = FocusSession.calculateEarnings(minutes: selectedDuration, tag: currentSessionTag)
        lastSessionFailed = false
        showFailureAnimation = false
        showSuccessAnimation = false

        startTimer()
    }

    func handleBackgroundTransition() {
        guard isSessionActive else { return }
        failSession()
    }

    func cancelSession() {
        guard isSessionActive else { return }
        failSession()
    }

    // MARK: - Private Methods
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func tick() {
        guard isSessionActive else { return }

        if remainingSeconds > 0 {
            remainingSeconds -= 1
        } else {
            completeSession()
        }
    }

    private func completeSession() {
        timer?.invalidate()
        timer = nil
        isSessionActive = false

        guard let startTime = sessionStartTime else { return }

        let session = FocusSession(
            startTime: startTime,
            endTime: Date(),
            durationMinutes: selectedDuration,
            status: .completed,
            earnedAsset: potentialEarnings,
            tag: currentSessionTag
        )

        modelContext?.insert(session)
        try? modelContext?.save()

        showSuccessAnimation = true

        // Reset after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.showSuccessAnimation = false
        }
    }

    private func failSession() {
        timer?.invalidate()
        timer = nil
        isSessionActive = false

        guard let startTime = sessionStartTime else { return }

        let elapsedMinutes = max(1, Int(Date().timeIntervalSince(startTime) / 60))

        let session = FocusSession(
            startTime: startTime,
            endTime: Date(),
            durationMinutes: elapsedMinutes,
            status: .failed,
            earnedAsset: 0, // No earnings for failed sessions
            tag: currentSessionTag
        )

        modelContext?.insert(session)
        try? modelContext?.save()

        lastSessionFailed = true
        showFailureAnimation = true
        potentialEarnings = 0

        // Reset after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
            self?.showFailureAnimation = false
        }
    }

    deinit {
        timer?.invalidate()
    }
}
