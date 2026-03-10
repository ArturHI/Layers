import SwiftUI

struct HomeView: View {
    @State private var surpriseTopic: Topic? = nil
    @State private var navigateToSurprise = false

    // Staggered entrance
    @State private var headerVisible  = false
    @State private var purposeVisible = false
    @State private var cardsVisible   = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    HeroHeader(headerVisible: headerVisible, purposeVisible: purposeVisible)

                    VStack(spacing: DS.Space.md) {
                        ForEach(allTopics) { topic in
                            NavigationLink(destination: TopicView(topic: topic)) {
                                TopicCard(topic: topic)
                            }
                            .buttonStyle(.plain)
                        }

                        SurpriseButton {
                            DS.Haptic.light()
                            surpriseTopic = allTopics.randomElement()
                            navigateToSurprise = true
                        }
                    }
                    .padding(.horizontal, DS.Space.lg)
                    .padding(.bottom, DS.Space.xxl + DS.Space.sm)
                    .opacity(cardsVisible ? 1 : 0)
                    .offset(y: cardsVisible ? 0 : 10)
                    .animation(DS.Motion.standard.delay(0.30), value: cardsVisible)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToSurprise) {
                if let t = surpriseTopic { TopicView(topic: t) }
            }
            .onAppear {
                // Staggered: header → purpose line → cards
                withAnimation(DS.Motion.standard) { headerVisible = true }
                withAnimation(DS.Motion.standard.delay(0.12)) { purposeVisible = true }
                withAnimation(DS.Motion.standard.delay(0.26)) { cardsVisible = true }
            }
        }
    }
}

// MARK: - HeroHeader
private struct HeroHeader: View {
    let headerVisible: Bool
    let purposeVisible: Bool

    var body: some View {
        ZStack {
            // Static soft blob — purely decorative
            Ellipse()
                .fill(RadialGradient(
                    colors: [Color.blue.opacity(0.12), Color.purple.opacity(0.07), Color.clear],
                    center: .center, startRadius: 10, endRadius: 160
                ))
                .frame(width: 300, height: 180)
                .blur(radius: 12)
                .accessibilityHidden(true)

            VStack(spacing: DS.Space.sm) {
                // Icon trio
                HStack(spacing: -DS.Space.xs) {
                    Image(systemName: "brain")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Color.purple.opacity(0.80))
                    Image(systemName: "sparkles")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.yellow.opacity(0.85))
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Color.orange.opacity(0.80))
                }
                .accessibilityHidden(true)
                .opacity(headerVisible ? 1 : 0)
                .offset(y: headerVisible ? 0 : -6)
                .animation(DS.Motion.standard, value: headerVisible)

                // App name
                Text("Layers")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.blue, .purple],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .opacity(headerVisible ? 1 : 0)
                    .animation(DS.Motion.standard.delay(0.06), value: headerVisible)

                // Purpose line — one sentence, personal and specific
                Text("Understand the systems shaping your world — at your level.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DS.Space.xl)
                    .opacity(purposeVisible ? 1 : 0)
                    .animation(DS.Motion.standard, value: purposeVisible)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DS.Space.xl)
        .padding(.bottom, DS.Space.lg)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Layers. Understand the systems shaping your world — at your level.")
    }
}

// MARK: - TopicCard
struct TopicCard: View {
    let topic: Topic
    @State private var pressed = false

    var body: some View {
        HStack(spacing: DS.Space.md) {
            ZStack {
                Circle()
                    .fill(topic.color.opacity(0.13))
                    .frame(width: 52, height: 52)
                Image(systemName: topic.symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(topic.color)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: DS.Space.xs) {
                Text(topic.name)
                    .font(.system(.headline, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                Text(topic.tagline)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                HStack(spacing: DS.Space.xs) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))
                        .foregroundStyle(topic.color.opacity(0.8))
                    Text("~2 min")
                        .font(.caption)
                        .foregroundStyle(topic.color.opacity(0.8))
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(.tertiaryLabel))
                .accessibilityHidden(true)
        }
        .padding(DS.Space.lg)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: topic.color.opacity(0.09), radius: 8, x: 0, y: 3)
        )
        .scaleEffect(pressed ? 0.97 : 1.0)
        .animation(DS.Motion.snap, value: pressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded   { _ in pressed = false }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(topic.name). \(topic.tagline). About 2 minutes.")
        .accessibilityHint("Double-tap to explore")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - SurpriseButton
private struct SurpriseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DS.Space.sm) {
                Text("🎲")
                    .font(.body)
                Text("Surprise me")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, DS.Space.md)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
            )
        }
        .accessibilityLabel("Surprise me — open a random topic")
    }
}
