import SwiftUI
import UIKit

/// The fixed sizes of the capture screen, from the approved "Face check" design. The
/// colours, the instruction's font and the room kept for the host's chrome come from
/// `FaceLivenessTheme`.
enum LivenessCaptureStyle {
    /// The window before the camera's first frame.
    static let emptyWindow = Color(red: 228 / 255, green: 230 / 255, blue: 235 / 255)

    /// The instruction sits this far below the window, at least this far in from the sides.
    static let captionGap: CGFloat = 40
    static let captionInset: CGFloat = 96
    static let titleLineHeightMultiple: CGFloat = 1.15

    /// The camera window is at most this share of the screen's height, and this tall, so it reads
    /// as part of the page in landscape and doesn't tower over it in portrait.
    static let windowHeightShare: CGFloat = 0.66
    static let maximumWindowHeight: CGFloat = 680

    /// The oval assumed until the service sends its own, as fractions of the checked frame; it has
    /// the service's usual proportions, so the window barely changes when the real one arrives.
    static let nominalOval = CGRect(x: 0.2, y: 0.17, width: 0.6, height: 0.6)

    /// The window moving onto the service's oval, in step with the camera image behind it.
    static let windowAnimationDuration: TimeInterval = 0.45
    static var windowAnimation: Animation? {
        UIAccessibility.isReduceMotionEnabled ? nil : .timingCurve(0.45, 0, 0.2, 1, duration: windowAnimationDuration)
    }

    /// As the face is caught the window turns to the page colour this fast, like a camera flash,
    /// then the check fades in over `checkingFadeDuration`.
    static let flashDuration: TimeInterval = 0.15
    static let checkingFadeDuration: TimeInterval = 0.4
    /// The old instruction fades out in this time, then the new one fades in in the same time.
    static let captionFadeDuration: TimeInterval = 0.15
    /// The focus that grows the circles goes once round its figure-of-eight in this time.
    static let scanFocusPeriod: TimeInterval = 5.4
    /// How far the focus reaches, as a share of the window's width: circles this far off are a third grown.
    static let scanFocusReach: CGFloat = 0.3
    /// About this many circles fit across the window.
    static let scanCirclesAcross: CGFloat = 7
    /// How far out from the window's centre, as a share of the way to its edge, the circles start
    /// to fade.
    static let scanFadeStart: CGFloat = 0.45

}
