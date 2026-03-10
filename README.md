# 🔷 Layers — Apple Swift Student Challenge 2026

An interactive educational app that explains **Blockchain, Artificial Intelligence, and Inflation** at three different levels of depth — built entirely in Swift Playgrounds and submitted to Apple's Swift Student Challenge 2026.

> *"Understand the systems shaping your world — at your level."*

---

## Concept

Complex topics like AI and blockchain are reshaping the world, but most explanations are either too simple or too technical. **Layers** solves this by letting the reader choose their level — Child, Teen, or Deep — and instantly updating the explanation, animations, and interactive demos to match.

---

## Features

### 🎚️ Three Levels of Depth
Every topic is explained at three levels that can be switched at any time:
- **Child** — simple analogies and relatable examples
- **Teen** — real mechanisms with accessible language
- **Deep** — technical depth with proper terminology (e.g. SHA-256, backpropagation, Fisher equation)

### 🎬 Custom Animations
Each topic has a hand-crafted animation that also adapts to the selected level:
- **Blockchain** — numbered blocks appear one by one and link into a chain, showing hash references at Deep level
- **AI** — coloured data points cluster together as a training progress bar fills; loss curve shown at Deep level
- **Inflation** — a price tag counts upward alongside a rising line chart; rate of change shown at Deep level

All animations support **reduced motion** via `accessibilityReduceMotion` and include a **Replay** button.

### 🃏 Expandable Flashcards
Each topic has three collapsible cards — *What it is*, *How it works*, *Example/In practice* — with key terms bolded inline. Cards expand with smooth spring animations.

### 🖐️ Interactive Simulations
Each topic has a hands-on "Try it" section:
- **Blockchain** — tap any block to tamper with it and watch the chain break, with a contextual explanation of why
- **AI** — choose between diverse and one-sided training data, then watch animated accuracy bars show the difference in model performance
- **Inflation** — drag a money supply slider and watch the price update in real time, with a warning card at extreme values

### 💡 Supporting Cards
Every topic includes:
- **Analogy card** — a one-sentence real-world comparison
- **Why this matters** — tuned to the audience level (e.g. practical for Child, systemic for Deep)
- **Still confused?** — a collapsible one-sentence fallback summary

### 🌟 Other
- Animated splash screen and staggered entrance animations throughout
- 3-step onboarding flow
- "Surprise me" button on the home screen for a random topic
- Reading mode toggle that increases font weight for readability
- **Fully offline** — no account, no tracking, no data ever leaves the device
- Haptic feedback on all interactions
- Full accessibility labels and VoiceOver support throughout

---

## Tech Stack

| Technology | Usage |
|---|---|
| **Swift** | Core language |
| **SwiftUI** | Entire UI — animations, layouts, transitions |
| **Swift Charts** | Line and data visualisations in animations |
| **Swift Playgrounds / SwiftPM** | App format for Swift Student Challenge submission |
| **AppStorage** | Persists onboarding state |

---

## App Structure

```
Sources/AppModule/
├── EconKidsApp.swift       # App entry, splash screen, root navigation
├── HomeView.swift          # Topic list, hero header, surprise button
├── TopicView.swift         # Topic page: level picker, flashcards, analogy, why-it-matters
├── TopicData.swift         # All content: topics, levels, sections, attributed lines
├── AnimationCard.swift     # Blockchain, AI, and Inflation animations (with replay)
├── InteractionCard.swift   # Blockchain tamper, AI dataset, Inflation slider simulations
├── OnboardingView.swift    # 3-step onboarding with page indicator
└── DesignSystem.swift      # Design tokens: spacing, radius, animation curves, haptics
```

---

## Running the App

**Requirements:** Swift Playgrounds 4+ on iPad or Mac, or Xcode 15+

1. Clone the repository:
```bash
git clone https://github.com/ArturHI/layers.git
```

2. Open `Layers_v9.swiftpm` in **Swift Playgrounds** or **Xcode**

3. Press **Run**

---

## Submission

Submitted to **Apple's Swift Student Challenge 2026** in February 2026. Result expected March 2026.
