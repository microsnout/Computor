//
//  MemorySelectPopup.swift
//  Computor
//
//  Created by Barry Hall on 2026-12-31.
//

import SwiftUI

struct MemorySelectPopup: View, KeyPressHandler {
    
    /// Select an existing memory if there are any or go directly to new memory popup
    
    @Environment(CalculatorModel.self) var model
    @Environment(KeyData.self) var keyData
    
    @State private var memorySheet: Bool = false
    
    func keyPress(_ event: KeyEvent ) -> KeyPressResult {
        return KeyPressResult.modalPopupContinue
    }
    
    
    func getGlobalMemoryRcl() -> [TaggedItem] {
        
        if model.aux.macroTag != SymbolTag.Null &&  model.aux.isRec {
            
            // We are recording a macro so we cannot allow Rcl of a computede memory that directly or indirectly references us
            
            let recTag = model.aux.macroTag
            
            var itemList: [TaggedItem] = []
            
            for memRec in model.state.memoryList {
                
                if memRec.symTag.isComputedMemoryTag {
                    
                    let refMemSet = model.getAllMemoryTagsReferenced( by: memRec.symTag)
                    
                    let recTagC = SymbolTag( recTag, mod: SymbolTag.computedMemMod)
                    
                    if refMemSet.contains( recTagC ) == false && recTagC != memRec.symTag  {
                        
                        // We add only memories that are not computed and referencing us
                        itemList.append(memRec)
                    }
                    
                    
                }
                else {
                    // All regular memories are allowed - as .sto parm
                    itemList.append(memRec)
                    
                }
            }
            
            return itemList
        }
        else {
            // All memories allowed to be recalled if not recording a macro
            return model.state.memoryList
        }
    }
    
    
    func getGlobalMemorySto() -> [TaggedItem] {
        
        // We can store any memnory except computed memories
        return model.state.memoryList.filter( { $0.symTag.isComputedMemoryTag == false } )
    }
    
    
    func getTagGroups() -> [SymbolTagGroup] {
        
        // You can recall any memory but you can't store computed memories
        let globalItems = keyData.pressedKey?.kc == .rcl ? getGlobalMemoryRcl() : getGlobalMemorySto()
        
        let globalGroup = SymbolTagGroup( label: "Global Memories", itemList: globalItems )
        
        if let lvf = model.currentLVF {
            
            var localTags: [SymbolTag]
            
            if keyData.pressedKey?.kc == .rcl {
                
                // Recall only existing tags
                localTags = Array( lvf.local.keys )
            }
            else {
                
                let kcLower: [KeyCode] =
                [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n, .o, .p, .q, .r, .s, .t, .u, .v, .w, .x, .y, .z]
                
                let tagLower: [SymbolTag] = kcLower.map { SymbolTag($0) }
                
                localTags = tagLower.map { SymbolTag( $0, mod: SymbolTag.localMemMod ) }
            }
            
            // Local variable frame list
            return [ SymbolTagGroup( label: "Local Memories", tagList: localTags), globalGroup ]
        }
        else {
            // Global context
            return [globalGroup ]
        }
    }
    
    
    func sendKeyEvent( _ tag: SymbolTag ) {
        
        if let kcOp = keyData.pressedKey {
            // Send event for memory op
            _ = model.keyPress( KeyEvent( kcOp.kc, mTag: tag ) )
            
        }
        
        // Close modal popup
        keyData.pressedKey = nil
        keyData.modalKey = .none
    }
    
    
    var body: some View {
        
        CustomModalPopup( keyPressHandler: self, myModalKey: .globalMemory ) {
            
            let tags = getTagGroups()
            
            SelectSymbolPopup( tagGroupList: tags, title: "Select Memory", sscc: sendKeyEvent ) {
                
                // Footer content that goes below the tag list box
                if keyData.pressedKey?.kc != .rcl  {
                    
                    HStack( spacing: 20 ) {
                        
                        // New Memory Button
                        Button( "New..." )
                        {
                            memorySheet = true
                        }
                        .foregroundStyle(Color("darkBlue"))
                    }
                    .padding( [.top, .bottom], 10)
                }
                else {
                    // Recall op has no New memory button
                    Spacer().frame( height: 20 ).padding([.top, .bottom], 0)
                }
            }
        }
        
        // Edit Memory
        .sheet( isPresented: $memorySheet) {
            
            MemoryEditSheet() {  newTag, newtxt in
                
                if newTag != SymbolTag.Null {
                    let _ = model.newGlobalMemory( newTag, caption: newtxt.isEmpty ? nil : newtxt )
                    model.changed()
                    model.saveDocument()
                    
                    // Select newly created memory to save user a touch
                    sendKeyEvent(newTag)
                }
            }
            .presentationDetents([.fraction(0.9)])
        }
    }
}

