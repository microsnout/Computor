//
//  KeyLayout.swift
//  Computor
//
//  Created by Barry Hall on 2025-03-02.
//
import SwiftUI


// ***************************************************
// Keypad Definitions

let ksNormal = KeySpec( width: 42, height: 35,
                        keyColor: "KeyColor", textColor: "KeyText")

let ksSoftkey = KeySpec( width: 42, height: 25,
                         keyColor: "KeyColor", textColor: "KeyText")

let ksSubFn = KeySpec( width: 48, height: 30,
                       keyColor: "Background", textColor: "PopText")

let ksSubpad = KeySpec( width: 42, height: 30,
                        keyColor: "Background", textColor: "PopText")

let ksUnits = KeySpec( width: 60, height: 25,
                       keyColor: "KeyColor", textColor: "KeyText")

let ksModalPop = KeySpec( width: 30, height: 30,
                          keyColor: "ModalKeyColor", textColor: "ModalKeyText")

let ksSheetPop = KeySpec( width: 30, height: 30,
                          keyColor: "SheetKeyColor", textColor: "blackFixed")

let ksModuleKey = KeySpec( width: 70, height: 30,
                          keyColor: "SheetKeyColor", textColor: "BlackText")

let psUnits = PadSpec (
    keySpec: ksUnits,
    cols: 5,
    keys: [ Key(.noop, "Angle"),
            Key(.noop, "Volume"),
            Key(.noop, "Length"),
            Key(.noop, "Speed"),
            Key(.noop, "User")
          ]
)

let psNumeric = PadSpec(
    keySpec: ksNormal,
    cols: 3,
    keys: [ Key(.d7, "ƒ{1.2}7"), Key(.d8, "ƒ{1.2}8"), Key(.d9, "ƒ{1.2}9"),
            Key(.d4, "ƒ{1.2}4"), Key(.d5, "ƒ{1.2}5"), Key(.d6, "ƒ{1.2}6"),
            Key(.d1, "ƒ{1.2}1"), Key(.d2, "ƒ{1.2}2"), Key(.d3, "ƒ{1.2}3"),
            Key(.d0, "ƒ{1.2}0"), Key(.dot, "ƒ{1.2}."),  Key(.chs, "ƒ{1.2}+/-")
          ]
)

let psEnter = PadSpec(
        keySpec: ksNormal,
        cols: 3,
        keys: [ Key(.enter, "Enter", size: 2), Key(.eex, "EE") ]
    )

let psOperations = PadSpec(
    keySpec: ksNormal,
    cols: 3,
    keys: [ Key(.divide, "ƒ{1.4}÷"),  Key(.factorial, "\u{1d48f}!"),  Key(.y2x, "y^{x}"),
            Key(.times,  "ƒ{1.4}×"),  Key(.deg, "ƒ{0.9}deg\u{00B0}"), Key(.inv, "1/x"),
            Key(.minus,  "ƒ{1.4}−"),  Key(.percent, "%"),             Key(.x2, "x^{2}"),
            Key(.plus,   "ƒ{1.4}+"),  Key(.xy, "ƒ{0.9}X\u{21c6}Y"),   Key(.sqrt, "\u{221a}x")
          ])

let psClear = PadSpec(
        keySpec: ksNormal,
        cols: 3,
        keys: [ Key(.backUndo, "ƒ{0.8}BACK/UNDO", size: 2), Key(.clearX, "ƒ{0.8}ClrX") ]
    )

let psSoftkeyL = PadSpec (
    keySpec: ksSoftkey,
    cols: 3,
    keys: [ Key(.F1),
            Key(.F2),
            Key(.F3)
          ]
)

let psSoftkeyR = PadSpec (
    keySpec: ksSoftkey,
    cols: 3,
    keys: [ Key(.F4),
            Key(.F5),
            Key(.F6)
          ]
)

let psUnitsL = PadSpec (
    keySpec: ksSoftkey,
    cols: 3,
    keys: [ Key(.U1),
            Key(.U2),
            Key(.U3),
          ]
)

let psUnitsR = PadSpec (
    keySpec: ksSoftkey,
    cols: 3,
    keys: [ Key(.U4),
            Key(.U5),
            Key(.U6),
          ]
)

let psFunctionsL = PadSpec(
        keySpec: ksSoftkey,
        cols: 3,
        keys: [ Key(.sin, "sin"),
                Key(.cos, "cos"),
                Key(.tan, "tan"),
            ]
    )

let psFunctionsR = PadSpec(
        keySpec: ksSoftkey,
        cols: 3,
        keys: [ Key(.log, "log"),
                Key(.tenExp, "10^{x}"),
                Key(.pi,  "ƒ{1.3}\u{1d6d1}")
            ]
    )

let psFunctions2L = PadSpec(
        keySpec: ksSoftkey,
        cols: 3,
        keys: [ Key(.lib,   "Lib"),
                Key(.stoX,  "ƒ{0.9}Sto"),
                Key(.rcl,  "ƒ{0.9}Rcl"),
            ]
    )

// ***

let psFunctions2R = PadSpec(
    keySpec: ksSoftkey,
    cols: 3,
    keys: [ Key(.zRe, "ƒ{0.8}Re( )"),
            Key(.seq, "ƒ{0.8}Seq"),
            Key(.noopBrace, "ç{GrayText}{ }"),
          ]
)

let psFunctions2Ro = PadSpec(
    keySpec: ksSoftkey,
    cols: 3,
    keys: [ Key(.zRe, "ƒ{0.8}Re( )"),
            Key(.seq, "ƒ{0.8}Seq"),
            Key(.openBrace, "{"),
          ]
)

let psFunctions2Rc = PadSpec(
        keySpec: ksSoftkey,
        cols: 3,
        keys: [ Key(.zRe, "ƒ{0.8}Re( )"),
                Key(.seq, "ƒ{0.8}Seq"),
                Key(.closeBrace, "}"),
            ]
    )

// ***

let psFormatL = PadSpec (
    keySpec: ksSoftkey,
    cols: 3,
    keys: [ Key(.fix, "fix"),
            Key(.sci, "sci"),
            Key(.multiValue, "\u{27e8}..\u{27e9}"),
        ],
    fontSize: 14.0
)

let psFormatR = PadSpec (
    keySpec: ksSoftkey,
    cols: 3,
    keys: [ Key(.matrix, "ƒ{0.8}={[ ]}"),
            Key(.fixL, "ƒ{0.8}.00\u{2190}"),
            Key(.fixR, "ƒ{0.8}.00\u{2192}"),
        ],
    fontSize: 14.0
)

func initKeyLayout() {
   
    // Extra Unit keys - not on submenus
    let _: [Key] = [
        
        Key(.mL,  "mL"),
        Key(.kg,  "kg"),
        Key(.hr,  "hr"),
        Key(.mi,  "mi"),
        Key(.km,  "km"),
        Key(.NM,  "NM"),
    ]
    
    SubPadSpec.define( .F0,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.clrFn, "Clear"),
                        Key(.recFn, "Rec"),
                        Key(.stopFn, "Stop"),
                        Key(.editFn, "Edit"),
                       ]
    )
    
    SubPadSpec.copySpec(from: .F0, list: [.F1, .F2, .F3, .F4, .F5, .F6])
    
    SubPadSpec.define( .sin,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.csc, "csc",    caption: "cosecant" ),
                        Key(.acsc, "acsc",  caption: "Inverse csc"),
                        Key(.asin, "asin",  caption: "Inverse sin" ),
                        Key(.sinh, "sinh",  caption: "Hyperbolic sin" ),
                        Key(.asinh, "asinh",caption: "Inverse sinh" ),
                       ],
                       caption: "Sin functions"
    )
    
    SubPadSpec.define( .cos,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.sec, "sec",    caption: "secant"),
                        Key(.asec, "asec",  caption: "Inverse secant"),
                        Key(.acos, "acos",  caption: "Inverse cos"),
                        Key(.cosh, "cosh",  caption: "Hyperbolic cos"),
                        Key(.acosh, "acosh",caption: "Inverse cosh"),
                       ],
                       caption: "Cos functions"
    )
    
    SubPadSpec.define( .tan,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.cot, "cot",    caption: "cotangent"),
                        Key(.acot, "acot",  caption: "Inverse cot"),
                        Key(.asin, "atan",  caption: "Inverse tan"),
                        Key(.tanh, "tanh",  caption: "Hyperbolic tan"),
                        Key(.atanh, "atanh",caption: "Inverse tanh"),
                        Key(.atan2, "atan2",caption: "atan y/x"),
                       ],
                       caption: "Tan functions"
    )
    
    SubPadSpec.define( .log,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.log,  "log"),
                        Key(.ln,   "ln"),
                        Key(.log2, "log_{2}"),
                        Key(.logY, "log_{y}x")
                       ]
    )

    SubPadSpec.define( .tenExp,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.tenExp, "10^{x}"),
                        Key(.eExp, "e^{x}"),
                        Key(.twoExp, "2^{x}"),
                        Key(.y2x, "y^{x}"),
                       ]
    )
    
    SubPadSpec.define( .xy,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.xy, "X\u{21c6}Y"),
                        Key(.xz, "X\u{21c6}Z"),
                        Key(.yz, "Y\u{21c6}Z"),
                       ]
    )

    SubPadSpec.define( .hr,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.us,  "\u{03BC}s",  caption: "Microseconds"),
                        Key(.ms,  "ms",         caption: "Milliseconds"),
                        Key(.second, "sec",     caption: "Seconds"),
                        Key(.min, "min",        caption: "Minutes"),
                        Key(.hr,  "hr",         caption: "Hours"),
                        Key(.day, "day",        caption: "Days"),
                        Key(.yr,  "a_{j}",      caption: "Julian Years"),
                        Key(.hms, "ƒ{0.8}HMSƒ{}", caption: "[Hours]h [Minutes]m [Seconds]s")
                       ],
                       caption: "Time"
    )

    SubPadSpec.define( .km,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.mm, "mm",      caption: "Millimeters"),
                        Key(.cm, "cm",      caption: "Centimeters"),
                        Key(.metre,  "m",   caption: "Meters"),
                        Key(.km, "km",      caption: "Kilometers"),
                       ],
                       caption: "Distance"
    )

    SubPadSpec.define( .mi,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.inch, "in",    caption: "Inches"),
                        Key(.ft, "ft",      caption: "Feet"),
                        Key(.yd,  "yd",     caption: "Yards"),
                        Key(.mi, "mi",      caption: "Miles"),
                        Key(.NM, "NM",      caption: "Nautical Miles")
                       ],
                       caption: "Distance"
    )

    SubPadSpec.define( .clearX,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.clearX,  "ƒ{0.8}ClrX",   caption: "Clear X"),
                        Key(.clearY,  "ƒ{0.8}ClrY",   caption: "Clear Y"),
                        Key(.clearZ,  "ƒ{0.8}ClrZ",   caption: "Clear Z"),
                        Key(.clearReg,"ƒ{0.8}CL Reg", caption: "Clear Registers"),
                       ],
                       caption: "Clear"
    )

    SubPadSpec.define( .deg,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.dm,   "dm",  caption: "Deg:Min"),
                        Key(.dms,  "dms", caption: "Deg:Min:Sec"),
                        Key(.rad,  "rad", caption: "Radians"),
                        Key(.minA, "min'", caption: ":Min:"),
                       ],
                       caption: "Angles"
    )

    SubPadSpec.define( .kg,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.mg,    "mg",   caption: "Milligrams"),
                        Key(.gram,  "g",    caption: "grams"),
                        Key(.kg,    "kg",   caption: "Kilograms"),
                        Key(.lb,    "lb",   caption: "Pounds"),
                        Key(.oz,    "oz",   caption: "Ounces"),
                        Key(.ton,   "ton",  caption: "Tons"),
                        Key(.tonne, "tn",   caption: "Metric Tonnes"),
                       ],
                       caption: "Mass"
    )

    SubPadSpec.define( .mL,
                       keySpec: ksSubpad,
                       keys: [
                        Key(.liter, "L",            caption: "Litres"),
                        Key(.floz,  "fl-oz",        caption: "Fluid Oz"),
                        Key(.cup,   "cup",          caption: "Cups"),
                        Key(.pint,  "pint",         caption: "Pints"),
                        Key(.quart, "quart",        caption: "Quarts"),
                        Key(.us_gal,"ƒ{0.9}US-gal", caption: "U.S. Gallons"),
                        Key(.gal,   "gal",          caption: "Imperial Gallons"),
                       ],
                       caption: "Volume"
    )
    
    SubPadSpec.define( .multiValue,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.spherical,  "ƒ{0.8}\u{27e8}\u{03c1}, \u{03b8}, \u{03c6}\u{27e9}ƒ{}", caption: "Spherical"),
                        Key(.polar,      "\u{27e8}\u{03c1}, ƒ{0.8}\u{03b8}ƒ{}\u{27e9}", caption: "Polar"),
                        Key(.complex,    "x ç{UnitText}+ç{} yç{UnitText}iç{}", caption: "Complex"),
                        Key(.vector,     "\u{27e8}x, y\u{27e9}", caption: "2D Vector"),
                        Key(.vector3D,   "ƒ{0.8}\u{27e8}x, y, z\u{27e9}ƒ{}", caption: "3D Vector"),
                        Key(.latlong,    "ƒ{0.7}lat lonƒ{}", caption: "Latitude, Longitude"),

                        // Eliminate rational numbers for now
                        // Key(.rationalV, "x / y"),
                       ],
                       caption: "Vector"
    )

    SubPadSpec.define( .seq,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.seq,    "ƒ{0.8}Seq",    caption: "ƒ{0.9}Seq x values from z by y" ),
                        Key(.range,  "ƒ{0.8}Range",  caption: "Range 1 to x" ),
                        Key(.mapX,   "ƒ{0.8}Map-x",  caption: "Map f(x)"   ),
                        Key(.mapXY,  "ƒ{0.8}Map-xy", caption: "Map f(x,y)" ),
                        Key(.reduce, "ƒ{0.8}Reduce", caption: "Reduce x"   ),
                       ],
                       caption: "Sequence Operations"
    )

    SubPadSpec.define( .matrix,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.reverseCols, "ƒ{0.8}={Rev[c]}", caption: "Reverse Columns"),
                        Key(.reverseRows, "ƒ{0.8}={Rev[r]}", caption: "Reverse Rows"),
                        Key(.addRow, "ƒ{0.8}+Row",   caption: "Add New Row"),
                        Key(.addCol, "ƒ{0.8}+Col",   caption: "Add New Col"),
                        Key(.transpose, "={[]}^{T}", caption: "Transpose"),
                        Key(.identity, "I_{N}",      caption: "Identity Matrix"),
                       ],
                       caption: "Matrix Operations"
    )

    SubPadSpec.define( .x2,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.x2, "x^{2}"),
                        Key(.x3, "x^{3}"),
                       ]
    )

    SubPadSpec.define( .d0,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.d000,    "000"),
                       ]
    )

    SubPadSpec.define( .lib,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.unit,    "ƒ{0.9}Unit"),
                       ]
    )

    SubPadSpec.define( .sqrt,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.sqrt,    "ƒ{1.2}\u{221a}ƒ{}x"),
                        Key(.root3,   "ƒ{1.2}\u{221b}ƒ{}x"),
                       ]
    )

    SubPadSpec.define( .zRe,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.zRe,  "ƒ{0.8}Re(x)",       caption: "Real(x)"),
                        Key(.zIm,  "ƒ{0.8}Im(x)",       caption: "Imaginary(x)"),
                        Key(.abs,  "|x|",               caption: "Abs(x)"),
                        Key(.zArg, "ƒ{0.9}Arg(x)",      caption: "Argument(x)"),
                        Key(.zConj,"ƒ{0.9}Conj(x)",   caption: "Conjugate(x)"),
                        Key(.zNorm,"ƒ{0.7}Norm(x)",     caption: "Normal(x)"),
                       ],
                       caption: "Complex Operations"
    )

    SubPadSpec.define( .times,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.dotProduct,   "X\u{0305} \u{22c5} Y\u{0305}"),
                        Key(.crossProduct, "X\u{0305} ƒ{1.5}\u{2a2f}ƒ{} Y\u{0305}"),
                       ]
    )

    SubPadSpec.define( .percent,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.minX,   "ƒ{0.9}min(x)",    caption: "Minimum"),
                        Key(.maxX,   "ƒ{0.9}max(x)",    caption: "Maximum"),
                        Key(.stdDev, "ƒ{1.2}\u{1d42c}", caption: "Standard Deviation"),
                        Key(.mean,   "ƒ{1.2}x\u{0305}", caption: "Mean"),
                        
                        Key(.deltaPercent, "\u{2206}%", caption: "Percent Difference x of y"),
                        Key(.totalPercent, "%T",        caption: "x Percent of Total y"),
                       ],
                       caption: "Percentage and Statistics"
    )

    SubPadSpec.define( .stoX,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.stoY,    "StoY"),
                        Key(.stoZ,    "StoZ"),
                       ]
    )
    
    SubPadSpec.define( .enter,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.roll, "R\u{2193}",  caption: "ƒ{0.9}Roll Down"),
                        Key(.comma, "ƒ{1.4}={,}",   caption: "Value Separator"),
                        Key(.lastx, "LSTx",      caption: "Last \u{1d499}"),
                       ],
                       caption: "Stack Op"
    )

    SubPadSpec.define( .pi,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.pi2,  "ƒ{1.3}\u{1d6d1}ƒ{}/2",  caption: "Pi/2  90\u{00b0}"),
                        Key(.pi3,  "ƒ{1.3}\u{1d6d1}ƒ{}/3",  caption: "Pi/3  60\u{00b0}"),
                        Key(.pi4,  "ƒ{1.3}\u{1d6d1}ƒ{}/4",  caption: "Pi/4  45\u{00b0}"),
                        Key(.pi6,  "ƒ{1.3}\u{1d6d1}ƒ{}/6",  caption: "Pi/6  30\u{00b0}"),
                        Key(.phi, "ƒ{1.2}\u{1d6d7}",  caption: "Golden Ratio"),
                        Key(.e, "ƒ{1.3}\u{1d486}",  caption: "Euler Number"),
                       ],
                       caption: "Constants"
    )

    SubPadSpec.define( .factorial,
                       keySpec: ksSubFn,
                       keys: [
                        Key(.floor,  "\u{230a}\u{230b}",  caption: "floor(\u{1d499})" ),
                        Key(.ceiling, "\u{2308}\u{2309}",  caption: "ceiling(\u{1d499})" ),
                        Key(.round, "round",  caption: "round(\u{1d499})" ),
                        Key(.sign, "sign",  caption: "sign(\u{1d499})" ),
                        Key(.gcd, "GCD", caption: "Greatest Common Divisor" ),
                        Key(.lcm, "LCM", caption: "Least Common Multiple" ),
                       ],
                       caption: "Integer Functions"
    )

    // Modal subpad definitions
    // Used to popup keypad for Sto, Rcl
    Key.defineModalKey( .stoX, .globalMemory )
    Key.defineModalKey( .stoY, .globalMemory )
    Key.defineModalKey( .stoZ, .globalMemory )
    Key.defineModalKey( .rcl,  .globalMemory )
    Key.defineModalKey( .lib,  .selectMacro  )
}


let psAlpha =
PadSpec(
    keySpec: ksSheetPop,
    cols: 6,
    keys: [
        Key(.A, "A"), Key(.B, "B"), Key(.C, "C"), Key(.D, "D"), Key(.E, "E"), Key(.F, "F"),
        Key(.G, "G"), Key(.H, "H"), Key(.I, "I"), Key(.J, "J"), Key(.K, "K"), Key(.L, "L"),
        Key(.M, "M"), Key(.N, "N"), Key(.O, "O"), Key(.P, "P"), Key(.Q, "Q"), Key(.R, "R"),
        Key(.S, "S"), Key(.T, "T"), Key(.U, "U"), Key(.V, "V"), Key(.W, "W"), Key(.X, "X"),
        Key(.Y, "Y"), Key(.Z, "Z"),
    ],
    caption: "Alpha Upper"
)


let psAlphaLower =
    PadSpec(
        keySpec: ksSheetPop,
        cols: 6,
        keys: [
            Key(.a, "a"), Key(.b, "b"), Key(.c, "c"), Key(.d, "d"), Key(.e, "e"), Key(.f, "f"),
            Key(.g, "g"), Key(.h, "h"), Key(.i, "i"), Key(.j, "j"), Key(.k, "k"), Key(.l, "l"),
            Key(.m, "m"), Key(.n, "n"), Key(.o, "o"), Key(.p, "p"), Key(.q, "q"), Key(.r, "r"),
            Key(.s, "s"), Key(.t, "t"), Key(.u, "u"), Key(.v, "v"), Key(.w, "w"), Key(.x, "x"),
            Key(.y, "y"), Key(.z, "z"),
        ],
        caption: "Alpha Lower"
)

let psGreek =
PadSpec(
    keySpec: ksSheetPop,
    cols: 6,
    keys: [
        Key(.alpha,   "\u{03b1}"), Key(.beta,    "\u{03b2}"), Key(.gamma,   "\u{03b3}"), Key(.delta,   "\u{03b4}"), Key(.epsilon, "\u{03b5}"), Key(.zeta,    "\u{03b6}"),
        Key(.eta,     "\u{03b7}"), Key(.theta,   "\u{03b8}"), Key(.iota,    "\u{03b9}"), Key(.kappa,   "\u{03ba}"), Key(.lambda,  "\u{03bb}"), Key(.mu,      "\u{03bc}"),
        Key(.nu,      "\u{03bd}"), Key(.xi,      "\u{03be}"), Key(.omicron, "\u{03bf}"), Key(.pi,      "\u{03c0}"), Key(.rho,     "\u{03c1}"), Key(.sigma,   "\u{03c3}"),
        Key(.tau,     "\u{03c4}"), Key(.upsilon, "\u{03c5}"), Key(.phi,     "\u{03c6}"), Key(.chi,     "\u{03c7}"), Key(.psi,     "\u{03c8}"), Key(.omega,   "\u{03c9}"),
        Key(.noop), Key(.noop),
    ],
    caption: "Greek"
)

let psScript =
    PadSpec(
        keySpec: ksSheetPop,
        cols: 6,
        keys: [
            Key(.scriptA, "\u{1D4D0}"), Key(.scriptB, "\u{1D4D1}"), Key(.scriptC, "\u{1D4D2}"), Key(.scriptD, "\u{1D4D3}"), Key(.scriptE, "\u{1D4D4}"), Key(.scriptF, "\u{1D4D5}"),
            Key(.scriptG, "\u{1D4D6}"), Key(.scriptH, "\u{1D4D7}"), Key(.scriptI, "\u{1D4D8}"), Key(.scriptJ, "\u{1D4D9}"), Key(.scriptK, "\u{1D4DA}"), Key(.scriptL, "\u{1D4DB}"),
            Key(.scriptM, "\u{1D4DC}"), Key(.scriptN, "\u{1D4DD}"), Key(.scriptO, "\u{1D4DE}"), Key(.scriptP, "\u{1D4DF}"), Key(.scriptQ, "\u{1D4E0}"), Key(.scriptR, "\u{1D4E1}"),
            Key(.scriptS, "\u{1D4E2}"), Key(.scriptT, "\u{1D4E3}"), Key(.scriptU, "\u{1D4E4}"), Key(.scriptV, "\u{1D4E5}"), Key(.scriptW, "\u{1D4E6}"), Key(.scriptX, "\u{1D4E7}"),
            Key(.scriptY, "\u{1D4E8}"), Key(.scriptZ, "\u{1D4E9}"),
        ],
        caption: "Script"
    )


let psDigits =
    PadSpec(
        keySpec: ksSheetPop,
        cols: 6,
        keys: [
            Key(.d1, "1"), Key(.d2, "2"), Key(.d3, "3"), Key(.d4, "4"), Key(.d5, "5"), Key(.d6, "6"),
            Key(.d7, "7"), Key(.d8, "8"), Key(.d9, "9"), Key(.d0, "0"), Key(.noop), Key(.noop),
            
            Key(.starSym,        KeyCode.extraSym[0] ),
            Key(.plusSym,        KeyCode.extraSym[1] ),
            Key(.primeSym,       KeyCode.extraSym[2] ),
            Key(.doublePrimeSym, KeyCode.extraSym[3] ),
            Key(.fullStopSym,    KeyCode.extraSym[4] ),
            Key(.percentSym,     KeyCode.extraSym[5] ),
            Key(.hashSym,        KeyCode.extraSym[6] ),
            Key(.funcSym,        KeyCode.extraSym[7] ),
            Key(.deltaSym,       KeyCode.extraSym[8] ),
            Key(.nablaSym,       KeyCode.extraSym[9] ),
            Key(.sumSym,         KeyCode.extraSym[10] ),
            Key(.integralSym,    KeyCode.extraSym[11] ),
            
            Key(.noop), Key(.noop),
        ],
        caption: "Memory"
    )

// ******************

let psFnUn =
PadSpec(
    keySpec: ksSheetPop,
    cols: 6,
    keys: [
        Key(.F1), Key(.F2), Key(.F3), Key(.F4), Key(.F5), Key(.F6),
        Key(.U1), Key(.U2), Key(.U3), Key(.U4), Key(.U5), Key(.U6),
    ],
    caption: "Fn Keys"
)

