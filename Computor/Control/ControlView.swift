//
//  ControlView.swift
//  Computor
//
//  Created by Barry Hall on 2025-08-01.
//

import SwiftUI

struct ControlView: View {
    @AppStorage("appAppearance") private var appearance: AppAppearance = .system

    @Environment(CalculatorModel.self) private var model

    var body: some View {
        @Bindable var model = model
        
        TabView {
            
            Group {
                ModuleView()
                    .tabItem {
                        Label( "Modules", systemImage: Const.Icon.cntlModules )
                    }
                
                SettingsView()
                    .tabItem {
                        Label( "Settings", systemImage: Const.Icon.cntlSettings )
                    }
                
                HelpView()
                    .tabItem {
                        Label( "Help", systemImage: Const.Icon.cntlHelp )
                    }
                
#if DEBUG
                DebugView()
                    .tabItem {
                        Label( "Debug", systemImage: Const.Icon.cntlDebug )
                    }
#endif
                
            }
            .preferredColorScheme(appearance.colorScheme)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color("Frame"), lineWidth: 1))
        }
    }
}
