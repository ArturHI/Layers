import SwiftUI

struct OnboardingView: View {
    let done: () -> Void
    @State private var page = 0

    private struct Step {
        let symbol: String
        let color: Color
        let title: String
        let caption: String
    }

    private let steps: [Step] = [
        Step(symbol: "hand.tap.fill",           color: .blue,
             title: "Pick a topic",
             caption: "Blockchain, AI, or Inflation — three ideas shaping the world."),
        Step(symbol: "slider.horizontal.3",      color: .purple,
             title: "Choose your level",
             caption: "Child, Teen, or Deep. Switch anytime — the explanation updates instantly."),
        Step(symbol: "hand.raised.fill",         color: .green,
             title: "No data collected",
             caption: "Layers works fully offline. No account, no tracking, no data ever leaves your device.")
    ]

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(steps.indices, id: \.self) { i in
                        OnboardingStep(
                            symbol: steps[i].symbol,
                            color: steps[i].color,
                            title: steps[i].title,
                            caption: steps[i].caption
                        )
                        .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(maxHeight: .infinity)

                VStack(spacing: DS.Space.xl) {
                    HStack(spacing: DS.Space.sm) {
                        ForEach(steps.indices, id: \.self) { i in
                            Capsule()
                                .fill(i == page ? steps[page].color : Color(.systemFill))
                                .frame(width: i == page ? 20 : 8, height: 8)
                                .animation(DS.Motion.spring, value: page)
                        }
                    }

                    Button {
                        DS.Haptic.medium()
                        if page < steps.count - 1 {
                            withAnimation(DS.Motion.standard) { page += 1 }
                        } else {
                            DS.Haptic.success()
                            done()
                        }
                    } label: {
                        Text(page < steps.count - 1 ? "Next" : "Get started →")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, DS.Space.md)
                            .background(
                                RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                                    .fill(steps[page].color)
                            )
                            .padding(.horizontal, DS.Space.xxl)
                    }
                    .animation(DS.Motion.standard, value: page)
                }
                .padding(.bottom, 52)
            }
        }
    }
}

// MARK: - Step slide
private struct OnboardingStep: View {
    let symbol: String
    let color: Color
    let title: String
    let caption: String

    var body: some View {
        VStack(spacing: DS.Space.xl) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 120, height: 120)
                Image(systemName: symbol)
                    .font(.system(size: 48, weight: .semibold))
                    .foregroundStyle(color)
            }

            VStack(spacing: DS.Space.sm) {
                Text(title)
                    .font(.system(.title2, design: .rounded))
                    .fontWeight(.black)
                    .multilineTextAlignment(.center)

                Text(caption)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DS.Space.xxl)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 60)
    }
}
