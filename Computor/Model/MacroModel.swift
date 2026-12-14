//
//  MacroModel.swift
//  Computor
//
//  Created by Barry Hall on 2026-12-13.
//

import SwiftUI

// Functions extending CalculatorModel to mange Macros within the database db


extension CalculatorModel {
    
    
    func changeMacroSymbol( old: SymbolTag, new: SymbolTag ) {
        
        /// ** Change Macro Symbol **
        
        print( "model.changeMacroSymbol oldTag=\(old.getRichText())  newTag=\(new.getRichText())" )
        
        // Symbol is local to macroMod because it is not allowed to change the symbol of a remote macro
        
        // Find remote tag from mod0
        let remTag = db.getRemoteSymbolTag( for: old, to: aux.macroMod /* from mod0 */ )
        
        if let kc = kstate.keyMap.keyAssignment(remTag) {
            
            // Update key assignment to new remote tag
            let newRemTag = SymbolTag( new, mod: remTag.mod )
            kstate.keyMap.assign(kc, tag: newRemTag)
        }
        
        // Change local tag to new local tag within current recording mod
        db.changeMacroTag(from: old, to: new, in: aux.macroMod)
        
        // If we are changing the tag of the current aux edit/rec macro, update it
        if old == aux.macroTag {
            aux.macroTag = new
        }
    }
    
    
    func changeMacroCaption( to newCap: String, for mTag: SymbolTag, in mod: ModuleRec ) {
        
        // Find this sym in the given module
        if let mr = mod.getLocalMacro(mTag) {
            
            // Update the caption
            mr.caption = newCap
            mod.saveModule()
        }
    }
    

}
