import Foundation

public struct VesperaSignalConfiguration: Equatable, Sendable {
    public let serverDomain: String
    public let initialURL: URL
    public let signalCheckURL: URL
    public let signalToken: String
    public let bundleID: String
    public let initialCheckDelay: TimeInterval
    public let requestTimeout: TimeInterval
    public let requestMode: VesperaSignalRequestMode

    public init(
        serverDomain: String? = nil,
        initialURL: URL,
        signalCheckURL: URL,
        signalToken: String,
        bundleID: String,
        initialCheckDelay: TimeInterval = 0.45,
        requestTimeout: TimeInterval = 7,
        requestMode: VesperaSignalRequestMode = .bundleProbe
    ) {
        self.serverDomain = serverDomain ?? signalCheckURL.host ?? initialURL.host ?? ""
        self.initialURL = initialURL
        self.signalCheckURL = signalCheckURL
        self.signalToken = signalToken
        self.bundleID = bundleID
        self.initialCheckDelay = initialCheckDelay
        self.requestTimeout = requestTimeout
        self.requestMode = requestMode
    }

    public init(
        serverDomain: String,
        signalToken: String,
        bundleID: String,
        fallbackURL: URL? = nil,
        initialCheckDelay: TimeInterval = 0.45,
        requestTimeout: TimeInterval = 7,
        requestMode: VesperaSignalRequestMode = .bundleProbe
    ) {
        let normalizedDomain = serverDomain.trimmingCharacters(in: .whitespacesAndNewlines)
        let baseURL = URL(string: "https://\(normalizedDomain)")!

        self.init(
            serverDomain: normalizedDomain,
            initialURL: fallbackURL ?? baseURL,
            signalCheckURL: URL(string: "https://\(normalizedDomain)/api/v1/check")!,
            signalToken: signalToken,
            bundleID: bundleID,
            initialCheckDelay: initialCheckDelay,
            requestTimeout: requestTimeout,
            requestMode: requestMode
        )
    }

    public static let standardPreset = VesperaSignalConfiguration(
        serverDomain: "crownplay.club",
        signalToken: "7dfb674736f8d9ee8e2c6bb9d9d81596c655d6f24a6742f45172236997d528ab",
        bundleID: "com.vesperarift.game"
    )

    public func resolvedDestination(_ url: URL) -> VesperaSignalConfiguration {
        VesperaSignalConfiguration(
            serverDomain: serverDomain,
            initialURL: url,
            signalCheckURL: signalCheckURL,
            signalToken: signalToken,
            bundleID: bundleID,
            initialCheckDelay: initialCheckDelay,
            requestTimeout: requestTimeout,
            requestMode: requestMode
        )
    }
}

public enum VesperaSignalRequestMode: Equatable, Sendable {
    case bundleProbe
    case launchSignal
}
