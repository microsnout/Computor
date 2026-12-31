//
//  AuxPlot.swift
//  Computor
//
//  Created by Barry Hall on 2025-03-30.
//
import SwiftUI


struct AuxPlotView: View {
    @Environment(CalculatorModel.self) private var model
    
    var body: some View {
        
        Group {
            if let pRec = model.aux.plotRec {
                
                Group {
                    let xTag = pRec.xTag
                    let yTag = pRec.yTag
                    
                    if let xMem = model.getMemory(xTag),
                       let yMem = model.getMemory(yTag) {
                        
                        // Two tags provided, plot yTag vs xTag
                        PlotMultiPointView( tvX: xMem.tv, tvY: yMem.tv )
                    }

//                    else {
//                        let xyTag = pRec.yTag
//                        
//                        // Only one tag provided, xyTag contains points
//                        if let xyMem = model.getMemory(xyTag) {
//                            
//                            if xyMem.tv.isSimple {
//                                
//                                // Memory contains a single point or complex value
//                                PlotVectorView( tv: xyMem.tv )
//                            }
//                            else {
//                                // Memory contains an array of points
//                                PlotPointsView( tv: xyMem.tv )
//                            }
//                            
//                        }
//                    }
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
        .onChange( of: model.aux.plotId ) { oldValue, newValue in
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
                    RichText( "Plots", size: .small, weight: .bold, defColor: Color("AuxHeaderText") )
                    Spacer()
                    PlotItemListMenu( isEditing: $isEditing )
                }
            }
            
            if model.aux.macroMod.plotList.isEmpty {
                Spacer()
                VStack {
                    // Placeholder for empty macro list
                    Text("Plot Definitions")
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
                        model.activeModule.deletePlot( pr.id )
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


