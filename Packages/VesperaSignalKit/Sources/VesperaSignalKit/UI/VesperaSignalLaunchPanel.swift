import SwiftUI

#if canImport(UIKit)
public struct VesperaSignalLaunchPanel: View {
    public let configuration: VesperaSignalConfiguration
    @AppStorage("settings.language") private var preferredLanguage = "en"
    @State private var isLoading = false
    @State private var statusMessage: String?
    @State private var presentedDestination: VesperaSignalPresentedDestination?

    public init(configuration: VesperaSignalConfiguration) {
        self.configuration = configuration
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Signal Check", systemImage: "chart.line.uptrend.xyaxis")
                .font(.headline)
                .foregroundStyle(VesperaSignalTheme.accent)

            Text("Sends the launch signal check and continues with the server-provided destination when available.")
                .font(.subheadline)
                .foregroundStyle(VesperaSignalTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                Task { await loadDestination() }
            } label: {
                HStack {
                    if isLoading {
                        ProgressView()
                            .tint(VesperaSignalTheme.navy)
                    }
                    Text(isLoading ? "Checking..." : "Check and open")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(VesperaSignalTheme.accent)
            .foregroundStyle(VesperaSignalTheme.navy)
            .disabled(isLoading)

            if let statusMessage {
                Text(statusMessage)
                    .font(.footnote)
                    .foregroundStyle(VesperaSignalTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VesperaSignalTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .fullScreenCover(item: $presentedDestination) { destination in
            NavigationStack {
                VesperaSignalBrowserScreen(configuration: destination.configuration)
            }
        }
        .vesperaSignalKeepsAudioAlive()
    }

    @MainActor
    private func loadDestination() async {
        isLoading = true
        statusMessage = nil
        defer { isLoading = false }

        do {
            let client = VesperaSignalRequestClient(configuration: configuration)
            let decision = try await client.loadDecision(preferredLanguage: preferredLanguage)

            guard decision.enabled else {
                statusMessage = "Server returned false. Continuing with the local app."
                return
            }

            guard let url = decision.url else {
                statusMessage = "Server returned true but did not include a URL."
                return
            }

            presentedDestination = VesperaSignalPresentedDestination(
                configuration: configuration.resolvedDestination(url)
            )
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}

public struct VesperaSignalPresentedDestination: Identifiable {
    public let id = UUID()
    public let configuration: VesperaSignalConfiguration

    public init(configuration: VesperaSignalConfiguration) {
        self.configuration = configuration
    }
}
#endif
