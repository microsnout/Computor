//
//  AuxMemoryDetailView.swift
//  Computor
//
//  Created by Barry Hall on 2025-02-28.
//
import SwiftUI


struct MemoryDetailView: View {
    @Environment(CalculatorModel.self) private var model

    @Binding var memRec: MemoryRec?
    
    @State private var renameSheet = false
    
    @State private var position: SymbolTag? = nil
    
    @State private var refreshView = false
    
    @State private var computedMem: Bool = false

    var body: some View {
        if let mr = model.aux.memRec {
            
            VStack {
                
                // HEADER
                AuxHeaderView( theme: Theme.lightBlue ) {
                    HStack {
                        
                        // Back to Memory List
                        Image( systemName: "chevron.left")
                            .padding( [.leading], 10 )
                            .foregroundColor( Color.black )
                            .onTapGesture {
                                withAnimation {
                                    model.aux.memRec = nil
                                }
                            }
                        
                        Spacer()
                        RichText( "Memory Detail", size: .small, weight: .bold, defColor: Color("AuxHeaderText") )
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
                
                if model.state.memory.isEmpty {
                    
                    // PLACEHOLDER VIEW
                    Text("Memory Detail")
                        .foregroundColor(/*@START_MENU_TOKEN@*/.blue/*@END_MENU_TOKEN@*/)
                }
                else {
                    // DETAIL VIEW
                    ScrollView(.vertical) {
                        LazyVStack {
                            
                            ForEach( model.state.memoryList ) { mr in
                                
                                let computed: Bool = mr.symTag.isComputedMemoryTag
                                let sym = computed ? "ç{AccentText}\(mr.symTag.getRichText())ç{}" : mr.symTag.getRichText()
                                let caption = mr.getCaption(model)
                                let (valueStr, _) = mr.tv.renderRichText()
                                
                                VStack {
                                    //  SYMBOL
                                    RichText("ƒ{1.5}\(sym)", size: .large, weight: .bold, design: .serif )
                                    
                                    // CAPTION
                                    RichText( "ƒ{1.2}\(caption)", size: .large, design: .serif, defColor: Color("UnitText") )
                                        .onTapGesture {
                                            renameSheet = true
                                        }
                                    
                                    TypedRegister( text: valueStr, size: .large ).padding( .leading, 0)
                                }
                                .id( mr.symTag )
                                .containerRelativeFrame(.vertical, count: 1, spacing: 0)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .scrollPosition( id: $position )
                    .onChange( of: position ) { oldRec, newRec in
                        
                        if let tag = newRec  {
                            print("Scrolling to \(tag)")
                            model.aux.macroTag = tag
                            
                            // This flag will allow disabling edit functions
                            computedMem = tag.isComputedMemoryTag
                        }
                    }
                    .onChange(of: memRec, initial: true) { _, newMemRec in
                        if let mr = newMemRec {
                            print("Scrolling to \(mr.symTag)")
                            withAnimation {
                                position = mr.symTag // Directly drives the scroll view
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Detail Memory Edit Controls
                HStack( spacing: 25 ) {
                    
                    Button( action: { model.memoryOp( key: .mPlus, tag: mr.symTag ) } ) {
                        // Memory Plus
                        Text( "M+" )
                    }
                    .disabled(computedMem)

                    Button( action: { model.memoryOp( key: .mMinus, tag: mr.symTag ) } ) {
                        // Memory Minus
                        Text( "M-" )
                    }
                    .disabled(computedMem)

                    Button( action: { model.memoryOp( key: .rclMem, tag: mr.symTag ) } ) {
                        // Recal memory to X
                        Image( systemName: "arrowshape.down" )
                    }
                    
                    Button( action: { model.memoryOp( key: .stoMem, tag: mr.symTag ) } ) {
                        // Store X to memory
                        Image( systemName: "arrowshape.up" )
                    }
                    .disabled(computedMem)

                    Button( action: { renameSheet = true } ) {
                        // Edit Memory details
                        Image( systemName: "square.and.pencil" )
                    }
                    .disabled(computedMem)
                }
                .frame( maxWidth: .infinity )
                .padding( [.bottom], 5 )
            }
            .padding( [.top], 0 )
            .padding( [.bottom], 10 )
            .onChange( of: mr ) { oldRec, newRec in
                position = newRec.symTag
            }
            
            // Edit Memory
            .sheet( isPresented: $renameSheet) {
                
                if let mr = model.aux.memRec {
                    
                    MemoryEditSheet( mTag: mr.symTag, caption: mr.caption ?? "" ) { newTag, newtxt in
                        
                        model.changeMemorySymbol( from: mr.symTag, to: newTag)
                        model.setMemoryCaption( of: newTag, to: newtxt.isEmpty ? nil : newtxt )
                        
                        refreshView.toggle()
                        
                        // Save changes to memory tag and caption immediately
                        model.changed()
                        model.saveDocument()
                    }
                    .presentationDetents([.fraction(0.9)])
                }
            }
        }
    }
}

