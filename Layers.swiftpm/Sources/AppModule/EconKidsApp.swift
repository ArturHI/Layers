import SwiftUI

@main
struct LayersApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

// MARK: - RootView
struct RootView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var launchDone = false
    @State private var logoScale: CGFloat = 0.78
    @State private var logoOpacity: Double = 0
    @State private var taglineOpacity: Double = 0

    var body: some View {
        Group {
            if !launchDone {
                splashView
            } else if !hasSeenOnboarding {
                OnboardingView { hasSeenOnboarding = true }
            } else {
                HomeView()
            }
        }
        .animation(DS.Motion.standard, value: launchDone)
        .animation(DS.Motion.standard, value: hasSeenOnboarding)
    }

    var splashView: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            VStack(spacing: DS.Space.md) {
                Image(systemName: "square.3.layers.3d")
                    .font(.system(size: 52))
                    .foregroundStyle(
                        LinearGradient(colors: [.blue, .purple],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)

                Text("Layers")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.blue, .purple],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .opacity(logoOpacity)

                Text("Understand the systems shaping your world.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .opacity(taglineOpacity)
            }
        }
        .onAppear {
            withAnimation(DS.Motion.spring) {
                logoScale   = 1.0
                logoOpacity = 1.0
            }
            withAnimation(DS.Motion.standard.delay(0.22)) {
                taglineOpacity = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                launchDone = true
            }
        }
    }
}
