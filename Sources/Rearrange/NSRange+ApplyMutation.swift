//
//  NSRange+ApplyMutation.swift
//  Edit
//
//  Created by Matt Massicotte on 2019-06-20.
//  Copyright © 2019 Chime Systems. All rights reserved.
//

import Foundation

extension NSRange {
    public func apply(_ change: RangeMutation) -> NSRange? {
        if location == NSNotFound {
            return nil
        }

        if change.presetLimit != nil && change.range.max > change.limit {
            assertionFailure()
            return nil
        }

        let startsBefore = change.range.location < location
        let endsAfter = change.range.max > max

        if length != 0 && change.overlaps(self) && (startsBefore || endsAfter) {
            // covers us completely, nothing survives
            if change.range.location <= location && change.range.max >= max {
                return nil
            }

            // overlaps our start, only the tail survives
            if startsBefore {
                return NSRange(location: change.range.max + change.delta, length: max - change.range.max)
            }

            // overlaps our end, only the head survives
            return NSRange(location: location, length: change.range.location - location)
        }

        // a trivial case
        if change.delta == 0 {
            return self
        }

        // past, nothing to do
        if change.range.location > max {
            return self
        }

        // in front of us, shift
        if change.range.max <= location {
            guard let new = shifted(by: change.delta) else {
                assertionFailure("change makes range invalid")
                return nil
            }

            if change.presetLimit != nil && new.max > change.postApplyLimit {
                assertionFailure()

                return nil
            }

            return new
        }

        if change.range.location == max && length != 0 {
            return self
        }

        // range has to be expanded, or possibly completely removed
        return shifted(endBy: change.delta)
    }
}

