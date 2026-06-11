import AVFoundation
import UIKit
import Foundation

enum GameFeedbackCue {
    case extractionSuccess
    case extractionDenied
    case purchaseSuccess
    case expeditionPurchased
    case eventSafe
    case eventRiskySuccess
    case eventRiskyFail
    case anomalyProgress
    case anomalyResolved
}

final class FeedbackController: ObservableObject {
    private var players: [String: AVAudioPlayer] = [:]
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .rigid)
    private let notification = UINotificationFeedbackGenerator()
    private let selection = UISelectionFeedbackGenerator()

    init() {
        VesperaAudioSessionCoordinator.handleSceneBecameActive()
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        notification.prepare()
        selection.prepare()
        ["lumen_chime", "rift_ping_1", "rift_ping_2", "anomaly_burst", "heat_lockout"].forEach(loadPlayer(named:))
    }

    func play(_ cue: GameFeedbackCue) {
        switch cue {
        case .extractionSuccess:
            impactLight.impactOccurred(intensity: 0.5)
            playSound(named: "rift_ping_1", volume: 0.18)

        case .extractionDenied:
            notification.notificationOccurred(.warning)
            playSound(named: "heat_lockout", volume: 0.12)

        case .purchaseSuccess:
            selection.selectionChanged()
            playSound(named: "lumen_chime", volume: 0.22)

        case .expeditionPurchased:
            impactMedium.impactOccurred(intensity: 0.62)
            playSound(named: "lumen_chime", volume: 0.2)

        case .eventSafe:
            selection.selectionChanged()
            playSound(named: "rift_ping_2", volume: 0.16)

        case .eventRiskySuccess:
            notification.notificationOccurred(.success)
            playSound(named: "lumen_chime", volume: 0.24)

        case .eventRiskyFail:
            notification.notificationOccurred(.error)
            playSound(named: "anomaly_burst", volume: 0.14)

        case .anomalyProgress:
            impactMedium.impactOccurred(intensity: 0.58)
            playSound(named: "rift_ping_2", volume: 0.14)

        case .anomalyResolved:
            impactHeavy.impactOccurred(intensity: 0.72)
            notification.notificationOccurred(.success)
            playSound(named: "anomaly_burst", volume: 0.18)
        }
    }

    private func loadPlayer(named name: String) {
        guard let url = soundURL(named: name) else { return }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            players[name] = player
        } catch {
            return
        }
    }

    private func playSound(named name: String, volume: Float) {
        guard let player = players[name] else { return }
        player.volume = volume
        player.currentTime = 0
        player.play()
    }

    func updateAmbient(
        currentTab: OutpostTab,
        sessionProgress: Double,
        nightportLevel: Int,
        coreLevel: Int,
        isSceneFocused: Bool
    ) {
        _ = currentTab
        _ = sessionProgress
        _ = nightportLevel
        _ = coreLevel
        _ = isSceneFocused
        stopAmbient()
    }

    func stopAmbient() {}

    private func soundURL(named name: String) -> URL? {
        if let nestedURL = Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Sounds") {
            return nestedURL
        }
        return Bundle.main.url(forResource: name, withExtension: "wav")
    }
}
