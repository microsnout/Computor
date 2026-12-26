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
        case function    // Replaces structured function cards
        case note        // General prose/callout card
    }
    
    let type: BlockType
    
    // Header & Link fields
    let title: String?
    let targetFile: String?
    let subtitle: String?
    
    // Function & Note fields
    let summary: [String]?
    let parameters: [String]?
    let example: String?
    let notes: [String]?
    
    // Stable ID derived from content for SwiftUI List diffing
    var id: String {
        "\(type.rawValue)-\(title ?? "")-\(targetFile ?? "")-\(summary?[0].prefix(20) ?? "")"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decode(BlockType.self, forKey: .type)
        title = try container.decodeIfPresent(String.self, forKey: .title)
        targetFile = try container.decodeIfPresent(String.self, forKey: .targetFile)
        subtitle = try container.decodeIfPresent(String.self, forKey: .subtitle)
        
        if let summaryArray = try? container.decodeIfPresent([String].self, forKey: .summary) {
            summary = summaryArray
        } else if let singleLine = try? container.decodeIfPresent(String.self, forKey: .summary) {
            summary = [singleLine]
        } else {
            summary = nil
        }

        parameters = try container.decodeIfPresent([String].self, forKey: .parameters)
        example = try container.decodeIfPresent(String.self, forKey: .example)
        
        if let notesArray = try? container.decodeIfPresent([String].self, forKey: .notes) {
            notes = notesArray
        } else if let singleNote = try? container.decodeIfPresent(String.self, forKey: .notes) {
            notes = [singleNote]
        } else {
            notes = nil
        }
    }

}
