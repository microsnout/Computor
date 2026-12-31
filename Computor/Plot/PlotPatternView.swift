//
//  PlotPatternView.swift
//  Computor
//
//  Created by Barry Hall on 2026-12-31.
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
                    RichText( "Plot", size: .small, weight: .bold, defColor: Color("AuxHeaderText") )
                }
                
                Spacer()
                Text( "Plot Help Text" )
                Spacer()
            }
            .id( PlotType.none )
        }
        
    }
}

