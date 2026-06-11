import Foundation

enum AnomalyResponseResult {
    case denied
    case progress
    case resolved
}

enum AnomalyAction {
    case contain
    case exploit
    case evacuate
}

enum EventResolutionResult {
    case denied
    case safe
    case riskySuccess
    case riskyFail
}

enum OutpostTab: String, CaseIterable, Identifiable {
    case core
    case outpost
    case research
    case expeditions
    case archive

    var id: String { rawValue }
}

enum OutpostPhase: Int, CaseIterable {
    case landingCamp = 1
    case riftOutpost = 2
    case nightportOutpost = 3
    case lumenCity = 4

    var title: String {
        switch self {
        case .landingCamp:
            return "Landing Camp"
        case .riftOutpost:
            return "Rift Outpost"
        case .nightportOutpost:
            return "Nightport Outpost"
        case .lumenCity:
            return "Lumen City"
        }
    }

    var detail: String {
        switch self {
        case .landingCamp:
            return "A fragile heat shelter anchored beside the first crystal seam."
        case .riftOutpost:
            return "The rift shelf is mapped and the first living crystal rigs are awake."
        case .nightportOutpost:
            return "Skimmer traffic and aurora conduits turn the edge into a working outpost."
        case .lumenCity:
            return "Vespera-7 glows around a mature city of heat pylons, towers and rift light."
        }
    }
}

enum VesperaCycleState: Int, CaseIterable, Codable {
    case calm
    case riftBloom
    case ionNight
    case pressureFront

    var title: String {
        switch self {
        case .calm:
            return "Calm Verge"
        case .riftBloom:
            return "Rift Bloom"
        case .ionNight:
            return "Ion Night"
        case .pressureFront:
            return "Pressure Front"
        }
    }

    var shortLabel: String {
        switch self {
        case .calm:
            return "Calm"
        case .riftBloom:
            return "Bloom"
        case .ionNight:
            return "Ion"
        case .pressureFront:
            return "Front"
        }
    }

    var detail: String {
        switch self {
        case .calm:
            return "The terminator line is stable. Heat recovery and expeditions run at baseline."
        case .riftBloom:
            return "Biolumen crystals are flaring through the rift. Manual core extractions hit harder."
        case .ionNight:
            return "Ion-charged night winds feed the grid. Core Heat recovers faster between bursts."
        case .pressureFront:
            return "The dark-side atmosphere is compressing the outpost. Expeditions pay more, but anomalies arrive sooner."
        }
    }

    var tintHex: Int {
        switch self {
        case .calm:
            return 0x14B8A6
        case .riftBloom:
            return 0xA3E635
        case .ionNight:
            return 0x8B5CF6
        case .pressureFront:
            return 0xF43F5E
        }
    }

    var extractionMultiplier: Double {
        switch self {
        case .riftBloom:
            return 1.2
        default:
            return 1
        }
    }

    var coreHeatRegenMultiplier: Double {
        switch self {
        case .ionNight:
            return 1.22
        case .pressureFront:
            return 0.92
        default:
            return 1
        }
    }

    var expeditionMultiplier: Double {
        switch self {
        case .pressureFront:
            return 1.18
        case .calm:
            return 0.96
        default:
            return 1
        }
    }

    var anomalyTempoMultiplier: Double {
        switch self {
        case .pressureFront:
            return 0.76
        case .calm:
            return 1.18
        default:
            return 1
        }
    }
}

enum VesperaAnomalyType: String, CaseIterable, Codable {
    case glasswindSurge
    case cryoVeinLeak
    case ionCrownFlare

    var title: String {
        switch self {
        case .glasswindSurge:
            return "Glasswind Surge"
        case .cryoVeinLeak:
            return "Cryo Vein Leak"
        case .ionCrownFlare:
            return "Ion Crown Flare"
        }
    }

    var detail: String {
        switch self {
        case .glasswindSurge:
            return "Needle-glass gusts are scouring exposed harvesters and blinding drone lenses."
        case .cryoVeinLeak:
            return "A cold rift vein is venting pressure through the thermal command spine."
        case .ionCrownFlare:
            return "An ionized aurora crown is disrupting Nightport relays and skimmer uplinks."
        }
    }

    var icon: String {
        switch self {
        case .glasswindSurge:
            return "wind"
        case .cryoVeinLeak:
            return "drop.triangle.fill"
        case .ionCrownFlare:
            return "sun.max.trianglebadge.exclamationmark.fill"
        }
    }

    var tintHex: Int {
        switch self {
        case .glasswindSurge:
            return 0xF59E0B
        case .cryoVeinLeak:
            return 0x60A5FA
        case .ionCrownFlare:
            return 0xF97316
        }
    }

    var actionTitle: String {
        switch self {
        case .glasswindSurge:
            return "SHIELD LENSES"
        case .cryoVeinLeak:
            return "SEAL VEIN"
        case .ionCrownFlare:
            return "GROUND RELAYS"
        }
    }
}

struct VesperaAnomaly: Identifiable, Codable {
    var id = UUID()
    let type: VesperaAnomalyType
    let affectedSystem: String
    var remainingActions: Int
    let totalActions: Int
    let passivePenalty: Double
    let extractionPenalty: Double
    let coreHeatPenalty: Double
    let reward: Double

    var resolvedProgress: Double {
        guard totalActions > 0 else { return 1 }
        return Double(totalActions - remainingActions) / Double(totalActions)
    }
}

enum ExpeditionWindowKind: CaseIterable, Identifiable {
    case scoutWindow
    case convoyWindow
    case capitalWindow

    var id: String {
        switch self {
        case .scoutWindow:
            return "safe_survey"
        case .convoyWindow:
            return "cargo_run"
        case .capitalWindow:
            return "night_expedition"
        }
    }

    var title: String {
        switch self {
        case .scoutWindow:
            return "Safe Survey"
        case .convoyWindow:
            return "Cargo Run"
        case .capitalWindow:
            return "Night Expedition"
        }
    }

    var subtitle: String {
        switch self {
        case .scoutWindow:
            return "Short safe reconnaissance with modest Lumen and a small Core Heat top-up."
        case .convoyWindow:
            return "Medium cargo route that rewards skimmer investment and outpost stability."
        case .capitalWindow:
            return "Risky night-side push with a chance to recover rare Fragments."
        }
    }

    var riskLabel: String {
        switch self {
        case .scoutWindow:
            return "SAFE"
        case .convoyWindow:
            return "CARGO"
        case .capitalWindow:
            return "RISK"
        }
    }

    var fragmentChance: Double {
        switch self {
        case .scoutWindow:
            return 0.04
        case .convoyWindow:
            return 0.12
        case .capitalWindow:
            return 0.38
        }
    }

    var duration: TimeInterval {
        switch self {
        case .scoutWindow:
            return 18
        case .convoyWindow:
            return 36
        case .capitalWindow:
            return 54
        }
    }

    var multiplier: Double {
        switch self {
        case .scoutWindow:
            return 1.0
        case .convoyWindow:
            return 1.45
        case .capitalWindow:
            return 1.95
        }
    }

    var flatBonus: Double {
        switch self {
        case .scoutWindow:
            return 1.6
        case .convoyWindow:
            return 4.5
        case .capitalWindow:
            return 8
        }
    }

    var baseCost: Double {
        switch self {
        case .scoutWindow:
            return 85
        case .convoyWindow:
            return 220
        case .capitalWindow:
            return 420
        }
    }

    var tintHex: Int {
        switch self {
        case .scoutWindow:
            return 0x14B8A6
        case .convoyWindow:
            return 0x8B5CF6
        case .capitalWindow:
            return 0xF43F5E
        }
    }
}

struct ExpeditionWindow: Identifiable {
    let kind: ExpeditionWindowKind
    let rate: Double
    let cost: Double

    var id: String { kind.id }
}

enum CommandEventType: String, CaseIterable, Codable {
    case salvageCache
    case blackMarketCell
    case relayGamble

    var title: String {
        switch self {
        case .salvageCache:
            return "Shard Cache"
        case .blackMarketCell:
            return "Black Ice Cells"
        case .relayGamble:
            return "Aurora Override"
        }
    }

    var detail: String {
        switch self {
        case .salvageCache:
            return "A luminous shard cache is drifting through scan range. Play it safe or push for a bigger haul."
        case .blackMarketCell:
            return "Night-side traders are offering unstable heat cells and a short expedition boost."
        case .relayGamble:
            return "A rogue aurora patch could unlock a major output spike if the rewrite holds."
        }
    }

    var safeTitle: String {
        switch self {
        case .salvageCache:
            return "Secure the shards"
        case .blackMarketCell:
            return "Buy certified cells"
        case .relayGamble:
            return "Stabilize the aurora"
        }
    }

    var safeDetail: String {
        switch self {
        case .salvageCache:
            return "Take a smaller payout with no added risk."
        case .blackMarketCell:
            return "Spend Lumen for full Core Heat and a brief expedition boost."
        case .relayGamble:
            return "Gain a stable expedition boost with no incident."
        }
    }

    var riskyTitle: String {
        switch self {
        case .salvageCache:
            return "Overdraw the cache"
        case .blackMarketCell:
            return "Run black ice"
        case .relayGamble:
            return "Force the rewrite"
        }
    }

    var riskyDetail: String {
        switch self {
        case .salvageCache:
            return "Higher payout, but the run may trigger a glasswind surge."
        case .blackMarketCell:
            return "Huge upside if it holds, but failure can trigger an ion crown flare."
        case .relayGamble:
            return "Major output spike or a cryo vein breach."
        }
    }

    var lifetime: TimeInterval {
        14
    }
}

struct TimedCommandEvent: Identifiable, Codable {
    var id = UUID()
    let type: CommandEventType
    var timeRemaining: TimeInterval
    let totalLifetime: TimeInterval

    var progress: Double {
        guard totalLifetime > 0 else { return 0 }
        return max(0, min(1, timeRemaining / totalLifetime))
    }
}

struct SaveState: Codable {
    let lumen: Double
    let totalLumen: Double
    let fragments: Int
    let totalFragments: Int
    let coreHeat: Double
    let totalExtractions: Int
    let totalPurchases: Int
    let facilityLevels: [String: Int]
    let techLevels: [String: Int]
    let shipCounts: [String: Int]
    let sessionDuration: TimeInterval
    let lastPurchaseMessage: String
    let unlockedAchievements: [String]
    let activeAnomaly: VesperaAnomaly?
    let anomaliesResolved: Int
    let activeEvent: TimedCommandEvent?
    let eventsResolved: Int
    let expeditionTimeRemaining: TimeInterval
    let expeditionSnapshotRate: Double
    let nextAnomalyTime: TimeInterval
    let nextEventTime: TimeInterval
    let safeCombo: Int
    let riskyCombo: Int
    let lastActiveAt: Date

    init(
        lumen: Double,
        totalLumen: Double,
        fragments: Int,
        totalFragments: Int,
        coreHeat: Double,
        totalExtractions: Int,
        totalPurchases: Int,
        facilityLevels: [String: Int],
        techLevels: [String: Int],
        shipCounts: [String: Int],
        sessionDuration: TimeInterval,
        lastPurchaseMessage: String,
        unlockedAchievements: [String],
        activeAnomaly: VesperaAnomaly?,
        anomaliesResolved: Int,
        activeEvent: TimedCommandEvent?,
        eventsResolved: Int,
        expeditionTimeRemaining: TimeInterval,
        expeditionSnapshotRate: Double,
        nextAnomalyTime: TimeInterval,
        nextEventTime: TimeInterval,
        safeCombo: Int,
        riskyCombo: Int,
        lastActiveAt: Date
    ) {
        self.lumen = lumen
        self.totalLumen = totalLumen
        self.fragments = fragments
        self.totalFragments = totalFragments
        self.coreHeat = coreHeat
        self.totalExtractions = totalExtractions
        self.totalPurchases = totalPurchases
        self.facilityLevels = facilityLevels
        self.techLevels = techLevels
        self.shipCounts = shipCounts
        self.sessionDuration = sessionDuration
        self.lastPurchaseMessage = lastPurchaseMessage
        self.unlockedAchievements = unlockedAchievements
        self.activeAnomaly = activeAnomaly
        self.anomaliesResolved = anomaliesResolved
        self.activeEvent = activeEvent
        self.eventsResolved = eventsResolved
        self.expeditionTimeRemaining = expeditionTimeRemaining
        self.expeditionSnapshotRate = expeditionSnapshotRate
        self.nextAnomalyTime = nextAnomalyTime
        self.nextEventTime = nextEventTime
        self.safeCombo = safeCombo
        self.riskyCombo = riskyCombo
        self.lastActiveAt = lastActiveAt
    }

    private enum CodingKeys: String, CodingKey {
        case lumen
        case totalLumen
        case fragments
        case totalFragments
        case coreHeat
        case totalExtractions
        case totalPurchases
        case facilityLevels
        case researchLevels
        case shipCounts
        case sessionDuration
        case lastPurchaseMessage
        case unlockedAchievements
        case activeAnomaly
        case anomaliesResolved
        case activeEvent
        case eventsResolved
        case expeditionTimeRemaining
        case expeditionSnapshotRate
        case nextAnomalyTime
        case nextEventTime
        case safeCombo
        case riskyCombo
        case lastActiveAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        lumen = try container.decode(Double.self, forKey: .lumen)
        totalLumen = try container.decode(Double.self, forKey: .totalLumen)
        fragments = try container.decodeIfPresent(Int.self, forKey: .fragments) ?? 0
        totalFragments = try container.decodeIfPresent(Int.self, forKey: .totalFragments) ?? fragments
        coreHeat = try container.decode(Double.self, forKey: .coreHeat)
        totalExtractions = try container.decodeIfPresent(Int.self, forKey: .totalExtractions) ?? 0
        totalPurchases = try container.decodeIfPresent(Int.self, forKey: .totalPurchases) ?? 0
        facilityLevels = try container.decode([String: Int].self, forKey: .facilityLevels)
        techLevels = try container.decode([String: Int].self, forKey: .researchLevels)
        shipCounts = try container.decode([String: Int].self, forKey: .shipCounts)
        sessionDuration = try container.decode(TimeInterval.self, forKey: .sessionDuration)
        lastPurchaseMessage = try container.decode(String.self, forKey: .lastPurchaseMessage)
        unlockedAchievements = try container.decode([String].self, forKey: .unlockedAchievements)
        activeAnomaly = try container.decodeIfPresent(VesperaAnomaly.self, forKey: .activeAnomaly)
        anomaliesResolved = try container.decode(Int.self, forKey: .anomaliesResolved)
        activeEvent = try container.decodeIfPresent(TimedCommandEvent.self, forKey: .activeEvent)
        eventsResolved = try container.decode(Int.self, forKey: .eventsResolved)
        expeditionTimeRemaining = try container.decode(TimeInterval.self, forKey: .expeditionTimeRemaining)
        expeditionSnapshotRate = try container.decode(Double.self, forKey: .expeditionSnapshotRate)
        nextAnomalyTime = try container.decode(TimeInterval.self, forKey: .nextAnomalyTime)
        nextEventTime = try container.decode(TimeInterval.self, forKey: .nextEventTime)
        safeCombo = try container.decode(Int.self, forKey: .safeCombo)
        riskyCombo = try container.decode(Int.self, forKey: .riskyCombo)
        lastActiveAt = try container.decode(Date.self, forKey: .lastActiveAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(lumen, forKey: .lumen)
        try container.encode(totalLumen, forKey: .totalLumen)
        try container.encode(fragments, forKey: .fragments)
        try container.encode(totalFragments, forKey: .totalFragments)
        try container.encode(coreHeat, forKey: .coreHeat)
        try container.encode(totalExtractions, forKey: .totalExtractions)
        try container.encode(totalPurchases, forKey: .totalPurchases)
        try container.encode(facilityLevels, forKey: .facilityLevels)
        try container.encode(techLevels, forKey: .researchLevels)
        try container.encode(shipCounts, forKey: .shipCounts)
        try container.encode(sessionDuration, forKey: .sessionDuration)
        try container.encode(lastPurchaseMessage, forKey: .lastPurchaseMessage)
        try container.encode(unlockedAchievements, forKey: .unlockedAchievements)
        try container.encodeIfPresent(activeAnomaly, forKey: .activeAnomaly)
        try container.encode(anomaliesResolved, forKey: .anomaliesResolved)
        try container.encodeIfPresent(activeEvent, forKey: .activeEvent)
        try container.encode(eventsResolved, forKey: .eventsResolved)
        try container.encode(expeditionTimeRemaining, forKey: .expeditionTimeRemaining)
        try container.encode(expeditionSnapshotRate, forKey: .expeditionSnapshotRate)
        try container.encode(nextAnomalyTime, forKey: .nextAnomalyTime)
        try container.encode(nextEventTime, forKey: .nextEventTime)
        try container.encode(safeCombo, forKey: .safeCombo)
        try container.encode(riskyCombo, forKey: .riskyCombo)
        try container.encode(lastActiveAt, forKey: .lastActiveAt)
    }
}

enum TechCategory: String, CaseIterable, Identifiable {
    case infrastructure
    case extraction

    var id: String { rawValue }

    var title: String {
        switch self {
        case .infrastructure:
            return "Expedition Systems"
        case .extraction:
            return "Rift Instruments"
        }
    }

    var subtitle: String {
        switch self {
        case .infrastructure:
            return "Scale expedition windows, grid output and Core Heat reserves"
        case .extraction:
            return "Boost manual Rift Core yield and recharge resilience"
        }
    }
}

struct FacilityDefinition: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let tintHex: Int
    let baseCost: Double
    let costMultiplier: Double
    let passiveGain: Double
    let extractionGain: Double
    let heatGain: Double
    let heatRegenGain: Double
}

struct TechDefinition: Identifiable {
    let id: String
    let category: TechCategory
    let title: String
    let subtitle: String
    let icon: String
    let tintHex: Int
    let baseCost: Double
    let costMultiplier: Double
    let passiveGain: Double
    let extractionGain: Double
    let heatGain: Double
    let heatRegenGain: Double
}

struct SkimmerDefinition: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let tintHex: Int
    let baseCost: Double
    let costMultiplier: Double
    let output: Double
}

struct AchievementDefinition: Identifiable {
    let id: String
    let title: String
    let detail: String
    let icon: String
}

final class VesperaRiftModel: ObservableObject {
    private static let firstEventLeadDelay: TimeInterval = 1.5

    private static let saveKey = "VesperaRift.SaveState.v1"
    private static let releaseResetKey = "VesperaRift.ReleaseReset.v3"
    private static let legacySaveKeys = [
        "VesperaRift.LegacyOutpost.SaveState.v1",
        "VesperaRift.LegacyOutpost.SaveState",
        "VesperaRift.LegacyOutpost.SaveState"
    ]

    @Published var currentTab: OutpostTab = .core
    @Published var lumen: Double = 0
    @Published var totalLumen: Double = 0
    @Published var fragments: Int = 0
    @Published var totalFragments: Int = 0
    @Published var coreHeat: Double = 22
    @Published var maxCoreHeat: Double = 22
    @Published var baseHeatRegen: Double = 1.2
    @Published var heatRegenRate: Double = 1.2
    @Published var basePassiveRate: Double = 0
    @Published var passiveRate: Double = 0
    @Published var expeditionTimeRemaining: TimeInterval = 0
    @Published var baseExtractionPower: Double = 1
    @Published var extractionPower: Double = 1
    @Published var totalExtractions: Int = 0
    @Published var totalPurchases: Int = 0
    @Published var facilityLevels: [String: Int] = [:]
    @Published var techLevels: [String: Int] = [:]
    @Published var shipCounts: [String: Int] = [:]
    @Published var sessionDuration: TimeInterval = 0
    @Published var lastExtractionGain: Double = 0
    @Published var lastPurchaseMessage: String = "Vespera-7 outpost online. Rift telemetry is stable."
    @Published var reactorPulse: Int = 0
    @Published var lastRiftExtractionAt: Date = .distantPast
    @Published var unlockedAchievements: Set<String> = []
    @Published var activeAnomaly: VesperaAnomaly?
    @Published var anomaliesResolved: Int = 0
    @Published var activeEvent: TimedCommandEvent?
    @Published var eventsResolved: Int = 0
    @Published var safeCombo: Int = 0
    @Published var riskyCombo: Int = 0
    @Published var activeCycle: VesperaCycleState = .calm
    @Published var riftSceneFocus: String = ""
    @Published var riftScenePulse: Int = 0
    @Published var riftSceneEventDate: Date = .distantPast

    private let sessionStart = Date()
    private var timer: Timer?
    private var lastTick = Date()
    private var accumulatedSessionDuration: TimeInterval = 0
    private var nextAnomalyTime: TimeInterval = 34
    private var nextEventTime: TimeInterval = 0
    private var expeditionSnapshotRate: Double = 0
    private var lastSaveDate = Date.distantPast

    let facilities: [FacilityDefinition] = [
        FacilityDefinition(
            id: "lumen_harvester",
            title: "Lumen Harvester",
            subtitle: "Crystal rigs pull biolumen from the rift shelf and raise manual core yield.",
            icon: "sparkles",
            tintHex: 0xA3E635,
            baseCost: 110,
            costMultiplier: 1.5,
            passiveGain: 1.1,
            extractionGain: 1.0,
            heatGain: 0,
            heatRegenGain: 0.05
        ),
        FacilityDefinition(
            id: "core",
            title: "Thermal Spine",
            subtitle: "Heat pylons stabilize the outpost grid and expand Core Heat capacity.",
            icon: "bolt.fill",
            tintHex: 0x14B8A6,
            baseCost: 360,
            costMultiplier: 1.56,
            passiveGain: 1.5,
            extractionGain: 0.6,
            heatGain: 4,
            heatRegenGain: 0.18
        ),
        FacilityDefinition(
            id: "nightport_array",
            title: "Nightport Array",
            subtitle: "Edge-side landing towers improve expedition output and support higher-risk plays.",
            icon: "antenna.radiowaves.left.and.right",
            tintHex: 0x8B5CF6,
            baseCost: 1_350,
            costMultiplier: 1.63,
            passiveGain: 5.1,
            extractionGain: 0,
            heatGain: 2,
            heatRegenGain: 0.08
        )
    ]

    let techTree: [TechDefinition] = [
        TechDefinition(
            id: "thermal_spine",
            category: .infrastructure,
            title: "Dawn Mirror",
            subtitle: "Reflects the thin daylight band into stronger expedition windows.",
            icon: "circle.hexagongrid.fill",
            tintHex: 0xA3E635,
            baseCost: 160,
            costMultiplier: 1.45,
            passiveGain: 0.3,
            extractionGain: 0,
            heatGain: 1,
            heatRegenGain: 0.05
        ),
        TechDefinition(
            id: "fusion_cell",
            category: .infrastructure,
            title: "Cryo Cell",
            subtitle: "Condenses night-side cold into deeper Core Heat reserves and faster recovery.",
            icon: "atom",
            tintHex: 0x38BDF8,
            baseCost: 820,
            costMultiplier: 1.55,
            passiveGain: 0.85,
            extractionGain: 0,
            heatGain: 3,
            heatRegenGain: 0.16
        ),
        TechDefinition(
            id: "plasma_conduit",
            category: .infrastructure,
            title: "Aurora Conduit",
            subtitle: "Routes ion light through the grid to strengthen timed opportunities.",
            icon: "dot.radiowaves.left.and.right",
            tintHex: 0x8B5CF6,
            baseCost: 3_800,
            costMultiplier: 1.62,
            passiveGain: 3.2,
            extractionGain: 0,
            heatGain: 2,
            heatRegenGain: 0.08
        ),
        TechDefinition(
            id: "quantum_core",
            category: .infrastructure,
            title: "Rift Singularity",
            subtitle: "Fragment-gated field sync turns premium expeditions into major output spikes.",
            icon: "sparkles.square.filled.on.square",
            tintHex: 0xFFFFFF,
            baseCost: 15_000,
            costMultiplier: 1.75,
            passiveGain: 14,
            extractionGain: 0,
            heatGain: 7,
            heatRegenGain: 0.22
        ),
        TechDefinition(
            id: "rift_spike",
            category: .extraction,
            title: "Pulse Gauntlet",
            subtitle: "Improves Lumen yield from every manual Rift Core extraction.",
            icon: "hand.raised.fill",
            tintHex: 0xA3E635,
            baseCost: 100,
            costMultiplier: 1.42,
            passiveGain: 0,
            extractionGain: 1.2,
            heatGain: 0,
            heatRegenGain: 0
        ),
        TechDefinition(
            id: "servo_glove",
            category: .extraction,
            title: "Servo Harness",
            subtitle: "Reduces downtime by improving Core Heat recovery between extraction bursts.",
            icon: "figure.run",
            tintHex: 0x14B8A6,
            baseCost: 760,
            costMultiplier: 1.48,
            passiveGain: 0,
            extractionGain: 4.2,
            heatGain: 1,
            heatRegenGain: 0.14
        ),
        TechDefinition(
            id: "pneumo_drill",
            category: .extraction,
            title: "Crystal Bore",
            subtitle: "Fragment-gated resonance drilling dramatically increases high-value extraction output.",
            icon: "wrench.and.screwdriver.fill",
            tintHex: 0xF43F5E,
            baseCost: 2_500,
            costMultiplier: 1.55,
            passiveGain: 0,
            extractionGain: 11,
            heatGain: 2,
            heatRegenGain: 0.06
        )
    ]

    let skimmers: [SkimmerDefinition] = [
        SkimmerDefinition(
            id: "verge_scout",
            title: "Glimmer Skiff",
            subtitle: "Fast edge craft improve event quality and boost short expeditions.",
            icon: "paperplane.fill",
            tintHex: 0x38BDF8,
            baseCost: 175,
            costMultiplier: 1.34,
            output: 0.45
        ),
        SkimmerDefinition(
            id: "crystal_drone",
            title: "Shard Drone",
            subtitle: "Autonomous drones improve salvage runs and anomaly response.",
            icon: "gearshape.2.fill",
            tintHex: 0xA3E635,
            baseCost: 760,
            costMultiplier: 1.4,
            output: 1.7
        ),
        SkimmerDefinition(
            id: "lumen_runner",
            title: "Lumen Hauler",
            subtitle: "Heavy cargo hulls increase the value of longer expedition windows.",
            icon: "shippingbox.fill",
            tintHex: 0x8B5CF6,
            baseCost: 4_500,
            costMultiplier: 1.48,
            output: 7.8
        ),
        SkimmerDefinition(
            id: "battle_cruiser",
            title: "Aegis Cruiser",
            subtitle: "Escort-class vessels stabilize risky decisions and anomaly operations.",
            icon: "shield.lefthalf.filled",
            tintHex: 0xFFFFFF,
            baseCost: 25_000,
            costMultiplier: 1.6,
            output: 28
        ),
        SkimmerDefinition(
            id: "dreadnought",
            title: "Night Ark",
            subtitle: "Flagship-class vessels supercharge expedition output and crisis recovery.",
            icon: "sparkles.tv.fill",
            tintHex: 0x14B8A6,
            baseCost: 200_000,
            costMultiplier: 1.75,
            output: 150
        )
    ]

    let achievements: [AchievementDefinition] = [
        AchievementDefinition(id: "first_extraction", title: "First Light", detail: "Complete your first Rift Core extraction.", icon: "hand.point.up.left.fill"),
        AchievementDefinition(id: "five_facility", title: "Outpost Dawn", detail: "Reach 5 total module upgrade levels.", icon: "building.2.fill"),
        AchievementDefinition(id: "skimmer_three", title: "Nightport Ready", detail: "Deploy 3 skimmers to the Vespera skimmer.", icon: "airplane.departure"),
        AchievementDefinition(id: "tech_four", title: "Research Bloom", detail: "Unlock 4 total research levels.", icon: "point.3.connected.trianglepath.dotted"),
        AchievementDefinition(id: "lumen_10k", title: "Ten-K Lumen", detail: "Accumulate 10K total Lumen.", icon: "bolt.circle.fill"),
        AchievementDefinition(id: "anomaly_clear", title: "Anomaly Warden", detail: "Resolve 3 live planetary anomalies.", icon: "checkmark.shield.fill")
    ]

    init() {
        clearLegacyProgressIfNeeded()
        loadProgress()
        recalculateEconomy()
        if coreHeat == 0 {
            coreHeat = maxCoreHeat
        }
        startClock()
    }

    deinit {
        timer?.invalidate()
        persistNow()
    }

    func extractRiftCore() -> Bool {
        let cost = extractionHeatCost()
        guard coreHeat >= cost else {
            lastPurchaseMessage = "Core Heat depleted. Wait for recovery or activate a support expedition."
            return false
        }

        let gain = extractionPower
        coreHeat -= cost
        lumen += gain
        totalLumen += gain
        totalExtractions += 1
        lastExtractionGain = gain
        reactorPulse += 1
        lastRiftExtractionAt = Date()
        lastPurchaseMessage = "Manual extraction complete: +\(formatted(gain)) Lumen."
        evaluateAchievements()
        persistIfNeeded(force: true)
        return true
    }

    func respondToAnomaly(action: AnomalyAction = .contain) -> AnomalyResponseResult {
        guard var anomaly = activeAnomaly else { return .denied }
        let cost: Double
        switch action {
        case .contain:
            cost = max(1.2, extractionHeatCost() + 0.4)
        case .exploit:
            cost = max(1.7, extractionHeatCost() + 0.95)
        case .evacuate:
            cost = max(0.8, extractionHeatCost() * 0.75)
        }
        guard coreHeat >= cost else {
            lastPurchaseMessage = "Containment teams need more live Core Heat before they can deploy."
            return .denied
        }

        coreHeat -= cost
        anomaly.remainingActions -= action == .contain ? 1 : 2
        totalExtractions += 1
        reactorPulse += 1
        lastRiftExtractionAt = Date()

        let stabilizationGain = max(1, baseExtractionPower * (action == .exploit ? 0.55 : 0.35))
        lumen += stabilizationGain
        totalLumen += stabilizationGain

        if action == .evacuate {
            activeAnomaly = nil
            let incomeLoss = min(lumen * 0.08, max(25, anomaly.reward * 0.36))
            lumen = max(0, lumen - incomeLoss)
            lastPurchaseMessage = "\(anomaly.type.title) evacuation completed near \(anomaly.affectedSystem). Lost \(formatted(incomeLoss)) Lumen output, but the anomaly pressure is gone."
            recalculateEconomy()
            persistIfNeeded(force: true)
            return .resolved
        }

        var fragmentText = ""
        if action == .exploit {
            if Double.random(in: 0...1) <= 0.48 + Double(shipCount(with: "crystal_drone")) * 0.025 {
                grantFragments(1)
                fragmentText = " 1 Fragment recovered."
            } else if !riskyRollSucceeded() {
                coreHeat = max(0, coreHeat - 2)
                anomaly.remainingActions += 1
                fragmentText = " Exploit backlash drained Core Heat."
            }
        }

        if anomaly.remainingActions <= 0 {
            activeAnomaly = nil
            anomaliesResolved += 1
            lumen += anomaly.reward
            totalLumen += anomaly.reward
            lastPurchaseMessage = "\(anomaly.type.title) resolved near \(anomaly.affectedSystem). +\(formatted(anomaly.reward)) Lumen secured.\(fragmentText)"
            recalculateEconomy()
            persistIfNeeded(force: true)
            return .resolved
        } else {
            activeAnomaly = anomaly
            lastPurchaseMessage = "\(anomaly.type.title) response in progress near \(anomaly.affectedSystem). \(anomaly.remainingActions) actions remaining.\(fragmentText)"
            recalculateEconomy()
            persistIfNeeded(force: true)
            return .progress
        }
    }

    func upgradeFacility(_ facility: FacilityDefinition) -> Bool {
        let cost = facilityCost(for: facility)
        guard spend(cost) else { return false }
        totalPurchases += 1
        facilityLevels[facility.id, default: 0] += 1
        recalculateEconomy()
        registerSceneEvent(focus: facility.id)
        lastPurchaseMessage = "\(facility.title) upgraded to level \(facilityLevel(for: facility))."
        persistIfNeeded(force: true)
        return true
    }

    func purchaseTech(_ tech: TechDefinition) -> Bool {
        let cost = techCost(for: tech)
        let fragmentCost = techFragmentCost(for: tech)
        guard spend(cost) else { return false }
        guard fragments >= fragmentCost else {
            lumen += cost
            lastPurchaseMessage = "\(tech.title) needs \(fragmentCost) Fragments from expeditions or anomaly exploits."
            return false
        }
        fragments -= fragmentCost
        totalPurchases += 1
        techLevels[tech.id, default: 0] += 1
        recalculateEconomy()
        registerSceneEvent(focus: tech.id)
        let fragmentText = fragmentCost > 0 ? " \(fragmentCost) Fragments fused." : ""
        lastPurchaseMessage = "\(tech.title) research advanced to level \(techLevel(for: tech)).\(fragmentText)"
        persistIfNeeded(force: true)
        return true
    }

    func purchaseSkimmer(_ skimmer: SkimmerDefinition) -> Bool {
        let cost = shipCost(for: skimmer)
        guard spend(cost) else { return false }
        totalPurchases += 1
        shipCounts[skimmer.id, default: 0] += 1
        recalculateEconomy()
        registerSceneEvent(focus: skimmer.id)
        lastPurchaseMessage = "\(skimmer.title) deployed to the outpost skimmer."
        persistIfNeeded(force: true)
        return true
    }

    func purchaseExpedition(_ offer: ExpeditionWindow) -> Bool {
        guard spend(offer.cost) else { return false }

        totalPurchases += 1
        let effectiveRate = offer.rate * passiveEfficiency()
        expeditionSnapshotRate = max(expeditionSnapshotRate, effectiveRate)
        expeditionTimeRemaining += offer.kind.duration
        if coreHeat < maxCoreHeat * 0.4 {
            coreHeat = min(maxCoreHeat, coreHeat + maxCoreHeat * 0.18)
        }
        recalculateEconomy()
        registerSceneEvent(focus: "nightport_array")
        var result = "\(offer.kind.title) activated for \(Int(offer.kind.duration)) seconds at \(formatted(effectiveRate))/s."
        if expeditionRecoveredFragment(offer.kind) {
            grantFragments(1)
            result += " Skimmers recovered 1 Fragment."
        }
        if offer.kind == .capitalWindow && !riskyRollSucceeded() {
            forceAnomaly([VesperaAnomalyType.glasswindSurge, .ionCrownFlare, .cryoVeinLeak].randomElement() ?? .ionCrownFlare)
            result += " Night-side pressure triggered a planetary anomaly."
        }
        lastPurchaseMessage = result
        persistIfNeeded(force: true)
        return true
    }

    func resolveEvent(safeChoice: Bool) -> EventResolutionResult {
        guard let event = activeEvent else { return .denied }
        defer { evaluateAchievements() }
        activeEvent = nil
        eventsResolved += 1

        switch event.type {
        case .salvageCache:
            if safeChoice {
                safeCombo += 1
                riskyCombo = 0
                let reward = 42 + Double(totalSkimmers()) * 8
                lumen += reward
                totalLumen += reward
                applyComboBonusesIfNeeded()
                persistIfNeeded(force: true)
                lastPurchaseMessage = "Salvage secured. +\(formatted(reward)) Lumen added to storage."
                return .safe
            } else if riskyRollSucceeded() {
                riskyCombo += 1
                safeCombo = 0
                let reward = (120 + Double(shipCount(with: "crystal_drone")) * 12) * (1 + Double(riskyCombo - 1) * 0.18)
                lumen += reward
                totalLumen += reward
                grantFragments(1)
                persistIfNeeded(force: true)
                lastPurchaseMessage = "Hot extract landed clean. +\(formatted(reward)) Lumen and 1 Fragment captured."
                return .riskySuccess
            } else {
                riskyCombo = 0
                safeCombo = max(0, safeCombo - 1)
                forceAnomaly(.glasswindSurge)
                persistIfNeeded(force: true)
                lastPurchaseMessage = "Hot extract failed. Dust shear hit the harvest corridor."
                return .riskyFail
            }

        case .blackMarketCell:
            if safeChoice {
                safeCombo += 1
                riskyCombo = 0
                let cost = 45.0
                guard spend(cost) else {
                    lastPurchaseMessage = "The clean cell dealer wants more Lumen."
                    return .denied
                }
                coreHeat = maxCoreHeat
                expeditionSnapshotRate = max(expeditionSnapshotRate, max(2, basePassiveRate + 1.8))
                expeditionTimeRemaining += 12
                applyComboBonusesIfNeeded()
                recalculateEconomy()
                persistIfNeeded(force: true)
                lastPurchaseMessage = "Clean cells installed. Full recharge and a short expedition pulse online."
                return .safe
            } else if riskyRollSucceeded() {
                riskyCombo += 1
                safeCombo = 0
                coreHeat = maxCoreHeat
                expeditionSnapshotRate = max(expeditionSnapshotRate, max(3, basePassiveRate * (1.25 + Double(riskyCombo - 1) * 0.08) + 3))
                expeditionTimeRemaining += 18
                if riskyCombo >= 2 { grantFragments(1) }
                recalculateEconomy()
                persistIfNeeded(force: true)
                lastPurchaseMessage = riskyCombo >= 2 ? "Black ice held. Full recharge, aggressive expedition burst and 1 Fragment secured." : "Black ice held. Full recharge and an aggressive expedition burst activated."
                return .riskySuccess
            } else {
                riskyCombo = 0
                safeCombo = max(0, safeCombo - 1)
                forceAnomaly(.ionCrownFlare)
                coreHeat = max(0, coreHeat - 3)
                persistIfNeeded(force: true)
                lastPurchaseMessage = "Counterfeit cells backfired and attracted a flare cascade."
                return .riskyFail
            }

        case .relayGamble:
            if safeChoice {
                safeCombo += 1
                riskyCombo = 0
                expeditionSnapshotRate = max(expeditionSnapshotRate, max(2.2, basePassiveRate * 1.1 + 1.8))
                expeditionTimeRemaining += 12
                applyComboBonusesIfNeeded()
                recalculateEconomy()
                persistIfNeeded(force: true)
                lastPurchaseMessage = "Relay patch stabilized. Output window extended without incident."
                return .safe
            } else if riskyRollSucceeded() {
                riskyCombo += 1
                safeCombo = 0
                expeditionSnapshotRate = max(expeditionSnapshotRate, max(3.8, basePassiveRate * 1.65 + 5))
                expeditionTimeRemaining += 22
                let bonus = 50 * (1 + Double(riskyCombo - 1) * 0.15)
                lumen += bonus
                totalLumen += bonus
                grantFragments(1)
                recalculateEconomy()
                persistIfNeeded(force: true)
                lastPurchaseMessage = "Aurora rewrite hit. Massive expedition output, bonus Lumen and 1 Fragment captured."
                return .riskySuccess
            } else {
                riskyCombo = 0
                safeCombo = max(0, safeCombo - 1)
                forceAnomaly(.cryoVeinLeak)
                persistIfNeeded(force: true)
                lastPurchaseMessage = "Relay overclock destabilized the cooling spine."
                return .riskyFail
            }
        }
    }

    func facilityLevel(for facility: FacilityDefinition) -> Int {
        facilityLevels[facility.id, default: 0]
    }

    func techLevel(for tech: TechDefinition) -> Int {
        techLevels[tech.id, default: 0]
    }

    func shipCount(for skimmer: SkimmerDefinition) -> Int {
        shipCounts[skimmer.id, default: 0]
    }

    func shipCount(with id: String) -> Int {
        shipCounts[id, default: 0]
    }

    func districtLevel(id: String) -> Int {
        facilityLevels[id, default: 0]
    }

    func researchLevel(id: String) -> Int {
        techLevels[id, default: 0]
    }

    func facilityCost(for facility: FacilityDefinition) -> Double {
        scaledCost(base: facility.baseCost, multiplier: facility.costMultiplier, level: facilityLevel(for: facility))
    }

    func techCost(for tech: TechDefinition) -> Double {
        scaledCost(base: tech.baseCost, multiplier: tech.costMultiplier, level: techLevel(for: tech))
    }

    func techFragmentCost(for tech: TechDefinition) -> Int {
        switch tech.id {
        case "quantum_core":
            return 2 + techLevel(for: tech)
        case "pneumo_drill":
            return techLevel(for: tech) >= 1 ? 1 + techLevel(for: tech) / 2 : 0
        default:
            return 0
        }
    }

    func techPriceText(for tech: TechDefinition) -> String {
        let lumen = formatted(techCost(for: tech))
        let fragmentCost = techFragmentCost(for: tech)
        return fragmentCost > 0 ? "\(lumen) + \(fragmentCost)F" : lumen
    }

    func shipCost(for skimmer: SkimmerDefinition) -> Double {
        scaledCost(base: skimmer.baseCost, multiplier: skimmer.costMultiplier, level: shipCount(for: skimmer))
    }

    func isAffordable(_ cost: Double) -> Bool {
        lumen >= cost
    }

    func isTechAffordable(_ tech: TechDefinition) -> Bool {
        lumen >= techCost(for: tech) && fragments >= techFragmentCost(for: tech)
    }

    func totalFacilityLevels() -> Int {
        facilityLevels.values.reduce(0, +)
    }

    func totalTechLevels() -> Int {
        techLevels.values.reduce(0, +)
    }

    func totalSkimmers() -> Int {
        shipCounts.values.reduce(0, +)
    }

    func skimmerWingOutput() -> Double {
        skimmers.reduce(0) { partialResult, skimmer in
            partialResult + Double(shipCount(for: skimmer)) * skimmer.output
        }
    }

    func phase() -> OutpostPhase {
        let progression = totalFacilityLevels() + totalTechLevels() + totalSkimmers()
        if progression >= 20 || totalLumen >= 120_000 || fragments >= 10 { return .lumenCity }
        if facilityLevel(with: "nightport_array") >= 2 || totalSkimmers() >= 6 || progression >= 12 { return .nightportOutpost }
        if facilityLevel(with: "lumen_harvester") >= 2 || totalTechLevels() >= 4 || progression >= 6 { return .riftOutpost }
        return .landingCamp
    }

    func synergySummary() -> String {
        let heat = heatSynergyMultiplier()
        let expedition = expeditionSynergyMultiplier()
        let anomaly = anomalyMitigation()
        return "Heat x\(String(format: "%.2f", heat))  •  Expedition x\(String(format: "%.2f", expedition))  •  Anomaly -\(Int(anomaly * 100))%"
    }

    func heatSynergyMultiplier() -> Double {
        let harvester = facilityLevel(with: "lumen_harvester")
        let spine = facilityLevel(with: "core")
        let pairs = min(harvester, spine)
        return 1 + Double(pairs) * 0.035
    }

    func expeditionSynergyMultiplier() -> Double {
        let nightport = facilityLevel(with: "nightport_array")
        let skimmerBonus = min(0.28, Double(totalSkimmers()) * 0.012)
        return 1 + Double(nightport) * 0.045 + skimmerBonus
    }

    func anomalyMitigation() -> Double {
        min(0.32, Double(totalTechLevels()) * 0.012 + Double(anomaliesResolved) * 0.018)
    }

    func unlockedSkimmerTypes() -> Int {
        skimmers.filter { shipCount(for: $0) > 0 }.count
    }

    func passiveEfficiency() -> Double {
        max(0.2, 1 - (activeAnomaly?.passivePenalty ?? 0))
    }

    func extractionEfficiency() -> Double {
        max(0.35, 1 - (activeAnomaly?.extractionPenalty ?? 0))
    }

    func heatEfficiency() -> Double {
        max(0.35, 1 - (activeAnomaly?.coreHeatPenalty ?? 0))
    }

    func outpostStability() -> Double {
        let penaltyWeight = (activeAnomaly?.passivePenalty ?? 0) + (activeAnomaly?.extractionPenalty ?? 0) + (activeAnomaly?.coreHeatPenalty ?? 0)
        let progressionBonus = min(0.24, Double(totalFacilityLevels() + totalTechLevels() + totalSkimmers()) * 0.009)
        return min(1, max(0.2, 0.72 - penaltyWeight * 0.65 + progressionBonus))
    }

    func alertLevelLabel() -> String {
        guard let activeAnomaly else { return activeEvent == nil ? "Nominal" : "Opportunity" }
        let penalty = activeAnomaly.passivePenalty + activeAnomaly.extractionPenalty + activeAnomaly.coreHeatPenalty
        switch penalty {
        case 0.55...:
            return "Critical"
        case 0.3...:
            return "Elevated"
        default:
            return "Watch"
        }
    }

    func extractionsPerMinute() -> Double {
        guard sessionDuration > 0 else { return Double(totalExtractions) }
        return Double(totalExtractions) / max(sessionDuration / 60, 1)
    }

    func achievementUnlocked(_ achievement: AchievementDefinition) -> Bool {
        unlockedAchievements.contains(achievement.id)
    }

    func categoryItems(for category: TechCategory) -> [TechDefinition] {
        techTree.filter { $0.category == category }
    }

    func sessionTier() -> Int {
        let progression = totalFacilityLevels() + totalTechLevels() + totalSkimmers()
        if accumulatedSessionDuration >= 480 || progression >= 18 { return 4 }
        if accumulatedSessionDuration >= 300 || progression >= 12 { return 3 }
        if accumulatedSessionDuration >= 120 || progression >= 6 { return 2 }
        return 1
    }

    func sessionTierLabel() -> String {
        switch sessionTier() {
        case 4:
            return "Tier IV"
        case 3:
            return "Tier III"
        case 2:
            return "Tier II"
        default:
            return "Tier I"
        }
    }

    func comboDescriptor() -> String {
        if riskyCombo > 0 { return "Risk x\(riskyCombo)" }
        if safeCombo > 0 { return "Safe x\(safeCombo)" }
        return "No combo"
    }

    func comboMomentumTitle() -> String {
        if riskyCombo >= 4 { return "High-Risk Chain" }
        if riskyCombo > 0 { return "Risk Chain Active" }
        if safeCombo >= 3 { return "Safe Chain Stable" }
        if safeCombo > 0 { return "Safe Chain Building" }
        return "Momentum Ready"
    }

    func comboMomentumDetail() -> String {
        if riskyCombo > 0 {
            return "Risk chains increase event payouts and raise the upside of late-session decisions."
        }
        if safeCombo > 0 {
            return "Safe chains grant bonus Lumen and Core Heat bursts every third decision."
        }
        return "Timed decisions build momentum that shapes each 5-10 minute command run."
    }

    func comboProgress() -> Double {
        if riskyCombo > 0 {
            return min(1, Double(riskyCombo) / 4)
        }
        if safeCombo > 0 {
            return min(1, Double(safeCombo % 3 == 0 ? 3 : safeCombo % 3) / 3)
        }
        return 0.08
    }

    func comboTintHex() -> Int {
        riskyCombo > 0 ? 0xF97316 : 0x60A5FA
    }

    func nextTierProgress() -> Double {
        let checkpoints = [120.0, 300.0, 480.0]
        let current = accumulatedSessionDuration

        switch sessionTier() {
        case 1:
            return min(1, current / checkpoints[0])
        case 2:
            return min(1, max(0, (current - checkpoints[0]) / (checkpoints[1] - checkpoints[0])))
        case 3:
            return min(1, max(0, (current - checkpoints[1]) / (checkpoints[2] - checkpoints[1])))
        default:
            return 1
        }
    }

    func nextTierDetail() -> String {
        let current = accumulatedSessionDuration
        switch sessionTier() {
        case 1:
            return "Tier II in ~\(max(0, Int(ceil((120 - current) / 60))))m: more events and stronger upgrade pacing."
        case 2:
            return "Tier III in ~\(max(0, Int(ceil((300 - current) / 60))))m: Capital Expeditions and higher pressure unlock."
        case 3:
            return "Tier IV in ~\(max(0, Int(ceil((480 - current) / 60))))m: peak anomaly pressure and expedition tempo."
        default:
            return "Tier IV active: full outpost pressure and top-end expedition cadence online."
        }
    }

    func expeditionOffers() -> [ExpeditionWindow] {
        ExpeditionWindowKind.allCases.filter { kind in
            kind != .capitalWindow || sessionTier() >= 3
        }.map { kind in
            let scaledRate = max(1.5, (basePassiveRate * kind.multiplier + kind.flatBonus + Double(shipCount(with: "lumen_runner")) * 0.35) * activeCycle.expeditionMultiplier)
            let scaledCost = kind.baseCost + Double(totalFacilityLevels() + totalTechLevels()) * 18
            return ExpeditionWindow(kind: kind, rate: scaledRate, cost: ceil(scaledCost))
        }
    }

    func extractionHeatCost() -> Double {
        max(0.74, 1 - Double(techLevel(with: "servo_glove")) * 0.025)
    }

    func heatFraction() -> Double {
        guard maxCoreHeat > 0 else { return 0 }
        return max(0, min(1, coreHeat / maxCoreHeat))
    }

    func formatted(_ value: Double) -> String {
        switch value {
        case 100_000...:
            return String(format: "%.0fK", value / 1_000)
        case 10_000...:
            return String(format: "%.1fK", value / 1_000)
        case 1_000...:
            return String(format: "%.1fK", value / 1_000)
        case 100...:
            return String(format: "%.0f", value)
        case 10...:
            return String(format: "%.1f", value)
        default:
            return String(format: "%.2f", value)
        }
    }

    func durationText() -> String {
        let totalSeconds = Int(sessionDuration)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return "\(minutes)m \(seconds)s"
    }

    func activeAnomalyOverlayStrength() -> Double {
        guard let activeAnomaly else { return 0 }
        return max(0.25, min(1, (activeAnomaly.passivePenalty + activeAnomaly.extractionPenalty + activeAnomaly.coreHeatPenalty) * 1.25))
    }

    func facilityBenefitText(for facility: FacilityDefinition) -> String {
        switch facility.id {
        case "lumen_harvester":
            return "+\(formatted(facility.passiveGain))/s expedition power, +\(formatted(facility.extractionGain)) extraction"
        case "core":
            return "+\(Int(facility.heatGain)) max Core Heat, +\(formatted(facility.heatRegenGain))/s regen"
        case "nightport_array":
            return "+\(formatted(facility.passiveGain))/s expedition strength and safer risky plays"
        default:
            return "+\(formatted(facility.passiveGain))/s potential"
        }
    }

    func facilityCurrentImpactText(for facility: FacilityDefinition) -> String {
        let level = facilityLevel(for: facility)
        guard level > 0 else { return "No live output yet. Upgrade to activate this district." }

        let passive = Double(level) * facility.passiveGain
        let extraction = Double(level) * facility.extractionGain
        let coreHeatCap = Double(level) * facility.heatGain
        let regen = Double(level) * facility.heatRegenGain

        var chunks: [String] = []
        if passive > 0 { chunks.append("\(formatted(passive))/s expedition potential") }
        if extraction > 0 { chunks.append("+\(formatted(extraction)) extraction power") }
        if coreHeatCap > 0 { chunks.append("+\(Int(coreHeatCap)) Core Heat cap") }
        if regen > 0 { chunks.append("+\(formatted(regen))/s Core Heat regen") }
        return chunks.joined(separator: "  •  ")
    }

    func techBenefitText(for tech: TechDefinition) -> String {
        if tech.passiveGain > 0 && tech.heatGain > 0 {
            return "+\(formatted(tech.passiveGain))/s potential • +\(Int(tech.heatGain)) cap"
        }
        if tech.extractionGain > 0 && tech.heatRegenGain > 0 {
            return "+\(formatted(tech.extractionGain)) extraction and +\(formatted(tech.heatRegenGain))/s regen"
        }
        if tech.extractionGain > 0 {
            return "+\(formatted(tech.extractionGain)) extraction per level"
        }
        return "+\(formatted(tech.passiveGain))/s expedition potential"
    }

    func techCurrentImpactText(for tech: TechDefinition) -> String {
        let level = techLevel(for: tech)
        guard level > 0 else { return "Research not deployed yet." }

        let passive = Double(level) * tech.passiveGain
        let extraction = Double(level) * tech.extractionGain
        let coreHeatCap = Double(level) * tech.heatGain
        let regen = Double(level) * tech.heatRegenGain

        var chunks: [String] = []
        if passive > 0 { chunks.append("\(formatted(passive))/s expedition baseline") }
        if extraction > 0 { chunks.append("+\(formatted(extraction)) live extraction") }
        if coreHeatCap > 0 { chunks.append("+\(Int(coreHeatCap)) Core Heat cap") }
        if regen > 0 { chunks.append("+\(formatted(regen))/s regen") }
        return chunks.joined(separator: "  •  ")
    }

    func skimmerBenefitText(for skimmer: SkimmerDefinition) -> String {
        "\(formatted(skimmer.output))/s expedition power  ·  Total: \(formatted(Double(shipCount(with: skimmer.id)) * skimmer.output))/s"
    }

    private func techLevel(with id: String) -> Int {
        techLevels[id, default: 0]
    }

    private func scaledCost(base: Double, multiplier: Double, level: Int) -> Double {
        ceil(base * pow(multiplier, Double(level)))
    }

    private func spend(_ cost: Double) -> Bool {
        guard lumen >= cost else {
            lastPurchaseMessage = "Insufficient Lumen. Push more extractions or resolve an event first."
            return false
        }
        lumen -= cost
        return true
    }

    func persistNow() {
        let state = SaveState(
            lumen: lumen,
            totalLumen: totalLumen,
            fragments: fragments,
            totalFragments: totalFragments,
            coreHeat: coreHeat,
            totalExtractions: totalExtractions,
            totalPurchases: totalPurchases,
            facilityLevels: facilityLevels,
            techLevels: techLevels,
            shipCounts: shipCounts,
            sessionDuration: accumulatedSessionDuration,
            lastPurchaseMessage: lastPurchaseMessage,
            unlockedAchievements: Array(unlockedAchievements),
            activeAnomaly: activeAnomaly,
            anomaliesResolved: anomaliesResolved,
            activeEvent: activeEvent,
            eventsResolved: eventsResolved,
            expeditionTimeRemaining: expeditionTimeRemaining,
            expeditionSnapshotRate: expeditionSnapshotRate,
            nextAnomalyTime: nextAnomalyTime,
            nextEventTime: nextEventTime,
            safeCombo: safeCombo,
            riskyCombo: riskyCombo,
            lastActiveAt: Date()
        )

        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: Self.saveKey)
        lastSaveDate = Date()
    }

    private func persistIfNeeded(force: Bool = false) {
        if force || Date().timeIntervalSince(lastSaveDate) > 2.5 {
            persistNow()
        }
    }

    private func loadProgress() {
        guard let data = UserDefaults.standard.data(forKey: Self.saveKey),
              let state = try? JSONDecoder().decode(SaveState.self, from: data) else { return }

        lumen = state.lumen
        totalLumen = state.totalLumen
        fragments = state.fragments
        totalFragments = state.totalFragments
        coreHeat = state.coreHeat
        totalExtractions = state.totalExtractions
        totalPurchases = state.totalPurchases
        facilityLevels = state.facilityLevels
        techLevels = state.techLevels
        shipCounts = state.shipCounts
        accumulatedSessionDuration = state.sessionDuration
        sessionDuration = state.sessionDuration
        lastPurchaseMessage = state.lastPurchaseMessage
        unlockedAchievements = Set(state.unlockedAchievements)
        activeAnomaly = state.activeAnomaly
        anomaliesResolved = state.anomaliesResolved
        activeEvent = state.activeEvent
        eventsResolved = state.eventsResolved
        expeditionTimeRemaining = state.expeditionTimeRemaining
        expeditionSnapshotRate = state.expeditionSnapshotRate
        nextAnomalyTime = state.nextAnomalyTime
        if state.eventsResolved == 0 && state.totalPurchases == 0 && state.totalExtractions < 30 {
            nextEventTime = sessionDuration + VesperaRiftModel.firstEventLeadDelay
        } else {
            nextEventTime = state.nextEventTime
        }
        safeCombo = state.safeCombo
        riskyCombo = state.riskyCombo

        recalculateEconomy()
        applyOfflineProgress(since: state.lastActiveAt)
    }

    private func clearLegacyProgressIfNeeded() {
        guard UserDefaults.standard.bool(forKey: Self.releaseResetKey) == false else { return }
        UserDefaults.standard.removeObject(forKey: Self.saveKey)
        Self.legacySaveKeys.forEach { key in
            UserDefaults.standard.removeObject(forKey: key)
        }
        UserDefaults.standard.set(true, forKey: Self.releaseResetKey)
    }

    private func applyOfflineProgress(since lastActiveAt: Date) {
        let elapsed = max(0, Date().timeIntervalSince(lastActiveAt))
        guard elapsed > 0 else { return }

        let previousExpeditionTime = expeditionTimeRemaining
        let expeditionDelta = min(previousExpeditionTime, elapsed)
        if expeditionDelta > 0 {
            let income = expeditionSnapshotRate * passiveEfficiency() * expeditionDelta
            lumen += income
            totalLumen += income
        }

        coreHeat = min(maxCoreHeat, coreHeat + heatRegenRate * elapsed)

        if var event = activeEvent {
            event.timeRemaining = max(0, event.timeRemaining - elapsed)
            if event.timeRemaining > 0 {
                activeEvent = event
            } else {
                activeEvent = nil
                nextEventTime = sessionDuration + 10
            }
        }

        expeditionTimeRemaining = max(0, expeditionTimeRemaining - elapsed)
        nextAnomalyTime = max(6, nextAnomalyTime - elapsed)
        nextEventTime = max(0, nextEventTime - elapsed)

        if previousExpeditionTime > 0 && expeditionTimeRemaining == 0 {
            lastPurchaseMessage = "Expedition window closed while command was away. Manual extraction resumed on return."
        } else if elapsed >= 15 {
            lastPurchaseMessage = "Command resumed after \(Int(elapsed))s offline. Core Heat, timers and expeditions were advanced."
        }

        recalculateEconomy()
    }

    private func applyComboBonusesIfNeeded() {
        if safeCombo > 0 && safeCombo.isMultiple(of: 3) {
            lumen += 32
            totalLumen += 32
            coreHeat = min(maxCoreHeat, coreHeat + 4)
            lastPurchaseMessage = "Safe combo bonus online. Discipline granted bonus Lumen and a recharge burst."
        }
    }

    private func recalculateEconomy() {
        let facilityPassive = facilities.reduce(0) { $0 + Double(facilityLevel(for: $1)) * $1.passiveGain }
        let facilityExtract = facilities.reduce(0) { $0 + Double(facilityLevel(for: $1)) * $1.extractionGain }
        let facilityCoreHeat = facilities.reduce(0) { $0 + Double(facilityLevel(for: $1)) * $1.heatGain }
        let facilityRegen = facilities.reduce(0) { $0 + Double(facilityLevel(for: $1)) * $1.heatRegenGain }

        let techPassive = techTree.reduce(0) { $0 + Double(techLevel(for: $1)) * $1.passiveGain }
        let techExtract = techTree.reduce(0) { $0 + Double(techLevel(for: $1)) * $1.extractionGain }
        let techCoreHeat = techTree.reduce(0) { $0 + Double(techLevel(for: $1)) * $1.heatGain }
        let techRegen = techTree.reduce(0) { $0 + Double(techLevel(for: $1)) * $1.heatRegenGain }

        basePassiveRate = (facilityPassive + techPassive + skimmerWingOutput()) * activeCycle.expeditionMultiplier * expeditionSynergyMultiplier()
        baseExtractionPower = 1 + facilityExtract + techExtract
        maxCoreHeat = 22 + facilityCoreHeat + techCoreHeat
        baseHeatRegen = (1.2 + facilityRegen + techRegen + Double(shipCount(with: "verge_scout")) * 0.025) * heatSynergyMultiplier()
        heatRegenRate = baseHeatRegen * heatEfficiency() * activeCycle.coreHeatRegenMultiplier
        extractionPower = baseExtractionPower * extractionEfficiency() * activeCycle.extractionMultiplier

        if expeditionTimeRemaining > 0 {
            passiveRate = expeditionSnapshotRate * passiveEfficiency()
        } else {
            passiveRate = 0
            expeditionSnapshotRate = 0
        }

        coreHeat = min(coreHeat, maxCoreHeat)
        evaluateAchievements()
    }

    private func evaluateAchievements() {
        if totalExtractions >= 1 { unlockedAchievements.insert("first_extraction") }
        if totalFacilityLevels() >= 5 { unlockedAchievements.insert("five_facility") }
        if totalSkimmers() >= 3 { unlockedAchievements.insert("skimmer_three") }
        if totalTechLevels() >= 4 { unlockedAchievements.insert("tech_four") }
        if totalLumen >= 10_000 { unlockedAchievements.insert("lumen_10k") }
        if anomaliesResolved >= 3 { unlockedAchievements.insert("anomaly_clear") }
    }

    private func startClock() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        let now = Date()
        let delta = now.timeIntervalSince(lastTick)
        lastTick = now
        accumulatedSessionDuration += delta

        let cycle = currentPlanetCycle()
        if cycle != activeCycle {
            activeCycle = cycle
            recalculateEconomy()
            lastPurchaseMessage = "\(cycle.title) over Vespera-7. \(cycle.detail)"
        }

        coreHeat = min(maxCoreHeat, coreHeat + heatRegenRate * delta)

        if expeditionTimeRemaining > 0 {
            expeditionTimeRemaining = max(0, expeditionTimeRemaining - delta)
            let income = passiveRate * delta
            if income > 0 {
                lumen += income
                totalLumen += income
            }
            if expeditionTimeRemaining == 0 {
                recalculateEconomy()
                lastPurchaseMessage = "Expedition window completed. Manual command is back in focus."
            }
        }

        if var activeEvent {
            activeEvent.timeRemaining = max(0, activeEvent.timeRemaining - delta)
            self.activeEvent = activeEvent.timeRemaining > 0 ? activeEvent : nil
            if activeEvent.timeRemaining == 0 {
                lastPurchaseMessage = "\(activeEvent.type.title) window expired before command acted."
                nextEventTime = sessionDuration + Double.random(in: 18...30)
            }
        }

        sessionDuration = accumulatedSessionDuration
        maybeSpawnEvent()
        maybeSpawnAnomaly()
        evaluateAchievements()
        persistIfNeeded()
    }

    private func maybeSpawnEvent() {
        guard activeEvent == nil else { return }
        guard totalPurchases > 0 || totalExtractions >= 30 else { return }

        if eventsResolved == 0 {
            nextEventTime = min(nextEventTime, sessionDuration + VesperaRiftModel.firstEventLeadDelay)
        }

        guard sessionDuration >= nextEventTime else { return }

        let type = CommandEventType.allCases.randomElement() ?? .salvageCache
        activeEvent = TimedCommandEvent(type: type, timeRemaining: type.lifetime, totalLifetime: type.lifetime)
        let tier = sessionTier()
        let lower = max(12, 24 - tier * 2)
        let upper = max(lower + 4, 34 - tier * 2)
        nextEventTime = sessionDuration + Double.random(in: Double(lower)...Double(upper))
        lastPurchaseMessage = "\(type.title) available. Choose a safe line or push a risky play."
    }

    private func maybeSpawnAnomaly() {
        guard activeAnomaly == nil else { return }
        guard sessionDuration >= nextAnomalyTime else { return }
        guard totalFacilityLevels() + totalTechLevels() + totalSkimmers() >= 2 else {
            nextAnomalyTime += 8
            return
        }

        let anomalyType = eligibleAnomalyTypes().randomElement() ?? .glasswindSurge
        spawnAnomaly(anomalyType)
        let tier = sessionTier()
        let tempo = activeCycle.anomalyTempoMultiplier
        let lower = max(12, Int(Double(max(18, 30 - tier * 2)) * tempo))
        let upper = max(lower + 6, Int(Double(max(lower + 6, 42 - tier * 2)) * tempo))
        nextAnomalyTime = sessionDuration + Double.random(in: Double(lower)...Double(upper))
    }

    private func currentPlanetCycle() -> VesperaCycleState {
        let cycleLength: TimeInterval = 80
        let index = Int(accumulatedSessionDuration / cycleLength) % VesperaCycleState.allCases.count
        return VesperaCycleState.allCases[index]
    }

    private func eligibleAnomalyTypes() -> [VesperaAnomalyType] {
        var types: [VesperaAnomalyType] = [.glasswindSurge]
        if facilityLevel(with: "core") > 0 || techLevel(with: "fusion_cell") > 0 {
            types.append(.cryoVeinLeak)
        }
        if facilityLevel(with: "nightport_array") > 0 || shipCount(with: "verge_scout") > 0 || shipCount(with: "lumen_runner") > 0 {
            types.append(.ionCrownFlare)
        }
        return types
    }

    private func forceAnomaly(_ type: VesperaAnomalyType) {
        activeAnomaly = nil
        spawnAnomaly(type)
        nextAnomalyTime = max(nextAnomalyTime, sessionDuration + 18)
    }

    private func registerSceneEvent(focus: String) {
        riftSceneFocus = focus
        riftScenePulse += 1
        riftSceneEventDate = Date()
    }

    private func spawnAnomaly(_ type: VesperaAnomalyType) {
        let systemInfo = systemForAnomaly(type)
        let level = systemInfo.level
        let severity = max(1, min(5, 1 + level / 2))
        let basePenalty = (0.11 + Double(severity) * 0.04) * (1 - anomalyMitigation())

        let anomaly = VesperaAnomaly(
            type: type,
            affectedSystem: systemInfo.name,
            remainingActions: 2 + severity,
            totalActions: 2 + severity,
            passivePenalty: type == .cryoVeinLeak ? basePenalty * 0.8 : basePenalty,
            extractionPenalty: type == .glasswindSurge ? 0.08 + Double(severity) * 0.02 : basePenalty * 0.45,
            coreHeatPenalty: type == .ionCrownFlare ? basePenalty * 0.65 : basePenalty * 0.5,
            reward: 55 + Double(severity) * 35
        )

        activeAnomaly = anomaly
        recalculateEconomy()
        lastPurchaseMessage = "\(anomaly.type.title) detected around \(anomaly.affectedSystem). Immediate action recommended."
    }

    private func systemForAnomaly(_ type: VesperaAnomalyType) -> (name: String, level: Int) {
        switch type {
        case .glasswindSurge:
            let level = facilityLevel(with: "lumen_harvester") + shipCount(with: "crystal_drone")
            return ("Lumen Harvester Array", max(1, level))
        case .cryoVeinLeak:
            let level = facilityLevel(with: "core") + techLevel(with: "fusion_cell") + techLevel(with: "plasma_conduit")
            return ("Thermal Spine", max(1, level))
        case .ionCrownFlare:
            let level = facilityLevel(with: "nightport_array") + shipCount(with: "verge_scout") + shipCount(with: "lumen_runner")
            return ("Nightport Array Uplink", max(1, level))
        }
    }

    private func riskyRollSucceeded() -> Bool {
        let nightportBonus = Double(facilityLevel(with: "nightport_array")) * 0.035
        let scoutBonus = Double(shipCount(with: "verge_scout")) * 0.02
        let cruiserBonus = Double(shipCount(with: "battle_cruiser")) * 0.015
        let chance = min(0.86, 0.55 + nightportBonus + scoutBonus + cruiserBonus)
        return Double.random(in: 0...1) <= chance
    }

    private func expeditionRecoveredFragment(_ kind: ExpeditionWindowKind) -> Bool {
        let droneBonus = Double(shipCount(with: "crystal_drone")) * 0.018
        let researchBonus = Double(techLevel(with: "quantum_core")) * 0.035
        let chance = min(0.72, kind.fragmentChance + droneBonus + researchBonus)
        return Double.random(in: 0...1) <= chance
    }

    private func grantFragments(_ amount: Int) {
        guard amount > 0 else { return }
        fragments += amount
        totalFragments += amount
    }

    private func facilityLevel(with id: String) -> Int {
        facilityLevels[id, default: 0]
    }
}
