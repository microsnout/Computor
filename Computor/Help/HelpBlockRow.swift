//
//  HelpBlockRow.swift
//  Computor
//
//  Created by Barry Hall on 2026-12-26.
//
import SwiftUI


struct HelpBlockRow: View {
    let block: HelpBlock
    
    var body: some View {
        
        switch block.type {
        case .header:
            if let title = block.title {
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(Color("AccentText"))
                    .padding(.top, 4)
            }
            
        case .link:
            if let title = block.title, let target = block.targetFile {
                
                NavigationLink(value: target) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.system(.body, design: .monospaced).weight(.black))
                            .foregroundStyle(Color("ModText"))
                        
                        if let subtitle = block.subtitle {
                            RichText(subtitle, size: .small, weight: .medium, design: .default)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            
        case .function:
            FunctionCard(block: block)
            
        case .note:
            HelpCardContainer {
                
                if let notes = block.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Notes:")
                            .font(.subheadline.bold())
                        
                        ForEach(notes, id: \.self) { note in
                            RichText(note, size: .normal, weight: .medium, design: .default)
                        }
                    }
                    .padding(.top, 4)
                }
                
                if let title = block.title {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color("AccentText"))
                }
                
                if let summary = block.summary, !summary.isEmpty {
                    
                    ForEach(summary, id: \.self) { line in
                        RichText(line, size: .normal, weight: .medium, design: .default)
                    }
                }
            }
        }
    }
}


struct FunctionCard: View {
    let block: HelpBlock
    
    var body: some View {
        
        HelpCardContainer {
            // Function Title (replaces ç{AccentText}ƒ{1.3}...)
            if let title = block.title {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(Color("AccentText"))
            }
            
            // Summary
            if let summary = block.summary, !summary.isEmpty {
                
                ForEach(summary, id: \.self) { line in
                    RichText(line, size: .normal, weight: .medium, design: .default)
                }
            }
            
            // Parameters (replaces ß{Parameters:})
            if let parameters = block.parameters, !parameters.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Parameters:")
                        .font(.subheadline.bold())
                    
                    ForEach(parameters, id: \.self) { param in
                        RichText(param, size: .normal, weight: .medium, design: .default)
                            .padding(.leading, 12)
                    }
                }
                .padding(.top, 4)
            }
            
            // Example (replaces ß{Example:})
            if let example = block.example {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Example:")
                        .font(.subheadline.bold())
                    
                    RichText(example, size: .normal, weight: .medium, design: .default)
                        .padding(.leading, 12)
                }
                .padding(.top, 4)
            }
            
            // Notes (replaces ß{Notes:})
            if let notes = block.notes, !notes.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Notes:")
                        .font(.subheadline.bold())
                    
                    ForEach(notes, id: \.self) { note in
                        RichText(note, size: .normal, weight: .medium, design: .default)
                    }
                }
                .padding(.top, 4)
            }
        }
    }
}

struct HelpCardContainer<Content: View>: View {
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color("ControlBack"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color("Frame"), lineWidth: 3)
        )
    }
}
