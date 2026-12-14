//
//  MacroModel.swift
//  Computor
//
//  Created by Barry Hall on 2026-12-13.
//

import SwiftUI

// Functions extending CalculatorModel to mange Macros within the database db


extension CalculatorModel {
    
    
    func changeLocalMacroSymbol( old: SymbolTag, new: SymbolTag ) {
        
        /// ** Change Macro Symbol **
        
        assert( old.isLocalTag && new.isLocalTag )
        
        print( "model.changeLocalMacroSymbol oldTag=\(old.getRichText())  newTag=\(new.getRichText())" )
        
        // Symbol is local to macroMod because it is not allowed to change the symbol of a remote macro
        
        if let kc = kstate.keyMap.keyAssignment(old) {
            
            // Update key assignment to new tag
            kstate.keyMap.assign(kc, tag: new)
        }
        
        // Change local tag to new local tag within current recording mod
        db.changeMacroTag(from: old, to: new, in: aux.macroMod)
        
        // If we are changing the tag of the current aux edit/rec macro, update it
        if old == aux.macroTag {
            aux.macroTag = new
        }
    }
    
    
    func changeLocalMacroCaption( to newCap: String, for mTag: SymbolTag ) {
        
        // Changes to local module only
        let mod = aux.macroMod
        
        // Find this sym in the given module
        if let mr = mod.getLocalMacro(mTag) {
            
            // Update the caption
            mr.caption = newCap
            mod.saveModule()
        }
    }
    
    
    func assignKey( _ kc: KeyCode, to tag: SymbolTag ) {
        
        /// ** Assign Key **
        
        if let oldKey = kstate.keyMap.keyAssignment(tag) {
            
            // This tag is already assinged to a key
            // Clear that assignment
            kstate.keyMap.clearKeyAssignment(oldKey)
        }
        
        kstate.keyMap.assign(kc, tag: tag )

        // Save now - don't wait for app losing focus
        changed()
        saveDocument()
    }
    
    
    func getKeyAssignment( for tag: SymbolTag, in mod: ModuleRec ) -> KeyCode? {
        
        /// ** Get Key Assignment **
        ///     tag is a local symbol in mfc
        
        if mod.isModZero {
            // Search for key with local sym tag
            return kstate.keyMap.keyAssignment(tag)
        }
        
        // Create a remote tag for symbols in mfc as seen from mod0
        let remTag = db.getRemoteSymbolTag( for: tag, to: mod )
        return kstate.keyMap.keyAssignment(remTag)
    }


}
