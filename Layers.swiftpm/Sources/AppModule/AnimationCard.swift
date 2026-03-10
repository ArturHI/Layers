import SwiftUI

// MARK: - AnimationCard
struct AnimationCard: View {
    let topic: Topic
    let level: Level

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(topic.color.opacity(0.08))
                .frame(height: 156)

            switch topic.name {
            case "Blockchain":
                BlockchainAnimation(level: level)
                    .accessibilityLabel(blockchainLabel)
            case "Artificial Intelligence":
                AIAnimation(level: level)
                    .accessibilityLabel(aiLabel)
            default:
                InflationAnimation(level: level)
                    .accessibilityLabel(inflationLabel)
            }
        }
        .frame(height: 156)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }

    private var blockchainLabel: String { "Animation: numbered blocks appearing and linking into a chain." }
    private var aiLabel: String         { "Animation: data points clustering; a progress bar fills as the model trains." }
    private var inflationLabel: String  { "Animation: a price tag counting upward; a line chart rises in step." }
}

// MARK: - ReplayButton
private struct ReplayButton: View {
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 11, weight: .semibold))
                Text("Replay")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(color.opacity(0.12))
            )
        }
        .accessibilityLabel("Replay animation")
        .transition(.opacity)
    }
}

// MARK: - Blockchain Animation
struct BlockchainAnimation: View {
    let level: Level
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @State private var visibleCount = 0
    @State private var linkOpacity: [Double] = [0, 0, 0, 0]
    @State private var finished = false
    @State private var generation = 0     // incremented to cancel pending callbacks

    private let blockColors: [Color] = [.blue, .indigo, .purple, .cyan]
    var blockCount: Int   { level == .child ? 3 : 4 }
    var stepDelay: Double { level == .child ? 0.68 : level == .teen ? 0.52 : 0.40 }
    var showHash: Bool    { level == .deep }
    var showTx: Bool      { level != .child }

    var body: some View {
        VStack(spacing: DS.Space.xs) {
            HStack(spacing: 0) {
                ForEach(0..<blockCount, id: \.self) { i in
                    HStack(spacing: 0) {
                        ZStack {
                            RoundedRectangle(cornerRadius: DS.Radius.sm - 2)
                                .fill(blockColors[i % blockColors.count].opacity(0.88))
                                .frame(width: showHash ? 48 : 44, height: showHash ? 52 : 44)
                            VStack(spacing: 1) {
                                Text("#\(i + 1)")
                                    .font(.system(size: showHash ? 10 : 11, weight: .black, design: .monospaced))
                                    .foregroundStyle(.white)
                                if showTx {
                                    Text("\(3 + i)tx")
                                        .font(.system(size: 8, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                                if showHash {
                                    Text("a3f\(i)…")
                                        .font(.system(size: 7, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                            }
                        }
                        .opacity(visibleCount > i ? 1 : 0)
                        .scaleEffect(visibleCount > i ? 1 : 0.5)
                        .animation(DS.Motion.spring.delay(reduceMotion ? 0 : Double(i) * stepDelay),
                                   value: visibleCount)

                        if i < blockCount - 1 {
                            Image(systemName: "link")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color.blue.opacity(0.65))
                                .padding(.horizontal, 3)
                                .opacity(linkOpacity[i])
                        }
                    }
                }
            }

            if finished {
                ReplayButton(color: .blue) { replay() }
            }
        }
        .onAppear { play() }
        .onDisappear { generation += 1 }    // cancels all pending callbacks
    }

    private func play() {
        let gen = generation
        finished = false
        visibleCount = 0
        linkOpacity = [0, 0, 0, 0]

        if reduceMotion {
            visibleCount = blockCount
            for i in 0..<blockCount - 1 { linkOpacity[i] = 1 }
            withAnimation(DS.Motion.standard.delay(0.1)) { finished = true }
            return
        }

        for i in 0..<blockCount {
            let d = Double(i) * stepDelay
            DispatchQueue.main.asyncAfter(deadline: .now() + d) {
                guard generation == gen else { return }
                visibleCount = i + 1
            }
            if i < blockCount - 1 {
                DispatchQueue.main.asyncAfter(deadline: .now() + d + stepDelay * 0.62) {
                    guard generation == gen else { return }
                    withAnimation(DS.Motion.standard) { linkOpacity[i] = 1 }
                }
            }
        }
        let done = Double(blockCount) * stepDelay + 0.3
        DispatchQueue.main.asyncAfter(deadline: .now() + done) {
            guard generation == gen else { return }
            withAnimation(DS.Motion.standard) { finished = true }
        }
    }

    private func replay() {
        DS.Haptic.light()
        generation += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { play() }
    }
}

// MARK: - AI Animation
struct AIAnimation: View {
    let level: Level
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @State private var progress: Double = 0
    @State private var dotPositions: [CGPoint] = []
    @State private var dotOpacities: [Double] = []
    @State private var finished = false
    @State private var generation = 0

    var dotCount: Int        { level == .child ? 6 : level == .teen ? 8 : 10 }
    var cycleDuration: Double { level == .child ? 1.8 : level == .teen ? 1.4 : 1.1 }
    var showLoss: Bool       { level == .deep }

    private let dotColors: [Color] = [.purple, .blue, .indigo, .cyan, .mint, .pink, .orange, .teal, .green, .red]

    var progressLabel: String {
        showLoss
            ? String(format: "Loss: %.2f", max(0.04, 0.92 - progress * 0.88))
            : "Accuracy: \(Int(progress * 100))%"
    }

    var body: some View {
        VStack(spacing: DS.Space.sm) {
            ZStack {
                ForEach(0..<dotCount, id: \.self) { i in
                    Circle()
                        .fill(dotColors[i % dotColors.count])
                        .frame(width: 10, height: 10)
                        .offset(
                            x: dotPositions.count > i ? dotPositions[i].x : startX(i),
                            y: dotPositions.count > i ? dotPositions[i].y : startY(i)
                        )
                        .opacity(dotOpacities.count > i ? dotOpacities[i] : 0)
                }
            }
            .frame(width: 200, height: 56)

            VStack(spacing: DS.Space.xs) {
                HStack {
                    Text(showLoss ? "Training…" : "Learning…")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(progressLabel)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.purple)
                }
                .padding(.horizontal, DS.Space.lg)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.purple.opacity(0.13))
                        Capsule()
                            .fill(LinearGradient(colors: [.blue, .purple],
                                                 startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * CGFloat(progress))
                    }
                }
                .frame(height: 8)
                .padding(.horizontal, DS.Space.lg)

                if showLoss {
                    Text("gradient descent")
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.purple.opacity(0.55))
                }
            }

            if finished {
                ReplayButton(color: .purple) { replay() }
            }
        }
        .onAppear { setupAndPlay() }
        .onDisappear { generation += 1 }
    }

    func startX(_ i: Int) -> CGFloat { CGFloat(i % 5) * 36 - 70 }
    func startY(_ i: Int) -> CGFloat { i < 5 ? -20 : 20 }

    private func setupAndPlay() {
        let gen = generation
        progress = 0
        finished = false
        dotPositions = (0..<dotCount).map { CGPoint(x: startX($0), y: startY($0)) }
        dotOpacities = Array(repeating: 0, count: dotCount)

        for i in 0..<dotCount {
            withAnimation(DS.Motion.standard.delay(Double(i) * 0.09)) {
                dotOpacities[i] = 1
            }
        }

        let clusterStart = Double(dotCount) * 0.09 + 0.12
        if !reduceMotion {
            for i in 0..<dotCount {
                let tx = CGFloat(i % 4 - 2) * 12
                let ty: CGFloat = i < dotCount / 2 ? -7 : 7
                withAnimation(DS.Motion.spring.delay(clusterStart + Double(i) * 0.03)) {
                    dotPositions[i] = CGPoint(x: tx, y: ty)
                }
            }
        }

        withAnimation(.linear(duration: reduceMotion ? 0.4 : cycleDuration).delay(clusterStart + 0.2)) {
            progress = 1.0
        }

        let doneMoment = clusterStart + cycleDuration + 0.4
        DispatchQueue.main.asyncAfter(deadline: .now() + doneMoment) {
            guard generation == gen else { return }
            withAnimation(DS.Motion.standard) { finished = true }
        }
    }

    private func replay() {
        DS.Haptic.light()
        generation += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { setupAndPlay() }
    }
}

// MARK: - Inflation Animation
struct InflationAnimation: View {
    let level: Level
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @State private var price: Int = 1
    @State private var tagScale: CGFloat = 1.0
    @State private var linePoints: [CGFloat] = [0.16, 0.16, 0.16, 0.16, 0.16]
    @State private var finished = false
    @State private var generation = 0

    var stepCount: Int    { level == .child ? 3 : 5 }
    var stepDelay: Double { level == .child ? 0.82 : level == .teen ? 0.65 : 0.48 }
    var showRate: Bool    { level == .deep }
    var symbol: String    { level == .deep ? "$" : "£" }

    private let allPrices: [Int]      = [1, 2, 3, 4, 5]
    private let allHeights: [CGFloat] = [0.16, 0.33, 0.52, 0.68, 0.85]

    var body: some View {
        VStack(spacing: DS.Space.xs) {
            HStack(spacing: DS.Space.lg) {
                VStack(spacing: DS.Space.xs) {
                    ZStack {
                        RoundedRectangle(cornerRadius: DS.Radius.sm)
                            .fill(LinearGradient(colors: [.orange, .red.opacity(0.8)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 84, height: 56)
                        VStack(spacing: 0) {
                            Text("\(symbol)\(price).00")
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .scaleEffect(tagScale)
                                .contentTransition(.numericText())
                            if showRate {
                                Text("+\(min(price * 2, 11))% p.a.")
                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                        }
                    }
                    Text("Price")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Price: \(symbol)\(price)")

                VStack(spacing: DS.Space.xs) {
                    GeometryReader { geo in
                        let w = geo.size.width; let h = geo.size.height
                        ZStack(alignment: .bottomLeading) {
                            Rectangle()
                                .fill(Color(.separator))
                                .frame(height: 1)
                                .frame(maxHeight: .infinity, alignment: .bottom)
                            Path { path in
                                let step = w / CGFloat(allPrices.count - 1)
                                for i in 0..<allPrices.count {
                                    let pt = CGPoint(x: CGFloat(i) * step, y: h * (1 - linePoints[i]))
                                    i == 0 ? path.move(to: pt) : path.addLine(to: pt)
                                }
                            }
                            .stroke(LinearGradient(colors: [.orange, .red],
                                                   startPoint: .leading, endPoint: .trailing),
                                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                        }
                    }
                    .frame(width: 110, height: 58)
                    Text("Over time →")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            if finished {
                ReplayButton(color: Color(red: 0.95, green: 0.55, blue: 0.25)) { replay() }
            }
        }
        .onAppear { play() }
        .onDisappear { generation += 1 }
    }

    private func play() {
        let gen = generation
        finished = false
        price = 1
        tagScale = 1.0
        linePoints = [0.16, 0.16, 0.16, 0.16, 0.16]

        for i in 1..<stepCount {
            let delay = Double(i) * (reduceMotion ? 0.26 : stepDelay)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                guard generation == gen else { return }
                withAnimation(DS.Motion.spring) { price = allPrices[i]; tagScale = 1.20 }
                withAnimation(DS.Motion.standard) { linePoints[i] = allHeights[i] }
                withAnimation(DS.Motion.standard.delay(0.12)) { tagScale = 1.0 }
            }
        }
        let done = Double(stepCount) * (reduceMotion ? 0.26 : stepDelay) + 0.3
        DispatchQueue.main.asyncAfter(deadline: .now() + done) {
            guard generation == gen else { return }
            withAnimation(DS.Motion.standard) { finished = true }
        }
    }

    private func replay() {
        DS.Haptic.light()
        generation += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { play() }
    }
}
