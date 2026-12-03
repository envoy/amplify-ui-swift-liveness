//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import UIKit

struct FaceInOvalMatching {
    let instructor: Instructor

    /// A face matches once its centre is inside the oval, at any size, so the visitor only holds still
    /// instead of leaning in to fill it. Rekognition still scores the recorded clip.
    func faceMatchState(for face: CGRect, in ovalRect: CGRect?) -> Instructor.Instruction {
        guard let oval = ovalRect else {
            return .none
        }
        let isCentredInOval = oval.contains(CGPoint(x: face.midX, y: face.midY))
        return instructor.instruction(for: isCentredInOval ? .match : .tooFar(nearnessPercentage: 0))
    }
}
