//
//  ENSlashMonthFormatParser.swift
//  SwiftyChrono
//
//  Created by Jerry Chen on 1/23/17.
//  Copyright © 2017 Potix. All rights reserved.
//

import Foundation

// -----------------
// MARK: - Constants
// -----------------

/*
 Month/Year date format with slash "/" (also "-" and ".") between numbers
 - 11/05
 - 06/2005
 */

private let PATTERN = "(^|[^\\d/]\\s+|[^\\w\\s])" +
    "([0-9]|0[1-9]|1[012])/([0-9]{4})" +
    "([^\\d/]|$)"

private let openningGroup = 1

private let endingGroup = 4

private let monthGroup = 2

private let yearGroup = 3

// --------------
// MARK: - Parser
// --------------

public class ENSlashMonthFormatParser: Parser {
    
    // ------------------
    // MARK: - Properties
    // ------------------

    override var pattern: String { return PATTERN }
    
    // ---------------
    // MARK: - Extract
    // ---------------
    
    override public func extract(text: String, ref: Date, match: NSTextCheckingResult, opt: [OptionType: OptionValue]) -> ParsedResult? {
        
        let openGroup = match.isNotEmpty(atRangeIndex: openningGroup) ? match.string(from: text, atRangeIndex: openningGroup) : ""
        
        let endGroup = match.isNotEmpty(atRangeIndex: endingGroup) ? match.string(from: text, atRangeIndex: endingGroup) : ""
        
        let fullMatchText = match.string(from: text, atRangeIndex: 0)
        
        let index = match.range(at: 0).location + match.range(at: openningGroup).length
        
        let matchText = fullMatchText.substring(utf16From: openGroup.utf16.count, to: fullMatchText.utf16.count - endGroup.utf16.count).trimmed()
        
        var result = ParsedResult(ref: ref, index: index, text: matchText)
        
        result.start.imply(.day, to: 1)
        
        result.start.assign(.month, value: Int(match.string(from: text, atRangeIndex: monthGroup)))
        
        result.start.assign(.year, value: Int(match.string(from: text, atRangeIndex: yearGroup)))
        
        result.tags[.enSlashMonthFormatParser] = true
        
        return result
        
    }
    
}
