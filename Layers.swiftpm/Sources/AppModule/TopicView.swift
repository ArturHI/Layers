import SwiftUI

struct TopicView: View {
    let topic: Topic
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State private var selectedLevel: Level = .child
    @State private var showConfused  = false
    @State private var readingMode   = false
    @State private var contentVisible = true
    @State private var animationID   = UUID()
    @State private var activeCard: Int? = nil

    // Staggered entrance
    @State private var headerVisible  = false
    @State private var pickerVisible  = false
    @State private var bodyVisible    = false

    var content: TopicContent { topic.content[selectedLevel]! }
    var levelIndex: Int { Level.allCases.firstIndex(of: selectedLevel) ?? 0 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Space.lg) {

                // ── Header ──────────────────────────────────────────
                HStack(spacing: DS.Space.md) {
                    ZStack {
                        Circle()
                            .fill(topic.color.opacity(readingMode ? 0.22 : 0.12))
                            .frame(width: 50, height: 50)
                        Image(systemName: topic.symbol)
                            .font(.system(size: 21, weight: .semibold))
                            .foregroundStyle(topic.color)
                    }
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(topic.name)
                            .font(.system(.title2, design: .rounded))
                            .fontWeight(.semibold)
                        Text(topic.tagline)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {
                        DS.Haptic.light()
                        withAnimation(DS.Motion.standard) { readingMode.toggle() }
                    } label: {
                        Image(systemName: readingMode ? "textformat.size.larger" : "textformat.size")
                            .font(.system(size: 19))
                            .foregroundStyle(readingMode ? topic.color : Color(.tertiaryLabel))
                    }
                    .accessibilityLabel(readingMode ? "Disable reading mode" : "Enable reading mode")
                }
                .padding(.horizontal, DS.Space.lg)
                .opacity(headerVisible ? 1 : 0)
                .offset(y: headerVisible ? 0 : (reduceMotion ? 0 : -8))
                .animation(DS.Motion.standard, value: headerVisible)

                // ── Level picker ────────────────────────────────────
                VStack(spacing: DS.Space.xs) {
                    Picker("Level", selection: $selectedLevel) {
                        ForEach(Level.allCases) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Explanation level: \(selectedLevel.rawValue)")
                    .onChange(of: selectedLevel) { _ in
                        DS.Haptic.light()
                        activeCard   = nil
                        showConfused = false
                        withAnimation(DS.Motion.standard) { contentVisible = false }
                        withAnimation(DS.Motion.standard.delay(0.22)) {
                            contentVisible = true
                            animationID    = UUID()
                        }
                    }

                    Text("Level \(levelIndex + 1) of 3")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(.horizontal, DS.Space.lg)
                .opacity(pickerVisible ? 1 : 0)
                .animation(DS.Motion.standard.delay(0.10), value: pickerVisible)

                // ── Animation ───────────────────────────────────────
                AnimationCard(topic: topic, level: selectedLevel)
                    .id(animationID)
                    .padding(.horizontal, DS.Space.lg)
                    .opacity(contentVisible && bodyVisible ? 1 : 0)
                    .animation(DS.Motion.standard.delay(0.18), value: bodyVisible)

                // ── Flashcards ──────────────────────────────────────
                FlashcardDeck(
                    content: content,
                    color: topic.color,
                    readingMode: readingMode,
                    selectedLevel: selectedLevel,
                    activeCard: $activeCard,
                    showConfused: $showConfused
                )
                .padding(.horizontal, DS.Space.lg)
                .opacity(contentVisible && bodyVisible ? 1 : 0)
                .animation(DS.Motion.standard.delay(0.22), value: bodyVisible)

                // ── Try it ──────────────────────────────────────────
                InteractionCard(topic: topic)
                    .padding(.horizontal, DS.Space.lg)
                    .opacity(contentVisible && bodyVisible ? 1 : 0)
                    .animation(DS.Motion.standard.delay(0.26), value: bodyVisible)

                Spacer(minLength: DS.Space.xxl + DS.Space.md)
            }
            .padding(.top, DS.Space.md)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(topic.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Stagger: header → picker → content
            withAnimation(DS.Motion.standard) { headerVisible = true }
            withAnimation(DS.Motion.standard.delay(0.10)) { pickerVisible = true }
            withAnimation(DS.Motion.standard.delay(0.20)) { bodyVisible = true }
        }
    }
}

// MARK: - FlashcardDeck
struct FlashcardDeck: View {
    let content: TopicContent
    let color: Color
    let readingMode: Bool
    let selectedLevel: Level
    @Binding var activeCard: Int?
    @Binding var showConfused: Bool

    var body: some View {
        VStack(spacing: DS.Space.sm) {
            ForEach(content.sections.indices, id: \.self) { i in
                Flashcard(
                    section: content.sections[i],
                    readingMode: readingMode,
                    isOpen: activeCard == i,
                    onTap: {
                        DS.Haptic.light()
                        withAnimation(DS.Motion.spring) {
                            activeCard = activeCard == i ? nil : i
                        }
                    }
                )
            }

            AnalogyCard(text: content.analogy, readingMode: readingMode)
            WhyCard(text: content.whyItMatters, color: color, readingMode: readingMode)
            StillConfusedCard(
                text: content.stillConfused,
                color: color,
                readingMode: readingMode,
                isOpen: $showConfused
            )
        }
    }
}

// MARK: - Flashcard
private struct Flashcard: View {
    let section: ContentSection
    let readingMode: Bool
    let isOpen: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onTap) {
                HStack(spacing: DS.Space.sm) {
                    ZStack {
                        Circle()
                            .fill(section.color.opacity(0.12))
                            .frame(width: 34, height: 34)
                        Image(systemName: section.icon)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(section.color)
                    }
                    .accessibilityHidden(true)
                    Text(section.label)
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(.tertiaryLabel))
                }
                .padding(DS.Space.md)
            }
            .accessibilityLabel("\(section.label). \(isOpen ? "Collapse" : "Expand")")
            .accessibilityAddTraits(.isButton)

            if isOpen {
                Divider().padding(.horizontal, DS.Space.md)
                VStack(alignment: .leading, spacing: DS.Space.sm) {
                    ForEach(section.lines.indices, id: \.self) { i in
                        AttributedLineView(line: section.lines[i], readingMode: readingMode)
                    }
                }
                .padding(DS.Space.md)
                .transition(.opacity.combined(with: .move(edge: .top)))
                .accessibilityElement(children: .combine)
                .accessibilityLabel(section.lines.map(\.text).joined(separator: ". "))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: isOpen ? section.color.opacity(0.09) : .black.opacity(0.04),
                        radius: isOpen ? 8 : 3, x: 0, y: isOpen ? 3 : 1)
        )
        .animation(DS.Motion.standard, value: isOpen)
    }
}

// MARK: - AnalogyCard
private struct AnalogyCard: View {
    let text: String
    let readingMode: Bool

    var body: some View {
        HStack(alignment: .top, spacing: DS.Space.sm) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(.yellow)
                .font(.callout)
                .padding(.top, 1)
                .accessibilityHidden(true)
            Text(text)
                .font(readingMode ? .callout.bold() : .callout)
                .italic()
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DS.Space.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Analogy: \(text)")
    }
}

// MARK: - WhyCard
private struct WhyCard: View {
    let text: String
    let color: Color
    let readingMode: Bool

    var body: some View {
        HStack(alignment: .top, spacing: DS.Space.sm) {
            Image(systemName: "star.fill")
                .foregroundStyle(color)
                .font(.caption)
                .padding(.top, 3)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: DS.Space.xs) {
                Text("Why this matters")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(color)
                    .textCase(.uppercase)
                    .kerning(0.4)
                Text(text)
                    .font(readingMode ? .callout.bold() : .callout)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(DS.Space.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(color.opacity(0.07))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Why this matters: \(text)")
    }
}

// MARK: - StillConfusedCard
private struct StillConfusedCard: View {
    let text: String
    let color: Color
    let readingMode: Bool
    @Binding var isOpen: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                DS.Haptic.light()
                withAnimation(DS.Motion.spring) { isOpen.toggle() }
            } label: {
                HStack(spacing: DS.Space.sm) {
                    Image(systemName: isOpen ? "chevron.up.circle.fill" : "questionmark.circle.fill")
                        .foregroundStyle(color)
                        .font(.system(size: 17))
                    Text("Still confused?")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(color)
                    Spacer()
                }
                .padding(DS.Space.md)
            }
            .accessibilityLabel(isOpen ? "Hide simple summary" : "Show one-sentence summary")
            .accessibilityAddTraits(.isButton)

            if isOpen {
                Divider().padding(.horizontal, DS.Space.md)
                Text(text)
                    .font(readingMode ? .body.bold() : .body)
                    .padding(DS.Space.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .accessibilityLabel("Simple summary: \(text)")
            }
        }
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .animation(DS.Motion.standard, value: isOpen)
    }
}

// MARK: - AttributedLineView
struct AttributedLineView: View {
    let line: AttributedLine
    let readingMode: Bool

    var body: some View {
        if let bold = line.bold, let range = line.text.range(of: bold) {
            let before = String(line.text[line.text.startIndex..<range.lowerBound])
            let after  = String(line.text[range.upperBound..<line.text.endIndex])
            Group { Text(before) + Text(bold).bold() + Text(after) }
                .font(readingMode ? .body.bold() : .body)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Text(line.text)
                .font(readingMode ? .body.bold() : .body)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
