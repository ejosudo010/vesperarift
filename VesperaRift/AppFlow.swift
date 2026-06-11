import SwiftUI

struct VesperaRootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var model = VesperaRiftModel()
    @StateObject private var feedback = FeedbackController()

    var body: some View {
        ZStack {
            OutpostBackground(
                activeAnomaly: model.activeAnomaly?.type,
                intensity: model.activeAnomalyOverlayStrength()
            )

            VStack(spacing: 10) {
                header
                TelemetryStrip(model: model)
                    .padding(.horizontal, 14)

                Group {
                    switch model.currentTab {
                    case .core:
                        BaseOverviewScreen(model: model, feedback: feedback)
                    case .outpost:
                        OutpostOperationsScreen(model: model)
                    case .research:
                        TechTreeScreen(model: model, feedback: feedback)
                    case .expeditions:
                        SkimmerWingScreen(model: model, feedback: feedback)
                    case .archive:
                        MissionLogsScreen(model: model)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                MissionFooterBar(selected: model.currentTab) { tab in
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        model.currentTab = tab
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 8)
            }
        }
        .onAppear {
            syncAmbient()
        }
        .onChange(of: scenePhase) { phase in
            if phase != .active {
                model.persistNow()
                feedback.stopAmbient()
            } else {
                syncAmbient()
            }
        }
        .onChange(of: model.currentTab) { _ in
            syncAmbient()
        }
        .onReceive(model.$sessionDuration) { _ in
            syncAmbient()
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            HStack(alignment: .center, spacing: 10) {
                Image("VesperaRiftLogo")
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 42, height: 42)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: .riftHex(0x60A5FA).opacity(0.18), radius: 12, x: 0, y: 6)

                VStack(alignment: .leading, spacing: 8) {
                    Text("VESPERA RIFT")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.62)
                        .allowsTightening(true)
                        .layoutPriority(1)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: "diamond.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.riftHex(0xF59E0B))
                    Text(model.formatted(model.lumen))
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.44))
                        .overlay(
                            Capsule()
                                .stroke(Color.riftHex(0x14B8A6).opacity(0.28), lineWidth: 1)
                        )
                )

                Text("FRAG \(model.fragments)")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.riftHex(0xA3E635))
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
    }

    private func syncAmbient() {
        feedback.updateAmbient(
            currentTab: model.currentTab,
            sessionProgress: min(1, model.sessionDuration / 600),
            nightportLevel: model.districtLevel(id: "nightport_array"),
            coreLevel: model.districtLevel(id: "core"),
            isSceneFocused: scenePhase == .active
        )
    }
}

struct TelemetryStrip: View {
    @ObservedObject var model: VesperaRiftModel

    var body: some View {
        HStack(spacing: 8) {
            telemetry("PHASE", model.phase().title, .riftHex(0xA3E635))
            telemetry("CYCLE", model.activeCycle.title, .riftHex(model.activeCycle.tintHex))
            telemetry("HEAT", "\(Int(model.coreHeat))/\(Int(model.maxCoreHeat))", .riftHex(0xF97316))
        }
        .padding(6)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.black.opacity(0.50))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.riftHex(0x14B8A6).opacity(0.18), lineWidth: 1)
                )
        )
    }

    private func telemetry(_ label: String, _ value: String, _ tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 8, weight: .heavy, design: .rounded))
                .foregroundStyle(.white.opacity(0.46))
            Text(value)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.74)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
    }
}

struct BaseOverviewScreen: View {
    @ObservedObject var model: VesperaRiftModel
    @ObservedObject var feedback: FeedbackController
    @State private var dismissedEventID: UUID?

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ResourceHeroCard(model: model)
                        .padding(.horizontal, 14)

                    RiftCoreView(
                        pulse: model.reactorPulse,
                        lastExtractionAt: model.lastRiftExtractionAt,
                        extractionGainText: model.formatted(model.extractionPower),
                        heatFraction: model.heatFraction(),
                        expeditionActive: model.expeditionTimeRemaining > 0,
                        activeAnomaly: model.activeAnomaly?.type
                    ) {
                        if model.extractRiftCore() {
                            feedback.play(.extractionSuccess)
                        } else {
                            feedback.play(.extractionDenied)
                        }
                    }
                    .padding(.horizontal, 14)

                    QuickStatsBar(items: [
                        ("EXTRACT", "\(model.totalExtractions)"),
                        ("HEAT", "\(Int(model.coreHeat))/\(Int(model.maxCoreHeat))"),
                        ("CYCLE", model.activeCycle.shortLabel.uppercased()),
                        ("ANOM", "\(model.anomaliesResolved)")
                    ])
                    .padding(.horizontal, 14)

                    OutpostStatusDeck(model: model)
                        .padding(.horizontal, 14)

                    ComboMomentumCard(model: model)
                        .padding(.horizontal, 14)

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.84)) {
                            model.currentTab = .outpost
                        }
                    } label: {
                        OutpostPanoramaCard(model: model)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 14)

                    if let anomaly = model.activeAnomaly {
                        AnomalyAlertCard(
                            anomaly: anomaly,
                            rewardText: model.formatted(anomaly.reward),
                            passivePenaltyText: "\(Int((1 - model.passiveEfficiency()) * 100))%",
                            extractionPenaltyText: "\(Int((1 - model.extractionEfficiency()) * 100))%",
                            containAction: {
                                switch model.respondToAnomaly(action: .contain) {
                                case .denied:
                                    feedback.play(.extractionDenied)
                                case .progress:
                                    feedback.play(.anomalyProgress)
                                case .resolved:
                                    feedback.play(.anomalyResolved)
                                }
                            },
                            exploitAction: {
                                switch model.respondToAnomaly(action: .exploit) {
                                case .denied:
                                    feedback.play(.extractionDenied)
                                case .progress:
                                    feedback.play(.eventRiskySuccess)
                                case .resolved:
                                    feedback.play(.anomalyResolved)
                                }
                            },
                            evacuateAction: {
                                switch model.respondToAnomaly(action: .evacuate) {
                                case .denied:
                                    feedback.play(.extractionDenied)
                                case .progress:
                                    feedback.play(.anomalyProgress)
                                case .resolved:
                                    feedback.play(.anomalyResolved)
                                }
                            }
                        )
                        .padding(.horizontal, 14)
                    }

                    ExpeditionExpeditionsCard(
                        offers: model.expeditionOffers(),
                        formatter: model.formatted(_:),
                        canAfford: { model.isAffordable($0.cost) },
                        action: { offer in
                            if model.purchaseExpedition(offer) {
                                feedback.play(.expeditionPurchased)
                            } else {
                                feedback.play(.extractionDenied)
                            }
                        }
                    )
                    .padding(.horizontal, 18)

                    VStack(alignment: .leading, spacing: 14) {
                        SectionTitleView(
                            title: "Rift Modules",
                            subtitle: "Expand the outpost core with upgrades that improve extraction yield, Core Heat capacity and expedition strength."
                        )

                        ForEach(model.facilities) { facility in
                            FacilityCard(
                                facility: facility,
                                level: model.facilityLevel(for: facility),
                                costText: model.formatted(model.facilityCost(for: facility)),
                                gainText: model.facilityBenefitText(for: facility),
                                enabled: model.isAffordable(model.facilityCost(for: facility))
                            ) {
                                if model.upgradeFacility(facility) {
                                    feedback.play(.purchaseSuccess)
                                } else {
                                    feedback.play(.extractionDenied)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 18)

                    CommandFeedCard(model: model)
                        .padding(.horizontal, 18)
                        .padding(.bottom, 18)
                }
            }

            if let event = presentedEvent {
                ZStack(alignment: .top) {
                    Color.black.opacity(0.22)
                        .ignoresSafeArea()
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.easeOut(duration: 0.24)) {
                                dismissedEventID = event.id
                            }
                        }

                    TimedEventCard(
                        event: event,
                        onSafe: {
                            dismissedEventID = nil
                            switch model.resolveEvent(safeChoice: true) {
                            case .safe:
                                feedback.play(.eventSafe)
                            case .riskySuccess:
                                feedback.play(.eventRiskySuccess)
                            case .riskyFail:
                                feedback.play(.eventRiskyFail)
                            case .denied:
                                feedback.play(.extractionDenied)
                            }
                        },
                        onRisky: {
                            dismissedEventID = nil
                            switch model.resolveEvent(safeChoice: false) {
                            case .safe:
                                feedback.play(.eventSafe)
                            case .riskySuccess:
                                feedback.play(.eventRiskySuccess)
                            case .riskyFail:
                                feedback.play(.eventRiskyFail)
                            case .denied:
                                feedback.play(.extractionDenied)
                            }
                        }
                    )
                    .padding(.horizontal, 18)
                    .padding(.top, 6)
                    .shadow(color: .black.opacity(0.28), radius: 26, x: 0, y: 18)
                    .transition(.asymmetric(
                        insertion: .offset(y: -18).combined(with: .opacity),
                        removal: .scale(scale: 0.985).combined(with: .opacity)
                    ))
                }
                .zIndex(10)
            }
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.88), value: presentedEvent?.id)
        .onChange(of: model.activeEvent?.id) { newValue in
            guard newValue != dismissedEventID else { return }
            withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                dismissedEventID = nil
            }
        }
    }

    private var presentedEvent: TimedCommandEvent? {
        guard let event = model.activeEvent else { return nil }
        return dismissedEventID == event.id ? nil : event
    }
}

struct TechTreeScreen: View {
    @ObservedObject var model: VesperaRiftModel
    @ObservedObject var feedback: FeedbackController

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                ForEach(TechCategory.allCases) { category in
                    VStack(alignment: .leading, spacing: 14) {
                        SectionTitleView(
                            title: category.title,
                            subtitle: category.subtitle
                        )

                        ForEach(model.categoryItems(for: category)) { tech in
                            let level = model.techLevel(for: tech)
                            TechCard(
                                tech: tech,
                                level: level,
                                costText: model.techPriceText(for: tech),
                                gainText: model.techBenefitText(for: tech),
                                enabled: model.isTechAffordable(tech)
                            ) {
                                if model.purchaseTech(tech) {
                                    feedback.play(.purchaseSuccess)
                                } else {
                                    feedback.play(.extractionDenied)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 18)
        }
    }
}

struct OutpostOperationsScreen: View {
    @ObservedObject var model: VesperaRiftModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                OutpostPanoramaCard(model: model, detailed: true)

                QuickStatsBar(items: [
                    ("STABILITY", "\(Int(model.outpostStability() * 100))%"),
                    ("PHASE", model.phase().title),
                    ("POTENTIAL", "\(model.formatted(model.basePassiveRate))/s"),
                    ("SKIMMERS", "\(model.totalSkimmers())")
                ])

                VStack(alignment: .leading, spacing: 14) {
                    SectionTitleView(
                        title: "Districts",
                        subtitle: "Track how each module improves Core Heat, expeditions and manual extraction in real time."
                    )

                    ForEach(model.facilities) { facility in
                        OutpostEffectCard(
                            title: facility.title,
                            subtitle: facility.subtitle,
                            icon: facility.icon,
                            tint: .riftHex(facility.tintHex),
                            levelText: "LVL \(model.facilityLevel(for: facility))",
                            primary: model.facilityBenefitText(for: facility),
                            secondary: model.facilityCurrentImpactText(for: facility)
                        )
                    }
                }

                VStack(alignment: .leading, spacing: 14) {
                    SectionTitleView(
                        title: "Research Systems",
                        subtitle: "Each research path changes the skyline and adds a clear gameplay bonus to the outpost."
                    )

                    ForEach(model.techTree) { tech in
                        OutpostEffectCard(
                            title: tech.title,
                            subtitle: tech.subtitle,
                            icon: tech.icon,
                            tint: .riftHex(tech.tintHex),
                            levelText: "LVL \(model.techLevel(for: tech))",
                            primary: model.techBenefitText(for: tech),
                            secondary: model.techCurrentImpactText(for: tech)
                        )
                    }
                }
                .padding(.bottom, 18)
            }
            .padding(.horizontal, 18)
        }
    }
}

struct SkimmerWingScreen: View {
    @ObservedObject var model: VesperaRiftModel
    @ObservedObject var feedback: FeedbackController

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                QuickStatsBar(items: [
                    ("SKIMMERS", "\(model.totalSkimmers())"),
                    ("EXPED EPS", "\(model.formatted(model.skimmerWingOutput()))/s"),
                    ("FRAGMENTS", "\(model.fragments)")
                ])

                VStack(alignment: .leading, spacing: 14) {
                    SectionTitleView(
                        title: "Skimmer Wing",
                        subtitle: "Commission specialized skimmers to strengthen expeditions, improve event outcomes and support anomaly response."
                    )

                    ForEach(model.skimmers) { skimmer in
                        let count = model.shipCount(for: skimmer)
                        SkimmerCard(
                            skimmer: skimmer,
                            count: count,
                            costText: model.formatted(model.shipCost(for: skimmer)),
                            outputText: "\(model.formatted(skimmer.output))/s",
                            totalText: model.skimmerBenefitText(for: skimmer),
                            enabled: model.isAffordable(model.shipCost(for: skimmer))
                        ) {
                            if model.purchaseSkimmer(skimmer) {
                                feedback.play(.purchaseSuccess)
                            } else {
                                feedback.play(.extractionDenied)
                            }
                        }
                    }
                }
                .padding(.bottom, 18)
            }
            .padding(.horizontal, 18)
        }
    }
}

struct MissionLogsScreen: View {
    @ObservedObject var model: VesperaRiftModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                StatListCard(title: "Energy Core", rows: [
                    ("Total Lumen Earned", "¤ \(model.formatted(model.totalLumen))"),
                    ("Current Lumen", "¤ \(model.formatted(model.lumen))"),
                    ("Fragments", "\(model.fragments)  (total \(model.totalFragments))"),
                    ("Expedition Output", "\(model.formatted(model.passiveRate))/s"),
                    ("Manual Extraction Power", "+\(model.formatted(model.extractionPower))"),
                    ("Total Core Extractions", "\(model.totalExtractions)")
                ])

                StatListCard(title: "Session Summary", rows: [
                    ("Session Duration", model.durationText()),
                    ("Extractions per Minute", "\(model.formatted(model.extractionsPerMinute()))"),
                    ("Facility Levels", "\(model.totalFacilityLevels())"),
                    ("Research Levels", "\(model.totalTechLevels())"),
                    ("Events Resolved", "\(model.eventsResolved)"),
                    ("Anomalies Cleared", "\(model.anomaliesResolved)")
                ])

                StatListCard(title: "Command Status", rows: [
                    ("Core Heat", "\(Int(model.coreHeat))/\(Int(model.maxCoreHeat))"),
                    ("Core Heat Regen", "\(model.formatted(model.heatRegenRate))/s"),
                    ("Planet Cycle", model.activeCycle.title),
                    ("Outpost Phase", model.phase().title),
                    ("Module Synergy", model.synergySummary()),
                    ("Expedition Potential", "\(model.formatted(model.basePassiveRate))/s"),
                    ("Live Expedition", "\(model.formatted(model.passiveRate))/s"),
                    ("Base Extraction Power", "+\(model.formatted(model.baseExtractionPower))"),
                    ("Live Extraction Power", "+\(model.formatted(model.extractionPower))"),
                    ("Stability", "\(Int(model.outpostStability() * 100))%"),
                    ("Alert Level", model.alertLevelLabel())
                ])

                StatListCard(title: "Skimmer Manifest", rows: model.skimmers.map { skimmer in
                    let count = model.shipCount(for: skimmer)
                    let totalOutput = Double(count) * skimmer.output
                    return (skimmer.title, count == 0 ? "0" : "x\(count)  (\(model.formatted(totalOutput))/s expedition)")
                })

                GlassPanel {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("ACHIEVEMENTS")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.riftHex(0xF97316))

                        ForEach(model.achievements) { achievement in
                            AchievementCard(
                                achievement: achievement,
                                unlocked: model.achievementUnlocked(achievement)
                            )
                        }
                    }
                }
                .padding(.bottom, 18)
            }
            .padding(.horizontal, 18)
        }
    }
}
