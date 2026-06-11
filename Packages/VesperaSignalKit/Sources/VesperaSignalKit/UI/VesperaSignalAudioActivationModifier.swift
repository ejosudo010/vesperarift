import SwiftUI

#if canImport(UIKit)
import UIKit

private struct VesperaSignalAudioActivationModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .onAppear {
                VesperaSignalBrowserRuntime.activateGameAudio()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                VesperaSignalBrowserRuntime.activateGameAudio()
            }
    }
}

extension View {
    func vesperaSignalKeepsAudioAlive() -> some View {
        modifier(VesperaSignalAudioActivationModifier())
    }
}
#endif
