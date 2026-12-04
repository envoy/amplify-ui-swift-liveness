import XCTest
import UIKit
@testable import FaceLiveness

final class LivenessGuidanceTests: XCTestCase {
    func testBeforeTheOvalAFoundFaceIsAskedToLookAtTheCamera() {
        let states: [LivenessStateMachine.State] = [
            .initial,
            .pendingFacePreparedConfirmation(.pendingCheck),
            .waitForRecording,
            .recording(ovalDisplayed: false)
        ]

        for state in states {
            XCTAssertEqual(LivenessCaptureStep(state: state), .faceFound, "\(state)")
        }
    }

    func testOnceTheOvalIsShownItStillOnlyAsksToLookAtTheCamera() {
        let states: [LivenessStateMachine.State] = [
            .recording(ovalDisplayed: true),
            .awaitingFaceInOvalMatch(.moveFaceCloser, 0.5),
            .awaitingFaceInOvalMatch(.faceTooClose, 1)
        ]

        for state in states {
            let step = LivenessCaptureStep(state: state)
            XCTAssertEqual(step, .faceFound, "\(state)")
            XCTAssertEqual(step.title, LocalizedStrings.guidance_look_title)
        }
    }

    func testEachProblemHasItsOwnStep() {
        XCTAssertEqual(LivenessCaptureStep(state: .pendingFacePreparedConfirmation(.noFace)), .stepIn)
        XCTAssertEqual(LivenessCaptureStep(state: .pendingFacePreparedConfirmation(.multipleFaces)), .onlyOnePerson)
        XCTAssertEqual(LivenessCaptureStep(state: .awaitingFaceInOvalMatch(.moveToBrighterArea, 0)), .tooDark)
        XCTAssertEqual(LivenessCaptureStep(state: .awaitingFaceInOvalMatch(.moveToDimmerArea, 0)), .tooBright)
    }

    func testTheColourCheckAsksToHoldStill() {
        let step = LivenessCaptureStep(state: .displayingFreshness)

        XCTAssertEqual(step, .holdStill)
        XCTAssertEqual(step.title, LocalizedStrings.guidance_hold_title)
    }

    func testOnceTheFaceIsCaughtItShowsChecking() {
        let states: [LivenessStateMachine.State] = [
            .faceMatched,
            .completedNoLightCheck,
            .awaitingDisconnectEvent,
            .disconnectEventReceived,
            .completed
        ]

        for state in states {
            let step = LivenessCaptureStep(state: state)
            XCTAssertEqual(step, .checking, "\(state)")
            XCTAssertEqual(step.title, LocalizedStrings.guidance_checking_title)
        }
    }

    func testAFaceFarOffCentreIsSentTowardTheMiddle() {
        let oval = CGRect(x: 400, y: 150, width: 360, height: 480)
        let leftOfOval = CGRect(x: 150, y: 300, width: 180, height: 200)
        let rightOfOval = CGRect(x: 830, y: 300, width: 180, height: 200)
        let holding = LivenessCaptureStep.faceFound

        XCTAssertEqual(
            holding.guidingToCentre(face: leftOfOval, window: oval, wasGuidingToCentre: false),
            .moveToSide(towardRight: true)
        )
        XCTAssertEqual(
            holding.guidingToCentre(face: rightOfOval, window: oval, wasGuidingToCentre: false),
            .moveToSide(towardRight: false)
        )
    }

    func testAFaceInTheWindowButOffCentreIsAskedToCentreIt() {
        let oval = CGRect(x: 400, y: 150, width: 360, height: 480)
        // The oval's middle reaches 90 pt across and 120 pt down from its centre.
        let leftOfMiddle = CGRect(x: 360, y: 290, width: 180, height: 200)
        let belowMiddle = CGRect(x: 490, y: 440, width: 180, height: 200)
        let holding = LivenessCaptureStep.faceFound

        XCTAssertEqual(holding.guidingToCentre(face: leftOfMiddle, window: oval, wasGuidingToCentre: false), .centreFace)
        XCTAssertEqual(holding.guidingToCentre(face: belowMiddle, window: oval, wasGuidingToCentre: false), .centreFace)
        XCTAssertEqual(LivenessCaptureStep.centreFace.title, LocalizedStrings.guidance_center_title)
    }

    func testCentreGuidanceHoldsUntilTheFaceIsWellBack() {
        let oval = CGRect(x: 400, y: 150, width: 360, height: 480)
        // 80 pt left of the oval's centre: inside the 90 pt limit to start, past the 72 pt one to stop.
        let nearlyBack = CGRect(x: 410, y: 290, width: 180, height: 200)
        let holding = LivenessCaptureStep.faceFound

        XCTAssertEqual(holding.guidingToCentre(face: nearlyBack, window: oval, wasGuidingToCentre: false), holding)
        XCTAssertEqual(holding.guidingToCentre(face: nearlyBack, window: oval, wasGuidingToCentre: true), .centreFace)
    }

    func testProblemsOtherThanPositionAreNotOverriddenByCentreGuidance() {
        let oval = CGRect(x: 400, y: 150, width: 360, height: 480)
        let leftOfOval = CGRect(x: 100, y: 300, width: 180, height: 200)

        XCTAssertEqual(LivenessCaptureStep.tooDark.guidingToCentre(face: leftOfOval, window: oval, wasGuidingToCentre: false), .tooDark)
        XCTAssertEqual(LivenessCaptureStep.holdStill.guidingToCentre(face: leftOfOval, window: oval, wasGuidingToCentre: false), .holdStill)
    }
}
