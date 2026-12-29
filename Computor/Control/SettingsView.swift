//
//  SettingsView.swift
//  Computor
//
//  Created by Barry Hall on 2024-10-31.
//

import SwiftUI

extension String {
    static var settingsSerifFontKey : String { "settings.serifFont" }
    static var settingsPriDispTextSize : String { "settings.priDispTextSize" }
    static var settingsAuxDispTextSize : String { "settings.auxDispTextSize" }
    static var settingsKeyCaptions : String { "settings.keyCaptions" }
    static var settingsModalConfirmation : String { "settings.modalConfirmation" }
    static var settingsRecordExecute : String { "settings.recordExecute" }
    static var settingsYellowDots : String { "settings.yellowDots" }
}


struct SectionHeaderText: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system( .headline, design: .monospaced ))
            .bold()
            .foregroundColor( Color("AccentText") )
            .padding(.vertical, 0)
    }
}


struct SettingsView: View {
    @AppStorage("appAppearance") private var appearance: AppAppearance = .system

    @Environment(CalculatorModel.self) private var model

    @AppStorage(.settingsSerifFontKey)
    private var serifFont = false
    
    @AppStorage(.settingsPriDispTextSize)
    private var priDispTextSize = TextSize.normal
    
    @AppStorage(.settingsAuxDispTextSize)
    private var auxDispTextSize = TextSize.normal

    @AppStorage(.settingsKeyCaptions)
    private var keyCaptions = true

    @AppStorage(.settingsModalConfirmation)
    private var modalConfirmation = true

    @AppStorage(.settingsRecordExecute)
    private var recordExecute = true

    @AppStorage(.settingsYellowDots)
    private var yellowDots = true
    
    @State private var modSettings = ModuleSettingRec()

    var body: some View {
        VStack {
            ModHeaderView() {
                HStack {
                    Spacer()
                    RichText( "ƒ{1.2}Settings", size: .large, weight: .bold, defColor: Color("KeyText") )
                    Spacer()
                }
            }

            NavigationStack {
                VStack {
                    List {
                        Group {
                            Section( header: SectionHeaderText( text: "Appearance").foregroundColor(Color("DisplayText"))  ) {
                                
                                // Appearance Colors - Light, Dark or System
                                Picker("Appearance", selection: $appearance) {
                                    ForEach(AppAppearance.allCases) { option in
                                        Text(option.title).tag(option)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                        
                            // SECTION TEXT
                            Section( header: SectionHeaderText( text: "Text Size").foregroundColor(Color("DisplayText"))  ) {
                                
                                Picker( selection: $priDispTextSize, label: Text("Primary Display")) {
                                    Text("Small").tag(TextSize.small)
                                    Text("Medium").tag(TextSize.normal)
                                    Text("Large").tag(TextSize.large)
                                }
                                
                                Picker( selection: $auxDispTextSize, label: Text("Auxiliary Display")) {
                                    Text("Small").tag(TextSize.small)
                                    Text("Medium").tag(TextSize.normal)
                                    Text("Large").tag(TextSize.large)
                                }
                            }
                            
                            // SECTION KEYBOARD
                            Section( header: SectionHeaderText( text: "Keyboard").foregroundColor(Color("DisplayText")) ) {
                                
                                Group {
                                    Toggle("Key help captions", isOn: $keyCaptions)
                                    Toggle("Subkey Yellow Dots", isOn: $yellowDots)
                                    Toggle("Parameter Confirmation", isOn: $modalConfirmation)
                                }
                                .tint( Color("Frame"))
                                .listRowSeparator(.hidden)
                            }
                            
                            // SECTION DOCUMENT
                            Section( header: SectionHeaderText( text: "Polar Co-ordinates").foregroundColor(Color("DisplayText")) ) {
                                
                                VStack {
                                    Image( modSettings.navPolar ? "polarNE" : "polarXY")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 150, height: 150)
                                }
                                
                                Group {
                                    Toggle("Navigation Style", isOn: $modSettings.navPolar)
                                }
                                .tint( Color("Frame"))
                                .listRowSeparator(.hidden)
                            }
                            
                            // SECTION UNITS
                            Section( header: SectionHeaderText( text: "Module").foregroundColor(Color("DisplayText")) ) {
                                
                                Picker( selection: $modSettings.unitSet, label: Text("Unit Keys")) {
                                    Text("Default").tag(SoftkeyUnits.mixed)
                                    Text("Metric").tag(SoftkeyUnits.metric)
                                    Text("Imperial").tag(SoftkeyUnits.imperial)
                                    Text("Physics").tag(SoftkeyUnits.physics)
                                    Text("Electrical").tag(SoftkeyUnits.electrical)
                                    Text("Navigation").tag(SoftkeyUnits.navigation)
                                }
                            }
                        }
                        .listSectionSeparator(.hidden, edges: .top)
                        .listSectionSeparatorTint( Color("AccentText"))
                    }
                    .listStyle( .grouped )
                }
            }
            .padding()
            .frame( maxWidth: .infinity, maxHeight: .infinity)
            .background(Color("ControlBack"))
            .scrollContentBackground(.hidden)
            .onAppear() {
                modSettings = model.kstate.settings
            }
            .onChange( of: modSettings ) {
                
                model.kstate.settings = modSettings
                model.changed()
                model.saveDocument()
                navigationPolar = modSettings.navPolar
            }
        }
    }
}
