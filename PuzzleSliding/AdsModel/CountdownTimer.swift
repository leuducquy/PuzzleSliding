import Combine
import Foundation

final class CountdownTimer: ObservableObject {
    @Published private(set) var timeLeft: TimeInterval
    private let duration: TimeInterval
    private var deadline: TimeInterval?
    private var subscription: AnyCancellable?

    var isComplete: Bool { timeLeft == 0 }

    init(_ duration: TimeInterval) {
        self.duration = duration
        timeLeft = duration
    }

    func reset() {
        pause()
        timeLeft = duration
    }

    func resumeTimer() {
        guard deadline == nil, !isComplete else { return }
        deadline = ProcessInfo.processInfo.systemUptime + timeLeft
        subscription = Timer.publish(every: 0.2, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.updateTime() }
    }

    func pause() {
        updateTime()
        stop()
    }

    private func updateTime() {
        guard let deadline else { return }
        timeLeft = max(0, deadline - ProcessInfo.processInfo.systemUptime)
        if isComplete { stop() }
    }

    private func stop() {
        subscription = nil
        deadline = nil
    }
}
