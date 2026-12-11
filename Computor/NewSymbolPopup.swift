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
    var symN = 0
    var superPt = 0
    var subPt = 0
    var symArray: [KeyCode] = []
    var symAvailable: Bool = false
}


struct NewSymbolPopup: View, KeyPressHandler {
    
    @Environment(CalculatorModel.self) var model
    @Environment(KeyData.self) var keyData
    
    @State private var state = NewSymbolState()
    
    // Can be 0 2 or 3, only one can be non-zero
    
    // Pre-existing symbol can be provided
    var tag: SymbolTag = SymbolTag.Null
    var modCode: Int   = 0
    
    var radius = 10.0
    var frameWidth = 0.0
    
    var scc: SymbolContinuationClosure
    
    enum CharSet: Int {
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
        
        if state.symN < Const.Symbol.maxChars {
            let ch = event.kc.str
            state.symName.append(ch)
            state.symArray.append( event.kc )
            state.symAvailable = isAvailable()
            state.symN += 1
        }
        return KeyPressResult.modalPopupContinue
    }
    
    
    func reset() {
        // Clear symbol name
        state.subPt = 0
        state.superPt = 0
        state.symN = 0
        state.symName = ""
        state.symArray = []
        state.symAvailable = false
    }
    
    
    func isAvailable() -> Bool {
        
        if state.symArray.isEmpty {
            return false
        }
        
        let newTag = SymbolTag( state.symArray, subPt: state.subPt, superPt: state.superPt, mod: modCode )
        
        if newTag == self.tag {
            // No change - original tag is available
            return true
        }
        
        if modCode == SymbolTag.globalMemMod {
            
            if let _ = model.getMemory(newTag) {
                // Memory already exists with this tag
                return false
            }
        }
        else if let _ = model.getLocalMacro(newTag) {
            // Macro already exists with this tag
            return false
        }
        
        // Tag is available
        return true
    }
    
    
    let dashStr: [String] = [
        "------", "-----", "----", "---", "--", "-", ""
    ]
    
    
    func getSymbolText() -> String {
        
        if state.symN == 0 {
            // Placeholder text
            return "ƒ{2.0}ç{GrayText}\(dashStr[0])ç{}"
        }
        
        if state.symN == 1 || (state.subPt == 0 && state.superPt == 0) {
            // No sub or superscripts
            return "ƒ{2.0}\(state.symName)ç{GrayText}\(dashStr[state.symN])ç{}"
        }
        
        let symA = Array(state.symName)
        
        if state.symN == 2 {
            assert( (state.subPt*state.superPt == 0) && (state.subPt+state.superPt == 2) )
            
            let op = state.subPt > 0 ? "_" : "^"
            
            return "ƒ{2.0}\(symA[0])\(op){\(symA[1])}ç{GrayText}\(op){\(dashStr[state.symN])}ç{}"
        }
        
        // symN is 4...6
        assert( (state.subPt*state.superPt == 0) && (state.subPt+state.superPt >= 2) )
        assert( state.symN <= Const.Symbol.maxChars )
        
        let op = state.subPt > 0 ? "_" : "^"
        let pt = state.subPt + state.superPt
        
        var str = "\(symA[0])"
        var x = 1
        
        while x < pt-1 {
            
            str += String(symA[x])
            x += 1
        }
        
        str += "\(op){"
        
        while x < state.symN {
            
            str += String(symA[x])
            x += 1
        }
        str += "}"
        return "ƒ{2.0}\(str)ç{GrayText}\(op){\(dashStr[state.symN])}ç{}"
    }
    
    var body: some View {
        
        let symText = (state.symN == 0 || state.symAvailable) ? getSymbolText() : "\(getSymbolText()) ƒ{0.8}[Not available]"
        
        VStack( alignment: .center ) {
            RichText( symText, size: .normal, defaultColor: "BlackText").padding( [.top], 20 )
            
            KeypadView( padSpec: padList[state.charSet.rawValue], keyPressHandler: self )
                .padding( [.leading, .trailing, .bottom] )
            
            HStack {
                Button( "", systemImage: "arrowshape.left.arrowshape.right" ) {
                    state.charSet = state.charSet.nextSet
                }
                
                HStack {
                    ForEach ( setList, id: \.self ) { cs in
                        Text( setLabels[cs.rawValue] )
                            .if ( cs == state.charSet ) { txt in
                                // Add border around selected char set
                                txt.overlay(
                                    RoundedRectangle( cornerRadius: 5).inset(by: -1).stroke(.blue, lineWidth: 1) )
                            }
                    }
                }
            }.padding( [.bottom], 12)
            
            HStack( spacing: 20 ) {
                
                // CLEAR X
                Button( action: {
                    reset()
                })
                {
                    Image( systemName: "clear" )
                }
                .disabled( state.symN == 0 )
                
                // SUBSCRIPT DOWN
                Button( action: {
                    if state.symN >= 2 && state.subPt == 0 {
                        
                        if state.superPt != 0 {
                            // Return to flat text
                            state.superPt = 0
                        }
                        else {
                            // Add subscript point
                            state.subPt = state.symN
                        }
                        state.symAvailable = isAvailable()
                    }
                })
                {
                    Image( systemName: "arrowshape.down" )
                }
                .disabled( state.symN < 2 || state.subPt > 0 )
                
                // SUPERSCRIPT UP
                Button( action: {
                    if state.symN >= 2 && state.superPt == 0 {
                        
                        if state.subPt != 0 {
                            // Return to flat text
                            state.subPt = 0
                        }
                        else {
                            // Add superscript point
                            state.superPt = state.symN
                        }
                        state.symAvailable = isAvailable()
                    }
                })
                {
                    Image( systemName: "arrowshape.up" )
                }
                .disabled( state.symN < 2 || state.superPt != 0 )
                
                // DELETE LEFT
                Button( action: {
                    if state.symN > 0 {
                        state.symN -= 1
                        state.symName.removeLast()
                        state.symArray.removeLast()
                        
                        if state.subPt+state.superPt > state.symN {
                            // BugFix
                            state.subPt = 0
                            state.superPt = 0
                        }
                        state.symAvailable = isAvailable()
                    }
                })
                {
                    Image( systemName: "delete.left" )
                }
                .disabled( state.symN == 0 )
                
                // OK  button, symbol selected
                Button( action: {
                    
                    if state.symN > 0 {
                        // Create symbol Tag
                        let tag = SymbolTag( state.symArray, subPt: state.subPt, superPt: state.superPt, mod: modCode )
                        
                        // Process tag in parent view
                        scc( tag )
                    }
                })
                {
                    Image( systemName: "checkmark.diamond.fill" )
                }
                .accentColor( Color.green )
                .disabled( !state.symAvailable || (state.subPt+state.superPt == 0) && (state.symName == "F1" || state.symName == "F2" || state.symName == "F3" || state.symName == "F4" || state.symName == "F5" || state.symName == "F6") )
                
            }.padding( [.bottom], 20)
        }
        .frame( maxWidth: .infinity )
        .accentColor( .black )
        .background() {
            
            Color( "SuperLightGray")
                .cornerRadius(radius)
                .border(Color("Frame"), width: frameWidth)
                .padding( [.leading, .trailing], 20 )
                .padding( [.top, .bottom], 5 )
        }
        .onAppear() {
            // Initialize provided tag specs
            let (str, arr, subPt, superPt, _) = tag.getSymSpecs()
            self.state.symName = str
            self.state.symArray = arr
            self.state.subPt = subPt
            self.state.superPt = state.superPt
            self.state.symN = str.count
        }
        .onChange( of: state.symName, initial: true ) {
            state.symN = state.symName.count
            
            if state.symN == 0 {
                // Back to zero chars, first can't be a digit
                state.charSet = NewSymbolPopup.CharSet.upper
            }
            
            if state.symN < 2 {
                // Reset subscript/superscript points if only one char
                state.superPt = 0
                state.subPt = 0
            }
        }
    }
}
