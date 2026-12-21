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


@main
struct ComputorApp: App {
    
    @State private var model = CalculatorModel()
    
    @AppStorage(.settingsDarkModeKey)
    private var darkMode = false
    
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
                .preferredColorScheme( darkMode ? .dark : .light)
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
