import AVFoundation
import UIKit

class SoundManager {
    static let shared = SoundManager()
    
    private var stepSound: AVAudioPlayer?
    private var completionSound: AVAudioPlayer?
    
    private init() {
        setupSounds()
    }
    
    private func setupSounds() {
        if let stepURL = Bundle.main.url(forResource: "step", withExtension: "wav") {
            stepSound = try? AVAudioPlayer(contentsOf: stepURL)
            stepSound?.prepareToPlay()
        }
        
        if let completionURL = Bundle.main.url(forResource: "completion", withExtension: "wav") {
            completionSound = try? AVAudioPlayer(contentsOf: completionURL)
            completionSound?.prepareToPlay()
        }
    }
    
    func playStepSound() {
        stepSound?.play()
    }
    
    func playCompletionSound() {
        completionSound?.play()
    }
    
    func playSystemSound() {
        AudioServicesPlaySystemSound(1075)
        //1075
        
    }
    
    func playCompletionSystemSound() {
        AudioServicesPlaySystemSound(1008)
        
        
    }
    
    func playStartSound() {
        AudioServicesPlaySystemSound(1008)
    }
    
    func playCountdownSound() {
        AudioServicesPlaySystemSound(1089)
    }
}
