//
//  String+Extension.swift
//  CD-BANK
//
//  Created by Amrendra Roy on 06/07/23.
//

import Foundation

extension String {
    func replace(string:String, replacement:String) -> String {
        return self.replacingOccurrences(of: string, with: replacement, options: NSString.CompareOptions.literal, range: nil)
    }
    
    func removeWhitespace() -> String {
        return self.replace(string: " ", replacement: "")
    }
    
    func masked(with unmaskedCount: Int) -> String {
        let unmaskedPrefix = unmaskedCount/2
        return prefix(unmaskedPrefix) + String(repeating: "*", count: Swift.max(0, count-unmaskedPrefix)) + suffix(unmaskedPrefix)
    }
}
