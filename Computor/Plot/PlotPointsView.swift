//
//  AuxPlotPoints.swift
//  Computor
//
//  Created by Barry Hall on 2025-03-06.
//
import SwiftUI


struct PlotPointsView: View {
    @Environment(CalculatorModel.self) private var model

    var tv: TaggedValue

    func getRange( _ tv: TaggedValue ) -> (Double, Double, Double, Double, Bool) {
        
        guard tv.isMatrix && tv.rows == 1 && tv.cols > 1 && vector2DTypes.contains(tv.vtp) else {
            return (0.0, 0.0, 0.0, 0.0, false)
        }
        
        let n = tv.cols
        
        var (xMin, yMin) = tv.getVector( r: 1, c: 1)
        var (xMax, yMax) = (xMin, yMin)
        
        for c in 2...n {
            let (x, y) = tv.getVector( c: c)
            xMin = min(x, xMin)
            yMin = min(y, yMin)
            xMax = max(x, xMax)
            yMax = max(y, yMax)
        }
        
        return (xMin, yMin, xMax, yMax, true)
    }
    
    
    func plotableValue( _ tv: TaggedValue ) -> Bool {
        
        // Require a row matrix of vector types or complex
        tv.isMatrix && tv.rows == 1 && tv.cols > 1 && vector2DTypes.contains(tv.vtp)
    }
    

    var body: some View {
        let (xMin, yMin, xMax, yMax, dataValid) = getRange(tv)
        
        if !dataValid {
            // We have been accessed with invalid state
            VStack {
                AuxHeaderView( theme: Theme.lightPurple ) {
                    HStack {
                        // Back to Memory List
                        Image( systemName: Const.Icon.chevronLeft)
                            .padding( [.leading], 10 )
                            .foregroundColor( Color.black )
                            .onTapGesture {
                                withAnimation {
                                    model.aux.plotRec = nil
                                }
                            }
                        
                        Spacer()
                        RichText( "Vector Plot", size: .small, weight: .bold, defColor: Color("AuxHeaderText") )
                        Spacer()

                        // BUTTON - New memory creation button
                        Image( systemName: model.aux.expanded ? Const.Icon.shrink : Const.Icon.expand )
                            .foregroundColor( Color("AuxHeaderText") )
                            .padding( [.trailing], 5 )
                            .onTapGesture {
                                withAnimation {
                                    model.aux.expanded.toggle()
                                }
                            }
                    }
                }
                
                Spacer()
                RichText( "Invalid Data", size: .small, weight: .bold, defColor: Color("AuxHeaderText") )
                Spacer()
            }
        }
        else {
            VStack {
                AuxHeaderView( theme: Theme.lightPurple ) {
                    HStack {
                        // Back to Memory List
                        Image( systemName: Const.Icon.chevronLeft)
                            .padding( [.leading], 10 )
                            .foregroundColor( Color.black )
                            .onTapGesture {
                                withAnimation {
                                    model.aux.plotRec = nil
                                }
                            }
                        
                        Spacer()
                        RichText( "Vector Plot", size: .small, weight: .bold, defColor: Color("AuxHeaderText") )
                        Spacer()
                    }
                }
                
                if !plotableValue(tv) {
                    
                    Spacer()
                    Text( "Require a matrix" )
                    Spacer()
                }
                else {
                    Canvas { context, size in
                        
                        // Entire viewport of the Canvas
                        let viewRect = CGRect( origin: CGPoint.zero, size: size )
                        
                        // Confine our plot to this area
                        let plotRect = viewRect.insetTo( fraction: 0.95 )
                        
                        context.withWindowContext( plotRect, within: viewRect ) { ctx, winRect in
                            
                            // Width and Height of plot window
                            let (wW, hW) = (winRect.width, winRect.height)
                            
                            let (xRange, yRange) = (xMax - xMin, yMax - yMin)
                            
                            // Scale factor for x and y within plot
                            var sxy = 0.75
                            
                            if hW/wW > abs(yRange)/abs(xRange) {
                                // Plot will terminate at X extent
                                sxy *= wW/abs(xRange)
                            }
                            else {
                                // Plot will terminate at Y extent
                                sxy *= hW/abs(yRange)
                            }
                            
                            // Compute origin point
                            let (xO, yO) = ( xRange/2 + xMin, yRange/2 + yMin )
                            
                            // Origin in window space
                            let (xWO, yWO) = ( wW/2 - xO*sxy, hW/2 - yO*sxy)
                            
                            // Find axis co-ordinates and origin point
                            let (xFrom, xTo) = ( CGPoint( x: 0, y: yWO), CGPoint( x: wW - 10, y: yWO) )
                            let (yFrom, yTo) = ( CGPoint( x: xWO, y: 0), CGPoint( x: xWO, y: hW - 10) )
                            
                            // X Axis
                            ctx.arrow( from: xFrom, to: xTo )
                            
                            // Y Axis
                            ctx.arrow( from: yFrom, to: yTo )
                            
                            // Axis Labels
                            let font = Font.custom("Times New Roman", size: 16).italic().bold()
                            let ( xAxisStr, yAxisStr ) = tv.vtp == .complex ? ("Re", "Im") : ("X", "Y")
                            context.text( xAxisStr, font: font, color: .blue, at: CGPoint(x: xTo.x + 10, y: xTo.y), in: ctx )
                            context.text( yAxisStr, font: font, color: .blue, at: CGPoint(x: yTo.x, y: yTo.y + 10), in: ctx )
                            
                            // Shift context to origin
                            ctx.withTransform( dx: xWO, dy: yWO ) { ptx in
                                
                                let n = tv.cols
                                let (x1, y1) = tv.getVector( c: 1)
                                var points = [CGPoint( x: x1 * sxy, y: y1 * sxy )]
                                
                                for c in 2...n {
                                    let (x, y) = tv.getVector( c: c)
                                    points.append( CGPoint( x: x * sxy, y: y * sxy ) )
                                }
                                
                                // Plot lines
                                let ss = StrokeStyle( lineWidth: 2 )
                                ptx.multiline( points: points, with: .color(.blue), style: ss )
                            }
                        }
                    }
                    .padding(10)
                }
            }
        }
    }
}

