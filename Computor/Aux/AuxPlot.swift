//
//  AuxPlot.swift
//  Computor
//
//  Created by Barry Hall on 2025-03-30.
//
import SwiftUI

enum PlotType {
    case none, vector2D, pointArray, multiPoint
}

struct PlotPattern {
    let type: PlotType
    let pattern: RegisterPattern
    
    init( _ type: PlotType, _ pattern: [RegisterSpec], where test: StateTest? = nil ) {
        self.type = type
        self.pattern = RegisterPattern( pattern, test )
    }
}


struct AuxPlotPatternView : View {
    
    @Environment(CalculatorModel.self) private var model

    static var plotPatternTable: [PlotPattern] = [
        
        PlotPattern(.vector2D,
                    [ .X(vector2DTypes) ]),
        
        PlotPattern(.multiPoint,
                    [ .X([.real], .matrix), .Y([.real], .matrix)], where: { $0.Xtv.rows == 1 && $0.Xtv.cols == $0.Ytv.cols && $0.Xtv.cols > 1 } ),
        
        PlotPattern(.pointArray,
                    [ .X(vector2DTypes, .matrix)], where: { $0.Xtv.cols > 1 } ),
        
    ]
    
    
    func matchPlotPattern() -> [PlotType] {
        
        var plotList = [PlotType]()
        
        for pat in AuxPlotPatternView.plotPatternTable {
            
            if model.state.patternMatch(pat.pattern) {
                plotList.append(pat.type)
            }
        }
        
        return plotList
    }
    
    
#if DEBUG
    func test( _ pt: PlotType ) {
        print( String( describing: pt))
    }
#endif

    
    var body: some View {
        
        // let _ = Self._printChanges()
        
        let plotList = matchPlotPattern()
        
        let plotType = plotList.isEmpty ? PlotType.none : plotList[0]

        // let _ = test(plotType)

        switch plotType {
            
        case .vector2D:
            PlotVectorView( tv: model.state.Xtv )
                .id( PlotType.vector2D )
            
        case .pointArray:
            PlotPointsView( tv: model.state.Xtv )
                .id( PlotType.pointArray )

        case .multiPoint:
            PlotMultiPointView( tvX: model.state.Xtv, tvY: model.state.Ytv )
                .id( PlotType.multiPoint )
            
        case .none:
            VStack {
                AuxHeaderView( theme: Theme.lightPurple ) {
                    RichText( "Plot", size: .small, weight: .bold, defaultColor: "AuxHeaderText" )
                }
                
                Spacer()
                Text( "Plot Help Text" )
                Spacer()
            }
            .id( PlotType.none )
        }
        
    }
}

// *********************************************


struct AuxPlotView: View {
    @Environment(CalculatorModel.self) private var model
    
    var body: some View {
        
        Group {
            if let pRec = model.aux.plotRec {
                
                Group {
                    if let xTag = pRec.vsTag {
                        
                        let yTag = pRec.symTag
                        
                        if let xMem = model.getMemory(xTag),
                           let yMem = model.getMemory(yTag) {
                            
                            // Two tags provided, plot yTag vs xTag
                            PlotMultiPointView( tvX: xMem.tv, tvY: yMem.tv )
                        }

                    }
                    else {
                        let xyTag = pRec.symTag
                        
                        // Only one tag provided, xyTag contains points
                        if let xyMem = model.getMemory(xyTag) {
                            
                            if xyMem.tv.isSimple {
                                
                                // Memory contains a single point or complex value
                                PlotVectorView( tv: xyMem.tv )
                            }
                            else {
                                // Memory contains an array of points
                                PlotPointsView( tv: xyMem.tv )
                            }
                            
                        }
                    }
                }
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            }
            else {
                // No plot selected, display list
                // List of all available plots
                PlotListView()
                    .transition(.asymmetric(insertion: .move(edge: .leading), removal: .move(edge: .trailing)))
            }
        }
        .onChange( of: model.aux.plotTag ) { oldValue, newValue in
            // Force saving of document to persist this value
            model.changed()
        }
    }
}


struct PlotListView: View {
    @Environment(CalculatorModel.self) private var model
    
    @State private var deleteDialog = false
    
    @State private var plotEditSheet: Bool = false

    @State private var dialogRec: PlotRec? = nil
    
    @State var isEditing: Bool = false

    
    var body: some View {
        @Bindable var bindableModel = model

        VStack {
            AuxHeaderView( theme: Theme.lightPurple ) {
                HStack {
                    Spacer()
                    RichText( "Plots", size: .small, weight: .bold, defaultColor: "AuxHeaderText" )
                    Spacer()
                    PlotItemListMenu( isEditing: $isEditing )
                }
            }
            
            if model.aux.macroMod.plotList.isEmpty {
                Spacer()
                VStack {
                    // Placeholder for empty macro list
                    Text("Plot Definitionst")
                        .foregroundColor(/*@START_MENU_TOKEN@*/.blue/*@END_MENU_TOKEN@*/)
                }
                Spacer()
            }
            else {
                
                AuxItemList<PlotRec>(  items: $bindableModel.activeFile.plotTable, isEditing: $isEditing, controls: { item,model in [.plot] } ) { cntl, item, model in
                    
                    if let pr = item as? PlotRec {
                        
                        switch cntl {
                            
                        case .select, .plot:
                            withAnimation {
                                // Switch to selected plot
                                model.aux.plotRec = pr
                            }

                        case .delete:
                            deleteDialog = true
                            dialogRec = pr

                        default:
                            break
                        }
                    }
                }
                .confirmationDialog("Confirm Deletion", isPresented: $deleteDialog, presenting: dialogRec) { pr in
                    
                    Button("Delete", role: .destructive) {
                        model.activeModule.deletePlot( pr.symTag )
                        dialogRec = nil
                    }
                    
                    Button("Cancel", role: .cancel) {
                        // User cancelled, do nothing
                        dialogRec = nil
                    }
                }
            }
        }
    }
}


struct PlotItemListMenu: View {
    @Environment(CalculatorModel.self) private var model
    
    @State private var plotEditSheet: Bool = false
    @State private var dividerSheet: Bool = false
    
    @Binding var isEditing: Bool
    
    var body: some View {
        
        if isEditing {
            
            Button( action: { withAnimation { isEditing = false } }) {
                RichText( "Done", size: .small, weight: .bold, defaultColor: "BlackText" )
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
                        
                        let pr = PlotRec( symTag: yTag, vsTag: xTag, caption: caption )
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
                        
                        let pr = PlotRec( symTag: SymbolTag.Divider, caption: newCaption )
                        model.activeModule.addPlot(pr)

                        model.changed()
                        model.saveDocument()
                    }
                }
            }
        }
    }
}


typealias PlotSheetContinuationClosure = ( _ tag: SymbolTag, _ xTag: SymbolTag?, _ str: String ) -> Void


struct PlotEditSheet: View {
    
    @Environment(\.dismiss) var dismiss
    
    @State var mTag: SymbolTag = SymbolTag.Null
    @State var xTag: SymbolTag? = nil
    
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
                    RichText( "Done", size: .large, weight: .bold, design: .default, defaultColor: "WhiteText")
                }
            }
            .padding( [.top], 5 )
            
            // Memory tag selector
            SheetCollapsibleView( code: 1, label: "={Y-Axis: }\(mTag.getRichText())", drop: $dropCode ) {
                
                let tagGroupList: [SymbolTagGroup] = [ SymbolTagGroup( label: "Memories:", itemList: model.state.memoryList) ]
                
                SelectSymbolPopup( tagGroupList: tagGroupList, title: "Select Macro", sscc: { tag in mTag = tag } ) { }
            }
            
            // Memory tag selector
            SheetCollapsibleView( code: 2, label: "={X-Axis: }\(xTag?.getRichText() ?? "")", drop: $dropCode ) {
                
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
