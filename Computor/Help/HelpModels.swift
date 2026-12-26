//
//  HelpModels.swift
//  Computor
//
//  Created by Barry Hall on 2026-12-26.
//

import Foundation


struct HelpPage: Codable {
    let title: String?
    let blocks: [HelpBlock]
}


struct HelpBlock: Codable, Identifiable {
    enum BlockType: String, Codable {
        case header      // Replaces "@@"
        case link        // Replaces "$$"
        case functionDoc // Replaces structured function cards
        case note        // General prose/callout card
    }
    
    let type: BlockType
    
    // Header & Link fields
    let title: String?
    let targetFile: String?
    let subtitle: String?
    
    // FunctionDoc & Note fields
    let summary: String?
    let parameters: [String]?
    let example: String?
    let notes: String?
    
    // Stable ID derived from content for SwiftUI List diffing
    var id: String {
        "\(type.rawValue)-\(title ?? "")-\(targetFile ?? "")-\(summary?.prefix(20) ?? "")"
    }
}
