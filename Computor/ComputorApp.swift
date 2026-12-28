//
//  ComputorApp.swift
//  Computor
//
//  Created by Barry Hall on 2024-10-22.
//  Restored project
//

import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let myAppDoc = UTType(exportedAs: "com.microsnout.Computor.doc")
}


enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}


@main
struct ComputorApp: App {
    @AppStorage("appAppearance") private var appearance: AppAppearance = .system
    
    @State private var model = CalculatorModel()
    
    @State private var replaceDialog = false
    
    @State private var replaceRec: ModuleRec? = nil

    init() {
        initKeyLayout()
        UnitDef.buildStdUnitData()
        TypeDef.buildStdTypeData()

        // Install Library Functions
        installFunctions()
    }

    
    var body: some Scene {
        WindowGroup {
            CalculatorView()
                .environment(model)
                .preferredColorScheme(appearance.colorScheme)
                .accentColor( Color("MenuIcon"))
                .onOpenURL { url in
                    
                    if let mf = importDocument( from: url) {
                        
                        // Successfully imported a module file, search to see if it already exists
                       
                        if let modRec = model.db.getModuleFileRec( id: mf.id ) {
                            
                            // Module exists, see if user wants to replace it
                            replaceRec = modRec
                            replaceDialog = true
                        }
                    }
                }
                .confirmationDialog("Confirm Module Replacement", isPresented: $replaceDialog, presenting: replaceRec) { mr in
                    
                    Button("Replace module \(mr.name)?", role: .destructive) {
                        replaceRec = nil
                    }
                    
                    Button("Cancel", role: .cancel) {
                        // User cancelled, do nothing
                        replaceRec = nil
                    }
                }
        }
    }
    
    
    func importDocument( from url: URL ) -> ModuleFile? {
        
        // Required when opening files from outside your app's sandbox (like Mail or Messages)
        let isSecured = url.startAccessingSecurityScopedResource()
        
        defer {
            if isSecured {
                url.stopAccessingSecurityScopedResource()
            }
        }
        
        do {
            let data = try Data(contentsOf: url)
            
            let modFile = try JSONDecoder().decode( ModuleFile.self, from: data)
            
            print( "Import: name=\(modFile.name) uuid=\(modFile.id.uuidString)" )
            
            return modFile
        }
        catch {
            print("Failed to import JSON: \(error)")
            return nil
        }
    }
}
