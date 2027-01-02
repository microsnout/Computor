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
                
                if let _ = pRec as? PlotRegPatternRec {
                    
                    PlotPatternView()
                }
                else if let pxy = pRec as? PlotXYRec {
                    
                    Group {
                        let xTag = pxy.xTag
                        let yTag = pxy.yTag
                        
                        if let xMem = model.getMemory(xTag),
                           let yMem = model.getMemory(yTag) {
                            
                            // Two tags provided, plot yTag vs xTag
                            PlotMultiPointView( tvX: xMem.tv, tvY: yMem.tv )
                        }
                    }
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                }
                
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
                            if let _ = pr as? PlotRegPatternRec {
                                // Don't allow deletion of the register pattern plot
                                // TODO: Find a way to disable or remove the trash can icon for this plot
                                break
                            }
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


