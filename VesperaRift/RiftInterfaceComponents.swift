import SwiftUI

extension Color {
    static func riftHex(_ value: Int) -> Color {
        Color(
            red: Double((value >> 16) & 0xFF) / 255.0,
            green: Double((value >> 8) & 0xFF) / 255.0,
            blue: Double(value & 0xFF) / 255.0
        )
    }
}

struct OutpostBackground: View {
    let activeAnomaly: VesperaAnomalyType?
    let intensity: Double

    var body: some View {
        TimelineView(.animation) { context in
            background(for: context.date.timeIntervalSinceReferenceDate)
        }
    }

    private func background(for time: TimeInterval) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    .riftHex(0x020617),
                    .riftHex(0x042F2E),
                    .riftHex(0x111827),
                    .black
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [.riftHex(0x8B5CF6).opacity(0.26), .clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 420
            )
            .ignoresSafeArea()

            Canvas { context, size in
                drawStars(context: context, size: size, time: time)
                drawOrbits(context: context, size: size, time: time)
                drawAnomalyOverlay(context: context, size: size, time: time)
            }
            .ignoresSafeArea()

            VStack {
                Spacer()
                LinearGradient(
                    colors: [.clear, .riftHex(0xA3E635).opacity(0.12)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 280)
            }
            .ignoresSafeArea()
        }
    }

    private func drawStars(context: GraphicsContext, size: CGSize, time: TimeInterval) {
        for index in 0..<52 {
            let baseX = CGFloat((index * 47) % max(Int(size.width), 1))
            let yDrift = CGFloat((time * Double(6 + index % 5)).truncatingRemainder(dividingBy: Double(size.height + 120)))
            let y = (CGFloat(index * 91) + yDrift).truncatingRemainder(dividingBy: size.height + 120) - 60
            let radius: CGFloat = index.isMultiple(of: 5) ? 3.2 : 1.8
            let color: Color = index.isMultiple(of: 7) ? .riftHex(0xF97316).opacity(0.55) : .white.opacity(0.72)
            context.fill(Path(ellipseIn: CGRect(x: baseX, y: y, width: radius, height: radius)), with: .color(color))
        }
    }

    private func drawOrbits(context: GraphicsContext, size: CGSize, time: TimeInterval) {
        let center = CGPoint(x: size.width / 2, y: size.height * 0.5)
        for index in 0..<3 {
            let orbit = CGRect(
                x: center.x - CGFloat(150 + index * 70),
                y: center.y - CGFloat(170 + index * 85),
                width: CGFloat(300 + index * 140),
                height: CGFloat(340 + index * 170)
            )
            context.stroke(
                Path(ellipseIn: orbit),
                with: .color(.white.opacity(0.08)),
                lineWidth: 1
            )
        }

        let angle = time * 0.2
        let planet = CGPoint(
            x: center.x + cos(angle) * 126,
            y: center.y + sin(angle) * 92
        )
        context.fill(
            Path(ellipseIn: CGRect(x: planet.x, y: planet.y, width: 8, height: 8)),
            with: .color(.riftHex(0xA3E635))
        )
    }

    private func drawAnomalyOverlay(context: GraphicsContext, size: CGSize, time: TimeInterval) {
        guard let activeAnomaly else { return }

        switch activeAnomaly {
        case .glasswindSurge:
            for index in 0..<24 {
                let offset = CGFloat((index * 53) % 120)
                let y = CGFloat((time * 55 + Double(index * 32)).truncatingRemainder(dividingBy: Double(size.height + 120))) - 60
                var path = Path()
                path.move(to: CGPoint(x: -40 + offset, y: y))
                path.addLine(to: CGPoint(x: size.width + 60, y: y + 52))
                context.stroke(path, with: .color(Color.riftHex(0xF59E0B).opacity(0.08 + intensity * 0.12)), lineWidth: 5)
            }

        case .cryoVeinLeak:
            for index in 0..<14 {
                let x = CGFloat((index * 31) % max(Int(size.width), 1))
                let dropY = CGFloat((time * Double(80 + index * 3)).truncatingRemainder(dividingBy: Double(size.height + 160))) - 80
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: dropY, width: 5, height: 22)),
                    with: .color(Color.riftHex(0x60A5FA).opacity(0.08 + intensity * 0.1))
                )
            }

        case .ionCrownFlare:
            let flare = Gradient(colors: [
                Color.riftHex(0xF97316).opacity(0.14 + intensity * 0.1),
                Color.riftHex(0xF59E0B).opacity(0.08 + intensity * 0.08),
                .clear
            ])
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .radialGradient(
                    flare,
                    center: CGPoint(x: size.width * 0.85, y: size.height * 0.12),
                    startRadius: 10,
                    endRadius: 280
                )
            )

            for index in 0..<10 {
                let x = size.width * 0.52 + CGFloat(index) * 18
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x - 80, y: size.height * 0.72))
                context.stroke(path, with: .color(Color.riftHex(0xFED7AA).opacity(0.08 + intensity * 0.08)), lineWidth: 2.5)
            }
        }
    }
}

struct GlassPanel<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.black.opacity(0.38))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.riftHex(0x14B8A6).opacity(0.18), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.32), radius: 14, x: 0, y: 10)
    }
}

struct ResourceHeroCard: View {
    @ObservedObject var model: VesperaRiftModel

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("CORE COMMAND")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.riftHex(0x14B8A6))
                            .tracking(1.2)
                        Text(model.activeCycle.detail)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.62))
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 10)

                    AlertChip(label: model.activeAnomaly == nil ? "NOMINAL" : "ANOMALY", tint: model.activeAnomaly == nil ? .riftHex(0x14B8A6) : .riftHex(0xF97316))
                }

                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ], spacing: 8) {
                    operatorMetric("LUMEN", model.formatted(model.lumen), "diamond.fill", .riftHex(0xF59E0B))
                    operatorMetric("EXTRACT", "+\(model.formatted(model.extractionPower))", "hand.point.up.left.fill", .riftHex(0xA3E635))
                    operatorMetric("HEAT", "\(Int(model.coreHeat))/\(Int(model.maxCoreHeat))", "thermometer.medium", .riftHex(0xF97316))
                    operatorMetric("REGEN", "+\(model.formatted(model.heatRegenRate))/s", "bolt.heart.fill", .riftHex(0x38BDF8))
                }
            }
        }
    }

    private func operatorMetric(_ label: String, _ value: String, _ icon: String, _ tint: Color) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.46))
                    .tracking(0.8)
                Text(value)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.045))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(tint.opacity(0.16), lineWidth: 1)
                )
        )
    }
}

struct OutpostStatusDeck: View {
    @ObservedObject var model: VesperaRiftModel

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("OUTPOST STATUS")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Live command telemetry for the Vesperan grid")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.62))
                    }

                    Spacer()

                    AlertChip(label: model.alertLevelLabel(), tint: model.activeAnomaly == nil ? .riftHex(0x1D4ED8) : .riftHex(0xF97316))
                }

                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    StatusMeterCard(
                        title: "Stability",
                        valueText: "\(Int(model.outpostStability() * 100))%",
                        caption: model.activeAnomaly == nil ? "Systems aligned" : "Pressure under control",
                        progress: model.outpostStability(),
                        tint: .riftHex(0x60A5FA)
                    )

                    StatusMeterCard(
                        title: "heat",
                        valueText: "\(Int(model.heatFraction() * 100))%",
                        caption: "\(model.formatted(model.heatRegenRate))/s regen",
                        progress: model.heatFraction(),
                        tint: .riftHex(0xF59E0B)
                    )

                    StatusMeterCard(
                        title: "Expedition",
                        valueText: model.expeditionTimeRemaining > 0 ? "\(Int(model.expeditionTimeRemaining))s" : "OFF",
                        caption: model.expeditionTimeRemaining > 0 ? "\(model.formatted(model.passiveRate))/s live" : "\(model.formatted(model.basePassiveRate))/s potential",
                        progress: model.expeditionTimeRemaining > 0 ? min(1, model.expeditionTimeRemaining / 36) : max(0.08, min(1, model.basePassiveRate / 40)),
                        tint: .riftHex(0xF97316)
                    )

                    StatusMeterCard(
                        title: model.sessionTierLabel(),
                        valueText: model.comboDescriptor(),
                        caption: "5-10 min pacing track",
                        progress: min(1, Double(model.sessionTier()) / 4),
                        tint: model.riskyCombo > 0 ? .riftHex(0xF97316) : .riftHex(0x60A5FA)
                    )
                }
            }
        }
    }
}

struct AnomalyAlertCard: View {
    let anomaly: VesperaAnomaly
    let rewardText: String
    let passivePenaltyText: String
    let extractionPenaltyText: String
    let containAction: () -> Void
    let exploitAction: () -> Void
    let evacuateAction: () -> Void

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Color.riftHex(anomaly.type.tintHex).opacity(0.18))
                            .frame(width: 64, height: 64)

                        Image(systemName: anomaly.type.icon)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(Color.riftHex(anomaly.type.tintHex))
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(anomaly.type.title)
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        Text(anomaly.affectedSystem.uppercased())
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.riftHex(anomaly.type.tintHex))
                            .tracking(1.2)

                        Text(anomaly.type.detail)
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.72))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                HStack(spacing: 10) {
                    AlertChip(label: "Passive -\(passivePenaltyText)", tint: .riftHex(0xF59E0B))
                    AlertChip(label: "Extract -\(extractionPenaltyText)", tint: .riftHex(0xF97316))
                    AlertChip(label: "Reward \(rewardText)", tint: .riftHex(0x1D4ED8))
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Containment progress")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.72))
                        Spacer()
                        Text("\(anomaly.totalActions - anomaly.remainingActions)/\(anomaly.totalActions)")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                    }

                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.black.opacity(0.38))

                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.riftHex(anomaly.type.tintHex), .white.opacity(0.92)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(18, proxy.size.width * anomaly.resolvedProgress))
                        }
                    }
                    .frame(height: 10)
                }

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        anomalyChoice(title: "CONTAIN", detail: "Stable response", icon: "shield.fill", tint: .riftHex(0x14B8A6), action: containAction)
                        anomalyChoice(title: "EXPLOIT", detail: "Fragment chance", icon: "diamond.fill", tint: .riftHex(0xA3E635), action: exploitAction)
                        anomalyChoice(title: "EVACUATE", detail: "Lose Lumen", icon: "figure.run", tint: .riftHex(0xF43F5E), action: evacuateAction)
                    }

                    VStack(spacing: 10) {
                        anomalyChoice(title: "CONTAIN", detail: "Stable response", icon: "shield.fill", tint: .riftHex(0x14B8A6), action: containAction)
                        anomalyChoice(title: "EXPLOIT", detail: "Fragment chance", icon: "diamond.fill", tint: .riftHex(0xA3E635), action: exploitAction)
                        anomalyChoice(title: "EVACUATE", detail: "Lose Lumen", icon: "figure.run", tint: .riftHex(0xF43F5E), action: evacuateAction)
                    }
                }
            }
        }
    }

    private func anomalyChoice(title: String, detail: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .heavy))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                    Text(detail)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.72))
                }
                Spacer(minLength: 4)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(tint.opacity(0.58))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(.white.opacity(0.12), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct TimedEventCard: View {
    let event: TimedCommandEvent
    let onSafe: () -> Void
    let onRisky: () -> Void

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("TIMED EVENT")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.riftHex(0xF97316))
                            .tracking(1.2)

                        Text(event.type.title)
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        Text(event.type.detail)
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.72))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer()

                    AlertChip(label: "\(Int(event.timeRemaining))s left", tint: .riftHex(0xA63A14))
                }

                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.black.opacity(0.38))

                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.riftHex(0xF97316), Color.riftHex(0xFED7AA)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(20, proxy.size.width * event.progress))
                    }
                }
                .frame(height: 10)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        EventChoiceButton(
                            title: event.type.safeTitle,
                            detail: event.type.safeDetail,
                            tint: .riftHex(0x2563EB),
                            action: onSafe
                        )

                        EventChoiceButton(
                            title: event.type.riskyTitle,
                            detail: event.type.riskyDetail,
                            tint: .riftHex(0xF97316),
                            action: onRisky
                        )
                    }

                    VStack(spacing: 12) {
                        EventChoiceButton(
                            title: event.type.safeTitle,
                            detail: event.type.safeDetail,
                            tint: .riftHex(0x2563EB),
                            action: onSafe
                        )

                        EventChoiceButton(
                            title: event.type.riskyTitle,
                            detail: event.type.riskyDetail,
                            tint: .riftHex(0xF97316),
                            action: onRisky
                        )
                    }
                }
            }
        }
    }
}

struct EventChoiceButton: View {
    let title: String
    let detail: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title.uppercased())
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)

                Text(detail)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.78))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(tint.opacity(0.78))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(.white.opacity(0.14), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct ExpeditionExpeditionsCard: View {
    let offers: [ExpeditionWindow]
    let formatter: (Double) -> String
    let canAfford: (ExpeditionWindow) -> Bool
    let action: (ExpeditionWindow) -> Void

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 16) {
                Text("EXPEDITION WINDOWS")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)

                Text("Lumen income only runs during limited expedition windows.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)

                ForEach(offers) { offer in
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top, spacing: 14) {
                            FeatureIcon(symbol: "clock.arrow.circlepath", tint: .riftHex(offer.kind.tintHex))

                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .top) {
                                    Text(offer.kind.title)
                                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                                        .foregroundStyle(.white)
                                        .lineLimit(2)
                                    Spacer(minLength: 8)
                                    VStack(alignment: .trailing, spacing: 6) {
                                        AlertChip(label: offer.kind.riskLabel, tint: .riftHex(offer.kind.tintHex))
                                        AlertChip(label: "\(Int(offer.kind.duration))s", tint: .riftHex(0x111827))
                                    }
                                }

                                Text(offer.kind.subtitle)
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.68))
                                    .fixedSize(horizontal: false, vertical: true)

                                Text("\(formatter(offer.rate))/s during expedition")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.riftHex(0xA3E635))

                                Text("Fragment chance: \(Int(offer.kind.fragmentChance * 100))% before skimmer and research bonuses")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.riftHex(0x38BDF8))
                            }
                        }

                        UpgradeActionButton(
                            title: "ACTIVATE",
                            costText: formatter(offer.cost),
                            accent: .riftHex(offer.kind.tintHex),
                            enabled: canAfford(offer),
                            action: {
                                action(offer)
                            }
                        )
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color.white.opacity(0.04))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .stroke(.white.opacity(0.08), lineWidth: 1)
                            )
                    )
                }
            }
        }
    }
}

struct AlertChip: View {
    let label: String
    let tint: Color

    var body: some View {
        Text(label.uppercased())
            .font(.system(size: 11, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(tint.opacity(0.78))
            )
    }
}

struct StatusMeterCard: View {
    let title: String
    let valueText: String
    let caption: String
    let progress: Double
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.66))

            Text(valueText)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.black.opacity(0.38))

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [tint, tint.opacity(0.35)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(12, proxy.size.width * max(0.04, min(progress, 1))))
                }
            }
            .frame(height: 8)

            Text(caption)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.66))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

struct ComboMomentumCard: View {
    @ObservedObject var model: VesperaRiftModel

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("COMBO MOMENTUM")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.riftHex(model.comboTintHex()))
                            .tracking(1.2)

                        Text(model.comboMomentumTitle())
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        Text(model.comboMomentumDetail())
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.74))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 8)

                    AlertChip(label: model.comboDescriptor(), tint: .riftHex(model.comboTintHex()))
                }

                StatusMeterCard(
                    title: model.sessionTierLabel(),
                    valueText: model.comboDescriptor(),
                    caption: model.nextTierDetail(),
                    progress: max(model.comboProgress(), model.nextTierProgress()),
                    tint: .riftHex(model.comboTintHex())
                )
            }
        }
    }
}

struct OutpostPanoramaCard: View {
    @ObservedObject var model: VesperaRiftModel
    var detailed: Bool = false
    @State private var inspectedZone: OutpostInspectZone = .core

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("OUTPOST VISTA")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color.riftHex(0xF97316))
                            .tracking(1.2)

                        Text(outpostTitle)
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        Text("Every facility, skimmer and research branch now changes the live skyline around the core.")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.72))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 8)

                    AlertChip(label: "Skimmers \(model.totalSkimmers())", tint: .riftHex(0x2563EB))
                }

                TimelineView(.animation) { context in
                    Canvas { context2D, size in
                        let time = context.date.timeIntervalSinceReferenceDate
                        let groundY = size.height * 0.78
                        let sessionProgress = min(1, model.sessionDuration / 600)
                        let cycle = outpostCycleValue(time: time, sessionProgress: sessionProgress)
                        drawSkyGlow(context: context2D, size: size, cycle: cycle)
                        drawCelestialBody(context: context2D, size: size, cycle: cycle)
                        drawTerrain(context: context2D, size: size, groundY: groundY)
                        drawSolarField(context: context2D, size: size, groundY: groundY)
                        drawOutpostDomes(context: context2D, size: size, groundY: groundY)
                        drawCoreSpines(context: context2D, size: size, groundY: groundY, time: time)
                        drawNightport(context: context2D, size: size, groundY: groundY, time: time)
                        drawTechVFX(context: context2D, size: size, groundY: groundY, time: time)
                        drawDrones(context: context2D, size: size, groundY: groundY, time: time)
                        drawCrewAndRovers(context: context2D, size: size, groundY: groundY, time: time)
                        drawSkimmerWing(context: context2D, size: size, groundY: groundY, time: time)
                        drawScenePulse(context: context2D, size: size, groundY: groundY, time: time)
                        drawSceneAnomaly(context: context2D, size: size, groundY: groundY, time: time)
                    }
                }
                .frame(height: detailed ? 290 : 220)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.riftHex(0x0B2147).opacity(0.9),
                                    Color.riftHex(0x111827).opacity(0.95)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(.white.opacity(0.08), lineWidth: 1)
                        )
                )
                .overlay {
                    GeometryReader { proxy in
                        let groundY = proxy.size.height * 0.78
                        ZStack {
                            inspectHotspot(zone: .harvester, size: proxy.size, groundY: groundY)
                            inspectHotspot(zone: .core, size: proxy.size, groundY: groundY)
                            inspectHotspot(zone: .nightport, size: proxy.size, groundY: groundY)
                            inspectHotspot(zone: .expeditions, size: proxy.size, groundY: groundY)
                        }
                    }
                }

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        progressChip("Harvester", value: harvesterLevel, tint: .riftHex(0xF59E0B))
                        progressChip("Core", value: coreLevel, tint: .riftHex(0x2563EB))
                        progressChip("Nightport", value: nightportLevel, tint: .riftHex(0xF97316))
                    }

                    VStack(spacing: 10) {
                        progressChip("Harvester", value: harvesterLevel, tint: .riftHex(0xF59E0B))
                        progressChip("Core", value: coreLevel, tint: .riftHex(0x2563EB))
                        progressChip("Nightport", value: nightportLevel, tint: .riftHex(0xF97316))
                    }
                }

                if detailed {
                    OutpostInspectCard(zone: inspectedZone, model: model)

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) {
                            progressChip("Solar", value: solarLevel, tint: .riftHex(0xF59E0B))
                            progressChip("Fusion", value: fusionLevel, tint: .riftHex(0x60A5FA))
                            progressChip("Plasma", value: conduitLevel, tint: .riftHex(0xFB923C))
                            progressChip("Quantum", value: techLevel(id: "quantum_core"), tint: .white)
                        }

                        VStack(spacing: 10) {
                            progressChip("Solar", value: solarLevel, tint: .riftHex(0xF59E0B))
                            progressChip("Fusion", value: fusionLevel, tint: .riftHex(0x60A5FA))
                            progressChip("Plasma", value: conduitLevel, tint: .riftHex(0xFB923C))
                            progressChip("Quantum", value: techLevel(id: "quantum_core"), tint: .white)
                        }
                    }
                }
            }
        }
    }

    private var harvesterLevel: Int { facilityLevel(id: "lumen_harvester") }
    private var coreLevel: Int { facilityLevel(id: "core") }
    private var nightportLevel: Int { facilityLevel(id: "nightport_array") }
    private var solarLevel: Int { techLevel(id: "thermal_spine") }
    private var fusionLevel: Int { techLevel(id: "fusion_cell") }
    private var conduitLevel: Int { techLevel(id: "plasma_conduit") }
    private var quantumLevel: Int { techLevel(id: "quantum_core") }
    private var handDrillLevel: Int { techLevel(id: "rift_spike") }
    private var servoLevel: Int { techLevel(id: "servo_glove") }
    private var pneumoLevel: Int { techLevel(id: "pneumo_drill") }
    private var scoutPods: Int { model.shipCount(with: "verge_scout") }
    private var miningDrones: Int { model.shipCount(with: "crystal_drone") }
    private var oreHaulers: Int { model.shipCount(with: "lumen_runner") }
    private var cruisers: Int { model.shipCount(with: "battle_cruiser") }
    private var dreadnoughts: Int { model.shipCount(with: "dreadnought") }

    private var outpostTitle: String {
        if dreadnoughts > 0 { return "Flagskimmer Citadel" }
        if nightportLevel >= 3 { return "Nightport Trade Spine" }
        if coreLevel >= 3 { return "Core District Rising" }
        if harvesterLevel >= 2 { return "Surface Outpost Expanding" }
        return "Landing Zone Alpha"
    }

    private func facilityLevel(id: String) -> Int {
        guard let facility = model.facilities.first(where: { $0.id == id }) else { return 0 }
        return model.facilityLevel(for: facility)
    }

    private func techLevel(id: String) -> Int {
        guard let tech = model.techTree.first(where: { $0.id == id }) else { return 0 }
        return model.techLevel(for: tech)
    }

    private func stagedBuildProgress(for keys: Set<String>, time: TimeInterval) -> Double {
        let elapsed = time - model.riftSceneEventDate.timeIntervalSinceReferenceDate
        guard elapsed >= 0, elapsed < 2.8, keys.contains(model.riftSceneFocus) else { return 1 }
        return max(0.16, min(1, elapsed / 2.2))
    }

    private func progressChip(_ title: String, value: Int, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.64))
            Text("LVL \(value)")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(tint.opacity(0.14))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(tint.opacity(0.22), lineWidth: 1)
                )
        )
    }

    private func inspectHotspot(zone: OutpostInspectZone, size: CGSize, groundY: CGFloat) -> some View {
        let frame = zone.frame(in: size, groundY: groundY)
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                inspectedZone = zone
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(zone == inspectedZone ? zone.tint.opacity(0.18) : .clear)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(zone == inspectedZone ? zone.tint.opacity(0.44) : .white.opacity(0.08), style: StrokeStyle(lineWidth: 1.2, dash: [6, 5]))
                VStack(spacing: 4) {
                    Image(systemName: zone.icon)
                        .font(.system(size: 14, weight: .bold))
                    if zone == inspectedZone || detailed {
                        Text(zone.shortLabel)
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .lineLimit(1)
                    }
                }
                .foregroundStyle(.white)
                .padding(6)
            }
        }
        .buttonStyle(.plain)
        .frame(width: frame.width, height: frame.height)
        .position(x: frame.midX, y: frame.midY)
    }

    private func outpostCycleValue(time: TimeInterval, sessionProgress: Double) -> Double {
        let movingCycle = (sin(time * 0.05 + sessionProgress * 4) + 1) * 0.5
        let lateSessionBias = max(0, sessionProgress - 0.35) * 0.55
        return max(0, min(1, movingCycle * 0.7 + lateSessionBias))
    }

    private func drawSkyGlow(context: GraphicsContext, size: CGSize, cycle: Double) {
        let warmOpacity = 0.08 + (1 - cycle) * 0.12
        let nightOpacity = 0.05 + cycle * 0.18
        context.fill(
            Path(ellipseIn: CGRect(x: size.width * 0.55, y: 8, width: size.width * 0.38, height: 62)),
            with: .color(Color.riftHex(0x60A5FA).opacity(nightOpacity))
        )
        context.fill(
            Path(ellipseIn: CGRect(x: size.width * 0.08, y: 24, width: size.width * 0.28, height: 48)),
            with: .color(Color.riftHex(0xF97316).opacity(warmOpacity))
        )
    }

    private func drawCelestialBody(context: GraphicsContext, size: CGSize, cycle: Double) {
        let isNightDominant = cycle > 0.56
        let bodyRect = CGRect(
            x: isNightDominant ? size.width * 0.75 : size.width * 0.1,
            y: 18,
            width: isNightDominant ? 26 : 34,
            height: isNightDominant ? 26 : 34
        )
        context.fill(
            Path(ellipseIn: bodyRect),
            with: .color(
                isNightDominant
                    ? Color.white.opacity(0.9)
                    : Color.riftHex(0xFED7AA).opacity(0.95)
            )
        )
    }

    private func drawTerrain(context: GraphicsContext, size: CGSize, groundY: CGFloat) {
        var terrain = Path()
        terrain.move(to: CGPoint(x: 0, y: groundY))
        terrain.addQuadCurve(
            to: CGPoint(x: size.width, y: groundY - 6),
            control: CGPoint(x: size.width * 0.5, y: groundY - 38)
        )
        terrain.addLine(to: CGPoint(x: size.width, y: size.height))
        terrain.addLine(to: CGPoint(x: 0, y: size.height))
        terrain.closeSubpath()

        context.fill(
            terrain,
            with: .linearGradient(
                Gradient(colors: [Color.riftHex(0x7C2D12), Color.black.opacity(0.95)]),
                startPoint: CGPoint(x: size.width * 0.5, y: groundY - 30),
                endPoint: CGPoint(x: size.width * 0.5, y: size.height)
            )
        )
    }

    private func drawSolarField(context: GraphicsContext, size: CGSize, groundY: CGFloat) {
        let panelCount = max(2, min(8, solarLevel + harvesterLevel))
        let build = stagedBuildProgress(for: ["lumen_harvester", "thermal_spine", "rift_spike"], time: Date().timeIntervalSinceReferenceDate)
        for index in 0..<panelCount {
            let width: CGFloat = 22
            let height: CGFloat = 10
            let x = 18 + CGFloat(index) * 26
            let y = groundY - (22 + CGFloat(index % 2) * 5) * build
            let rect = CGRect(x: x, y: y, width: width, height: height)
            context.fill(Path(roundedRect: rect, cornerRadius: 3), with: .color(Color.riftHex(0x1D4ED8).opacity(0.28 + 0.6 * build)))
            context.stroke(Path(roundedRect: rect, cornerRadius: 3), with: .color(.white.opacity(0.22)), lineWidth: 1)
        }
        drawScaffold(context: context, rect: CGRect(x: 18, y: groundY - 44, width: CGFloat(panelCount) * 26, height: 34), tint: .riftHex(0xF59E0B), progress: build)
    }

    private func drawOutpostDomes(context: GraphicsContext, size: CGSize, groundY: CGFloat) {
        let domeCount = max(2, min(7, harvesterLevel + solarLevel / 2 + 2))
        let build = stagedBuildProgress(for: ["lumen_harvester", "thermal_spine", "rift_spike"], time: Date().timeIntervalSinceReferenceDate)
        for index in 0..<domeCount {
            let diameter = CGFloat(30 + (index % 3) * 10)
            let x = 52 + CGFloat(index) * 38
            let scaledDiameter = diameter * build
            let rect = CGRect(x: x, y: groundY - scaledDiameter, width: scaledDiameter, height: scaledDiameter)
            context.fill(
                Path(ellipseIn: rect),
                with: .linearGradient(
                    Gradient(colors: [Color.white.opacity(0.34), Color.riftHex(0x60A5FA).opacity(0.1)]),
                    startPoint: CGPoint(x: rect.minX, y: rect.minY),
                    endPoint: CGPoint(x: rect.maxX, y: rect.maxY)
                )
            )
            context.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.18)), lineWidth: 1)
        }
    }

    private func drawCoreSpines(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        let spineCount = max(1, min(5, coreLevel + fusionLevel / 2 + 1))
        let build = stagedBuildProgress(for: ["core", "fusion_cell", "plasma_conduit", "quantum_core", "servo_glove", "pneumo_drill"], time: time)
        for index in 0..<spineCount {
            let height = CGFloat(46 + index * 14) * build
            let width: CGFloat = 20
            let x = size.width * 0.42 + CGFloat(index) * 28
            let rect = CGRect(x: x, y: groundY - height, width: width, height: height)
            context.fill(Path(roundedRect: rect, cornerRadius: 8), with: .color(Color.riftHex(0x1E3A8A).opacity(0.88)))
            context.fill(
                Path(CGRect(x: x + 6, y: groundY - height + 8, width: 8, height: height - 20)),
                with: .color(Color.riftHex(0x60A5FA).opacity(0.7 + 0.15 * sin(time + Double(index))))
            )
            context.stroke(Path(roundedRect: rect, cornerRadius: 8), with: .color(.white.opacity(0.14)), lineWidth: 1)
        }
        drawCrane(context: context, base: CGPoint(x: size.width * 0.36, y: groundY), mastHeight: 86 * build, boomLength: 58, tint: .riftHex(0x60A5FA))
    }

    private func drawNightport(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard nightportLevel > 0 || oreHaulers > 0 || scoutPods > 0 else { return }

        let build = stagedBuildProgress(for: ["nightport_array", "safe_survey", "cargo_run", "night_expedition", "verge_scout", "lumen_runner"], time: time)
        let baseX = size.width * 0.78
        let dockRect = CGRect(x: baseX, y: groundY - 72 * build, width: 54, height: 72 * build)
        context.fill(Path(roundedRect: dockRect, cornerRadius: 12), with: .color(Color.riftHex(0x111827).opacity(0.92)))
        context.stroke(Path(roundedRect: dockRect, cornerRadius: 12), with: .color(.white.opacity(0.14)), lineWidth: 1)

        let ringRect = CGRect(x: baseX - 26, y: groundY - (104 * build), width: 110, height: 48 * build)
        context.stroke(Path(ellipseIn: ringRect), with: .color(Color.riftHex(0xF97316).opacity(0.42)), lineWidth: 3)

        if conduitLevel > 0 {
            let pulseWidth = 36 + CGFloat(8 * sin(time * 1.6))
            context.fill(
                Path(ellipseIn: CGRect(x: baseX + 10, y: groundY - 90, width: pulseWidth, height: 18)),
                with: .color(Color.riftHex(0xFB923C).opacity(0.14))
            )
        }
        drawCrane(context: context, base: CGPoint(x: baseX - 14, y: groundY), mastHeight: 76 * build, boomLength: 42, tint: .riftHex(0xF97316))
    }

    private func drawDrones(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        let count = max(1, min(6, miningDrones))
        for index in 0..<count {
            let x = size.width * 0.24 + CGFloat(index) * 34
            let y = groundY - 76 - CGFloat(index % 2) * 14 + CGFloat(sin(time * 1.8 + Double(index)) * 9)
            let droneRect = CGRect(x: x, y: y, width: 12, height: 12)
            context.fill(Path(ellipseIn: droneRect), with: .color(Color.riftHex(0xF59E0B).opacity(0.9)))

            var beam = Path()
            beam.move(to: CGPoint(x: x + 6, y: y + 12))
            beam.addLine(to: CGPoint(x: x + 2, y: groundY - 4))
            beam.addLine(to: CGPoint(x: x + 10, y: groundY - 4))
            beam.closeSubpath()
            context.fill(beam, with: .color(Color.riftHex(0xF59E0B).opacity(0.12)))
        }
    }

    private func drawCrewAndRovers(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        let crewCount = max(2, min(7, harvesterLevel + handDrillLevel / 2 + nightportLevel))
        for index in 0..<crewCount {
            let patrol = CGFloat((sin(time * (0.7 + Double(index) * 0.08)) + 1) * 0.5)
            let x = 26 + CGFloat(index) * (size.width - 60) / CGFloat(max(crewCount, 1)) + patrol * 14
            let y = groundY - 10 - CGFloat(index % 2) * 3
            context.fill(Path(ellipseIn: CGRect(x: x, y: y - 8, width: 5, height: 5)), with: .color(.white.opacity(0.8)))
            context.stroke(Path(CGRect(x: x + 2, y: y - 2, width: 1, height: 8)), with: .color(.white.opacity(0.72)), lineWidth: 1)
        }

        let roverCount = max(1, min(4, servoLevel / 2 + pneumoLevel / 2 + nightportLevel / 2 + 1))
        for index in 0..<roverCount {
            let roll = CGFloat((cos(time * (0.5 + Double(index) * 0.07)) + 1) * 0.5)
            let x = 40 + CGFloat(index) * 70 + roll * 24
            let y = groundY - 16 - CGFloat(index % 2) * 5
            let body = CGRect(x: x, y: y, width: 16, height: 8)
            context.fill(Path(roundedRect: body, cornerRadius: 3), with: .color(Color.riftHex(0x9CA3AF).opacity(0.9)))
            context.fill(Path(ellipseIn: CGRect(x: x + 2, y: y + 7, width: 4, height: 4)), with: .color(.black.opacity(0.85)))
            context.fill(Path(ellipseIn: CGRect(x: x + 10, y: y + 7, width: 4, height: 4)), with: .color(.black.opacity(0.85)))
            if servoLevel > 0 {
                context.fill(Path(ellipseIn: CGRect(x: x + 14, y: y + 1, width: 10, height: 4)), with: .color(Color.riftHex(0x60A5FA).opacity(0.18)))
            }
        }
    }

    private func drawScaffold(context: GraphicsContext, rect: CGRect, tint: Color, progress: Double) {
        guard progress < 0.98 else { return }
        var scaffold = Path()
        scaffold.addRoundedRect(in: rect, cornerSize: CGSize(width: 6, height: 6))
        for step in 1..<4 {
            let y = rect.minY + CGFloat(step) * rect.height / 4
            scaffold.move(to: CGPoint(x: rect.minX, y: y))
            scaffold.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        for step in 1..<6 {
            let x = rect.minX + CGFloat(step) * rect.width / 6
            scaffold.move(to: CGPoint(x: x, y: rect.minY))
            scaffold.addLine(to: CGPoint(x: x, y: rect.maxY))
        }
        context.stroke(scaffold, with: .color(tint.opacity(0.24)), lineWidth: 1)
    }

    private func drawCrane(context: GraphicsContext, base: CGPoint, mastHeight: CGFloat, boomLength: CGFloat, tint: Color) {
        guard mastHeight > 18 else { return }
        var crane = Path()
        crane.move(to: base)
        crane.addLine(to: CGPoint(x: base.x, y: base.y - mastHeight))
        crane.addLine(to: CGPoint(x: base.x + boomLength, y: base.y - mastHeight))
        crane.move(to: CGPoint(x: base.x + boomLength - 8, y: base.y - mastHeight))
        crane.addLine(to: CGPoint(x: base.x + boomLength - 8, y: base.y - mastHeight + 24))
        context.stroke(crane, with: .color(tint.opacity(0.28)), lineWidth: 2)
    }

    private func drawSkimmerWing(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        drawScoutPods(context: context, size: size, groundY: groundY, time: time)
        drawHaulers(context: context, size: size, groundY: groundY, time: time)
        drawCruisers(context: context, size: size, groundY: groundY, time: time)
        drawDreadnought(context: context, size: size, groundY: groundY, time: time)
    }

    private func drawScoutPods(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        let count = min(4, max(0, scoutPods))
        for index in 0..<count {
            let phase = time * 0.3 + Double(index) * 0.8
            let x = CGFloat(phase.truncatingRemainder(dividingBy: Double(size.width + 60))) - 30
            let y = groundY - 136 - CGFloat(index * 10) + CGFloat(sin(phase * 2.2) * 6)
            drawScoutGlyph(context: context, origin: CGPoint(x: x, y: y), scale: 0.95)
        }
    }

    private func drawHaulers(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        let count = min(2, max(0, oreHaulers))
        for index in 0..<count {
            let phase = time * 0.18 + Double(index) * 1.3
            let x = CGFloat(phase.truncatingRemainder(dividingBy: Double(size.width + 110))) - 60
            let y = groundY - 108 - CGFloat(index * 14) + CGFloat(cos(phase * 1.7) * 5)
            drawHaulerGlyph(context: context, origin: CGPoint(x: x, y: y), scale: 1.15)
        }
    }

    private func drawCruisers(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard cruisers > 0 else { return }
        let x = size.width * 0.56 + CGFloat(cos(time * 0.36) * 22)
        let y = groundY - 156 + CGFloat(sin(time * 0.72) * 5)
        drawCruiserGlyph(context: context, origin: CGPoint(x: x, y: y), scale: 1.3)
    }

    private func drawDreadnought(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard dreadnoughts > 0 else { return }
        let x = size.width * 0.18 + CGFloat(cos(time * 0.22) * 14)
        let y = groundY - 178 + CGFloat(sin(time * 0.45) * 4)
        drawDreadnoughtGlyph(context: context, origin: CGPoint(x: x, y: y), scale: 1.55)
    }

    private func drawScoutGlyph(context: GraphicsContext, origin: CGPoint, scale: CGFloat) {
        var hull = Path()
        hull.move(to: CGPoint(x: origin.x, y: origin.y + 4 * scale))
        hull.addLine(to: CGPoint(x: origin.x + 22 * scale, y: origin.y))
        hull.addLine(to: CGPoint(x: origin.x + 7 * scale, y: origin.y + 10 * scale))
        hull.closeSubpath()
        context.fill(hull, with: .color(Color.riftHex(0x60A5FA).opacity(0.94)))
        drawEngineTrail(context: context, origin: origin, scale: scale)
    }

    private func drawHaulerGlyph(context: GraphicsContext, origin: CGPoint, scale: CGFloat) {
        let body = CGRect(x: origin.x, y: origin.y, width: 28 * scale, height: 12 * scale)
        context.fill(Path(roundedRect: body, cornerRadius: 4 * scale), with: .color(Color.riftHex(0xF97316).opacity(0.92)))
        context.fill(Path(CGRect(x: origin.x + 8 * scale, y: origin.y - 4 * scale, width: 10 * scale, height: 4 * scale)), with: .color(.white.opacity(0.72)))
        drawEngineTrail(context: context, origin: origin, scale: scale)
    }

    private func drawCruiserGlyph(context: GraphicsContext, origin: CGPoint, scale: CGFloat) {
        var hull = Path()
        hull.move(to: CGPoint(x: origin.x, y: origin.y + 6 * scale))
        hull.addLine(to: CGPoint(x: origin.x + 30 * scale, y: origin.y))
        hull.addLine(to: CGPoint(x: origin.x + 38 * scale, y: origin.y + 6 * scale))
        hull.addLine(to: CGPoint(x: origin.x + 24 * scale, y: origin.y + 12 * scale))
        hull.closeSubpath()
        context.fill(hull, with: .color(.white.opacity(0.92)))
        context.stroke(hull, with: .color(Color.riftHex(0x60A5FA).opacity(0.5)), lineWidth: 1)
        drawEngineTrail(context: context, origin: origin, scale: scale)
    }

    private func drawDreadnoughtGlyph(context: GraphicsContext, origin: CGPoint, scale: CGFloat) {
        let body = CGRect(x: origin.x, y: origin.y, width: 42 * scale, height: 14 * scale)
        context.fill(Path(roundedRect: body, cornerRadius: 6 * scale), with: .color(Color.riftHex(0xDBEAFE).opacity(0.96)))
        context.fill(Path(CGRect(x: origin.x + 10 * scale, y: origin.y - 6 * scale, width: 18 * scale, height: 6 * scale)), with: .color(Color.riftHex(0x2563EB).opacity(0.82)))
        context.stroke(Path(roundedRect: body, cornerRadius: 6 * scale), with: .color(.white.opacity(0.3)), lineWidth: 1)
        drawEngineTrail(context: context, origin: origin, scale: scale * 1.15)
    }

    private func drawEngineTrail(context: GraphicsContext, origin: CGPoint, scale: CGFloat) {
        var trail = Path()
        trail.move(to: CGPoint(x: origin.x - 10 * scale, y: origin.y + 6 * scale))
        trail.addLine(to: CGPoint(x: origin.x, y: origin.y + 3 * scale))
        trail.addLine(to: CGPoint(x: origin.x, y: origin.y + 9 * scale))
        trail.closeSubpath()
        context.fill(trail, with: .color(Color.riftHex(0xFED7AA).opacity(0.34)))
    }

    private func drawTechVFX(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        drawSolarArrayVFX(context: context, size: size, groundY: groundY, time: time)
        drawFusionCellVFX(context: context, size: size, groundY: groundY, time: time)
        drawPlasmaConduitVFX(context: context, size: size, groundY: groundY, time: time)
        drawQuantumCoreVFX(context: context, size: size, groundY: groundY, time: time)
        drawHandDrillVFX(context: context, size: size, groundY: groundY, time: time)
        drawServoGloveVFX(context: context, size: size, groundY: groundY, time: time)
        drawPneumoDrillVFX(context: context, size: size, groundY: groundY, time: time)
    }

    private func drawSolarArrayVFX(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard solarLevel > 0 else { return }
        for index in 0..<min(4, solarLevel) {
            let pulse = CGFloat((sin(time * 2 + Double(index)) + 1) * 0.5)
            context.fill(
                Path(ellipseIn: CGRect(x: 28 + CGFloat(index) * 40, y: groundY - 52, width: 8 + pulse * 10, height: 4 + pulse * 5)),
                with: .color(Color.riftHex(0xFED7AA).opacity(0.16))
            )
        }
    }

    private func drawFusionCellVFX(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard fusionLevel > 0 else { return }
        for index in 0..<min(3, fusionLevel) {
            var path = Path()
            let start = CGPoint(x: size.width * 0.48 + CGFloat(index) * 18, y: groundY - 112)
            path.move(to: start)
            path.addQuadCurve(
                to: CGPoint(x: start.x + 22, y: groundY - 76),
                control: CGPoint(x: start.x + CGFloat(sin(time * 2.2 + Double(index)) * 14), y: groundY - 132)
            )
            context.stroke(path, with: .color(Color.riftHex(0x60A5FA).opacity(0.24)), lineWidth: 2)
        }
    }

    private func drawPlasmaConduitVFX(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard conduitLevel > 0 else { return }
        for index in 0..<2 {
            var conduit = Path()
            conduit.move(to: CGPoint(x: size.width * 0.58, y: groundY - 64 + CGFloat(index) * 8))
            conduit.addCurve(
                to: CGPoint(x: size.width * 0.8, y: groundY - 78 + CGFloat(index) * 8),
                control1: CGPoint(x: size.width * 0.64, y: groundY - 96),
                control2: CGPoint(x: size.width * 0.72, y: groundY - 56 + CGFloat(sin(time * 2) * 8))
            )
            context.stroke(conduit, with: .color(Color.riftHex(0xFB923C).opacity(0.2)), lineWidth: 3)
        }
    }

    private func drawQuantumCoreVFX(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard quantumLevel > 0 else { return }
        let radius = 18 + CGFloat((sin(time * 1.5) + 1) * 0.5) * 10
        let rect = CGRect(x: size.width * 0.52 - radius, y: groundY - 108 - radius, width: radius * 2, height: radius * 2)
        context.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.22)), lineWidth: 2)
    }

    private func drawHandDrillVFX(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard handDrillLevel > 0 else { return }
        for index in 0..<min(3, handDrillLevel) {
            let x = size.width * 0.2 + CGFloat(index) * 36
            let y = groundY - 26
            context.fill(
                Path(ellipseIn: CGRect(x: x, y: y - CGFloat((sin(time * 5 + Double(index)) + 1) * 4), width: 3, height: 3)),
                with: .color(Color.riftHex(0xF97316).opacity(0.42))
            )
        }
    }

    private func drawServoGloveVFX(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard servoLevel > 0 else { return }
        for index in 0..<min(3, servoLevel) {
            var trail = Path()
            let startX = 48 + CGFloat(index) * 92
            trail.move(to: CGPoint(x: startX, y: groundY - 18))
            trail.addLine(to: CGPoint(x: startX + 16 + CGFloat(cos(time * 2 + Double(index)) * 6), y: groundY - 24))
            context.stroke(trail, with: .color(Color.riftHex(0x60A5FA).opacity(0.18)), lineWidth: 2)
        }
    }

    private func drawPneumoDrillVFX(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard pneumoLevel > 0 else { return }
        let pulse = CGFloat((sin(time * 2.7) + 1) * 0.5)
        let width = 120 + pulse * 80
        let rect = CGRect(x: size.width * 0.22, y: groundY - 18, width: width, height: 10)
        context.stroke(Path(roundedRect: rect, cornerRadius: 5), with: .color(Color.riftHex(0xF59E0B).opacity(0.16)), lineWidth: 2)
    }

    private func drawScenePulse(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        let elapsed = time - model.riftSceneEventDate.timeIntervalSinceReferenceDate
        guard elapsed >= 0, elapsed < 2.2 else { return }

        let zone = focusZone(for: model.riftSceneFocus, size: size, groundY: groundY)
        let ringScale = 1 + elapsed * 0.9
        let opacity = max(0, 0.26 - elapsed * 0.1)
        let ringRect = CGRect(
            x: zone.x - 22 * ringScale,
            y: zone.y - 22 * ringScale,
            width: 44 * ringScale,
            height: 44 * ringScale
        )
        context.stroke(
            Path(ellipseIn: ringRect),
            with: .color(zone.tint.opacity(opacity)),
            lineWidth: 3
        )

        context.fill(
            Path(ellipseIn: CGRect(x: zone.x - 10, y: zone.y - 10, width: 20, height: 20)),
            with: .color(zone.tint.opacity(max(0.08, 0.22 - elapsed * 0.08)))
        )
    }

    private func focusZone(for focus: String, size: CGSize, groundY: CGFloat) -> (x: CGFloat, y: CGFloat, tint: Color) {
        switch focus {
        case "lumen_harvester", "thermal_spine", "rift_spike":
            return (size.width * 0.18, groundY - 28, .riftHex(0xF59E0B))
        case "core", "fusion_cell", "plasma_conduit", "quantum_core", "servo_glove", "pneumo_drill":
            return (size.width * 0.54, groundY - 66, .riftHex(0x60A5FA))
        case "nightport_array", "safe_survey", "cargo_run", "night_expedition":
            return (size.width * 0.84, groundY - 72, .riftHex(0xF97316))
        case "verge_scout":
            return (size.width * 0.42, groundY - 136, .riftHex(0x60A5FA))
        case "lumen_runner":
            return (size.width * 0.68, groundY - 112, .riftHex(0xF97316))
        case "battle_cruiser":
            return (size.width * 0.58, groundY - 156, .white)
        case "dreadnought":
            return (size.width * 0.24, groundY - 178, .riftHex(0xDBEAFE))
        case "crystal_drone":
            return (size.width * 0.3, groundY - 84, .riftHex(0xF59E0B))
        default:
            return (size.width * 0.5, groundY - 58, .riftHex(0xF97316))
        }
    }

    private func drawSceneAnomaly(context: GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        guard let anomaly = model.activeAnomaly?.type else { return }

        switch anomaly {
        case .glasswindSurge:
            for index in 0..<8 {
                let y = groundY - 110 + CGFloat(index) * 14
                var path = Path()
                path.move(to: CGPoint(x: -30, y: y))
                path.addLine(to: CGPoint(x: size.width + 20, y: y + 10 + CGFloat(sin(time * 1.7 + Double(index)) * 4)))
                context.stroke(path, with: .color(Color.riftHex(0xF59E0B).opacity(0.16)), lineWidth: 3)
            }
        case .cryoVeinLeak:
            for index in 0..<6 {
                let x = size.width * 0.45 + CGFloat(index) * 18
                let y = groundY - 120 + CGFloat((time * Double(20 + index)).truncatingRemainder(dividingBy: 80))
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: 6, height: 16)),
                    with: .color(Color.riftHex(0x60A5FA).opacity(0.18))
                )
            }
        case .ionCrownFlare:
            for index in 0..<5 {
                var ray = Path()
                ray.move(to: CGPoint(x: size.width * 0.94, y: 12))
                ray.addLine(to: CGPoint(x: size.width * 0.7 - CGFloat(index) * 18, y: groundY - 92 + CGFloat(index) * 12))
                context.stroke(ray, with: .color(Color.riftHex(0xFED7AA).opacity(0.18)), lineWidth: 2.5)
            }
        }
    }
}

struct RiftCoreView: View {
    let pulse: Int
    let lastExtractionAt: Date
    let extractionGainText: String
    let heatFraction: Double
    let expeditionActive: Bool
    let activeAnomaly: VesperaAnomalyType?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            TimelineView(.animation) { context in
                let impact = extractionImpact(at: context.date)
                RiftFissureExtractionDeck(
                    time: context.date.timeIntervalSinceReferenceDate,
                    impact: impact,
                    extractionGainText: extractionGainText,
                    heatFraction: heatFraction,
                    expeditionActive: expeditionActive,
                    activeAnomaly: activeAnomaly
                )
            }
            .frame(maxWidth: .infinity)
            .frame(height: 348)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .frame(height: 356)
        .clipped()
    }

    private func extractionImpact(at date: Date) -> Double {
        let elapsed = date.timeIntervalSince(lastExtractionAt)
        guard elapsed >= 0, elapsed < 0.42 else { return 0 }
        let normalized = 1 - (elapsed / 0.42)
        return sin(normalized * .pi) * 0.92
    }
}

struct RiftFissureExtractionDeck: View {
    let time: TimeInterval
    let impact: Double
    let extractionGainText: String
    let heatFraction: Double
    let expeditionActive: Bool
    let activeAnomaly: VesperaAnomalyType?

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.riftHex(0x020617).opacity(0.86),
                                Color.riftHex(0x042F2E).opacity(0.52),
                                Color.riftHex(0x0F172A).opacity(0.88)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.riftHex(0x14B8A6).opacity(0.24), lineWidth: 1)
                    )

                Canvas { context, canvasSize in
                    drawBackgroundGrid(context: context, size: canvasSize)
                    drawPulse(context: context, size: canvasSize)
                    drawAnomaly(context: context, size: canvasSize)
                    drawSkimmerTraces(context: context, size: canvasSize)
                    drawRift(context: context, size: canvasSize)
                    drawCoreHeatSegments(context: context, size: canvasSize)
                }

                VStack {
                    HStack(alignment: .top) {
                        commandLabel
                        Spacer()
                        VStack(alignment: .trailing, spacing: 8) {
                            railMetric("GAIN", "+\(extractionGainText)", .riftHex(0xA3E635))
                            railMetric("HEAT", "\(Int(max(0, min(heatFraction, 1)) * 100))%", .riftHex(0xF97316))
                        }
                    }

                    Spacer()

                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 7) {
                            Text("EXTRACT THE RIFT")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)

                            Text(expeditionActive ? "SKIMMER WINDOW IS FEEDING THE CORE" : "LIVE CRYSTAL EXTRACTION CHANNEL")
                                .font(.system(size: 10, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white.opacity(0.58))
                                .tracking(1.0)
                                .lineLimit(2)
                        }

                        Spacer()

                        Image(systemName: activeAnomalyIcon)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(activeTint)
                            .frame(width: 46, height: 46)
                            .background(Color.black.opacity(0.36), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(activeTint.opacity(0.24), lineWidth: 1)
                            )
                    }
                }
                .padding(18)
            }
            .scaleEffect(1 + impact * 0.008)
            .shadow(color: activeTint.opacity(0.18 + impact * 0.16), radius: 24 + impact * 14, x: 0, y: 14)
            .frame(width: size.width, height: size.height)
        }
    }

    private var commandLabel: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 7) {
                Circle()
                    .fill(activeTint)
                    .frame(width: 7, height: 7)
                    .shadow(color: activeTint.opacity(0.8), radius: 8)
                Text("RIFT CORE")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundStyle(activeTint)
                    .tracking(1.2)
            }

            Text(activeAnomaly == nil ? "FISSURE ONLINE" : "ANOMALY CONTACT")
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundStyle(.white.opacity(0.52))
        }
    }

    private func railMetric(_ label: String, _ value: String, _ tint: Color) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(label)
                .font(.system(size: 8, weight: .heavy, design: .rounded))
                .foregroundStyle(.white.opacity(0.44))
                .tracking(0.8)
            Text(value)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(tint)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Color.black.opacity(0.34), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var activeTint: Color {
        guard let activeAnomaly else {
            return expeditionActive ? .riftHex(0x38BDF8) : .riftHex(0x14B8A6)
        }
        return .riftHex(activeAnomaly.tintHex)
    }

    private var activeAnomalyIcon: String {
        activeAnomaly?.icon ?? (expeditionActive ? "paperplane.circle.fill" : "bolt.trianglebadge.exclamationmark.fill")
    }

    private func drawBackgroundGrid(context: GraphicsContext, size: CGSize) {
        for index in 0..<7 {
            let y = size.height * 0.16 + CGFloat(index) * size.height * 0.12
            var path = Path()
            path.move(to: CGPoint(x: 18, y: y))
            path.addLine(to: CGPoint(x: size.width - 18, y: y - 20))
            context.stroke(path, with: .color(.white.opacity(0.035)), lineWidth: 1)
        }

        for index in 0..<6 {
            let x = size.width * 0.18 + CGFloat(index) * size.width * 0.13
            var path = Path()
            path.move(to: CGPoint(x: x, y: 22))
            path.addLine(to: CGPoint(x: x - 70, y: size.height - 22))
            context.stroke(path, with: .color(Color.riftHex(0x14B8A6).opacity(0.035)), lineWidth: 1)
        }
    }

    private func drawPulse(context: GraphicsContext, size: CGSize) {
        guard impact > 0.01 else { return }
        let center = CGPoint(x: size.width * 0.52, y: size.height * 0.5)
        let radius = 42 + CGFloat(impact) * 160
        let rect = CGRect(x: center.x - radius, y: center.y - radius * 0.58, width: radius * 2, height: radius * 1.16)
        context.stroke(
            Path(ellipseIn: rect),
            with: .color(Color.white.opacity(0.22 * impact)),
            lineWidth: 3
        )
    }

    private func drawAnomaly(context: GraphicsContext, size: CGSize) {
        guard let activeAnomaly else { return }
        switch activeAnomaly {
        case .glasswindSurge:
            for index in 0..<9 {
                let y = CGFloat((time * 34 + Double(index * 31)).truncatingRemainder(dividingBy: Double(size.height + 80))) - 30
                var path = Path()
                path.move(to: CGPoint(x: -30, y: y))
                path.addLine(to: CGPoint(x: size.width + 30, y: y + 34))
                context.stroke(path, with: .color(Color.riftHex(0xF59E0B).opacity(0.12)), lineWidth: 3)
            }

        case .cryoVeinLeak:
            for index in 0..<10 {
                let x = size.width * 0.18 + CGFloat(index) * size.width * 0.075
                let y = CGFloat((time * Double(38 + index * 2)).truncatingRemainder(dividingBy: Double(size.height + 80))) - 30
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: 5, height: 20)),
                    with: .color(Color.riftHex(0x60A5FA).opacity(0.14))
                )
            }

        case .ionCrownFlare:
            for index in 0..<8 {
                let x = size.width * 0.62 + CGFloat(index) * 20
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x - 120, y: size.height))
                context.stroke(path, with: .color(Color.riftHex(0xFED7AA).opacity(0.16)), lineWidth: 2.5)
            }
        }
    }

    private func drawSkimmerTraces(context: GraphicsContext, size: CGSize) {
        guard expeditionActive else { return }
        for index in 0..<5 {
            let phase = CGFloat((time * Double(0.24 + Double(index) * 0.03)).truncatingRemainder(dividingBy: 1))
            let y = size.height * (0.26 + CGFloat(index) * 0.11)
            var path = Path()
            path.move(to: CGPoint(x: size.width * phase - 70, y: y))
            path.addLine(to: CGPoint(x: size.width * phase + 46, y: y - 18))
            context.stroke(path, with: .color(Color.riftHex(0x38BDF8).opacity(0.22)), lineWidth: 2)
        }
    }

    private func drawRift(context: GraphicsContext, size: CGSize) {
        let centerX = size.width * 0.52
        let points = [
            CGPoint(x: centerX - 24, y: size.height * 0.08),
            CGPoint(x: centerX + 30, y: size.height * 0.22),
            CGPoint(x: centerX - 14, y: size.height * 0.36),
            CGPoint(x: centerX + 44, y: size.height * 0.52),
            CGPoint(x: centerX - 8, y: size.height * 0.68),
            CGPoint(x: centerX + 28, y: size.height * 0.90)
        ]

        let glowColor = activeTint.opacity(0.20 + heatFraction * 0.20 + impact * 0.22)
        drawPolyline(context: context, points: points, color: glowColor, width: 42)
        drawPolyline(context: context, points: offset(points, dx: -34), color: Color.riftHex(0x111827).opacity(0.82), width: 28)
        drawPolyline(context: context, points: offset(points, dx: 34), color: Color.riftHex(0x111827).opacity(0.82), width: 28)
        drawPolyline(context: context, points: points, color: activeTint.opacity(0.58 + heatFraction * 0.24), width: 11)
        drawPolyline(context: context, points: points, color: Color.white.opacity(0.55 + impact * 0.26), width: 3)

        for index in 0..<5 {
            let point = points[min(index + 1, points.count - 1)]
            let shard = CGRect(
                x: point.x + CGFloat(index % 2 == 0 ? -90 : 58),
                y: point.y - 16,
                width: 42,
                height: 30
            )
            context.fill(crystalShard(in: shard, lean: index % 2 == 0 ? -1 : 1), with: .linearGradient(
                Gradient(colors: [activeTint.opacity(0.32), Color.riftHex(0xA3E635).opacity(0.08)]),
                startPoint: shard.origin,
                endPoint: CGPoint(x: shard.maxX, y: shard.maxY)
            ))
        }
    }

    private func drawCoreHeatSegments(context: GraphicsContext, size: CGSize) {
        let segments = 9
        let filled = Int(ceil(max(0, min(heatFraction, 1)) * Double(segments)))
        let leftX = size.width * 0.13
        let rightX = size.width * 0.83
        for index in 0..<segments {
            let y = size.height * 0.20 + CGFloat(index) * size.height * 0.065
            let tint = index < filled ? activeTint : Color.white.opacity(0.10)
            drawSegment(context: context, x: leftX, y: y, tint: tint, mirrored: false)
            drawSegment(context: context, x: rightX, y: y, tint: tint, mirrored: true)
        }
    }

    private func drawSegment(context: GraphicsContext, x: CGFloat, y: CGFloat, tint: Color, mirrored: Bool) {
        var path = Path()
        let direction: CGFloat = mirrored ? -1 : 1
        path.move(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: x + 42 * direction, y: y - 8))
        path.addLine(to: CGPoint(x: x + 54 * direction, y: y + 3))
        path.addLine(to: CGPoint(x: x + 8 * direction, y: y + 13))
        path.closeSubpath()
        context.fill(path, with: .color(tint.opacity(0.58)))
    }

    private func drawPolyline(context: GraphicsContext, points: [CGPoint], color: Color, width: CGFloat) {
        var path = Path()
        guard let first = points.first else { return }
        path.move(to: first)
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        context.stroke(
            path,
            with: .color(color),
            style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
        )
    }

    private func offset(_ points: [CGPoint], dx: CGFloat) -> [CGPoint] {
        points.map { CGPoint(x: $0.x + dx, y: $0.y) }
    }

    private func crystalShard(in rect: CGRect, lean: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY + 4 * lean))
        path.addLine(to: CGPoint(x: rect.midX + 8 * lean, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY - 5 * lean))
        path.closeSubpath()
        return path
    }
}

struct QuickStatsBar: View {
    let items: [(String, String)]

    var body: some View {
        GlassPanel {
            HStack {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    VStack(spacing: 6) {
                        Text(item.0)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.66))

                        Text(item.1)
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)

                    if index < items.count - 1 {
                        Divider()
                            .overlay(.white.opacity(0.12))
                    }
                }
            }
        }
    }
}

struct CommandFeedCard: View {
    @ObservedObject var model: VesperaRiftModel

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(feedTint.opacity(0.16))
                            .frame(width: 54, height: 54)

                        Image(systemName: feedIcon)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(feedTint)
                    }

                    VStack(alignment: .leading, spacing: 5) {
                        Text("COMMAND FEED")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(feedTint)
                            .tracking(1.2)
                        Text(feedTitle)
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                        Text(model.lastPurchaseMessage)
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.82))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        feedMetric("Modules", "\(model.totalFacilityLevels())")
                        feedMetric("Research", "\(model.totalTechLevels())")
                        feedMetric("Skimmers", "\(model.totalSkimmers())")
                    }

                    VStack(spacing: 10) {
                        feedMetric("Modules", "\(model.totalFacilityLevels())")
                        feedMetric("Research", "\(model.totalTechLevels())")
                        feedMetric("Skimmers", "\(model.totalSkimmers())")
                    }
                }
            }
            .frame(minHeight: 132, alignment: .top)
        }
    }

    private var feedIcon: String {
        let text = model.lastPurchaseMessage.lowercased()
        if text.contains("deployed") || text.contains("expedition") { return "airplane.circle.fill" }
        if text.contains("research") || text.contains("relay") || text.contains("cells") { return "cpu.fill" }
        if text.contains("anomaly") || text.contains("storm") || text.contains("flare") || text.contains("contain") { return "exclamationmark.shield.fill" }
        if text.contains("upgraded") { return "building.2.crop.circle.fill" }
        return "waveform.path.ecg.rectangle.fill"
    }

    private var feedTint: Color {
        let text = model.lastPurchaseMessage.lowercased()
        if text.contains("deployed") || text.contains("expedition") { return .riftHex(0x60A5FA) }
        if text.contains("research") || text.contains("relay") { return .riftHex(0xF97316) }
        if text.contains("anomaly") || text.contains("storm") || text.contains("flare") || text.contains("contain") { return .riftHex(0xF59E0B) }
        return .riftHex(0xF97316)
    }

    private var feedTitle: String {
        let text = model.lastPurchaseMessage.lowercased()
        if text.contains("deployed") { return "Skimmer Deployment Registered" }
        if text.contains("research") { return "Research Delta Applied" }
        if text.contains("upgraded") { return "Outpost Structure Expanded" }
        if text.contains("expedition") { return "Command Window Shifted" }
        if text.contains("anomaly") || text.contains("storm") || text.contains("flare") || text.contains("contain") { return "Operational Pressure Update" }
        return "Live Outpost Update"
    }

    private func feedMetric(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.62))
            Text(value)
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

enum OutpostInspectZone: String, CaseIterable {
    case harvester
    case core
    case nightport
    case expeditions

    var shortLabel: String {
        switch self {
        case .harvester: return "Extract"
        case .core: return "Core"
        case .nightport: return "Nightport"
        case .expeditions: return "Skimmers"
        }
    }

    var icon: String {
        switch self {
        case .harvester: return "sun.max.fill"
        case .core: return "bolt.fill"
        case .nightport: return "antenna.radiowaves.left.and.right"
        case .expeditions: return "paperplane.fill"
        }
    }

    var tint: Color {
        switch self {
        case .harvester: return .riftHex(0xF59E0B)
        case .core: return .riftHex(0x60A5FA)
        case .nightport: return .riftHex(0xF97316)
        case .expeditions: return .white
        }
    }

    func frame(in size: CGSize, groundY: CGFloat) -> CGRect {
        switch self {
        case .harvester:
            return CGRect(x: size.width * 0.04, y: groundY - 70, width: size.width * 0.28, height: 90)
        case .core:
            return CGRect(x: size.width * 0.36, y: groundY - 120, width: size.width * 0.24, height: 140)
        case .nightport:
            return CGRect(x: size.width * 0.72, y: groundY - 116, width: size.width * 0.2, height: 130)
        case .expeditions:
            return CGRect(x: size.width * 0.16, y: groundY - 190, width: size.width * 0.68, height: 94)
        }
    }
}

struct OutpostInspectCard: View {
    let zone: OutpostInspectZone
    @ObservedObject var model: VesperaRiftModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(zone.shortLabel.uppercased())
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundStyle(zone.tint)
                    .tracking(1.2)
                Spacer()
                Image(systemName: zone.icon)
                    .foregroundStyle(zone.tint)
            }

            Text(title)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text(detail)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.76))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(zone.tint.opacity(0.18), lineWidth: 1)
                )
        )
    }

    private var title: String {
        switch zone {
        case .harvester: return "Rift Harvest District"
        case .core: return "Thermal Spine"
        case .nightport: return "Nightport Array"
        case .expeditions: return "Commanded Flight Paths"
        }
    }

    private var detail: String {
        switch zone {
        case .harvester:
            let harvester = model.districtLevel(id: "lumen_harvester")
            let solar = model.researchLevel(id: "thermal_spine")
            return "Harvester LVL \(harvester) and Solar LVL \(solar) are shaping dome count, panel fields and early Lumen tempo."
        case .core:
            let core = model.districtLevel(id: "core")
            let fusion = model.researchLevel(id: "fusion_cell")
            let quantum = model.researchLevel(id: "quantum_core")
            return "Core LVL \(core), Fusion LVL \(fusion) and Quantum LVL \(quantum) are feeding Core Heat cap, regen and core VFX intensity."
        case .nightport:
            let nightport = model.districtLevel(id: "nightport_array")
            let plasma = model.researchLevel(id: "plasma_conduit")
            return "Nightport LVL \(nightport) and Plasma LVL \(plasma) are powering expeditions, uplinks and skimmer traffic."
        case .expeditions:
            return "\(model.totalSkimmers()) total skimmers are visible over the rift. Skimmer output is \(model.formatted(model.skimmerWingOutput()))/s expedition potential."
        }
    }
}

struct VesperaRiftBadge: View {
    let size: CGFloat
    let tint: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.06))
                .overlay(
                    Circle()
                        .stroke(tint.opacity(0.2), lineWidth: 1)
                )

            Canvas { context, canvasSize in
                var mane = Path()
                mane.move(to: CGPoint(x: canvasSize.width * 0.2, y: canvasSize.height * 0.32))
                mane.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.34, y: canvasSize.height * 0.18), control: CGPoint(x: canvasSize.width * 0.2, y: canvasSize.height * 0.2))
                mane.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.54, y: canvasSize.height * 0.2), control: CGPoint(x: canvasSize.width * 0.44, y: canvasSize.height * 0.12))
                mane.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.34, y: canvasSize.height * 0.46), control: CGPoint(x: canvasSize.width * 0.46, y: canvasSize.height * 0.36))
                mane.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.28, y: canvasSize.height * 0.74), control: CGPoint(x: canvasSize.width * 0.22, y: canvasSize.height * 0.58))
                mane.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.56, y: canvasSize.height * 0.84), control: CGPoint(x: canvasSize.width * 0.34, y: canvasSize.height * 0.9))
                mane.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.8, y: canvasSize.height * 0.58), control: CGPoint(x: canvasSize.width * 0.8, y: canvasSize.height * 0.84))
                mane.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.66, y: canvasSize.height * 0.24), control: CGPoint(x: canvasSize.width * 0.84, y: canvasSize.height * 0.32))
                mane.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.44, y: canvasSize.height * 0.18), control: CGPoint(x: canvasSize.width * 0.58, y: canvasSize.height * 0.16))

                var face = Path()
                face.move(to: CGPoint(x: canvasSize.width * 0.38, y: canvasSize.height * 0.3))
                face.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.66, y: canvasSize.height * 0.34), control: CGPoint(x: canvasSize.width * 0.54, y: canvasSize.height * 0.2))
                face.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.74, y: canvasSize.height * 0.44), control: CGPoint(x: canvasSize.width * 0.78, y: canvasSize.height * 0.36))
                face.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.63, y: canvasSize.height * 0.54), control: CGPoint(x: canvasSize.width * 0.74, y: canvasSize.height * 0.58))
                face.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.52, y: canvasSize.height * 0.52), control: CGPoint(x: canvasSize.width * 0.58, y: canvasSize.height * 0.58))

                var eye = Path()
                eye.move(to: CGPoint(x: canvasSize.width * 0.54, y: canvasSize.height * 0.34))
                eye.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.6, y: canvasSize.height * 0.35), control: CGPoint(x: canvasSize.width * 0.57, y: canvasSize.height * 0.32))

                var mouth = Path()
                mouth.move(to: CGPoint(x: canvasSize.width * 0.64, y: canvasSize.height * 0.48))
                mouth.addQuadCurve(to: CGPoint(x: canvasSize.width * 0.54, y: canvasSize.height * 0.52), control: CGPoint(x: canvasSize.width * 0.59, y: canvasSize.height * 0.57))

                context.stroke(mane, with: .color(tint), style: StrokeStyle(lineWidth: 2.8, lineCap: .round, lineJoin: .round))
                context.stroke(face, with: .color(tint), style: StrokeStyle(lineWidth: 2.8, lineCap: .round, lineJoin: .round))
                context.stroke(eye, with: .color(tint), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                context.stroke(mouth, with: .color(tint), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

struct OutpostEffectCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    let levelText: String
    let primary: String
    let secondary: String

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 14) {
                    FeatureIcon(symbol: icon, tint: tint)

                    VStack(alignment: .leading, spacing: 7) {
                        HStack(alignment: .top) {
                            Text(title)
                                .font(.system(size: 22, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.82)

                            Spacer(minLength: 8)

                            CapsuleLabel(text: levelText)
                        }

                        Text(subtitle)
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.7))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Per level")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundStyle(tint)
                        .tracking(1.1)
                    Text(primary)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.05))
                )

                VStack(alignment: .leading, spacing: 8) {
                    Text("Live outpost result")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.riftHex(0xF97316))
                        .tracking(1.1)
                    Text(secondary)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.86))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(tint.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(tint.opacity(0.18), lineWidth: 1)
                        )
                )
            }
        }
    }
}

struct SectionTitleView: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.riftHex(0xF97316))
                .tracking(1.2)

            Text(subtitle)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct UpgradeActionButton: View {
    let title: String
    let costText: String
    let accent: Color
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ViewThatFits(in: .horizontal) {
                primaryButtonLayout
                compactButtonLayout
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 76)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(enabled ? accent : .white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(enabled ? 0.12 : 0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1 : 0.56)
    }

    private var primaryButtonLayout: some View {
        HStack(spacing: 14) {
            labelBlock(alignment: .leading)
            Spacer(minLength: 12)
            costBlock
        }
    }

    private var compactButtonLayout: some View {
        VStack(alignment: .leading, spacing: 10) {
            labelBlock(alignment: .leading)
            HStack {
                Spacer()
                costBlock
            }
        }
    }

    private func labelBlock(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 4) {
            Text(title)
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.78)
                .fixedSize(horizontal: false, vertical: true)
            Text(enabled ? "Ready to deploy" : "More Lumen required")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var costBlock: some View {
        HStack(spacing: 6) {
            Image(systemName: "diamond.fill")
            Text(costText)
        }
        .font(.system(size: 16, weight: .black, design: .rounded))
        .foregroundStyle(enabled ? .white : .white.opacity(0.8))
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(.white.opacity(enabled ? 0.16 : 0.08))
        )
    }
}

struct FacilityCard: View {
    let facility: FacilityDefinition
    let level: Int
    let costText: String
    let gainText: String
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 16) {
                    FeatureIcon(symbol: facility.icon, tint: .riftHex(facility.tintHex))

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 12) {
                            Text(facility.title)
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)

                            Spacer(minLength: 8)

                            CapsuleLabel(text: "LVL \(level)")
                        }

                        Text(facility.subtitle)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.68))
                            .fixedSize(horizontal: false, vertical: true)

                        Text(gainText)
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.riftHex(0xF97316))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                UpgradeActionButton(
                    title: "UPGRADE",
                    costText: costText,
                    accent: .riftHex(facility.tintHex),
                    enabled: enabled,
                    action: action
                )
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}

struct TechCard: View {
    let tech: TechDefinition
    let level: Int
    let costText: String
    let gainText: String
    let enabled: Bool
    let action: () -> Void

    private var actionAccent: Color {
        tech.tintHex >= 0xF0F0F0 ? .riftHex(0x2563EB) : .riftHex(tech.tintHex)
    }

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 16) {
                    FeatureIcon(symbol: tech.icon, tint: .riftHex(tech.tintHex))

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 12) {
                            Text(tech.title)
                                .font(.system(size: 24, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.82)

                            Spacer(minLength: 8)

                            CapsuleLabel(text: "LVL \(level)")
                        }

                        Text(tech.subtitle)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.68))
                            .fixedSize(horizontal: false, vertical: true)

                        Text(gainText)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.riftHex(0xF97316))
                            .lineLimit(3)
                            .minimumScaleFactor(0.88)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                UpgradeActionButton(
                    title: "RESEARCH",
                    costText: costText,
                    accent: actionAccent,
                    enabled: enabled,
                    action: action
                )
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}

struct SkimmerCard: View {
    let skimmer: SkimmerDefinition
    let count: Int
    let costText: String
    let outputText: String
    let totalText: String
    let enabled: Bool
    let action: () -> Void

    private var actionAccent: Color {
        skimmer.tintHex >= 0xF0F0F0 ? .riftHex(0x1D4ED8) : .riftHex(skimmer.tintHex)
    }

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 16) {
                    FeatureIcon(symbol: skimmer.icon, tint: .riftHex(skimmer.tintHex))

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 12) {
                            Text(skimmer.title)
                                .font(.system(size: 24, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.82)

                            Spacer(minLength: 8)

                            if count > 0 {
                                CapsuleLabel(text: "x\(count)")
                            }
                        }

                        Text(skimmer.subtitle)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.68))
                            .fixedSize(horizontal: false, vertical: true)

                        Text("\(outputText) each  ·  \(totalText)")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.riftHex(0xF97316))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                UpgradeActionButton(
                    title: "BUY",
                    costText: costText,
                    accent: actionAccent,
                    enabled: enabled,
                    action: action
                )
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}

struct CapsuleLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.riftHex(0xA63A14).opacity(0.65), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct FeatureIcon: View {
    let symbol: String
    let tint: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(tint.opacity(0.18))
                .frame(width: 88, height: 88)

            Image(systemName: symbol)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(tint)
        }
    }
}

struct StatListCard: View {
    let title: String
    let rows: [(String, String)]

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 18) {
                Text(title.uppercased())
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.riftHex(0xF97316))

                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    VStack(spacing: 0) {
                        HStack {
                            Text(row.0)
                                .font(.system(size: 17, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.72))
                            Spacer()
                            Text(row.1)
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                        }

                        if index < rows.count - 1 {
                            Divider()
                                .overlay(.white.opacity(0.08))
                                .padding(.top, 14)
                        }
                    }
                }
            }
        }
    }
}

struct AchievementCard: View {
    let achievement: AchievementDefinition
    let unlocked: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill((unlocked ? Color.riftHex(0xF97316) : Color.black.opacity(0.38)))
                    .frame(width: 52, height: 52)
                Image(systemName: achievement.icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(unlocked ? .white : .white.opacity(0.55))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                Text(achievement.detail)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.62))
            }

            Spacer()

            if unlocked {
                Text("DONE")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.riftHex(0xFED7AA))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(unlocked ? 0.1 : 0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(unlocked ? Color.riftHex(0xF97316).opacity(0.35) : Color.black.opacity(0.38), lineWidth: 1)
                )
        )
    }
}

struct MissionFooterBar: View {
    let selected: OutpostTab
    let action: (OutpostTab) -> Void

    var body: some View {
        HStack(spacing: 8) {
            footerButton(.core, title: "CORE", icon: "bolt.fill")
            footerButton(.outpost, title: "OUTPOST", icon: "building.2.fill")
            footerButton(.research, title: "RESEARCH", icon: "point.3.filled.connected.trianglepath.dotted")
            footerButton(.expeditions, title: "EXPED", icon: "paperplane.fill")
            footerButton(.archive, title: "ARCHIVE", icon: "chart.bar.xaxis")
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(Color.black.opacity(0.42))
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(.white.opacity(0.14), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.26), radius: 16, x: 0, y: 12)
    }

    private func footerButton(_ tab: OutpostTab, title: String, icon: String) -> some View {
        let isSelected = selected == tab
        return Button {
            action(tab)
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                Text(title)
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.74)
            }
            .foregroundStyle(isSelected ? .white : .white.opacity(0.75))
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                Capsule()
                    .fill(
                        isSelected
                            ? LinearGradient(
                                colors: [Color.riftHex(0xA63A14), Color.riftHex(0xF97316)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            : LinearGradient(colors: [.clear, .clear], startPoint: .leading, endPoint: .trailing)
                    )
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? .white.opacity(0.16) : .clear, lineWidth: 1)
            )
            .shadow(color: isSelected ? Color.riftHex(0xF97316).opacity(0.26) : .clear, radius: 14, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }
}
