import SwiftUI

// MARK: - Design Tokens
// Single source of truth. Every view references these — never hardcodes values.

enum DS {

    // Spacing
    enum Space {
        static let xs: CGFloat  = 4
        static let sm: CGFloat  = 8
        static let md: CGFloat  = 16
        static let lg: CGFloat  = 20
        static let xl: CGFloat  = 28
        static let xxl: CGFloat = 40
    }

    // Corner radius
    enum Radius {
        static let sm: CGFloat  = 10
        static let md: CGFloat  = 16
        static let lg: CGFloat  = 22
        static let pill: CGFloat = 999
    }

    // Animation — one curve used everywhere
    enum Motion {
        // Standard content transition: used for ALL opacity/content swaps
        static let standard = Animation.easeInOut(duration: 0.22)
        // Spring: used for scale/positional feedback
        static let spring   = Animation.spring(response: 0.32, dampingFraction: 0.72)
        // Fast: quick value updates (e.g. slider readouts)
        static let fast     = Animation.easeOut(duration: 0.10)
        // Fast spring: press feedback
        static let snap     = Animation.spring(response: 0.22, dampingFraction: 0.70)
        // Slow: ambient / decorative
        static let ambient  = Animation.easeInOut(duration: 2.8)
    }

    // Haptics
    enum Haptic {
        static func light()    { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        static func medium()   { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
        static func success()  { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    }
}
