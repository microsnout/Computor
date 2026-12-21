//
//  LibraryView.swift
//  Computor
//
//  Created by Barry Hall on 2025-08-01.
//

import SwiftUI


struct ModuleView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @Environment(CalculatorModel.self) private var model

    // Open macro module edit sheet for adding or creating new modules
    @State private var addItem:    Bool = false
    @State private var editItem:   ModuleRec? = nil
    
    @Binding var list: [ModuleRec]
    
    var body: some View {
        
        NavigationStack {
            VStack {
                List {
                    
                    ForEach(list) { mfr in
                        let caption = mfr.isModZero ? "" : (mfr.caption ?? "ç{GrayText}-caption-ç{}")
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                RichText(mfr.name, size: .normal, weight: .bold, design: .monospaced, defaultColor: "BlackText")
                                if !caption.isEmpty {
                                    RichText(caption, size: .normal, weight: .thin, design: .serif, defaultColor: "ModText")
                                }
                            }
                            
                            Spacer()
                            
                            Button(action: { loadModule(mfr) }) {
                                Image(systemName: Const.Icon.document)
                            }
                            .padding([.trailing], 10)
                            
                            ActionMenu(editItem: $editItem, mfr: mfr)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color("ControlBack"))
                        )
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        .deleteDisabled(mfr.isModZero)
                    }
                    .onMove { fromOffsets, toOffset in
                        list.move(fromOffsets: fromOffsets, toOffset: toOffset)
                        model.db.modTable.saveTable()
                    }
                    .onDelete(perform: deleteItems)

                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                
                .safeAreaInset(edge: .bottom) {
                    Button(action: { addItem = true }) {
                        HStack {
                            Image(systemName: "plus.circle")
                                .foregroundColor(Color("ModText"))
                            RichText("Add Macro Module", size: .small, weight: .bold, design: .monospaced, defaultColor: "ModText")
                            Spacer()
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color("ControlBack"))
                        )
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                    }
                }
            }
            .background(.white)
            .toolbar {
                
                ToolbarItem(placement: .principal) {
                    SectionHeaderText( text: "Macro Modules" )
                }
                
                ToolbarItem( placement: .topBarTrailing ) {
                    EditButton()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }

        // Add a new macro module
        .sheet( isPresented: $addItem ) {
            
            EditModuleSheet( submitLabel: "Create" ) { (name: String, caption: String) in
                
                let capStr: String? = caption.isEmpty ? nil : caption
                _ = model.db.createNewModule( symbol: name, caption: capStr)
            }
        }
        
        // Edit name and caption of macro module
        .sheet( item: $editItem ) { (mfr: ModuleRec) in
            
            EditModuleSheet( editName: mfr.name , editCaption: mfr.caption ?? "", submitLabel: "Save" ) { (newName: String, newCaption: String) in
                
                model.db.setModuleSymbolandCaption( mfr, newSym: newName, newCaption: newCaption.isEmpty ? nil : newCaption )
            }
        }
    }
    
    
    func loadModule( _ mr: ModuleRec ) {
        model.loadDocument( mr.name )
        dismiss()
    }
    
    func deleteItems(at offsets: IndexSet) {
        let itemsToDelete = offsets.map { list[$0] }
        
        for mfr in itemsToDelete {
            if mfr == model.aux.macroMod {
                model.aux.macroMod = model.db.getModZero()
                model.aux.macroRec = nil
            }
            model.db.deleteModule(mfr)
        }
    }
}


struct ActionMenu: View {
    
    @Binding var editItem: ModuleRec?
    
    var mfr: ModuleRec
    
    var body: some View {
        let mfrURL = mfr.objectDirectoryURL.appendingPathComponent( mfr.filename )
        
        Menu {
            Button {
                // Open module edit sheet
                editItem = mfr
            }
            label: {
                Label( "Edit symbol and caption", systemImage: "pencil")
            }
            
            ShareLink(
                item: mfrURL,
                preview: SharePreview(
                    mfr.name,
                    image: Image("AppIcon")
                )
            ) {
                Label("Share Document", systemImage: "square.and.arrow.up")
            }
        }
        label: {
            Label("", systemImage: "ellipsis")
        }
        .disabled( mfr.isModZero )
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
