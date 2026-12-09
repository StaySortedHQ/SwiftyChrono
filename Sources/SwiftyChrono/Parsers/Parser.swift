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
                    startIndex = resumeIndex(atOrAfter: result.index + result.text.utf16.count, in: text, length: textLength)
                    
                    if !strictMode || result.hasPossibleDates() {
                        
                        results.append(result)
                        
                    }
                    
                } else { // extraction is failure, skip this extraction and move on to specific index
                    
                    // A skip endpoint can fall inside a composed character
                    // sequence (a trailing \W may consume only its first
                    // scalar).
                    startIndex = resumeIndex(atOrAfter: result.index, in: text, length: textLength)
                    
                }
                
            } else { // extraction is failure
                
                // If fail, move on by one scalar
                let location = existingMatch.range.location
                
                startIndex = location < textLength
                    ? resumeIndex(atOrAfter: location + scalarLength(at: location, in: text, length: textLength), in: text, length: textLength)
                    : textLength
                
            }
            
            let remainingTextLength = textLength - startIndex
            
            match = remainingTextLength > 0 ? regex?.firstMatch(in: text, range: NSRange(location: startIndex, length: remainingTextLength)) : nil
            
        }
        
        return results
        
    }
    
    /// Where the next search may start, at or after `index` (UTF-16 offsets
    /// of `text`). It skips only scalars that continue the preceding grapheme
    /// (marks, joiners, selectors, modifiers, joined pictographs), so no search
    /// starts on one. It never skips a letter or digit, so it cannot split a
    /// token (a Prepend scalar composes with the digit after it), and it never
    /// moves backward.
    private func resumeIndex(atOrAfter index: Int, in text: String, length: Int) -> Int {
        
        let string = text as NSString
        
        var position = min(max(index, 0), length)
        
        while position < length, string.rangeOfComposedCharacterSequence(at: position).location < position {
            
            let width = scalarLength(at: position, in: text, length: length)
            
            if let scalar = string.substring(with: NSRange(location: position, length: width)).unicodeScalars.first,
               isLetterOrDigit(scalar) {
                
                break
                
            }
            
            position += width
            
        }
        
        return position
        
    }
    
    /// UTF-16 width of the scalar starting at `index` (1 for a lone surrogate).
    private func scalarLength(at index: Int, in text: String, length: Int) -> Int {
        
        let string = text as NSString
        
        guard index + 1 < length,
              UTF16.isLeadSurrogate(string.character(at: index)),
              UTF16.isTrailSurrogate(string.character(at: index + 1))
        else { return 1 }
        
        return 2
        
    }
    
    private func isLetterOrDigit(_ scalar: Unicode.Scalar) -> Bool {
        
        switch scalar.properties.generalCategory {
        case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter,
             .decimalNumber, .letterNumber, .otherNumber:
            return true
        default:
            return false
        }
        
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
