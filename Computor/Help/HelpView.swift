//
//  HelpView.swift
//  Computor
//
//  Created by Barry Hall on 2025-05-10.
//
import SwiftUI


struct HelpView: View {
    
    var body: some View {
        
        VStack(spacing: 0) {
            ModHeaderView {
                HStack {
                    Spacer()
                    RichText("ƒ{1.2}User Guide", size: .large, weight: .bold, defColor: Color("KeyText") )
                    Spacer()
                }
            }
            
            NavigationStack {
                HelpPageView(pageFile: "root")
                    .navigationDestination(for: String.self) { targetFile in
                        HelpPageView(pageFile: targetFile)
                    }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color("ControlBack"))
            .scrollContentBackground(.hidden)
        }
    }
}

struct HelpPageView: View {
    let pageFile: String
    @State private var page: HelpPage?
    @State private var loadError: String?
    
    var body: some View {
        List {
            if let page {
                ForEach(page.blocks) { block in
                    HelpBlockRow(block: block)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
            } else if let loadError {
                Text(loadError)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color("ControlBack"))
        .task(id: pageFile) {
            loadPage()
        }
    }
    
    private func loadPage() {
        guard let url = Bundle.main.url(forResource: pageFile, withExtension: "json") else {
            loadError = "Help page '\(pageFile)' not found."
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            page = try JSONDecoder().decode(HelpPage.self, from: data)
            loadError = nil
        } catch {
            loadError = "Failed to load '\(pageFile)': \(error.localizedDescription)"
        }
    }
}
