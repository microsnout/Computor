//
//  PlotItemMenu.swift
//  Computor
//
//  Created by Barry Hall on 2026-12-31.
//

import SwiftUI


struct PlotItemListMenu: View {
    @Environment(CalculatorModel.self) private var model
    
    @State private var plotEditSheet: Bool = false
    @State private var dividerSheet: Bool = false
    
    @Binding var isEditing: Bool
    
    var body: some View {
        
        if isEditing {
            
            Button( action: { withAnimation { isEditing = false } }) {
                RichText( "Done", size: .small, weight: .bold, defColor: Color.black )
                    .padding( [.trailing], 8 )
            }
        }
        else {
            Menu {
                Button( action: { withAnimation { withAnimation { plotEditSheet = true } } } ) {
                    Label( "Create New plot", systemImage: Const.Icon.plus )
                }
                
                Button( action: { withAnimation { dividerSheet = true } } ) {
                    Label( "Add Divider", systemImage: Const.Icon.listDivider )
                }
                
                Button( action:  { withAnimation { isEditing = true } } ) {
                    Label( "Edit Plot List", systemImage: Const.Icon.edit )
                }
                
                Button( action: { withAnimation { model.aux.expanded.toggle() } } ) {
                    Label( model.aux.expanded ? "Collapse Plot List" : "Expand Plot List",
                           systemImage: model.aux.expanded ? Const.Icon.shrink : Const.Icon.expand )
                }
            }
            label: {
                Image( systemName: "ellipsis")
                    .foregroundColor( Color("AuxHeaderText") )
                    .padding( [.trailing], 10 )
            }
            .disabled( false )
            .sheet( isPresented: $plotEditSheet) {
                
                // Edit Plot
                PlotEditSheet() {  yTag, xTag, caption in
                    
                    if yTag != SymbolTag.Null {
                        
                        let pr = PlotXYRec( yTag: yTag, xTag: xTag, caption: caption )
                        model.activeModule.addPlot(pr)
                        
                        model.changed()
                        model.saveDocument()
                        
                        print( "Create Plot: \(yTag.getRichText())" )
                    }
                }
                .presentationDetents([.fraction(0.9)])
            }
            .sheet( isPresented: $dividerSheet ) {
                
                ListDividerEditSheet() { newCaption in
                    
                    if !newCaption.isEmpty {
                        
                        let pr = PlotXYRec( symTag: SymbolTag.Divider, yTag: SymbolTag.Null, xTag: SymbolTag.Null, caption: newCaption )
                        model.activeModule.addPlot(pr)
                        
                        model.changed()
                        model.saveDocument()
                    }
                }
            }
        }
    }
}
