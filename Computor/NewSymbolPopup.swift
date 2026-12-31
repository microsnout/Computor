//
//  NewSymbolPopup.swift
//  Computor
//
//  Created by Barry Hall on 2026-01-01.
//

import SwiftUI


// *** SYMBOL EDIT POPUP ***

typealias SymbolContinuationClosure = ( _ symTag: SymbolTag ) -> Void


@Observable
class NewSymbolState {
    var charSet = NewSymbolPopup.CharSet.upper
    var symName = ""
    
    // Can be 0 2 or 3, only one can be non-zero
    var superPt = 0
    var subPt = 0
    
    var symArray: [KeyCode] = []
    
    // Context needed for availability checks
    var model: CalculatorModel?
    var modCode: Int = 0
    
    private var _originalTag: SymbolTag = .Null
    
    var originalTag: SymbolTag {
        get { _originalTag }
        set {
            _originalTag = newValue
            
            // Initialize provided tag specs
            let (str, arr, sub, sup, mod) = _originalTag.getSymSpecs()
            symName = str
            symArray = arr
            subPt = sub
            superPt = sup
            modCode = mod
        }
    }
    
    // Computed properties
    var symN: Int { symArray.count }
    
    var currentTag: SymbolTag {
        SymbolTag(symArray, subPt: subPt, superPt: superPt, mod: modCode)
    }
    
    var isAvailable: Bool {
        guard symN > 0, let model else { return false }
        
        let newTag = currentTag
        
        if newTag == _originalTag {
            // The original unedited tag is always available
            return true
        }
        
        if modCode == SymbolTag.globalMemMod {
            // Check if there is already a global memory with this tag
            return model.getMemory(newTag) == nil
        }
        
        if modCode == SymbolTag.computedMemMod {
            // This tag is a computed memory, check if there is a macro with this tag
            return model.getLocalMacro(newTag) == nil
        }
        
        // Default to available
        return true
    }
    
    // isFn return true if symbol is F0..F9, which are reserverd for function keys
    var isFn: Bool { symN == 2 && superPt+subPt==0 && symArray[0] == KeyCode.F && symArray[1].isDigit }
    
    func append(_ kc: KeyCode) {
        // Add new symbol char if there is room
        guard symN < Const.Symbol.maxChars else { return }
        symName.append(kc.str)
        symArray.append(kc)
    }
    
    func deleteLast() {
        // Remove rightmost symbol char if there is one
        guard symN > 0 else { return }
        symName.removeLast()
        symArray.removeLast()
        
        if subPt + superPt > symN {
            // We have removed the sub or super scripted char, clear sub and super points
            subPt = 0
            superPt = 0
        }
    }
    
    func subscriptDown() {
        guard symN >= 2 && subPt == 0 else { return }
        
        if superPt != 0 {
            // Return to No sub or super
            superPt = 0
        } else {
            // Mark subscript point
            subPt = symN
        }
    }
    
    func superscriptUp() {
        guard symN >= 2 && superPt == 0 else { return }
        
        if subPt != 0 {
            // Return to No sub or super
            subPt = 0
        } else {
            // Mark superscript point
            superPt = symN
        }
    }
    
    func reset() {
        // Clear symbol editor state
        subPt = 0
        superPt = 0
        symName = ""
        symArray = []
    }
    
    
    let dashStr: [String] = [
        "------", "-----", "----", "---", "--", "-", ""
    ]
    
    
    func getSymbolText() -> String {
        
        if symN == 0 {
            // Placeholder text
            return "ƒ{2.0}ç{GrayText}\(dashStr[0])ç{}"
        }
        
        if symN == 1 || subPt+superPt == 0 {
            // Single char or No sub or superscripts
            return "ƒ{2.0}\(symName)ç{GrayText}\(dashStr[symN])ç{}"
        }
        
        let symA = Array(symName)
        
        if symN == 2 {
            // One of these must be zero
            assert( (subPt*superPt == 0) && (subPt+superPt == 2) )
            
            // Subscript code is '_', superscript code is '^' for RichText
            let op = subPt > 0 ? "_" : "^"
            
            return "ƒ{2.0}\(symA[0])\(op){\(symA[1])}ç{GrayText}\(op){\(dashStr[symN])}ç{}"
        }
        
        // symN is 3...6
        assert( (subPt*superPt == 0) && (subPt+superPt >= 2) )
        assert( symN <= Const.Symbol.maxChars )
        
        let op = subPt > 0 ? "_" : "^"
        let pt = subPt + superPt
        
        var str = "\(symA[0])"
        var x = 1
        
        while x < pt-1 {
            
            str += String(symA[x])
            x += 1
        }
        
        str += "\(op){"
        
        while x < symN {
            
            str += String(symA[x])
            x += 1
        }
        str += "}"
        return "ƒ{2.0}\(str)ç{GrayText}\(op){\(dashStr[symN])}ç{}"
    }
    
    
    func getDisplayText() -> String {
        
        let text = getSymbolText()
        
        if isAvailable || symN == 0 {
            // An empty sym is not available but does not display 'Not Available'
            return text
        }
        
        // Mark symbol display as unavailable
        return "\(text) ƒ{0.8}[Not available]"
    }
}



struct NewSymbolPopup: View, KeyPressHandler {
    
    @Environment(CalculatorModel.self) var model
    @Environment(KeyData.self) var keyData
    
    @State private var state = NewSymbolState()
    
    // Pre-existing symbol can be provided for editing
    var tag: SymbolTag = SymbolTag.Null
    var modCode: Int   = 0
    
    var scc: SymbolContinuationClosure
    
    enum CharSet: Int {
        // All possible symbol characters in 5 groups
        // uppercase letters, lowercase letters, greek letters, script letters and digits plus special chars
        
        case upper = 0, lower, greek, script, digit
        
        var nextSet: CharSet {
            switch self {
            case .upper:    return .lower
            case .lower:    return .greek
            case .greek:    return .script
            case .script:   return .digit
            case .digit:    return .upper
            }
        }
    }
    
    let setList: [CharSet] = [.upper, .lower, .greek, .script, .digit]
    
    let padList: [PadSpec] = [psAlpha, psAlphaLower, psGreek, psScript, psDigits]
    
    let setLabels = ["ABC", "abc", "\u{03b1}\u{03b2}\u{03b3}", "\u{1D4D0}\u{1D4D1}\u{1D4D2}", "123"]
    
    func keyPress(_ event: KeyEvent ) -> KeyPressResult {
        
        // Append new keycode to symbol
        state.append(event.kc)
        return KeyPressResult.modalPopupContinue
    }
    
    
    func update() {
        scc( state.isAvailable ? state.currentTag : SymbolTag.Null )
    }
    
    
    var body: some View {
        
        let symText = state.getDisplayText()
        
        VStack( alignment: .center ) {
            RichText( symText, size: .normal).padding( [.top], 20 )
            
            KeypadView( padSpec: padList[state.charSet.rawValue], keyPressHandler: self )
                .padding( [.leading, .trailing, .bottom] )
            
            HStack {
                Button( "", systemImage: "arrowshape.left.arrowshape.right" ) {
                    state.charSet = state.charSet.nextSet
                }
                
                HStack {
                    ForEach ( setList, id: \.self ) { cs in
                        Text( setLabels[cs.rawValue] ).foregroundColor(.black)
                            .if ( cs == state.charSet ) { txt in
                                // Add border around selected char set
                                txt.overlay(
                                    RoundedRectangle( cornerRadius: 5).inset(by: -1).stroke(.blue, lineWidth: 1) )
                            }
                    }
                }
            }.padding( [.bottom], 12)
            
            // Symbol Editing Control Buttons
            HStack( spacing: 20 ) {
                
                // CLEAR
                Button( action: { state.reset(); update() } )
                {
                    Image( systemName: "clear" )
                }
                .disabled( state.symN == 0 )
                
                // SUBSCRIPT DOWN
                Button( action: { state.subscriptDown(); update() } )
                {
                    Image( systemName: "arrowshape.down" )
                }
                .disabled( state.symN < 2 || state.subPt > 0 )
                
                // SUPERSCRIPT UP
                Button( action: { state.superscriptUp(); update() } )
                {
                    Image( systemName: "arrowshape.up" )
                }
                .disabled( state.symN < 2 || state.superPt != 0 )
                
                // DELETE LEFT
                Button( action: { state.deleteLast(); update() } )
                {
                    Image( systemName: "delete.left" )
                }
                .disabled( state.symN == 0 )
                
                // OK  button, symbol selected. Process tag in parent view
                Button( action: { scc( state.currentTag ) } )
                {
                    Image( systemName: "checkmark.diamond.fill" )
                }
                .accentColor( Color("mediumGreen") )
                .disabled( !state.isAvailable )
                
            }.padding( [.bottom], 20)
        }
        .frame( maxWidth: .infinity )
        .accentColor( Color.accentColor )
        .background() {
            
            Color( uiColor: .systemBackground )
                .cornerRadius(Const.UI.popupRadius)
                .border(Color("Frame"), width: Const.UI.popupFrameWidth)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color("Frame"), lineWidth: 1))
                // .padding( [.leading, .trailing], 20 )
                // .padding( [.top, .bottom], 5 )
        }
        .onAppear() {
            state.model = model
            state.originalTag = tag
            state.modCode = modCode
        }
        .onChange( of: state.symName, initial: true ) {
            
            if state.symN == 0 {
                // Back to zero chars, first can't be a digit
                state.charSet = NewSymbolPopup.CharSet.upper
            }
            
            if state.symN < 2 {
                // Reset subscript/superscript points if only one char
                state.superPt = 0
                state.subPt = 0
            }
            
            update()
        }
    }
}
