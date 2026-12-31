//
//  PlotEditSheet.swift
//  Computor
//
//  Created by Barry Hall on 2026-12-31.
//

import SwiftUI


typealias PlotSheetContinuationClosure = ( _ tag: SymbolTag, _ xTag: SymbolTag, _ str: String ) -> Void


struct PlotEditSheet: View {
    
    @Environment(\.dismiss) var dismiss
    
    @State var mTag: SymbolTag = SymbolTag.Null
    @State var xTag: SymbolTag = SymbolTag.Null
    
    @State var caption: String = ""
    
    @Environment(CalculatorModel.self) private var model
    
    var pcc: PlotSheetContinuationClosure
    
    @State var dropCode: Int = 0
    
    var body: some View {
        
        VStack( alignment: .leading ) {
            
            // DONE Button
            HStack {
                Spacer()
                
                Button( action: { pcc(mTag, xTag, caption); dismiss() } ) {
                    RichText( "Done", size: .large, weight: .bold, design: .default, defColor: Color.white)
                }
            }
            .padding( [.top], 5 )
            
            // Memory tag selector
            SheetCollapsibleView( code: 1, label: "={Y-Axis: }\(mTag.getRichText())", drop: $dropCode ) {
                
                let tagGroupList: [SymbolTagGroup] = [ SymbolTagGroup( label: "Memories:", itemList: model.state.memoryList) ]
                
                SelectSymbolPopup( tagGroupList: tagGroupList, title: "Select Macro", sscc: { tag in mTag = tag } ) { }
            }
            
            // Memory tag selector
            SheetCollapsibleView( code: 2, label: "={X-Axis: }\(xTag.getRichText() )", drop: $dropCode ) {
                
                let tagGroupList: [SymbolTagGroup] = [ SymbolTagGroup( label: "Memories:", itemList: model.state.memoryList) ]
                
                SelectSymbolPopup( tagGroupList: tagGroupList, title: "Select Macro", sscc: { tag in xTag = tag } ) { }
            }
            .disabled(mTag == SymbolTag.Null)
            
            // Caption Editor
            SheetTextField( label: "Caption:", placeholder: Const.Placeholder.xcaption, text: $caption )
                .disabled( mTag.isComputedMemoryTag )
            
            Spacer()
        }
        .padding( [.leading, .trailing], 40 )
        .presentationBackground( Color.black.opacity(0.7) )
        .presentationDetents( [.fraction(0.9), .large] )
    }
}
