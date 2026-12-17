//
//  AuxMacroListView.swift
//  Computor
//
//  Created by Barry Hall on 2025-02-28.
//
import SwiftUI


struct AuxMacroView: View {
    @Environment(CalculatorModel.self) private var model

    var body: some View {
        
        // if we are recording OR there is a selected symbol, we are in detail view
        
        Group {
            if let _ = model.aux.macroRec {
                
                // Detailed view of selected macro
                MacroDetailView()
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            }
            else {
                // List of all available macros
                MacroListView()
                    .transition(.asymmetric(insertion: .move(edge: .leading), removal: .move(edge: .trailing)))
            }
        }
        .onChange(of: model.aux.macroRec ) { oldValue, newValue in
            // Force saving of document to persist this value
            model.changed()
        }
    }
}


struct MacroListView: View {
    @Environment(CalculatorModel.self) private var model
    
    @State private var deleteDialog = false
    
    @State private var dialogRec: MacroRec? = nil
    
    @State var isEditing: Bool = false

    var body: some View {
        @Bindable var bindableModel = model

        VStack {
            AuxHeaderView( theme: Theme.lightYellow ) {
                HStack {
                    Spacer()
                    RichText( "Macros", size: .small, weight: .bold, defaultColor: "AuxHeaderText" )
                    Spacer()
                    MacroItemListMenu( isEditing: $isEditing )
                }
            }
            
            if model.aux.macroMod.macroList.isEmpty {
                Spacer()
                VStack {
                    // Placeholder for empty macro list
                    Text("Macro List")
                        .foregroundColor(/*@START_MENU_TOKEN@*/.blue/*@END_MENU_TOKEN@*/)
                }
                Spacer()
            }
            else {
                
                AuxItemList<MacroRec>(  items: $bindableModel.activeFile.macroTable, isEditing: $isEditing, controls: macroListControls ) { cntl, item, model in
                    
                    if let mr = item as? MacroRec {
                        
                        switch cntl {
                            
                        case .select:
                            // Navigate to selected item
                           withAnimation {
                               model.aux.loadMacro(mr)
                           }
                            
                        case .play:
                            model.macroPlay(mr)
                            
                        case .delete:
                            deleteDialog = true
                            dialogRec = mr

                        default:
                            break
                        }
                    }
                }
                .confirmationDialog("Confirm Deletion", isPresented: $deleteDialog, presenting: dialogRec) { mr in
                    
                    Button("Delete", role: .destructive) {
                        dialogRec = nil
                        model.deleteMacro( mr.symTag, from: model.aux.macroMod)
                    }
                    
                    Button("Cancel", role: .cancel) {
                        // User cancelled, do nothing
                        dialogRec = nil
                    }
                }
            }
        }
    }
}


func macroListControls( _ item: ItemRec, _ model: CalculatorModel ) -> [ListControl] {
    
    return [.play]
}


struct MacroItemListMenu: View {
    @Environment(CalculatorModel.self) private var model
    
    @State private var dividerSheet: Bool = false
    
    @Binding var isEditing: Bool
    
    var body: some View {
        
        if isEditing {
            
            Button( action: { withAnimation { isEditing = false } }) {
                RichText( "Done", size: .small, weight: .bold, defaultColor: "BlackText" )
                    .padding( [.trailing], 8 )
            }
        }
        else {
            Menu {
                Button( action: { withAnimation { model.createNewMacro() } } ) {
                    Label( "Create New Macro", systemImage: Const.Icon.plus )
                }
                
                Button( action: { withAnimation { dividerSheet = true } } ) {
                    Label( "Add Divider", systemImage: Const.Icon.listDivider )
                }
                
                Button( action:  { withAnimation { isEditing = true } } ) {
                    Label( "Edit Macro List", systemImage: Const.Icon.edit )
                }
                
                Button( action: { withAnimation { model.aux.expanded.toggle() } } ) {
                    Label( model.aux.expanded ? "Collapse Macro List" : "Expand Macro List",
                           systemImage: model.aux.expanded ? Const.Icon.shrink : Const.Icon.expand )
                }
            }
            label: {
                Image( systemName: "ellipsis")
                    .foregroundColor( Color("AuxHeaderText") )
                    .padding( [.trailing], 10 )
            }
            .disabled( false )
            .sheet( isPresented: $dividerSheet ) {
                
                ListDividerEditSheet() { newCaption in
                    
                    if !newCaption.isEmpty {
                        
                        let mr = MacroRec( tag: SymbolTag.Divider, caption: newCaption )
                        model.db.addMacro( mr, to: model.aux.macroMod )
                        
                        model.changed()
                        model.saveDocument()
                    }
                }
            }
        }
    }
}
