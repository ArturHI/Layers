import SwiftUI

// MARK: - InteractionCard dispatcher
struct InteractionCard: View {
    let topic: Topic

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: DS.Space.sm + DS.Space.xs) {
                ZStack {
                    Circle()
                        .fill(topic.color.opacity(0.13))
                        .frame(width: 36, height: 36)
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(topic.color)
                }
                .accessibilityHidden(true)
                Text("Try it")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
            }
            .padding(DS.Space.md)

            Divider().padding(.horizontal, DS.Space.md)

            Group {
                switch topic.name {
                case "Blockchain":              BlockchainInteraction(color: topic.color)
                case "Artificial Intelligence": AIInteraction(color: topic.color)
                default:                        InflationInteraction(color: topic.color)
                }
            }
            .padding(DS.Space.md)
        }
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

// MARK: - Blockchain: tamper a block → chain breaks
private struct BlockchainInteraction: View {
    let color: Color
    @State private var tamperedIndex: Int? = nil
    @State private var showReset = false

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.md) {
            Text("Tap a block to try editing it.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { i in
                    HStack(spacing: 0) {
                        let isTampered = tamperedIndex != nil && i == tamperedIndex
                        let isBroken   = tamperedIndex != nil && i > tamperedIndex!

                        Button {
                            guard tamperedIndex == nil else { return }
                            DS.Haptic.medium()
                            withAnimation(DS.Motion.spring) {
                                tamperedIndex = i
                                showReset = true
                            }
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(isTampered ? Color.red.opacity(0.85)
                                          : isBroken  ? Color.orange.opacity(0.60)
                                          : color.opacity(0.82))
                                    .frame(width: 72, height: 56)
                                VStack(spacing: 1) {
                                    if isTampered {
                                        Image(systemName: "pencil.slash")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(.white)
                                        Text("Edited!")
                                            .font(.system(size: 9, weight: .black))
                                            .foregroundStyle(.white)
                                    } else if isBroken {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .font(.system(size: 14))
                                            .foregroundStyle(.white)
                                        Text("Invalid")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(.white)
                                    } else {
                                        Text("Block \(i + 1)")
                                            .font(.system(size: 10, weight: .black, design: .monospaced))
                                            .foregroundStyle(.white)
                                            .multilineTextAlignment(.center)
                                    }
                                }
                            }
                        }
                        .disabled(tamperedIndex != nil)
                        .accessibilityLabel(isTampered ? "Block \(i+1) — edited, chain broken"
                                            : isBroken  ? "Block \(i+1) — invalid hash"
                                            : "Block \(i+1) — tap to try editing")

                        if i < 2 {
                            Image(systemName: isBroken || (tamperedIndex != nil && i >= tamperedIndex!) ? "xmark" : "link")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(isBroken || (tamperedIndex != nil && i >= tamperedIndex!)
                                                 ? Color.red : color.opacity(0.6))
                                .padding(.horizontal, 4)
                        }
                    }
                }
            }

            if let idx = tamperedIndex {
                Text(idx == 0
                     ? "Editing the first block breaks the entire chain — every block's fingerprint is now wrong."
                     : "Editing block \(idx + 1) breaks all blocks after it. The network would reject this.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if showReset {
                Button {
                    DS.Haptic.light()
                    withAnimation(DS.Motion.standard) { tamperedIndex = nil; showReset = false }
                } label: {
                    Text("Reset chain")
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(color)
                }
                .transition(.opacity)
            }
        }
        .animation(DS.Motion.standard, value: tamperedIndex)
    }
}

// MARK: - AI: choose dataset → side-by-side accuracy bars animate in
private struct AIInteraction: View {
    let color: Color
    @State private var choice: DataChoice? = nil
    @State private var barBalanced: Double = 0
    @State private var barSkewed:   Double = 0

    enum DataChoice: CaseIterable { case balanced, skewed }
    private let targetBalanced = 0.92
    private let targetSkewed   = 0.61

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.md) {
            Text("Choose a training dataset. See how it shapes the model.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            // Selector buttons
            HStack(spacing: DS.Space.sm) {
                ForEach(DataChoice.allCases, id: \.self) { option in
                    let accent: Color = option == .balanced ? color : .orange
                    let selected = choice == option

                    Button {
                        DS.Haptic.light()
                        withAnimation(DS.Motion.spring) { choice = option }
                        animateBars()
                    } label: {
                        VStack(spacing: DS.Space.xs) {
                            Image(systemName: option == .balanced ? "person.2.fill" : "person.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(selected ? accent : .secondary)
                            Text(option == .balanced ? "Diverse data" : "One-sided data")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DS.Space.sm + DS.Space.xs)
                        .background(
                            RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                                .fill(selected ? accent.opacity(0.13) : Color(.tertiarySystemFill))
                                .overlay(
                                    RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                                        .stroke(selected ? accent : Color.clear, lineWidth: 1.5)
                                )
                        )
                        .foregroundStyle(selected ? accent : .secondary)
                    }
                    .accessibilityLabel(option == .balanced ? "Select diverse training data" : "Select one-sided training data")
                    .accessibilityAddTraits(selected ? [.isSelected] : [])
                }
            }

            // Side-by-side bars — appear once a choice is made
            if choice != nil {
                VStack(alignment: .leading, spacing: DS.Space.sm) {
                    Text("Model accuracy")
                        .font(.caption)
                        .textCase(.uppercase)
                        .kerning(0.3)
                        .foregroundStyle(.secondary)

                    AccuracyBar(label: "Diverse data",    value: barBalanced, pct: 92,
                                barColor: color,  highlighted: choice == .balanced)
                    AccuracyBar(label: "One-sided data",  value: barSkewed,   pct: 61,
                                barColor: .orange, highlighted: choice == .skewed)

                    Text(choice == .balanced
                         ? "Diverse training data → reliable, fair predictions."
                         : "One-sided data → skewed outputs. Models reflect what they were shown.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity.combined(with: .move(edge: .top)))

                    Text("Models reflect their data.")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(choice == .balanced ? color : .orange)
                        .transition(.opacity)
                }
                .transition(.opacity)
            }
        }
        .animation(DS.Motion.standard, value: choice)
    }

    // Sequenced animation: balanced bar first, then skewed 0.15s later
    private func animateBars() {
        barBalanced = 0
        barSkewed   = 0
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.easeOut(duration: 0.55)) { barBalanced = targetBalanced }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.33) {
            withAnimation(.easeOut(duration: 0.45)) { barSkewed = targetSkewed }
        }
    }
}

// Reusable bar for the AI interaction
private struct AccuracyBar: View {
    let label: String
    let value: Double
    let pct: Int
    let barColor: Color
    let highlighted: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(label)
                    .font(.caption)
                    .fontWeight(highlighted ? .semibold : .regular)
                    .foregroundStyle(highlighted ? barColor : .secondary)
                Spacer()
                Text("\(pct)%")
                    .font(.caption.monospacedDigit())
                    .fontWeight(.semibold)
                    .foregroundStyle(highlighted ? barColor : .secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(.systemFill))
                    Capsule()
                        .fill(barColor.opacity(highlighted ? 1.0 : 0.4))
                        .frame(width: geo.size.width * CGFloat(value))
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(pct) percent accuracy")
    }
}

// MARK: - Inflation: continuous slider → price + overshoot warning
private struct InflationInteraction: View {
    let color: Color
    @State private var sliderValue: Double = 1.0   // 0…3

    private var displayPrice: Double { 0.60 + (sliderValue / 3.0) * 1.60 }
    private var priceString: String  { String(format: "£%.2f", displayPrice) }

    private var priceColor: Color {
        switch sliderValue {
        case ..<0.7:  return .green
        case ..<1.7:  return .primary
        case ..<2.4:  return .orange
        default:      return .red
        }
    }

    private var caption: String {
        switch sliderValue {
        case ..<0.7:  return "Low supply — deflation risk, prices falling."
        case ..<1.7:  return "Stable. Supply and demand in balance."
        case ..<2.4:  return "Rising prices — inflation building."
        default:      return "Too much money chasing the same goods."
        }
    }

    private var supplyLabel: String {
        switch sliderValue {
        case ..<0.7:  return "Very Low"
        case ..<1.4:  return "Normal"
        case ..<2.2:  return "High"
        default:      return "Extreme"
        }
    }

    private var showWarning: Bool { sliderValue >= 2.4 }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.md) {
            Text("Drag the slider to change the money supply.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            VStack(spacing: DS.Space.xs) {
                HStack {
                    Text("Money supply")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(supplyLabel)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(priceColor)
                        .animation(DS.Motion.standard, value: supplyLabel)
                }
                Slider(value: $sliderValue, in: 0...3)
                    .tint(priceColor)
                    .accessibilityLabel("Money supply slider")
                    .accessibilityValue(supplyLabel)
            }

            // Large price readout
            HStack(alignment: .firstTextBaseline, spacing: DS.Space.xs) {
                Text(priceString)
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(priceColor)
                    .contentTransition(.numericText())
                Text("per item")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .animation(DS.Motion.fast, value: displayPrice)

            Text(caption)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .animation(DS.Motion.standard, value: caption)

            // Overshoot warning — slides in when extreme
            if showWarning {
                HStack(alignment: .top, spacing: DS.Space.sm) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                        .font(.footnote)
                        .padding(.top, 1)
                    Text("Too much money chasing the same goods — this is what drives runaway inflation.")
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(DS.Space.sm + DS.Space.xs)
                .background(
                    RoundedRectangle(cornerRadius: DS.Radius.sm, style: .continuous)
                        .fill(Color.red.opacity(0.09))
                )
                .transition(.opacity.combined(with: .scale(scale: 0.97)))
            }
        }
        .animation(DS.Motion.standard, value: showWarning)
    }
}
