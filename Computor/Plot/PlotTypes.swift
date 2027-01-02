//
//  PlotTypes.swift
//  Computor
//
//  Created by Barry Hall on 2027-01-01.
//

import Foundation


enum PlotClass: String, Codable {
    case base
    case xy
    case regPat
    
    // Add future PlotRec subclasses here
}


@Observable
class PlotRec: ItemRec {
    
    var pclass: PlotClass { .base }
    
    let uuid: UUID
    
    override var id: String { uuid.uuidString }
    
    init( symTag: SymbolTag = SymbolTag(.null), caption: String? = nil) {
        self.uuid = UUID()
        
        super.init( tag: symTag, caption: caption )
    }
    
    override func getRichSymText() -> String {
        "\(self.symTag.getRichText())"
    }
    
    func getCaption() -> String {
        caption ?? Const.Placeholder.caption
    }
    
    override func getSecondLineText( _ model: CalculatorModel ) -> String {
        return ""
    }
    
    private enum CodingKeys: String, CodingKey {
        case uuid
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.uuid = try container.decode(UUID.self, forKey: .uuid)
        
        try super.init(from: decoder)
    }
    
    override func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode( uuid, forKey: .uuid)
        
        try super.encode(to: encoder)
    }
}


@Observable
class PlotRegPatternRec : PlotRec {
    
    override var pclass: PlotClass { .regPat }
    
    init() {
        
        super.init( symTag: SymbolTag.Null, caption: "Register x,y plot" )
    }
    
    override func getRichSymText() -> String {
        ""
    }
    
    override func getSecondLineText( _ model: CalculatorModel ) -> String {
        return ""
    }
    
    private enum CodingKeys: String, CodingKey {
        case reg
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        try super.init(from: decoder)
    }
    
    override func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try super.encode(to: encoder)
    }
}


@Observable
class PlotXYRec : PlotRec {
    
    override var pclass: PlotClass { .xy }
    
    var yTag: SymbolTag
    var xTag: SymbolTag
    
    init( symTag: SymbolTag = SymbolTag(.null), yTag: SymbolTag, xTag: SymbolTag, caption: String? = nil) {
        self.yTag = yTag
        self.xTag = xTag
        
        super.init( symTag: symTag, caption: caption )
    }
    
    override func getRichSymText() -> String {
        ""
    }
    
    override func getSecondLineText( _ model: CalculatorModel ) -> String {
        let vsSym = xTag.getRichText()
        return "ç{GrayText}ƒ{0.9}\u{1d4e8}-Axis: ç{BlackText}\(self.yTag.getRichText()) ç{GrayText}ƒ{0.9}\u{1d4e7}-Axis: ç{BlackText}\(vsSym)"
    }
    
    private enum CodingKeys: String, CodingKey {
        case yTag, xTag
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.yTag = try container.decode(SymbolTag.self, forKey: .yTag)
        self.xTag = try container.decode(SymbolTag.self, forKey: .xTag)
        
        try super.init(from: decoder)
    }
    
    override func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode( yTag, forKey: .yTag)
        try container.encode( xTag, forKey: .xTag)
        
        try super.encode(to: encoder)
    }
}


