import CoreGraphics
import Foundation

/// What the capture screen is asking the visitor to do: one instruction, and how the guides on
/// the camera show it. Each case is one screen of the approved "Face check guidance" design.
enum LivenessCaptureStep: Equatable {
    /// A face is in view: hold still while the oval comes up and the face settles in it.
    case faceFound
    /// No face in view.
    case stepIn
    /// The face is off to one side; `towardRight` is the way to move on screen (the preview is
    /// mirrored, so it is also the visitor's own right).
    case moveToSide(towardRight: Bool)
    case onlyOnePerson
    case tooDark
    case tooBright
    /// The face is in the oval and the still clip is recording; the ring completes.
    case holdStill

    /// The one line shown under the camera.
    var title: String {
        switch self {
        case .faceFound:
            LocalizedStrings.guidance_hold_title
        case .stepIn:
            LocalizedStrings.guidance_step_in_title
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
        }
    }

    /// How full the ring around the oval is.
    var ringProgress: Double {
        self == .holdStill ? 1 : 0
    }

    var isMovingToSide: Bool {
        if case .moveToSide = self { true } else { false }
    }
}

extension LivenessCaptureStep {
    /// The step for a state of the check, before the face's position is taken into account.
    init(state: LivenessStateMachine.State) {
        switch state {
        case .pendingFacePreparedConfirmation(let reason), .awaitingFaceInOvalMatch(let reason, _):
            self = Self.correcting(reason)
        case .faceMatched, .displayingFreshness, .completedNoLightCheck, .completedDisplayingFreshness,
             .completed, .awaitingDisconnectEvent, .disconnectEventReceived:
            self = .holdStill
        default:
            self = .faceFound
        }
    }

    /// The visitor is never asked to change distance: a face of any size only has to hold still.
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

    /// Swaps in "move to the side" when the face is far enough off centre that it won't line up
    /// with the oval. `target` is the oval, or the checked part of the camera before the oval.
    /// Once shown it stays until the face is well back towards the middle, so it doesn't flicker.
    func guidingToSide(face: CGRect?, target: CGRect, wasGuidingToSide: Bool) -> LivenessCaptureStep {
        switch self {
        case .faceFound, .moveToSide:
            break
        default:
            return self
        }
        guard let face, !target.isEmpty else { return self }
        let offset = face.midX - target.midX
        let limit = target.width * (wasGuidingToSide ? 0.32 : 0.45)
        guard abs(offset) > limit else { return self }
        return .moveToSide(towardRight: offset < 0)
    }
}
