//
//  Util.swift
//  SwiftyChrono
//
//  Created by Jerry Chen on 1/18/17.
//  Copyright © 2017 Potix. All rights reserved.
//

import Foundation

let HALF = Int.min
let HALF_SECOND_IN_MS = millisecondsToNanoSeconds(500) // unit: nanosecond

/// get ascending order from two number.
/// ATTENSION:
func sortTwoNumbers(_ index1: Int, _ index2: Int) -> (lessNumber: Int, greaterNumber: Int) {
    
    if index1 == index2 {
        
        return (index1, index2)
        
    }
    
    let lessNumber = index1 < index2 ? index1 : index2
    
    let greaterNumber = index1 > index2 ? index1 : index2
    
    return (lessNumber, greaterNumber)
    
}

extension NSTextCheckingResult {
    
    func isNotEmpty(atRangeIndex index: Int) -> Bool {
        
        range(at: index).length != 0
        
    }
    
    func isEmpty(atRangeIndex index: Int) -> Bool {
        
        range(at: index).length == 0
        
    }
    
    func string(from text: String, atRangeIndex index: Int) -> String {
        
        text.subString(with: range(at: index))
        
    }
    
}

extension String {
    
    var firstString: String? {
        
        substring(from: 0, to: 1)
        
    }
    
    func subString(with range: NSRange) -> String {
        
        (self as NSString).substring(with: range)
        
    }
    
    func substring(from idx: Int) -> String {
        
        String(self[index(startIndex, offsetBy: idx)...])
        
    }
    
    func substring(from startIdx: Int, to endIdx: Int? = nil) -> String {
        
        if startIdx < 0 || (endIdx != nil && endIdx! < 0) {
            
            return ""
            
        }
        
        let start = index(startIndex, offsetBy: startIdx)
        
        let end = endIdx != nil ? index(startIndex, offsetBy: endIdx!) : endIndex
        
        return String(self[start..<end])
        
    }
    
    // ParsedResult.index, NSRegularExpression ranges and every span the
    // parsers and refiners compute are UTF-16 offsets into the original
    // input. Use these helpers for those coordinates; the Character-offset
    // helpers above are only for character-wise reads of a match.

    /// The slice between two UTF-16 offsets, or "" when they are not a range
    /// of this string.
    func substring(utf16From startIdx: Int, to endIdx: Int? = nil) -> String {
        
        let length = utf16.count
        
        let end = endIdx ?? length
        
        guard startIdx >= 0, startIdx <= end, end <= length else {
            
            return ""
            
        }
        
        return (self as NSString).substring(with: NSRange(location: startIdx, length: end - startIdx))
        
    }
    
    /// The composed character that ends at a UTF-16 offset, or "" at the start.
    func composedCharacter(beforeUTF16 idx: Int) -> String {
        
        guard idx > 0, idx <= utf16.count else {
            
            return ""
            
        }
        
        let string = self as NSString
        
        let start = string.rangeOfComposedCharacterSequence(at: idx - 1).location
        
        return string.substring(with: NSRange(location: start, length: idx - start))
        
    }
    
    func range(ofStartIndex idx: Int, length: Int) -> Range<String.Index> {
        
        let startIndex0 = index(startIndex, offsetBy: idx)
        
        let endIndex0 = index(startIndex, offsetBy: idx + length)
        
        return Range(uncheckedBounds: (lower: startIndex0, upper: endIndex0))
        
    }
    
    func range(ofStartIndex startIdx: Int, andEndIndex endIdx: Int) -> Range<String.Index> {
        
        let startIndex0 = index(startIndex, offsetBy: startIdx)
        
        let endIndex0 = index(startIndex, offsetBy: endIdx)
        
        return Range(uncheckedBounds: (lower: startIndex0, upper: endIndex0))
        
    }
    
    func trimmed() -> String {
        
        trimmingCharacters(in: .whitespacesAndNewlines)
        
    }
    
}

extension NSRegularExpression {
    
    static func isMatch(forPattern pattern: String, in text: String) -> Bool {
        
        (try? NSRegularExpression(pattern: pattern, options: .caseInsensitive))?.firstMatch(in: text, range: NSRange(location: 0, length: text.utf16.count)) != nil
        
    }
    
}

extension Dictionary {
    
    mutating func merge(with dictionary: Dictionary) {
        
        dictionary.forEach { updateValue($1, forKey: $0) }
        
    }
    
    func merged(with dictionary: Dictionary) -> Dictionary {
        
        var dict = self
        
        dict.merge(with: dictionary)
        
        return dict
        
    }
    
}
