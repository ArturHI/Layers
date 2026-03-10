import SwiftUI

// MARK: - Level
enum Level: String, CaseIterable, Identifiable {
    case child = "Child"
    case teen  = "Teen"
    case deep  = "Deep"
    var id: String { rawValue }
}

// MARK: - ContentSection
struct ContentSection {
    let icon: String
    let label: String
    let color: Color
    let lines: [AttributedLine]
}

struct AttributedLine {
    let text: String
    let bold: String?
}

// MARK: - TopicContent
struct TopicContent {
    let sections: [ContentSection]
    let analogy: String
    let stillConfused: String
    let whyItMatters: String    // now required at every level, tuned to audience
}

// MARK: - Topic
struct Topic: Identifiable {
    let id = UUID()
    let name: String
    let symbol: String
    let color: Color
    let tagline: String
    let content: [Level: TopicContent]
}

func L(_ text: String, bold: String? = nil) -> AttributedLine {
    AttributedLine(text: text, bold: bold)
}

// MARK: - Static Data
let allTopics: [Topic] = [

    // ── BLOCKCHAIN ──────────────────────────────────────────────────────────
    Topic(
        name: "Blockchain",
        symbol: "link",
        color: Color(red: 0.38, green: 0.61, blue: 0.96),
        tagline: "Trust without a middleman",
        content: [
            .child: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.38, green: 0.61, blue: 0.96), lines: [
                        L("A shared notebook that nobody can secretly change.", bold: "shared notebook"),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("Thousands of people each hold an identical copy."),
                        L("When someone adds something, every copy updates."),
                        L("Old entries are locked — nobody can erase them.", bold: "locked"),
                    ]),
                    ContentSection(icon: "star.fill", label: "Example",
                                   color: .orange, lines: [
                        L("Imagine a class scoreboard every student keeps a copy of."),
                        L("Nobody can secretly change the score — everyone would notice.", bold: "everyone would notice"),
                    ]),
                ],
                analogy: "Think of it like… a notebook the whole class copies — so no one can cheat.",
                stillConfused: "It's a shared notebook that no one can secretly change.",
                whyItMatters: "This helps you understand why some apps let you own things — like game items — without needing a company to keep track."
            ),
            .teen: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.38, green: 0.61, blue: 0.96), lines: [
                        L("A tamper-resistant digital ledger anyone can verify.", bold: "tamper-resistant"),
                        L("No single company or government controls it."),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("Each block holds transactions plus a fingerprint of the block before it."),
                        L("Change one block — every block after it breaks.", bold: "every block breaks"),
                        L("Thousands of computers hold identical copies — no single point of failure."),
                    ]),
                    ContentSection(icon: "star.fill", label: "Example",
                                   color: .orange, lines: [
                        L("Bitcoin uses a blockchain to record every transaction ever made."),
                        L("Anyone can check the full history. No company can quietly edit it."),
                    ]),
                ],
                analogy: "Think of it like… Google Docs edit history — but permanent, public, and run by nobody.",
                stillConfused: "It's a chain of records anyone can check but nobody can edit.",
                whyItMatters: "It changes who you can trust online — you may not need to rely on a bank or platform to verify that something happened."
            ),
            .deep: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.38, green: 0.61, blue: 0.96), lines: [
                        L("A distributed ledger secured by cryptographic hashing and consensus.", bold: "cryptographic hashing"),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("Each block stores data, its own SHA-256 hash, and the previous block's hash."),
                        L("Proof-of-Work or Proof-of-Stake provide Sybil resistance.", bold: "Sybil resistance"),
                        L("A 51% attack lets a majority miner rewrite recent history — the central security assumption."),
                    ]),
                    ContentSection(icon: "star.fill", label: "In practice",
                                   color: .orange, lines: [
                        L("Smart contracts are Turing-complete programs deployed and executed on-chain.", bold: "Smart contracts"),
                        L("Scalability trilemma: decentralisation, security, and throughput resist simultaneous optimisation."),
                    ]),
                ],
                analogy: "Think of it like… a Merkle tree — flip any leaf and every ancestor hash up to the root breaks.",
                stillConfused: "It's a public record book secured by maths that no single person controls.",
                whyItMatters: "This matters because it removes the need for any central authority — bank, government, or company — to verify that a record is real."
            ),
        ]
    ),

    // ── ARTIFICIAL INTELLIGENCE ─────────────────────────────────────────────
    Topic(
        name: "Artificial Intelligence",
        symbol: "brain",
        color: Color(red: 0.55, green: 0.40, blue: 0.92),
        tagline: "Computers that learn from examples",
        content: [
            .child: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.55, green: 0.40, blue: 0.92), lines: [
                        L("A computer program that improves by practising.", bold: "improves by practising"),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("Show it 1,000 photos of cats and 1,000 of dogs."),
                        L("It finds patterns — pointy ears, whiskers, tails.", bold: "patterns"),
                        L("More examples → more accurate guesses."),
                    ]),
                    ContentSection(icon: "star.fill", label: "Example",
                                   color: .orange, lines: [
                        L("Face ID on your phone uses AI to recognise your face."),
                        L("It learned from many face images to tell yours apart.", bold: "learned"),
                    ]),
                ],
                analogy: "Think of it like… getting better at spelling by reading lots of books.",
                stillConfused: "It's a program that gets more accurate the more examples it sees.",
                whyItMatters: "AI already helps your phone, your search results, and your music recommendations — knowing how it works helps you use it wisely."
            ),
            .teen: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.55, green: 0.40, blue: 0.92), lines: [
                        L("Algorithms that improve automatically with data.", bold: "automatically"),
                        L("Instead of writing every rule, developers give the system examples."),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("A neural network stacks simple maths — multiply, add, squish — millions of times."),
                        L("Training adjusts internal weights to reduce prediction errors.", bold: "weights"),
                        L("If training data is skewed, the model's outputs will reflect that skew."),
                    ]),
                    ContentSection(icon: "star.fill", label: "Example",
                                   color: .orange, lines: [
                        L("Large language models work by predicting the most likely next word.", bold: "predicting the next word"),
                        L("Whether that process counts as 'understanding' is an open question researchers still debate."),
                    ]),
                ],
                analogy: "Think of it like… phone autocomplete, scaled up to write full essays.",
                stillConfused: "It's software that improves by finding patterns across large amounts of data.",
                whyItMatters: "AI systems are making decisions in hiring, lending, and medicine — understanding their limits matters for everyone, not just engineers."
            ),
            .deep: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.55, green: 0.40, blue: 0.92), lines: [
                        L("Gradient descent over high-dimensional parameter spaces.", bold: "gradient descent"),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("Backpropagation computes ∂Loss/∂weight via the chain rule across every layer."),
                        L("Transformers use self-attention: O(n²) token interactions capture long-range context.", bold: "self-attention"),
                        L("RLHF aligns model outputs to human preferences via a trained reward model."),
                    ]),
                    ContentSection(icon: "star.fill", label: "In practice",
                                   color: .orange, lines: [
                        L("Emergent capabilities appear at scale — not explicitly programmed.", bold: "Emergent capabilities"),
                        L("Hallucination arises when training distribution doesn't match deployment inputs."),
                    ]),
                ],
                analogy: "Think of it like… navigating a billion-dimensional landscape, always stepping downhill toward lower loss.",
                stillConfused: "It's a system that tunes millions of numbers until its outputs match what we want.",
                whyItMatters: "This matters because AI is reshaping every industry — understanding how it works is becoming as foundational as knowing how the internet works."
            ),
        ]
    ),

    // ── INFLATION ───────────────────────────────────────────────────────────
    Topic(
        name: "Inflation",
        symbol: "chart.line.uptrend.xyaxis",
        color: Color(red: 0.95, green: 0.55, blue: 0.25),
        tagline: "Why money buys less over time",
        content: [
            .child: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.95, green: 0.55, blue: 0.25), lines: [
                        L("When prices go up, your money buys less.", bold: "buys less"),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("More money chasing the same amount of stuff."),
                        L("Sellers realise people will pay more — so they charge more.", bold: "charge more"),
                        L("A little inflation every year is considered normal."),
                    ]),
                    ContentSection(icon: "star.fill", label: "Example",
                                   color: .orange, lines: [
                        L("A snack that cost £1 one year might cost £1.05 the next."),
                        L("Your money didn't shrink — but what it buys did.", bold: "what it buys did"),
                    ]),
                ],
                analogy: "Think of it like… everyone getting double pocket money but the shop not getting more sweets.",
                stillConfused: "Inflation means prices go up so your money doesn't stretch as far.",
                whyItMatters: "It helps explain why the same things cost more every year — and why saving money isn't always enough on its own."
            ),
            .teen: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.95, green: 0.55, blue: 0.25), lines: [
                        L("A sustained rise in the general price level.", bold: "sustained rise"),
                        L("Measured by the Consumer Price Index — a basket of everyday goods."),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("Demand-pull: too much money chasing too few goods."),
                        L("Cost-push: rising production costs get passed on to consumers.", bold: "Cost-push"),
                        L("Central banks raise interest rates to slow inflation by making borrowing costlier."),
                    ]),
                    ContentSection(icon: "star.fill", label: "Example",
                                   color: .orange, lines: [
                        L("When energy prices surge — for example after a supply shock — most other prices follow."),
                        L("Central banks respond by raising rates to cool demand.", bold: "raising rates"),
                    ]),
                ],
                analogy: "Think of it like… a queue for limited trainers — more buyers means sellers can charge more.",
                stillConfused: "Inflation is when prices keep rising and your money gradually loses purchasing power.",
                whyItMatters: "Inflation affects your future wages, the cost of a mortgage, and how much your savings are really worth — it's one of the most practical economic concepts to understand."
            ),
            .deep: TopicContent(
                sections: [
                    ContentSection(icon: "questionmark.circle.fill", label: "What it is",
                                   color: Color(red: 0.95, green: 0.55, blue: 0.25), lines: [
                        L("Persistent price-level increases driven by monetary and real factors.", bold: "monetary and real factors"),
                    ]),
                    ContentSection(icon: "gearshape.fill", label: "How it works",
                                   color: .purple, lines: [
                        L("Fisher equation: MV = PQ — money × velocity = price level × real output.", bold: "MV = PQ"),
                        L("Inflation expectations are self-fulfilling: workers demand higher wages, firms raise prices."),
                        L("QE expands the monetary base; inflation depends on whether velocity rises.", bold: "velocity"),
                    ]),
                    ContentSection(icon: "star.fill", label: "In practice",
                                   color: .orange, lines: [
                        L("The short-run Phillips Curve trade-off has flattened significantly since the 1990s."),
                        L("Hyperinflation (>50%/month) destroys price signals and can collapse a monetary economy.", bold: "Hyperinflation"),
                    ]),
                ],
                analogy: "Think of it like… a wage-price spiral — each loop feeds the next until external pressure or tight policy breaks the cycle.",
                stillConfused: "Inflation is a cycle where rising prices push wages up, which pushes prices up again.",
                whyItMatters: "This matters because inflation silently erodes real wages, savings, and purchasing power — understanding the mechanism helps you make better long-term financial decisions."
            ),
        ]
    ),
]
