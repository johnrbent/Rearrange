//
//  NSRangeApplyMutationTests.swift
//  TextProcessingTests
//
//  Created by Matt Massicotte on 12/12/17.
//  Copyright © 2017 Chime Systems Inc. All rights reserved.
//

import XCTest
@testable import Rearrange

class NSRangeApplyMutationTests: XCTestCase {
    func testApplyTextChangeRightAtLimit() {
        let range = NSMakeRange(10, 2)

        let change = RangeMutation(range: NSMakeRange(5, 1), delta: -1, limit: 12)

        XCTAssertEqual(range.apply(change), NSMakeRange(9, 2))
    }

    func testApplyTextChangeAtUpperBoundary() {
        let range = NSMakeRange(0, 5)

        let change = RangeMutation(range: NSMakeRange(5, 1), delta: -1, limit: 11)

        XCTAssertEqual(range.apply(change), NSMakeRange(0, 5))
    }

    func testApplyTextChangeAfter() {
        let range = NSMakeRange(0, 5)

        let change = RangeMutation(range: NSMakeRange(10, 1), delta: -1, limit: 11)

        XCTAssertEqual(range.apply(change), NSMakeRange(0, 5))
    }

    func testApplyTextChangeAtZero() {
        let range = NSMakeRange(0, 5)

        let change = RangeMutation(range: NSMakeRange(0, 0), delta: 5, limit: 10)

        XCTAssertEqual(range.apply(change), NSMakeRange(5, 5))
    }

    func testApplyTextChangeAtZeroWithZeroLength() {
        let range = NSMakeRange(0, 0)

        let change = RangeMutation(range: NSMakeRange(0, 0), delta: 5, limit: 10)

        XCTAssertEqual(range.apply(change), NSMakeRange(5, 0))
    }

    func testApplyTextChangeRemovingAtZeroWithZeroLength() {
        let range = NSMakeRange(0, 0)

        let change = RangeMutation(range: NSMakeRange(0, 5), delta: -5, limit: 10)

        XCTAssertEqual(range.apply(change), nil)
    }

    func testApplyTextChangeAfterWithZeroLength() {
        let range = NSMakeRange(0, 0)

        let change = RangeMutation(range: NSMakeRange(5, 0), delta: 5, limit: 10)

        XCTAssertEqual(range.apply(change), NSMakeRange(0, 0))
    }

    func testApplyTextChangeExpandingWithin() {
        let range = NSMakeRange(0, 10)

        let change = RangeMutation(range: NSMakeRange(5, 0), delta: 1, limit: 11)

        XCTAssertEqual(range.apply(change), NSMakeRange(0, 11))
    }

    func testApplyTextChangeRemovingWithin() {
        let range = NSMakeRange(0, 10)

        let change = RangeMutation(range: NSMakeRange(5, 2), delta: -2, limit: 10)

        XCTAssertEqual(range.apply(change), NSMakeRange(0, 8))
    }

    func testApplyTextChangeRemovingEntireRange() {
        let range = NSMakeRange(2, 4)

        let change = RangeMutation(range: NSMakeRange(0, 10), delta: -10)

        XCTAssertEqual(range.apply(change), nil)
    }

    func testApplyTextChangeRemovingEntireRangeZeroLength() {
        let range = NSMakeRange(2, 0)

        let change = RangeMutation(range: NSMakeRange(0, 10), delta: -10)

        XCTAssertEqual(range.apply(change), nil)
    }

    func testApplyTextChangeMakingRangeZero() {
        let range = NSMakeRange(0, 10)

        let change = RangeMutation(range: NSMakeRange(0, 10), delta: -10, limit: 10)

        XCTAssertEqual(range.apply(change), NSMakeRange(0, 0))
    }

    func testApplyTextChangeAtBeginning() {
        let range = NSMakeRange(5, 5)

        let change = RangeMutation(range: NSMakeRange(5, 0), delta: 1, limit: 11)

        XCTAssertEqual(range.apply(change), NSMakeRange(6, 5))
    }

    func testApplyTextChangeAtBeginningWithZeroLength() {
        let range = NSMakeRange(5, 0)

        let change = RangeMutation(range: NSMakeRange(5, 0), delta: 1, limit: 11)

        XCTAssertEqual(range.apply(change), NSMakeRange(6, 0))
    }

    func testApplyTextChangePushingRangePastLimit() {
        let range = NSRange(5..<10)

        let change = RangeMutation(range: NSRange(1..<1), delta: 1, limit: 10)

        XCTAssertEqual(range.apply(change), NSRange(6..<11))
    }

    func testApplyMutationToNotFound() {
        let change = RangeMutation(range: NSMakeRange(5, 0), delta: 1, limit: 11)

        XCTAssertNil(NSRange.notFound.apply(change))
    }

    func testApplyTextChangeRemovingStartOfRange() {
        let range = NSRange(10..<20)

        let change = RangeMutation(range: NSRange(5..<15), delta: -10)

        XCTAssertEqual(range.apply(change), NSRange(5..<10))
    }

    func testApplyTextChangeRemovingEndOfRange() {
        let range = NSRange(10..<20)

        let change = RangeMutation(range: NSRange(15..<25), delta: -10)

        XCTAssertEqual(range.apply(change), NSRange(10..<15))
    }

    func testApplyTextChangeReplacingEntireRange() {
        let range = NSRange(2..<6)

        XCTAssertNil(range.apply(RangeMutation(range: NSRange(0..<10), delta: -3)))
        XCTAssertNil(range.apply(RangeMutation(range: NSRange(0..<10), delta: 5)))
    }

    func testApplyTextChangeOverlappingStartOfIndexSet() {
        let set = IndexSet(integersIn: NSRange(10..<20))

        let change = RangeMutation(range: NSRange(5..<15), delta: -10)

        XCTAssertEqual(set.apply(change), IndexSet(integersIn: NSRange(5..<10)))
    }

    func testApplyTextChangeTable() {
        let range = NSRange(10..<20)

        // (replaced range, delta, expected result)
        let cases: [(NSRange, Int, NSRange?)] = [
            // before and after
            (NSRange(0..<5), -5, NSRange(5..<15)),
            (NSRange(25..<30), -5, NSRange(10..<20)),
            // insertions at the edges
            (NSRange(10..<10), 3, NSRange(13..<23)),
            (NSRange(20..<20), 3, NSRange(10..<20)),
            // within
            (NSRange(12..<15), -3, NSRange(10..<17)),
            (NSRange(12..<15), 2, NSRange(10..<22)),
            // overlapping the start: only the tail survives
            (NSRange(5..<15), -10, NSRange(5..<10)),
            (NSRange(5..<15), 0, NSRange(15..<20)),
            (NSRange(5..<15), -5, NSRange(10..<15)),
            (NSRange(5..<15), 5, NSRange(20..<25)),
            // overlapping the end: only the head survives
            (NSRange(15..<25), -10, NSRange(10..<15)),
            (NSRange(15..<25), 0, NSRange(10..<15)),
            (NSRange(15..<25), -5, NSRange(10..<15)),
            (NSRange(15..<25), 5, NSRange(10..<15)),
            // covering the whole range
            (NSRange(5..<25), -20, nil),
            (NSRange(5..<25), -5, nil),
            (NSRange(5..<25), 5, nil),
            (NSRange(5..<25), 0, nil),
            (NSRange(10..<25), -5, nil),
            (NSRange(5..<20), -5, nil),
            // identical
            (NSRange(10..<20), -10, NSRange(10..<10)),
            (NSRange(10..<20), 0, NSRange(10..<20)),
            // same-length replacement inside, or touching an edge from outside
            (NSRange(12..<15), 0, NSRange(10..<20)),
            (NSRange(5..<10), 0, NSRange(10..<20)),
            (NSRange(20..<25), 0, NSRange(10..<20)),
        ]

        for (mutationRange, delta, expected) in cases {
            let change = RangeMutation(range: mutationRange, delta: delta)

            XCTAssertEqual(range.apply(change), expected, "\(mutationRange) delta \(delta)")
        }
    }
}
