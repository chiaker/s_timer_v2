import Foundation
import Combine

final class PlayerViewModel: ObservableObject {
    @Published private(set) var sequence: TimerSequence
    @Published private(set) var currentStepIndex: Int = 0
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var isCompleted: Bool = false
    @Published private(set) var isCountdown: Bool = false
    @Published private(set) var countdownSeconds: Int = 5

    private var timerCancellable: AnyCancellable?
    private var countdownCancellable: AnyCancellable?

    init(sequence: TimerSequence) {
        self.sequence = sequence
        self.remainingSeconds = sequence.steps.first?.durationSeconds ?? 0
    }

    func start() {
        guard !sequence.steps.isEmpty else { return }
        
        if isCountdown {
            return
        }
        
        isCountdown = true
        countdownSeconds = 5
        startCountdown()
    }

    private func startCountdown() {
        countdownCancellable?.cancel()
        countdownCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                
                if self.countdownSeconds > 1 {
                    self.countdownSeconds -= 1
                    
                } else {
                    self.countdownCancellable?.cancel()
                    self.isCountdown = false
                    self.startWorkout()
                }
            }
    }
    
    private func startWorkout() {
        isRunning = true
        isCompleted = false
        remainingSeconds = sequence.steps[currentStepIndex].durationSeconds
        SoundManager.shared.playStartSound()
        subscribeTimer()
    }

    func pause() {
        if isCountdown {
            countdownCancellable?.cancel()
            isCountdown = false
            countdownSeconds = 5
            return
        }
        
        isRunning = false
        timerCancellable?.cancel()
    }

    func stop() {
        pause()
        currentStepIndex = 0
        remainingSeconds = sequence.steps.first?.durationSeconds ?? 0
        isCompleted = false
        isCountdown = false
        countdownSeconds = 5
    }

    func skipToNext() {
        guard currentStepIndex + 1 < sequence.steps.count else {
            complete()
            return
        }
        currentStepIndex += 1
        remainingSeconds = sequence.steps[currentStepIndex].durationSeconds
        
        SoundManager.shared.playSystemSound()
    }

    func backToPrevious() {
        guard currentStepIndex > 0 else { return }
        currentStepIndex -= 1
        remainingSeconds = sequence.steps[currentStepIndex].durationSeconds
        
        SoundManager.shared.playSystemSound()
    }

    private func complete() {
        pause()
        isCompleted = true
        
        SoundManager.shared.playCompletionSystemSound()
    }

    private func subscribeTimer() {
        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                guard self.isRunning else { return }
                guard self.remainingSeconds > 0 else {
                    self.skipToNext()
                    return
                }
                self.remainingSeconds -= 1
            }
    }
}


