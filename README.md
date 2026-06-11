# Vespera Rift

Premium SwiftUI iPhone game prototype about surviving and expanding an outpost on Vespera-7, a dark tidally locked planet cut open by bioluminescent rift crystals.

## Core Loop

- Extract the Rift Core to earn Lumen.
- Manage Core Heat, because manual extraction is limited by energy.
- Buy rift modules to improve extraction yield, Core Heat capacity, regeneration and expedition strength.
- Unlock research upgrades that reshape the outpost skyline and strengthen long-run growth.
- Launch expedition windows with skimmers to create short bursts of passive Lumen income.
- React to planetary anomalies by containing, exploiting or evacuating them.
- Recover rare Fragments from events, anomaly exploitation and night expeditions.
- Watch the outpost visually evolve as modules, research and skimmer levels grow.

## New Concept Features

- `VesperaCycleState`: rotating planet cycles alter extraction strength, Core Heat recovery, expedition output and anomaly tempo.
- `OutpostPhase`: Landing Camp, Rift Outpost, Nightport Vespera and Lumen City milestones reshape the command framing.
- `Fragments`: a second rare resource gates high-tier Rift research.
- `AnomalyAction`: anomalies now offer Contain, Exploit and Evacuate choices with different costs and outcomes.
- Module synergies boost heat recovery, expedition rewards and anomaly mitigation.
- Anomalies are themed as Glasswind Surge, Cryo Vein Leak and Ion Crown Flare.
- Economy language is shifted toward Lumen, Core Heat, Rift Modules, Expedition Windows and Skimmer Wing.
- New generated `VesperaRiftLogo` and app icon replace the earlier placeholder brand.

## Main Screens

- `Core`: Rift Core extraction, Core Heat, expedition windows, anomalies and module upgrades.
- `Outpost`: live visualization of the Vespera-7 outpost with inspect zones.
- `Research`: research tree with expedition and rift instrument upgrades.
- `Expeditions`: skimmer shop and skimmer wing expansion.
- `Archive`: statistics, progress and achievements.

## Build

```sh
xcodebuild -project VesperaRift.xcodeproj -scheme VesperaRift -destination 'generic/platform=iOS Simulator' build
```

## Firebase

- Firebase is connected through Swift Package Manager with `FirebaseAnalyticsWithoutAdIdSupport` and `FirebaseMessaging`.
- Add your real `GoogleService-Info.plist` to the `VesperaRift` target. The app safely skips Firebase startup until that file exists.
- Firebase app bundle id should match `com.vesperarift.game`.
- For push delivery, enable APNs in Apple Developer and upload the APNs auth key or certificates in Firebase Console.
- The project includes `VesperaRift.entitlements` with `aps-environment=production` for release signing.

## VesperaSignalKit

- The active local signal package is copied into `Packages/VesperaSignalKit`.
- Xcode links the package product `VesperaSignalKit` from `Packages/VesperaSignalKit`.
- `VesperaSignalBridge.swift` uses `VesperaSignalConfiguration` and `VesperaSignalRootFlow` from VesperaSignalKit v1 for native-or-web launch routing.
