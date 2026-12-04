//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import UIKit

struct FaceInOvalMatching {
    let instructor: Instructor

    /// The face's centre has to be in the middle of the oval, within this share of its width and
    /// height, so the face is mostly in the window whatever its size.
    static let centreAreaShare: CGFloat = 0.5

    /// A face matches once it is centred in the oval, at any size, so the visitor only holds still
    /// instead of leaning in to fill it. Rekognition still scores the recorded clip.
    func faceMatchState(for face: CGRect, in ovalRect: CGRect?) -> Instructor.Instruction {
        guard let oval = ovalRect else {
            return .none
        }
        let isCentred = Self.isCentred(CGPoint(x: face.midX, y: face.midY), in: oval)
        return instructor.instruction(for: isCentred ? .match : .tooFar(nearnessPercentage: 0))
    }

    /// Whether `point` is inside the oval's middle: an ellipse round its centre, `share` of its size.
    static func isCentred(_ point: CGPoint, in oval: CGRect, share: CGFloat = centreAreaShare) -> Bool {
        let x = (point.x - oval.midX) / (oval.width * share / 2)
        let y = (point.y - oval.midY) / (oval.height * share / 2)
        return x * x + y * y <= 1
    }
}
