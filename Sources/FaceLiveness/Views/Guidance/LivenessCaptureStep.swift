import CoreGraphics
import Foundation

/// What the capture screen is asking the visitor to do: one instruction, and how the guides on
/// the camera show it. Each case is one screen of the approved "Face check guidance" design.
enum LivenessCaptureStep: Equatable {
    /// A face is in view: look at the camera while the oval comes up and the face settles in it.
    case faceFound
    /// No face in view.
    case stepIn
    /// The face is in the window but not in the middle of it.
    case centreFace
    /// The face is out of the window to one side; `towardRight` is the way to move on screen (the
    /// preview is mirrored, so it is also the visitor's own right).
    case moveToSide(towardRight: Bool)
    case onlyOnePerson
    case tooDark
    case tooBright
    /// The colour check is flashing on the face, which has to stay in the oval.
    case holdStill
    /// The face is caught: the camera freezes on it and the face is checked, even while the last of
    /// the clip still records.
    case checking

    /// The one line shown under the camera.
    var title: String {
        switch self {
        case .faceFound:
            LocalizedStrings.guidance_look_title
        case .stepIn:
            LocalizedStrings.guidance_step_in_title
        case .centreFace:
            LocalizedStrings.guidance_center_title
        case .moveToSide(let towardRight):
            towardRight ? LocalizedStrings.guidance_move_right_title : LocalizedStrings.guidance_move_left_title
        case .onlyOnePerson:
            LocalizedStrings.guidance_one_person_title
        case .tooDark:
            LocalizedStrings.guidance_too_dark_title
        case .tooBright:
            LocalizedStrings.guidance_too_bright_title
        case .holdStill:
            LocalizedStrings.guidance_hold_title
        case .checking:
            LocalizedStrings.guidance_checking_title
        }
    }


    /// Whether the step asks the visitor to move their face toward the middle of the window.
    var isGuidingToCentre: Bool {
        switch self {
        case .centreFace, .moveToSide:
            true
        default:
            false
        }
    }
}

extension LivenessCaptureStep {
    /// The step for a state of the check, before the face's position is taken into account.
    init(state: LivenessStateMachine.State) {
        switch state {
        case .pendingFacePreparedConfirmation(let reason), .awaitingFaceInOvalMatch(let reason, _):
            self = Self.correcting(reason)
        case .displayingFreshness:
            self = .holdStill
        case .faceMatched, .completedNoLightCheck, .completedDisplayingFreshness, .completed, .awaitingDisconnectEvent,
             .disconnectEventReceived:
            self = .checking
        default:
            self = .faceFound
        }
    }

    /// The visitor is never asked to change distance: a face of any size only has to look at the camera.
    private static func correcting(_ reason: LivenessStateMachine.FaceNotPreparedReason) -> LivenessCaptureStep {
        switch reason {
        case .pendingCheck, .notInOval, .moveFaceCloser, .moveFaceLeft, .moveFaceRight, .faceTooClose:
            .faceFound
        case .noFace:
            .stepIn
        case .multipleFaces:
            .onlyOnePerson
        case .moveToBrighterArea:
            .tooDark
        case .moveToDimmerArea:
            .tooBright
        }
    }

    /// Swaps in "centre your face" while the face is too far off centre to match, or "move to the
    /// side" while it is out of the window altogether. Once shown it stays until the face is well
    /// inside the matching area, so it doesn't flicker.
    func guidingToCentre(face: CGRect?, window: CGRect, wasGuidingToCentre: Bool) -> LivenessCaptureStep {
        switch self {
        case .faceFound, .centreFace, .moveToSide:
            break
        default:
            return self
        }
        guard let face, !window.isEmpty else { return self }
        let share = FaceInOvalMatching.centreAreaShare * (wasGuidingToCentre ? 0.8 : 1)
        guard !FaceInOvalMatching.isCentred(CGPoint(x: face.midX, y: face.midY), in: window, share: share) else {
            return self
        }
        let offset = face.midX - window.midX
        guard abs(offset) > window.width / 2 else { return .centreFace }
        return .moveToSide(towardRight: offset < 0)
    }
}
