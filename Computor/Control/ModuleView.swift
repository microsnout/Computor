//
//  LibraryView.swift
//  Computor
//
//  Created by Barry Hall on 2025-08-01.
//

import SwiftUI


struct ModuleView: View {
    @Environment(CalculatorModel.self) private var model
    @Environment(\.dismiss) var dismiss

    // Open macro module edit sheet for adding or creating new modules
    @State private var deleteDialog: Bool = false
    @State private var dialogRec:  ModuleRec? = nil
    @State private var editItem:  ModuleRec? = nil

    @State var isEditing: Bool = false

    var body: some View {
        @Bindable var bindableModel = model
        
        VStack {
            ModHeaderView() {
                ZStack {
                    HStack {
                        Spacer()
                        RichText( "ƒ{1.2}Modules", size: .large, weight: .bold, defaultColor: "KeyText" )
                        Spacer()
                    }
                    HStack {
                        Spacer()
                        ModItemListMenu( isEditing: $isEditing )
                    }
                }
            }
            
            ModItemList(  items: $bindableModel.db.modTable.objTable, isEditing: $isEditing, controls: modListControls ) { cntl, mr, model in
                
                switch cntl {
                    
                case .select:
                    // Navigate to selected item
                    withAnimation {
                        model.loadDocument(mr.name)
                        dismiss()
                    }
                    
                case .delete:
                    deleteDialog = true
                    dialogRec = mr
                    
                default:
                    break
                }
            }
            .confirmationDialog("Confirm Deletion", isPresented: $deleteDialog, presenting: dialogRec) { mr in
                
                Button("Delete", role: .destructive) {
                    dialogRec = nil
                    
                    // Are we deleting the currently loaded module
                    if mr.id == model.activeModule.id {
                        
                        // Revert to Mod0, it is not possible to delete Mod0
                        model.loadDocument( modZeroSym )
                    }
                    
                    model.db.deleteModule(mr)
                }
                
                Button("Cancel", role: .cancel) {
                    // User cancelled, do nothing
                    dialogRec = nil
                }
            }
        }

    }
    
    
    func modListControls( _ item: ModuleRec, _ model: CalculatorModel ) -> [ListControl] {
        
        return []
    }
}


struct ModHeaderView<Content: View>: View {
    
    @ViewBuilder let content: Content
    
    var body: some View {
        
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color("Frame"), Color("Background")]), startPoint: .top, endPoint: .bottom)
            content
        }
        .frame( maxWidth: .infinity, maxHeight: Const.UI.modFrameHeight )
    }
    
}


struct ModItemListMenu: View {
    @Environment(CalculatorModel.self) private var model
    
    @State private var addItem:   Bool = false
    
    @Binding var isEditing: Bool
    
    var body: some View {
        
        if isEditing {
            
            Button( action: {  withAnimation { isEditing = false } }) {
                
                Text("Done")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    // Adjust padding to control the oval's width vs. height
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    // Solid color or material removes the gradient behind the icon
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .padding( .trailing, 20 )
        }
        else {
            Menu {
                Button( action: { withAnimation { addItem = true } } ) {
                    Label( "Create New Module", systemImage: Const.Icon.plus )
                }
                
                Button( action:  { isEditing = true } ) {
                    Label( "Edit Module List", systemImage: Const.Icon.edit )
                }
            }
            label: {
                Image( systemName: "ellipsis")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    // Adjust padding to control the oval's width vs. height
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    // Solid color or material removes the gradient behind the icon
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .disabled( false )
            .padding( .trailing, 20 )
            .compositingGroup()
            .sheet( isPresented: $addItem ) {
                
                EditModuleSheet( submitLabel: "Create" ) { (name: String, caption: String) in
                    
                    let capStr: String? = caption.isEmpty ? nil : caption
                    _ = model.db.createNewModule( symbol: name, caption: capStr)
                }
            }
        }
    }
}


struct ModItemMenu: View {
    @Environment(CalculatorModel.self) private var model

    @State private var editItem:  ModuleRec? = nil

    var mfr: ModuleRec
    
    var body: some View {
        let mfrURL = mfr.objectDirectoryURL.appendingPathComponent( mfr.filename )

        Menu {
            ShareLink(
                item: mfrURL,
                
                preview: SharePreview(
                    mfr.name,
                    image: Image("AppIcon")
                )
            ) {
                Label("Share Module", systemImage: "square.and.arrow.up")
            }
            
            Button( action:  { withAnimation { editItem = mfr } } ) {
                Label( "Edit name and caption", systemImage: Const.Icon.edit )
            }
        }
        label: {
            Image( systemName: "ellipsis")
                .foregroundStyle( Color("AuxHeaderText").opacity(mfr.isModZero ? 0.3 : 1.0))
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
                .contentShape(Rectangle())
        }
        .disabled( mfr.isModZero )
        .sheet( item: $editItem ) { mr in
            
            EditModuleSheet( editName: mr.name , editCaption: mr.caption ?? "", submitLabel: "Save" ) { (newName: String, newCaption: String) in
                
                model.db.setModuleSymbolandCaption( mr, newSym: newName, newCaption: newCaption.isEmpty ? nil : newCaption )
            }
        }
    }
}


struct EditModuleSheet: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State var editName: String = ""
    @State var editCaption: String = ""
    
    var submitLabel: String
    
    @FocusState private var nameFocus: Bool
    
    var cc: ( String, String ) -> Void
    
    var body: some View {
        
        VStack( alignment: .leading, spacing: 0 ) {
            
            Text("Name:")
                .focused( $nameFocus )
                .foregroundColor(.white)
                .background( Color.clear )
                .padding( [.leading, .top], 20 )
            
            
            TextField( "-Name-", text: $editName )
                .font(.system(size: 18).monospaced())
                .textInputAutocapitalization(.characters)
                .textCase(.uppercase)
                .disableAutocorrection(true)
                .onAppear {
                    // if let name = value.caption {
                    //     editName = name
                    // }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25 ) {
                        nameFocus = true
                    }
                }
                .onChange(of: editName) { oldValue, newValue in
                    let list = Array(newValue)
                    
                    if list.count == 1 && list[0].isNumber {
                        // Don't allow names beginning with digits
                        editName = ""
                    }
                    else {
                        // Filter out all chars except letters and digits, limit length to 6
                        editName = String( list.filter( { $0.isLetter || $0.isNumber } ).prefix(Const.Limit.modNameLen) ).uppercased()
                    }
                }
                .frame( maxWidth: 100 )
                .textFieldStyle(.roundedBorder)
                .padding( [.leading, .trailing], 20 )
                .padding( [.top], 10)
                .foregroundColor(.black)
            
            Text("Caption:")
                .foregroundColor(.white)
                .background( Color.clear )
                .padding( [.leading, .top], 20 )
            
            
            TextField( "-Caption-", text: $editCaption )
                .textFieldStyle(.roundedBorder)
                .padding( [.leading, .trailing], 20 )
                .padding( [.top], 10)
                .foregroundColor(.black)
            
            Text( "Enter module name, up to 6 characters, letters or numbers. Caption is an optional description of module." )
                .foregroundColor(.white)
                .background( Color.clear )
                .padding( [.top], 30 )
                .padding( [.leading, .trailing], 40 )
            
            HStack {
                Spacer()
                
                // CANCEL
                Button( action: { editName = ""; editCaption = ""; dismiss() } ) {
                    Text("Cancel")
                        .foregroundColor(.white)
                        .background( Color.clear )
                }
                Spacer()
                
                // CREATE
                Button( action: { cc(editName, editCaption); dismiss() } ) {
                    Text(submitLabel)
                        .foregroundColor( editName.count > 0 ? .white : Color("GrayText"))
                        .background( Color.clear )
                }
                .disabled( editName.count == 0 )
                Spacer()
            }
            .padding( [.top], 30 )
            
            Spacer()
        }
        .presentationBackground( Color.black.opacity(0.7) )
        .presentationDetents( [.fraction(0.5)] )
    }
}


typealias ModListClosure = ( _ item: ModuleRec, _ model: CalculatorModel ) -> [ListControl]

typealias ModPressClosure = ( _ cntl: ListControl,  _ item: ModuleRec, _ model: CalculatorModel ) -> Void


struct ModItemList: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(CalculatorModel.self) private var model
    
    @Binding var items: [ModuleRec]
    
    @Binding var isEditing: Bool
    
    var controls: ModListClosure
    
    var cpc: ModPressClosure
    
    var body: some View {
        
        List {
            ForEach ( items ) { item in
                
                let name: String = item.name
                
                let caption: String = item.caption ?? ""
                
                VStack( spacing: 0 ) {
                    HStack {
                        
                        // Memory two line description
                        VStack( alignment: .leading, spacing: 0 ) {
                            
                            VStack( alignment: .leading ) {
                                // Tag Symbol
                                RichText(name, size: .small, weight: .bold, design: .serif, defaultColor: "BlackText" )
                                
                                // Caption text
                                RichText(caption, size: .normal, weight: .bold, design: .serif, defaultColor: "UnitText" )
                            }
                        }
                        .frame(height: Const.UI.listItemHeight )
                        .padding( [.leading ], Const.UI.listItemPadding )

                        Spacer()
                        
                        // Button controls at right of rows
                        HStack( spacing: Const.UI.listItemSpacing ) {
                            
                            let controlList = isEditing ? (item.isModZero ? [] : [.delete]) : controls(item, model)

                            
                            ForEach( controlList, id: \.self ) { cntl in
                                
                                Button( action: { cpc(cntl, item, model) } ) {
                                    Image( systemName: cntl.icon )
                                        .padding(10)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.borderless)
                            }
                            
                            if !isEditing {
                                ModItemMenu( mfr: item )
                            }
                        }
                        .padding( [.trailing], 20 )
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard !isEditing else { return }
                        withAnimation {
                            cpc(.select, item, model)
                        }
                    }
                }
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                .listRowBackground(Color("GreyBack"))
                .listRowSeparator(.hidden)
                .moveDisabled(item.isModZero)
            }
            .onMove(perform: moveItem)
        }
        .listStyle(.plain)
        .listRowSpacing(7)
        .padding( .horizontal, 20 )
        .padding( .vertical, 5)
        .environment(\.editMode, .constant(isEditing ? .active : .inactive))
        .environment(\.defaultMinListRowHeight, 0)
        .environment(\.defaultMinListHeaderHeight, 0)
        .scrollContentBackground(.hidden)
        .presentationBackground(Color(.systemBackground))
    }
    
    private func moveItem(from source: IndexSet, to destination: Int) {
        items.move(fromOffsets: source, toOffset: destination)
        model.db.modTable.saveTable()
    }
}

