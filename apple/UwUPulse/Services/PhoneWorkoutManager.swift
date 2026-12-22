import Foundation
import HealthKit
import Observation
import PulseKit
import WatchConnectivity

/// iPhone side of the watch workout: starts the watch app, receives the mirrored session
/// and its heart-rate data. The watch sends every sample over WatchConnectivity as well: that
/// wakes this app in the background or relaunches it when the mirrored channel is gone.
@MainActor @Observable
final class PhoneWorkoutManager: NSObject {
    enum Phase: Equatable { case idle, starting, running, stopping }

    private(set) var phase: Phase = .idle
    private(set) var lastError: String?
    private(set) var watchPaired = false
    private(set) var watchAppInstalled = false
    private(set) var authorizationRequested = false
    /// The user declined Health access; only they can change that, in the Health app.
    private(set) var healthDenied = false

    @ObservationIgnored var onHeartRate: ((WatchHeartRate) -> Void)?
    @ObservationIgnored var onStateChange: (() -> Void)?

    private let healthStore = HKHealthStore()
    private var mirroredSession: HKWorkoutSession?
    private var startTimeout: Task<Void, Never>?
    private var stopTimeout: Task<Void, Never>?
    private var staleTimeout: Task<Void, Never>?
    /// The user stopped a start the watch had not answered yet: end it when it does.
    private var cancelledStartAt: Date?
    /// Samples still on their way right after a stop must not look like a new workout.
    private var endedAt: Date?
    /// Newest watch sample forwarded; the same sample arrives on both channels.
    private var lastWatchTs: Int64 = 0

    var healthAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    var linkState: WatchLinkState {
        guard healthAvailable, watchPaired else { return .unavailable }
        return phase == .running || phase == .stopping ? .running : .idle
    }

    /// Must run early at launch: a background launch for a mirrored session delivers it here.
    func setUp() {
        healthStore.workoutSessionMirroringStartHandler = { [weak self] session in
            Task { @MainActor in self?.adopt(session) }
        }
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    func requestAuthorizationIfNeeded() async {
        guard healthAvailable else { return }
        let read: Set<HKObjectType> = [HKQuantityType(.heartRate)]
        let share: Set<HKSampleType> = [HKObjectType.workoutType()]
        do {
            let status = try await healthStore.statusForAuthorizationRequest(toShare: share, read: read)
            if status == .shouldRequest {
                try await healthStore.requestAuthorization(toShare: share, read: read)
            }
            authorizationRequested = true
            healthDenied = healthStore.authorizationStatus(for: HKObjectType.workoutType()) == .sharingDenied
        } catch {
            lastError = error.localizedDescription
        }
    }

    /// Launches the watch app with a workout configuration; the watch then mirrors back.
    func startWorkout() async {
        guard phase == .idle else { return }
        lastError = nil
        cancelledStartAt = nil
        endedAt = nil
        phase = .starting
        notify()
        await requestAuthorizationIfNeeded()
        // Stopped while the Health sheet was open.
        guard phase == .starting else { return }
        guard !healthDenied else {
            phase = .idle
            notify()
            return
        }
        let config = HKWorkoutConfiguration()
        config.activityType = .other
        config.locationType = .indoor
        do {
            try await healthStore.startWatchApp(toHandle: config)
            guard phase == .starting else { return }
            // If no mirrored session arrives, fall back to idle.
            startTimeout?.cancel()
            startTimeout = Task { [weak self] in
                try? await Task.sleep(for: .seconds(20))
                guard !Task.isCancelled, let self, self.phase == .starting else { return }
                self.phase = .idle
                self.lastError = String(localized: "The watch did not start the workout.")
                self.notify()
            }
        } catch {
            guard phase == .starting else { return }
            phase = .idle
            lastError = error.localizedDescription
            notify()
        }
    }

    /// Asks the watch to end (and discard) the workout.
    func stopWorkout() async {
        guard phase != .stopping else { return }
        startTimeout?.cancel()
        guard let session = mirroredSession else {
            // Running without a mirror (heard only over WatchConnectivity): ask the watch directly.
            if phase == .starting { cancelledStartAt = .now }
            askWatchToStop()
            sessionEnded()
            return
        }
        await stop(session)
    }

    private func stop(_ session: HKWorkoutSession) async {
        phase = .stopping
        notify()
        stopTimeout?.cancel()
        stopTimeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, let self, self.phase == .stopping else { return }
            self.askWatchToStop()
            self.sessionEnded()
            self.lastError = String(localized: "The watch did not answer. Stop the workout on your watch.")
        }
        do {
            try await session.sendToRemoteWorkoutSession(data: WorkoutChannelMessage.command(.stop).encoded())
        } catch {
            // Fallback: stop through the mirrored session itself.
            session.stopActivity(with: .now)
        }
    }

    private func askWatchToStop() {
        let link = WCSession.default
        guard WCSession.isSupported(), link.activationState == .activated, link.isReachable else { return }
        link.sendMessage(
            [WorkoutChannelMessage.watchConnectivityKey: WorkoutChannelMessage.command(.stop).encoded()],
            replyHandler: nil, errorHandler: nil)
    }

    /// True once for a start the user stopped before the watch answered.
    private func takeCancelledStart() -> Bool {
        guard let at = cancelledStartAt else { return false }
        cancelledStartAt = nil
        return Date.now.timeIntervalSince(at) < 60
    }

    private func adopt(_ session: HKWorkoutSession) {
        startTimeout?.cancel()
        staleTimeout?.cancel()
        mirroredSession = session
        session.delegate = self
        if takeCancelledStart() {
            Task { await stop(session) }
            return
        }
        phase = .running
        lastError = nil
        notify()
    }

    private func sessionEnded() {
        stopTimeout?.cancel()
        staleTimeout?.cancel()
        mirroredSession = nil
        endedAt = .now
        phase = .idle
        notify()
    }

    /// The mirrored channel is gone, but the watch may still measure and send over
    /// WatchConnectivity: only silence ends the workout here.
    private func mirrorLost() {
        mirroredSession = nil
        if phase == .running { armStaleTimeout() } else { sessionEnded() }
    }

    private func armStaleTimeout() {
        staleTimeout?.cancel()
        staleTimeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(45))
            guard !Task.isCancelled, let self, self.phase == .running, self.mirroredSession == nil else { return }
            self.sessionEnded()
        }
    }

    /// Whether a callback belongs to the session in use, not to an older one.
    private func isCurrent(_ id: ObjectIdentifier) -> Bool {
        mirroredSession.map { ObjectIdentifier($0) } == id
    }

    private func notify() { onStateChange?() }

    fileprivate func handle(_ messages: [WorkoutChannelMessage]) {
        for message in messages {
            switch message {
            case .heartRate(let hr):
                guard LinkLimits.isValidBPM(hr.bpm), hr.ts > lastWatchTs else { continue }
                lastWatchTs = hr.ts
                if phase == .stopping { continue }
                if phase == .idle, let endedAt, Date.now.timeIntervalSince(endedAt) < 5 { continue }
                if takeCancelledStart() {
                    askWatchToStop()
                    endedAt = .now
                    continue
                }
                if phase == .idle || phase == .starting {
                    // Relaunched in the background, or the mirror has not (re)arrived yet.
                    startTimeout?.cancel()
                    phase = .running
                    notify()
                }
                if mirroredSession == nil { armStaleTimeout() }
                onHeartRate?(hr)
            case .command(.stop):
                // The watch ended the workout; only matters when no mirrored session tells us.
                if mirroredSession == nil, phase != .idle { sessionEnded() }
            case .command(.start):
                break
            }
        }
    }

    fileprivate func updateWatch(paired: Bool, installed: Bool) {
        watchPaired = paired
        watchAppInstalled = installed
        notify()
    }
}

extension PhoneWorkoutManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState, date: Date
    ) {
        guard toState == .ended || toState == .stopped else { return }
        let id = ObjectIdentifier(workoutSession)
        Task { @MainActor in
            guard self.isCurrent(id) else { return }
            if toState == .ended { self.sessionEnded() } else { self.phase = .stopping; self.notify() }
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        let message = error.localizedDescription
        let id = ObjectIdentifier(workoutSession)
        Task { @MainActor in
            guard self.isCurrent(id) else { return }
            self.mirrorLost()
            self.lastError = message
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]) {
        let messages = data.compactMap(WorkoutChannelMessage.decode)
        Task { @MainActor in self.handle(messages) }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didDisconnectFromRemoteDeviceWithError error: Error?) {
        let id = ObjectIdentifier(workoutSession)
        Task { @MainActor in
            guard self.isCurrent(id) else { return }
            self.mirrorLost()
        }
    }
}

extension PhoneWorkoutManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let paired = session.isPaired, installed = session.isWatchAppInstalled
        Task { @MainActor in self.updateWatch(paired: paired, installed: installed) }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        let paired = session.isPaired, installed = session.isWatchAppInstalled
        Task { @MainActor in self.updateWatch(paired: paired, installed: installed) }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let data = message[WorkoutChannelMessage.watchConnectivityKey] as? Data,
              let decoded = WorkoutChannelMessage.decode(data) else { return }
        Task { @MainActor in self.handle([decoded]) }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
}

#if DEBUG
extension PhoneWorkoutManager {
    /// `-demo` launch argument (screenshots): a paired watch with a running workout.
    func showDemo() {
        watchPaired = true
        watchAppInstalled = true
        phase = .running
    }
}
#endif
