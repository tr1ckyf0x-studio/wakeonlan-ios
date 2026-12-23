//
//  AboutLinks.swift
//  Wake on LAN
//
//  Created by Vladislav Lisianskii on 23. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import Foundation
import SharedMacros

/// The addresses the about screen's tiles open.
enum AboutLinks {
    /// The App Store page, which is what the share tile shares.
    static let appStore = #URL("https://apps.apple.com/app/id1575138731")

    /// The same page, opened straight on the review form.
    ///
    /// Deliberately not `RequestReviewAction`: Apple documents that the review request may present
    /// nothing — at most three times in 365 days, and never on demand — and says not to call it in
    /// response to a tap. A tile that promises a review therefore opens the form itself.
    static let writeReview = #URL("https://apps.apple.com/app/id1575138731?action=write-review")

    /// The repository.
    static let sourceCode = #URL("https://github.com/tr1ckyf0x-studio/wakeonlan-ios")
}
