import VesperaSignalKit
import AVFoundation
import SwiftUI

enum VesperaSignalBridge {
    static let launchConfig = VesperaSignalConfiguration(
        serverDomain: "crownplay.club",
        signalToken: "7dfb674736f8d9ee8e2c6bb9d9d81596c655d6f24a6742f45172236997d528ab",
        bundleID: "com.vesperarift.game"
    )
}

enum VesperaAudioSessionCoordinator {
    static func bootstrap() {
        activatePlaybackSession()
    }

    static func handleSceneBecameActive() {
        activatePlaybackSession()
    }

    private static func activatePlaybackSession() {
        let audioSession = AVAudioSession.sharedInstance()

        do {
            try audioSession.setCategory(
                .playback,
                mode: .moviePlayback,
                options: [.mixWithOthers, .allowAirPlay, .allowBluetoothA2DP]
            )
            try audioSession.setActive(true, options: [])
        } catch {
            #if DEBUG
            print("VesperaAudioSessionCoordinator activation failed: \(error)")
            #endif
        }
    }
}

struct VesperaSignalLaunchEntry<NativeContent: View>: View {
    private let nativeContent: () -> NativeContent

    init(
        languageCode: String = Locale.current.language.languageCode?.identifier ?? "en",
        @ViewBuilder content: @escaping () -> NativeContent
    ) {
        _ = languageCode
        self.nativeContent = content
    }

    var body: some View {
        VesperaSignalRootFlow(
            configuration: VesperaSignalBridge.launchConfig,
            requestReviewBeforeCheck: false
        ) {
            nativeContent()
        }
    }
}
