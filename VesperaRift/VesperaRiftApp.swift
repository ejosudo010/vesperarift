import SwiftUI

@main
struct VesperaRiftApp: App {
    @UIApplicationDelegateAdaptor(FirebaseAppDelegate.self) private var firebaseAppDelegate
    @Environment(\.scenePhase) private var scenePhase

    init() {
        VesperaAudioSessionCoordinator.bootstrap()
    }

    var body: some Scene {
        WindowGroup {
            VesperaSignalLaunchEntry {
                VesperaRootView()
            }
            .onAppear {
                VesperaAudioSessionCoordinator.handleSceneBecameActive()
            }
            .onChange(of: scenePhase) { newPhase in
                guard newPhase == .active else { return }
                VesperaAudioSessionCoordinator.handleSceneBecameActive()
            }
        }
    }
}
