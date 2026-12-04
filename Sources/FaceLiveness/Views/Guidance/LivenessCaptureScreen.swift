import SwiftUI
import UIKit

/// The capture screen in the host's page style: the camera seen through an oval window on the
/// page and the instruction under it. Once the face is caught the window flashes to the page
/// colour, as if a photo were taken, and the check fills it in place of the face, so it is clear
/// the photo is taken and the wait never looks like a frozen screen.
struct LivenessCaptureScreen<Camera: View>: View {
    @Environment(\.livenessTheme) private var theme
    let step: LivenessCaptureStep
    /// The camera window on screen: the service's oval once it is shown, else where it will be.
    let window: CGRect
    let camera: Camera

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                camera
                    .frame(width: proxy.size.width, height: proxy.size.height)
                ZStack(alignment: .topLeading) {
                    if isChecking {
                        Color(theme.backgroundColor)
                            .transition(.opacity.animation(.easeOut(duration: LivenessCaptureStyle.flashDuration)))
                        LivenessCheckingScan(area: window, accent: Color(theme.accentColor))
                            .transition(.opacity.animation(
                                .easeInOut(duration: LivenessCaptureStyle.checkingFadeDuration)
                                    .delay(LivenessCaptureStyle.flashDuration)))
                    }
                }
                .animation(.easeOut(duration: LivenessCaptureStyle.flashDuration), value: isChecking)
                LivenessOvalCutout(oval: window)
                    .fill(Color(theme.backgroundColor), style: FillStyle(eoFill: true))
                LivenessCaption(title: caption, top: window.maxY)
            }
        }
        .ignoresSafeArea()
    }
}

private extension LivenessCaptureScreen {
    var isChecking: Bool {
        step == .checking
    }

    /// The line under the window: none while checking, where the dots say it on their own.
    var caption: String {
        isChecking ? "" : step.title
    }
}

/// The instruction, in the host's page title style, centred under the camera window.
struct LivenessCaption: View {
    @Environment(\.livenessTheme) private var theme
    let title: String
    /// The bottom of the camera window.
    let top: CGFloat

    var body: some View {
        let font = theme.titleFont
        // SwiftUI only animates the swap from a container that stays put.
        ZStack {
            Text(title)
                .font(Font(font as CTFont))
                .lineSpacing(max(theme.titleLineHeight - font.lineHeight, 0))
                .foregroundColor(Color(theme.titleColor))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .id(title)
                .transition(Self.fadeThroughPage)
        }
        .animation(.easeInOut(duration: LivenessCaptureStyle.captionFadeDuration), value: title)
        .frame(maxWidth: .infinity, alignment: .top)
        .padding(.horizontal, LivenessCaptureStyle.captionInset)
        .padding(.top, top + LivenessCaptureStyle.captionGap)
        .accessibilityAddTraits(.updatesFrequently)
    }

    /// The old instruction fades out to the page, then the new one fades in: never both at once.
    private static var fadeThroughPage: AnyTransition {
        let half = LivenessCaptureStyle.captionFadeDuration
        return .asymmetric(
            insertion: .opacity.animation(.easeOut(duration: half).delay(half)),
            removal: .opacity.animation(.easeIn(duration: half)))
    }
}

/// The screen with an oval hole, filled even-odd so only the page round the window is drawn.
struct LivenessOvalCutout: Shape {
    var oval: CGRect

    var animatableData: CGRect.AnimatableData {
        get { oval.animatableData }
        set { oval.animatableData = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path(rect.insetBy(dx: -2, dy: -2))
        path.addEllipse(in: oval)
        return path
    }
}
