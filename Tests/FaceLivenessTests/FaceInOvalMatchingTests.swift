import XCTest
@testable import FaceLiveness

final class FaceInOvalMatchingTests: XCTestCase {
    private let oval = CGRect(x: 400, y: 150, width: 360, height: 480)

    func testASmallFaceCentredInTheOvalMatches() {
        let smallCentredFace = CGRect(x: 540, y: 340, width: 80, height: 100)

        XCTAssertEqual(settledMatching(.match).faceMatchState(for: smallCentredFace, in: oval), .match)
    }

    func testAFaceBiggerThanTheOvalStillMatchesWhenCentred() {
        let bigCentredFace = CGRect(x: 360, y: 110, width: 440, height: 560)

        XCTAssertEqual(settledMatching(.match).faceMatchState(for: bigCentredFace, in: oval), .match)
    }

    func testAFaceCentredOutsideTheOvalDoesNotMatch() {
        let besideOval = CGRect(x: 100, y: 340, width: 180, height: 200)

        XCTAssertEqual(
            settledMatching(.tooFar(nearnessPercentage: 0)).faceMatchState(for: besideOval, in: oval),
            .tooFar(nearnessPercentage: 0)
        )
    }

    func testAFaceALittleOffCentreStillMatches() {
        // Centre 60 pt left of and 50 pt below the oval's: inside its middle, 90 by 120 pt either way.
        let offCentre = CGRect(x: 430, y: 340, width: 180, height: 200)

        XCTAssertEqual(settledMatching(.match).faceMatchState(for: offCentre, in: oval), .match)
    }

    func testAFaceHalfOutOfTheOvalDoesNotMatch() {
        let onTheOvalsEdge = CGRect(x: 310, y: 340, width: 180, height: 200)

        XCTAssertEqual(
            settledMatching(.tooFar(nearnessPercentage: 0)).faceMatchState(for: onTheOvalsEdge, in: oval),
            .tooFar(nearnessPercentage: 0)
        )
    }

    func testNothingIsDecidedBeforeTheOvalIsShown() {
        let face = CGRect(x: 540, y: 340, width: 80, height: 100)

        // Instruction's == has no `.none` case, so match the case instead.
        guard case .none = settledMatching(.match).faceMatchState(for: face, in: nil) else {
            return XCTFail("Expected no instruction before the oval")
        }
    }

    /// The instructor only reports an instruction once it has repeated for a few frames.
    private func settledMatching(_ instruction: Instructor.Instruction) -> FaceInOvalMatching {
        FaceInOvalMatching(
            instructor: Instructor(previousInstruction: instruction, runningCount: Instructor.settledFrameCount)
        )
    }
}
