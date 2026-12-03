import XCTest
import UIKit
@testable import FaceLiveness

final class LivenessGuidanceTests: XCTestCase {
    func testBeforeTheOvalAFoundFaceIsAskedToHoldStill() {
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

    func testOnceTheOvalIsShownItStillOnlyAsksToHoldStill() {
        let states: [LivenessStateMachine.State] = [
            .recording(ovalDisplayed: true),
            .awaitingFaceInOvalMatch(.moveFaceCloser, 0.5),
            .awaitingFaceInOvalMatch(.faceTooClose, 1)
        ]

        for state in states {
            let step = LivenessCaptureStep(state: state)
            XCTAssertEqual(step, .faceFound, "\(state)")
            XCTAssertEqual(step.title, LocalizedStrings.guidance_hold_title)
            XCTAssertEqual(step.ringProgress, 0)
        }
    }

    func testEachProblemHasItsOwnStep() {
        XCTAssertEqual(LivenessCaptureStep(state: .pendingFacePreparedConfirmation(.noFace)), .stepIn)
        XCTAssertEqual(LivenessCaptureStep(state: .pendingFacePreparedConfirmation(.multipleFaces)), .onlyOnePerson)
        XCTAssertEqual(LivenessCaptureStep(state: .awaitingFaceInOvalMatch(.moveToBrighterArea, 0)), .tooDark)
        XCTAssertEqual(LivenessCaptureStep(state: .awaitingFaceInOvalMatch(.moveToDimmerArea, 0)), .tooBright)
    }

    func testAMatchAndFinishingHoldStillWithAFullRing() {
        for state in [LivenessStateMachine.State.faceMatched, .completedNoLightCheck, .completed] {
            let step = LivenessCaptureStep(state: state)
            XCTAssertEqual(step, .holdStill, "\(state)")
            XCTAssertEqual(step.ringProgress, 1)
        }
    }

    func testAFaceFarOffCentreIsSentTowardTheMiddle() {
        let oval = CGRect(x: 400, y: 150, width: 360, height: 480)
        let leftOfOval = CGRect(x: 150, y: 300, width: 180, height: 200)
        let rightOfOval = CGRect(x: 830, y: 300, width: 180, height: 200)
        let holding = LivenessCaptureStep.faceFound

        XCTAssertEqual(
            holding.guidingToSide(face: leftOfOval, target: oval, wasGuidingToSide: false),
            .moveToSide(towardRight: true)
        )
        XCTAssertEqual(
            holding.guidingToSide(face: rightOfOval, target: oval, wasGuidingToSide: false),
            .moveToSide(towardRight: false)
        )
    }

    func testSideGuidanceHoldsUntilTheFaceIsWellBack() {
        let oval = CGRect(x: 400, y: 150, width: 360, height: 480)
        // 140 pt left of the oval's centre: inside the 162 pt limit to start, past the 115 pt one to stop.
        let nearlyBack = CGRect(x: 350, y: 300, width: 180, height: 200)
        let holding = LivenessCaptureStep.faceFound

        XCTAssertEqual(holding.guidingToSide(face: nearlyBack, target: oval, wasGuidingToSide: false), holding)
        XCTAssertEqual(
            holding.guidingToSide(face: nearlyBack, target: oval, wasGuidingToSide: true),
            .moveToSide(towardRight: true)
        )
    }

    func testProblemsOtherThanPositionAreNotOverriddenBySideGuidance() {
        let oval = CGRect(x: 400, y: 150, width: 360, height: 480)
        let leftOfOval = CGRect(x: 100, y: 300, width: 180, height: 200)

        XCTAssertEqual(LivenessCaptureStep.tooDark.guidingToSide(face: leftOfOval, target: oval, wasGuidingToSide: false), .tooDark)
        XCTAssertEqual(LivenessCaptureStep.holdStill.guidingToSide(face: leftOfOval, target: oval, wasGuidingToSide: false), .holdStill)
    }
}
