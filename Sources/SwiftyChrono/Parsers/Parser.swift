//
//  Parser.swift
//  SwiftyChrono
//
//  Created by Jerry Chen on 1/18/17.
//  Copyright © 2017 Potix. All rights reserved.
//

import Foundation

public class Parser {
    
    // ------------------
    // MARK: - Properties
    // ------------------

    let strictMode: Bool
    
    var pattern: String { "" }
    
    var language: Language { .english }
    
    // ------------
    // MARK: - Init
    // ------------

    public init(strictMode: Bool) {
        
        self.strictMode = strictMode
        
    }
    
    public func extract(text: String, ref: Date, match: NSTextCheckingResult, opt: [OptionType: OptionValue]) -> ParsedResult? {
        
        nil
        
    }
    
    public func execute(text: String, ref: Date, opt: [OptionType: OptionValue]) -> [ParsedResult] {
        
        var results = [ParsedResult]()
        
        let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive)
        
        // Every offset here is a UTF-16 offset into the original text, the
        // coordinate space of NSRegularExpression and ParsedResult.index.
        let textLength = text.utf16.count
        
        var startIndex = 0
        
        var match = regex?.firstMatch(in: text, range: NSRange(location: startIndex, length: textLength))
        
        while let existingMatch = match {
            
            let result = extract(text: text, ref: ref, match: existingMatch, opt: opt)
            
            if let result = result {
                
                if !result.isMoveIndexMode { // extraction is success, normal mode
                    
                    // If success, start from the end of the result
                    startIndex = result.index + result.text.utf16.count
                    
                    if !strictMode || result.hasPossibleDates() {
                        
                        results.append(result)
                        
                    }
                    
                } else { // extraction is failure, skip this extraction and move on to specific index
                    
                    // A skip endpoint can fall inside a composed character
                    // sequence (a trailing \W may consume only its first
                    // scalar); resume after the whole sequence.
                    startIndex = composedBoundary(atOrAfter: result.index, in: text, length: textLength)
                    
                }
                
            } else { // extraction is failure
                
                // If fail, move on by one character
                let location = existingMatch.range.location
                
                startIndex = location < textLength
                    ? NSMaxRange((text as NSString).rangeOfComposedCharacterSequence(at: location))
                    : textLength
                
            }
            
            let remainingTextLength = textLength - startIndex
            
            match = remainingTextLength > 0 ? regex?.firstMatch(in: text, range: NSRange(location: startIndex, length: remainingTextLength)) : nil
            
        }
        
        return results
        
    }
    
    /// The first composed-character-sequence boundary at or after `index`,
    /// in UTF-16 offsets of `text`; never moves backward.
    private func composedBoundary(atOrAfter index: Int, in text: String, length: Int) -> Int {
        
        guard index > 0 else { return 0 }
        
        guard index < length else { return length }
        
        let sequence = (text as NSString).rangeOfComposedCharacterSequence(at: index)
        
        return sequence.location < index ? NSMaxRange(sequence) : index
        
    }
    
    final func matchTextAndIndex(from text: String, andMatchResult matchResult: NSTextCheckingResult) -> (matchText: String, index: Int) {
        
        let index1Length = matchResult.range(at: 1).length
        
        let matchText = matchResult.string(from: text, atRangeIndex: 0).substring(utf16From: index1Length)
        
        let index = matchResult.range(at: 0).location + index1Length
        
        return (matchText, index)
        
    }
    
    final func matchTextAndIndexForCHHant(from text: String, andMatchResult matchResult: NSTextCheckingResult) -> (matchText: String, index: Int) {
        
        let matchText = matchResult.string(from: text, atRangeIndex: 0)
        
        let index = matchResult.range(at: 0).location
        
        return (matchText, index)
        
    }
    
}
