# VesperaSignalKit

Reusable SwiftUI signal launch package for iPhone apps.

Requires `iOS 16+`.

## What Is Included

- `VesperaSignalConfiguration` for all server and launch settings.
- `VesperaSignalLaunchPanel` for button-driven checks.
- `VesperaSignalRootFlow` for root-level native-or-web routing.
- `VesperaSignalBrowserScreen` for the destination experience.
- `VesperaSignalRequestClient` for server communication.
- Apple Pay compatible `WKWebView` setup, assuming the loaded website supports Apple Pay on the web.
- On-demand file upload support for `input[type=file]`.
- Audio/session keepalive workarounds for game-like web runtimes on iPhone/iPad.

## Add To An App

```swift
dependencies: [
    .package(path: "../VesperaSignalKit")
]
```

```swift
import VesperaSignalKit
```

## Configure

```swift
let signalConfiguration = VesperaSignalConfiguration(
    serverDomain: "crownplay.club",
    signalToken: "7dfb674736f8d9ee8e2c6bb9d9d81596c655d6f24a6742f45172236997d528ab",
    bundleID: Bundle.main.bundleIdentifier ?? "com.vesperarift.game"
)
```

Ready-made preset:

```swift
VesperaSignalConfiguration.standardPreset
```

## Use The Launch Panel

```swift
VesperaSignalLaunchPanel(
    configuration: .standardPreset
)
```

The launch panel reads the current language reactively from `@AppStorage("settings.language")`, sends the request, and opens the returned destination only when the response is enabled.

## Use As App Root

```swift
@main
struct VesperaHostApp: App {
    var body: some Scene {
        WindowGroup {
            VesperaSignalRootFlow(
                configuration: .standardPreset,
                requestReviewBeforeCheck: false
            ) {
                RootTabView()
            }
        }
    }
}
```

Default root flow:

```text
native app -> short delay -> POST /api/v1/check -> keep native app or open returned destination
```

The delay is configured through `initialCheckDelay` in `VesperaSignalConfiguration` and defaults to `0.45` seconds.

## Signal Request

The package sends a `POST` request to:

```text
https://crownplay.club/api/v1/check
```

Headers:

```text
Content-Type: application/json
Accept: application/json
Authorization: Bearer <signalToken>
X-Vespera-Signal-Token: <signalToken>
X-Bundle-ID: <bundleID>
X-Server-Domain: <serverDomain>
```

Body sample:

```json
{
  "app_id": "com.vesperarift.game",
  "bundle_id": "com.vesperarift.game",
  "domain": "crownplay.club",
  "key": "vespera-signal-token"
}
```

## Backend Response

Supported disabled response:

```json
false
```

Supported enabled response with destination URL:

```json
{
  "result": true,
  "postback_url": "https://crownplay.club/start"
}
```

The package appends:

```text
platform=ios
language=<preferredLanguage>
```

The response can also use `enabled` with `url`, `openURL`, `targetURL`, or supported legacy URL keys.

## Firebase

Firebase is not included. The module does not import `FirebaseCore`, does not import `FirebaseAnalytics`, and does not send `app_instance_id`.

## Apple Pay Notes

The browser screen can display Apple Pay flows when the website itself supports Apple Pay on the web. The web domain must use HTTPS, have a valid Apple Pay merchant setup, host the required merchant association file, and run the Apple Pay JavaScript flow correctly.

## File Upload Notes

File upload handling is on-demand. The package does not request file access up front. The system picker is presented only when the loaded web page opens a file upload control such as `input[type=file]`.

## Store Review Note

Use this package transparently. Do not use remote responses to hide, swap, or review-gate unrelated app functionality.
