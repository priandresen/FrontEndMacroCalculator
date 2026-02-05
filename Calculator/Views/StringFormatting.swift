//
//  StringFormatting.swift
//  Calculator
//
//  Created by Priscilla Andresen on 2/4/26.
//

import Foundation

extension String {
    var sentenceCased: String {
        let lower = self.lowercased()
        return lower.prefix(1).uppercased() + lower.dropFirst()
    }
}
