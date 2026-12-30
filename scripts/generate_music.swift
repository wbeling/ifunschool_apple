#!/usr/bin/env swift
import Foundation
import AppKit
import CoreGraphics

enum Clef {
    case treble
    case bass
}

enum Accidental {
    case sharp
    case flat
    case natural
    case doubleSharp
}

enum NoteValue {
    case whole
    case half
    case quarter
    case eighth
    case sixteenth
}

enum MusicRenderKind {
    case symbolClef(Clef, alto: Bool)
    case symbolAccidental(Accidental)
    case symbolNoteValue(NoteValue)
    case symbolRest(NoteValue)
    case symbolRepeat
    case symbolFermata
    case singleNote(clef: Clef, stepFromBottomLine: Int, accidental: Accidental?)
    case timeSignature(top: Int, bottom: Int)
    case dynamicMark(String)
    case keySignature(sharps: Int) // +1..+6 sharps, -1..-5 flats, 0 = none
    case interval(steps: [Int], accidentals: [Accidental?]) // steps from C4= -2 in treble
    case tempoMark(String, staccato: Bool)
    case chord(steps: [Int], accidentals: [Accidental?])
}

struct MusicSpec {
    let key: String
    let kind: MusicRenderKind
}

func allMusicSpecs() -> [MusicSpec] {
    var list: [MusicSpec] = []

    // Beginner (18): Symbols & note/rest values
    list.append(MusicSpec(key: "music_treble_clef", kind: .symbolClef(.treble, alto: false)))
    list.append(MusicSpec(key: "music_bass_clef", kind: .symbolClef(.bass, alto: false)))
    list.append(MusicSpec(key: "music_alto_clef", kind: .symbolClef(.treble, alto: true)))
    list.append(MusicSpec(key: "music_sharp", kind: .symbolAccidental(.sharp)))
    list.append(MusicSpec(key: "music_flat", kind: .symbolAccidental(.flat)))
    list.append(MusicSpec(key: "music_natural", kind: .symbolAccidental(.natural)))
    list.append(MusicSpec(key: "music_double_sharp", kind: .symbolAccidental(.doubleSharp)))
    list.append(MusicSpec(key: "music_whole_note", kind: .symbolNoteValue(.whole)))
    list.append(MusicSpec(key: "music_half_note", kind: .symbolNoteValue(.half)))
    list.append(MusicSpec(key: "music_quarter_note", kind: .symbolNoteValue(.quarter)))
    list.append(MusicSpec(key: "music_eighth_note", kind: .symbolNoteValue(.eighth)))
    list.append(MusicSpec(key: "music_sixteenth_note", kind: .symbolNoteValue(.sixteenth)))
    list.append(MusicSpec(key: "music_whole_rest", kind: .symbolRest(.whole)))
    list.append(MusicSpec(key: "music_half_rest", kind: .symbolRest(.half)))
    list.append(MusicSpec(key: "music_quarter_rest", kind: .symbolRest(.quarter)))
    list.append(MusicSpec(key: "music_eighth_rest", kind: .symbolRest(.eighth)))
    list.append(MusicSpec(key: "music_repeat_sign", kind: .symbolRepeat))
    list.append(MusicSpec(key: "music_fermata", kind: .symbolFermata))

    // Easy (18): Treble clef notes (E4 = 0, F4 = 1, G4 = 2, ... F5 = 8; C4 = -2, D4 = -1, G5 = 9, A5 = 10)
    list.append(MusicSpec(key: "music_t_c4", kind: .singleNote(clef: .treble, stepFromBottomLine: -2, accidental: nil)))
    list.append(MusicSpec(key: "music_t_d4", kind: .singleNote(clef: .treble, stepFromBottomLine: -1, accidental: nil)))
    list.append(MusicSpec(key: "music_t_e4", kind: .singleNote(clef: .treble, stepFromBottomLine: 0, accidental: nil)))
    list.append(MusicSpec(key: "music_t_f4", kind: .singleNote(clef: .treble, stepFromBottomLine: 1, accidental: nil)))
    list.append(MusicSpec(key: "music_t_g4", kind: .singleNote(clef: .treble, stepFromBottomLine: 2, accidental: nil)))
    list.append(MusicSpec(key: "music_t_a4", kind: .singleNote(clef: .treble, stepFromBottomLine: 3, accidental: nil)))
    list.append(MusicSpec(key: "music_t_b4", kind: .singleNote(clef: .treble, stepFromBottomLine: 4, accidental: nil)))
    list.append(MusicSpec(key: "music_t_c5", kind: .singleNote(clef: .treble, stepFromBottomLine: 5, accidental: nil)))
    list.append(MusicSpec(key: "music_t_d5", kind: .singleNote(clef: .treble, stepFromBottomLine: 6, accidental: nil)))
    list.append(MusicSpec(key: "music_t_e5", kind: .singleNote(clef: .treble, stepFromBottomLine: 7, accidental: nil)))
    list.append(MusicSpec(key: "music_t_f5", kind: .singleNote(clef: .treble, stepFromBottomLine: 8, accidental: nil)))
    list.append(MusicSpec(key: "music_t_g5", kind: .singleNote(clef: .treble, stepFromBottomLine: 9, accidental: nil)))
    list.append(MusicSpec(key: "music_t_a5", kind: .singleNote(clef: .treble, stepFromBottomLine: 10, accidental: nil)))
    list.append(MusicSpec(key: "music_t_fs4", kind: .singleNote(clef: .treble, stepFromBottomLine: 1, accidental: .sharp)))
    list.append(MusicSpec(key: "music_t_bb4", kind: .singleNote(clef: .treble, stepFromBottomLine: 4, accidental: .flat)))
    list.append(MusicSpec(key: "music_t_cs5", kind: .singleNote(clef: .treble, stepFromBottomLine: 5, accidental: .sharp)))
    list.append(MusicSpec(key: "music_t_eb5", kind: .singleNote(clef: .treble, stepFromBottomLine: 7, accidental: .flat)))
    list.append(MusicSpec(key: "music_t_fs5", kind: .singleNote(clef: .treble, stepFromBottomLine: 8, accidental: .sharp)))

    // Medium (18): Bass clef notes (G2 = 0, A2 = 1, B2 = 2, C3 = 3, D3 = 4, E3 = 5, F3 = 6, G3 = 7, A3 = 8, B3 = 9, C4 = 10) + Time Signatures + Dynamics
    list.append(MusicSpec(key: "music_b_g2", kind: .singleNote(clef: .bass, stepFromBottomLine: 0, accidental: nil)))
    list.append(MusicSpec(key: "music_b_a2", kind: .singleNote(clef: .bass, stepFromBottomLine: 1, accidental: nil)))
    list.append(MusicSpec(key: "music_b_b2", kind: .singleNote(clef: .bass, stepFromBottomLine: 2, accidental: nil)))
    list.append(MusicSpec(key: "music_b_c3", kind: .singleNote(clef: .bass, stepFromBottomLine: 3, accidental: nil)))
    list.append(MusicSpec(key: "music_b_d3", kind: .singleNote(clef: .bass, stepFromBottomLine: 4, accidental: nil)))
    list.append(MusicSpec(key: "music_b_e3", kind: .singleNote(clef: .bass, stepFromBottomLine: 5, accidental: nil)))
    list.append(MusicSpec(key: "music_b_f3", kind: .singleNote(clef: .bass, stepFromBottomLine: 6, accidental: nil)))
    list.append(MusicSpec(key: "music_b_g3", kind: .singleNote(clef: .bass, stepFromBottomLine: 7, accidental: nil)))
    list.append(MusicSpec(key: "music_b_a3", kind: .singleNote(clef: .bass, stepFromBottomLine: 8, accidental: nil)))
    list.append(MusicSpec(key: "music_b_c4", kind: .singleNote(clef: .bass, stepFromBottomLine: 10, accidental: nil)))
    list.append(MusicSpec(key: "music_ts_2_4", kind: .timeSignature(top: 2, bottom: 4)))
    list.append(MusicSpec(key: "music_ts_3_4", kind: .timeSignature(top: 3, bottom: 4)))
    list.append(MusicSpec(key: "music_ts_4_4", kind: .timeSignature(top: 4, bottom: 4)))
    list.append(MusicSpec(key: "music_ts_6_8", kind: .timeSignature(top: 6, bottom: 8)))
    list.append(MusicSpec(key: "music_dyn_pp", kind: .dynamicMark("pp")))
    list.append(MusicSpec(key: "music_dyn_p", kind: .dynamicMark("p")))
    list.append(MusicSpec(key: "music_dyn_mf", kind: .dynamicMark("mf")))
    list.append(MusicSpec(key: "music_dyn_ff", kind: .dynamicMark("ff")))

    // Hard (18): Key signatures (12) + Ledger line notes (6)
    list.append(MusicSpec(key: "music_ks_0", kind: .keySignature(sharps: 0)))
    list.append(MusicSpec(key: "music_ks_1s", kind: .keySignature(sharps: 1)))
    list.append(MusicSpec(key: "music_ks_2s", kind: .keySignature(sharps: 2)))
    list.append(MusicSpec(key: "music_ks_3s", kind: .keySignature(sharps: 3)))
    list.append(MusicSpec(key: "music_ks_4s", kind: .keySignature(sharps: 4)))
    list.append(MusicSpec(key: "music_ks_5s", kind: .keySignature(sharps: 5)))
    list.append(MusicSpec(key: "music_ks_6s", kind: .keySignature(sharps: 6)))
    list.append(MusicSpec(key: "music_ks_1f", kind: .keySignature(sharps: -1)))
    list.append(MusicSpec(key: "music_ks_2f", kind: .keySignature(sharps: -2)))
    list.append(MusicSpec(key: "music_ks_3f", kind: .keySignature(sharps: -3)))
    list.append(MusicSpec(key: "music_ks_4f", kind: .keySignature(sharps: -4)))
    list.append(MusicSpec(key: "music_ks_5f", kind: .keySignature(sharps: -5)))
    list.append(MusicSpec(key: "music_t_b5", kind: .singleNote(clef: .treble, stepFromBottomLine: 11, accidental: nil)))
    list.append(MusicSpec(key: "music_t_c6", kind: .singleNote(clef: .treble, stepFromBottomLine: 12, accidental: nil)))
    list.append(MusicSpec(key: "music_t_a3", kind: .singleNote(clef: .treble, stepFromBottomLine: -4, accidental: nil)))
    list.append(MusicSpec(key: "music_b_e2", kind: .singleNote(clef: .bass, stepFromBottomLine: -2, accidental: nil)))
    list.append(MusicSpec(key: "music_b_f2", kind: .singleNote(clef: .bass, stepFromBottomLine: -1, accidental: nil)))
    list.append(MusicSpec(key: "music_b_d4", kind: .singleNote(clef: .bass, stepFromBottomLine: 11, accidental: nil)))

    // Ultimate (18): 12 Intervals from C4 (step -2) + 6 Tempo/Articulation marks
    list.append(MusicSpec(key: "music_int_min2", kind: .interval(steps: [-2, -1], accidentals: [nil, .flat])))
    list.append(MusicSpec(key: "music_int_maj2", kind: .interval(steps: [-2, -1], accidentals: [nil, nil])))
    list.append(MusicSpec(key: "music_int_min3", kind: .interval(steps: [-2, 0], accidentals: [nil, .flat])))
    list.append(MusicSpec(key: "music_int_maj3", kind: .interval(steps: [-2, 0], accidentals: [nil, nil])))
    list.append(MusicSpec(key: "music_int_p4", kind: .interval(steps: [-2, 1], accidentals: [nil, nil])))
    list.append(MusicSpec(key: "music_int_tt", kind: .interval(steps: [-2, 1], accidentals: [nil, .sharp])))
    list.append(MusicSpec(key: "music_int_p5", kind: .interval(steps: [-2, 2], accidentals: [nil, nil])))
    list.append(MusicSpec(key: "music_int_min6", kind: .interval(steps: [-2, 3], accidentals: [nil, .flat])))
    list.append(MusicSpec(key: "music_int_maj6", kind: .interval(steps: [-2, 3], accidentals: [nil, nil])))
    list.append(MusicSpec(key: "music_int_min7", kind: .interval(steps: [-2, 4], accidentals: [nil, .flat])))
    list.append(MusicSpec(key: "music_int_maj7", kind: .interval(steps: [-2, 4], accidentals: [nil, nil])))
    list.append(MusicSpec(key: "music_int_p8", kind: .interval(steps: [-2, 5], accidentals: [nil, nil])))
    list.append(MusicSpec(key: "music_tempo_largo", kind: .tempoMark("Largo", staccato: false)))
    list.append(MusicSpec(key: "music_tempo_adagio", kind: .tempoMark("Adagio", staccato: false)))
    list.append(MusicSpec(key: "music_tempo_andante", kind: .tempoMark("Andante", staccato: false)))
    list.append(MusicSpec(key: "music_tempo_allegro", kind: .tempoMark("Allegro", staccato: false)))
    list.append(MusicSpec(key: "music_tempo_presto", kind: .tempoMark("Presto", staccato: false)))
    list.append(MusicSpec(key: "music_art_staccato", kind: .tempoMark("", staccato: true)))

    // Godlike (18): Triads & 7th chords on treble staff
    list.append(MusicSpec(key: "music_ch_cmaj", kind: .chord(steps: [-2, 0, 2], accidentals: [nil, nil, nil])))
    list.append(MusicSpec(key: "music_ch_cmin", kind: .chord(steps: [-2, 0, 2], accidentals: [nil, .flat, nil])))
    list.append(MusicSpec(key: "music_ch_cdim", kind: .chord(steps: [-2, 0, 2], accidentals: [nil, .flat, .flat])))
    list.append(MusicSpec(key: "music_ch_caug", kind: .chord(steps: [-2, 0, 2], accidentals: [nil, nil, .sharp])))
    list.append(MusicSpec(key: "music_ch_gmaj", kind: .chord(steps: [2, 4, 6], accidentals: [nil, nil, nil])))
    list.append(MusicSpec(key: "music_ch_gmin", kind: .chord(steps: [2, 4, 6], accidentals: [nil, .flat, nil])))
    list.append(MusicSpec(key: "music_ch_dmaj", kind: .chord(steps: [-1, 1, 3], accidentals: [nil, .sharp, nil])))
    list.append(MusicSpec(key: "music_ch_dmin", kind: .chord(steps: [-1, 1, 3], accidentals: [nil, nil, nil])))
    list.append(MusicSpec(key: "music_ch_fmaj", kind: .chord(steps: [1, 3, 5], accidentals: [nil, nil, nil])))
    list.append(MusicSpec(key: "music_ch_fmin", kind: .chord(steps: [1, 3, 5], accidentals: [nil, .flat, nil])))
    list.append(MusicSpec(key: "music_ch_amaj", kind: .chord(steps: [3, 5, 7], accidentals: [nil, .sharp, nil])))
    list.append(MusicSpec(key: "music_ch_amin", kind: .chord(steps: [3, 5, 7], accidentals: [nil, nil, nil])))
    list.append(MusicSpec(key: "music_ch_cmaj7", kind: .chord(steps: [-2, 0, 2, 4], accidentals: [nil, nil, nil, nil])))
    list.append(MusicSpec(key: "music_ch_c7", kind: .chord(steps: [-2, 0, 2, 4], accidentals: [nil, nil, nil, .flat])))
    list.append(MusicSpec(key: "music_ch_cmin7", kind: .chord(steps: [-2, 0, 2, 4], accidentals: [nil, .flat, nil, .flat])))
    list.append(MusicSpec(key: "music_ch_g7", kind: .chord(steps: [2, 4, 6, 8], accidentals: [nil, nil, nil, nil])))
    list.append(MusicSpec(key: "music_ch_fsdim", kind: .chord(steps: [1, 3, 5], accidentals: [.sharp, nil, nil])))
    list.append(MusicSpec(key: "music_ch_ebmaj", kind: .chord(steps: [0, 2, 4], accidentals: [.flat, nil, nil])))

    return list
}

let inkColor = NSColor(calibratedRed: 0.10, green: 0.12, blue: 0.18, alpha: 1.0)
let cardBgColor = NSColor(calibratedRed: 0.985, green: 0.985, blue: 0.995, alpha: 1.0)

func drawTextCentered(_ str: String, at center: CGPoint, font: NSFont, color: NSColor = inkColor) {
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
    let attr = NSAttributedString(string: str, attributes: attrs)
    let sz = attr.size()
    attr.draw(at: NSPoint(x: center.x - sz.width / 2.0, y: center.y - sz.height / 2.0))
}

func drawStaff(ctx: CGContext, left: CGFloat, right: CGFloat, bottomY: CGFloat, space: CGFloat) {
    ctx.setStrokeColor(inkColor.withAlphaComponent(0.78).cgColor)
    ctx.setLineWidth(max(1.5, space * 0.11))
    for i in 0..<5 {
        let y = bottomY + CGFloat(i) * space
        ctx.move(to: CGPoint(x: left, y: y))
        ctx.addLine(to: CGPoint(x: right, y: y))
    }
    ctx.strokePath()
}

func drawClef(_ clef: Clef, alto: Bool = false, ctx: CGContext, x: CGFloat, bottomY: CGFloat, space: CGFloat) {
    let appleFont = NSFont(name: "AppleSymbols", size: space * (clef == .treble ? 6.8 : 4.2))
        ?? NSFont.systemFont(ofSize: space * 5.0)
    if alto {
        // Classic C-clef: double vertical bars + two stacked C curves centered on middle line (line index 2)
        let midY = bottomY + 2.0 * space
        ctx.setFillColor(inkColor.cgColor)
        ctx.fill(CGRect(x: x - space * 0.9, y: bottomY, width: space * 0.28, height: space * 4.0))
        ctx.fill(CGRect(x: x - space * 0.45, y: bottomY, width: space * 0.12, height: space * 4.0))

        ctx.setStrokeColor(inkColor.cgColor)
        ctx.setLineWidth(space * 0.22)
        for sign: CGFloat in [-1.0, 1.0] {
            let cy = midY + sign * space
            ctx.addArc(center: CGPoint(x: x + space * 0.2, y: cy), radius: space * 0.72, startAngle: -.pi * 0.45, endAngle: .pi * 0.45, clockwise: false)
            ctx.strokePath()
            ctx.setFillColor(inkColor.cgColor)
            ctx.addArc(center: CGPoint(x: x + space * 0.3, y: cy + sign * space * 0.55), radius: space * 0.18, startAngle: 0, endAngle: .pi * 2, clockwise: false)
            ctx.fillPath()
        }
        return
    }
    if clef == .treble {
        drawTextCentered("\u{1D11E}", at: CGPoint(x: x, y: bottomY + space * 1.95), font: appleFont)
    } else {
        drawTextCentered("\u{1D122}", at: CGPoint(x: x, y: bottomY + space * 2.15), font: appleFont)
    }
}

func drawAccidentalGlyph(_ acc: Accidental, at center: CGPoint, fontSize: CGFloat, ctx: CGContext) {
    if acc == .doubleSharp {
        let r = fontSize * 0.22
        ctx.setStrokeColor(inkColor.cgColor)
        ctx.setLineWidth(max(2.0, fontSize * 0.08))
        ctx.move(to: CGPoint(x: center.x - r, y: center.y - r))
        ctx.addLine(to: CGPoint(x: center.x + r, y: center.y + r))
        ctx.move(to: CGPoint(x: center.x - r, y: center.y + r))
        ctx.addLine(to: CGPoint(x: center.x + r, y: center.y - r))
        ctx.strokePath()
        ctx.setFillColor(inkColor.cgColor)
        for dx in [-r, r] {
            for dy in [-r, r] {
                ctx.fill(CGRect(x: center.x + dx - r * 0.26, y: center.y + dy - r * 0.26, width: r * 0.52, height: r * 0.52))
            }
        }
        return
    }
    let sym: String = acc == .sharp ? "\u{266F}" : (acc == .flat ? "\u{266D}" : "\u{266E}")
    let font = NSFont(name: "AppleSymbols", size: fontSize) ?? NSFont.systemFont(ofSize: fontSize)
    drawTextCentered(sym, at: center, font: font)
}

func drawLedgerLines(ctx: CGContext, x: CGFloat, step: Int, bottomY: CGFloat, space: CGFloat) {
    let halfLen = space * 0.95
    ctx.setStrokeColor(inkColor.cgColor)
    ctx.setLineWidth(max(1.8, space * 0.12))
    if step <= -2 {
        var s = -2
        while s >= step {
            let y = bottomY + CGFloat(s) * (space / 2.0)
            ctx.move(to: CGPoint(x: x - halfLen, y: y))
            ctx.addLine(to: CGPoint(x: x + halfLen, y: y))
            s -= 2
        }
    }
    if step >= 10 {
        var s = 10
        while s <= step {
            let y = bottomY + CGFloat(s) * (space / 2.0)
            ctx.move(to: CGPoint(x: x - halfLen, y: y))
            ctx.addLine(to: CGPoint(x: x + halfLen, y: y))
            s += 2
        }
    }
    ctx.strokePath()
}

func drawNoteHead(ctx: CGContext, center: CGPoint, space: CGFloat, filled: Bool, tilt: Bool = true) {
    let rx = space * 0.66
    let ry = space * 0.46
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    if tilt { ctx.rotate(by: 0.35) }
    let rect = CGRect(x: -rx, y: -ry, width: rx * 2.0, height: ry * 2.0)
    if filled {
        ctx.setFillColor(inkColor.cgColor)
        ctx.fillEllipse(in: rect)
    } else {
        ctx.setFillColor(cardBgColor.cgColor)
        ctx.fillEllipse(in: rect)
        ctx.setStrokeColor(inkColor.cgColor)
        ctx.setLineWidth(max(2.0, space * 0.16))
        ctx.strokeEllipse(in: rect)
    }
    ctx.restoreGState()
}

func drawFlags(ctx: CGContext, stemTop: CGPoint, count: Int, space: CGFloat, stemUp: Bool) {
    ctx.setStrokeColor(inkColor.cgColor)
    ctx.setLineWidth(max(2.2, space * 0.18))
    ctx.setLineCap(.round)
    for i in 0..<count {
        let dy = stemUp ? -CGFloat(i) * space * 0.65 : CGFloat(i) * space * 0.65
        let start = CGPoint(x: stemTop.x, y: stemTop.y + dy)
        let cp1 = CGPoint(x: stemTop.x + space * 1.1, y: start.y + (stemUp ? -space * 0.55 : space * 0.55))
        let cp2 = CGPoint(x: stemTop.x + space * 1.0, y: start.y + (stemUp ? -space * 1.3 : space * 1.3))
        let end = CGPoint(x: stemTop.x + space * 0.45, y: start.y + (stemUp ? -space * 1.75 : space * 1.75))
        ctx.move(to: start)
        ctx.addCurve(to: end, control1: cp1, control2: cp2)
        ctx.strokePath()
    }
}

func renderMusic(spec: MusicSpec, width: Int, height: Int) -> Data? {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: width,
        pixelsHigh: height,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { return nil }

    NSGraphicsContext.saveGraphicsState()
    guard let nsCtx = NSGraphicsContext(bitmapImageRep: rep) else {
        NSGraphicsContext.restoreGraphicsState()
        return nil
    }
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext

    let w = CGFloat(width)
    let h = CGFloat(height)
    let cardRect = CGRect(x: w * 0.03, y: h * 0.04, width: w * 0.94, height: h * 0.92)
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: h * 0.09, cornerHeight: h * 0.09, transform: nil)
    ctx.setFillColor(cardBgColor.cgColor)
    ctx.addPath(cardPath)
    ctx.fillPath()
    ctx.setStrokeColor(NSColor(calibratedWhite: 0.80, alpha: 1.0).cgColor)
    ctx.setLineWidth(max(2.0, h * 0.012))
    ctx.addPath(cardPath)
    ctx.strokePath()

    let space = h * 0.10
    let bottomY = h * 0.5 - space * 2.0
    let staffLeft = w * 0.12
    let staffRight = w * 0.88

    switch spec.kind {
    case .symbolClef(let clef, let alto):
        drawStaff(ctx: ctx, left: staffLeft, right: staffRight, bottomY: bottomY, space: space)
        drawClef(clef, alto: alto, ctx: ctx, x: w * 0.50, bottomY: bottomY, space: space * 1.15)

    case .symbolAccidental(let acc):
        drawAccidentalGlyph(acc, at: CGPoint(x: w * 0.5, y: h * 0.5), fontSize: h * 0.52, ctx: ctx)

    case .symbolNoteValue(let val):
        let cx = w * 0.48
        let cy = h * 0.36
        let s = h * 0.12
        let filled = (val != .whole && val != .half)
        drawNoteHead(ctx: ctx, center: CGPoint(x: cx, y: val == .whole ? h * 0.5 : cy), space: s, filled: filled, tilt: val != .whole)
        if val != .whole {
            let stemX = cx + s * 0.58
            let stemTop = CGPoint(x: stemX, y: cy + s * 3.1)
            ctx.setStrokeColor(inkColor.cgColor)
            ctx.setLineWidth(max(2.5, s * 0.16))
            ctx.move(to: CGPoint(x: stemX, y: cy + s * 0.1))
            ctx.addLine(to: stemTop)
            ctx.strokePath()
            if val == .eighth {
                drawFlags(ctx: ctx, stemTop: stemTop, count: 1, space: s, stemUp: true)
            } else if val == .sixteenth {
                drawFlags(ctx: ctx, stemTop: stemTop, count: 2, space: s, stemUp: true)
            }
        }

    case .symbolRest(let val):
        if val == .whole || val == .half {
            drawStaff(ctx: ctx, left: w * 0.24, right: w * 0.76, bottomY: bottomY, space: space)
            ctx.setFillColor(inkColor.cgColor)
            let rw = space * 1.8
            let rh = space * 0.48
            if val == .whole {
                // Hangs DOWN from 4th line (index 3)
                ctx.fill(CGRect(x: w * 0.5 - rw / 2, y: bottomY + 3 * space - rh, width: rw, height: rh))
            } else {
                // Sits ON TOP of 3rd line (index 2)
                ctx.fill(CGRect(x: w * 0.5 - rw / 2, y: bottomY + 2 * space, width: rw, height: rh))
            }
        } else if val == .quarter {
            // Classic stylized Z + C hook quarter rest centered
            let cx = w * 0.5
            let s = h * 0.11
            ctx.setStrokeColor(inkColor.cgColor)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.setLineWidth(s * 0.42)
            ctx.move(to: CGPoint(x: cx - s * 0.4, y: h * 0.74))
            ctx.addLine(to: CGPoint(x: cx + s * 0.45, y: h * 0.58))
            ctx.addLine(to: CGPoint(x: cx - s * 0.42, y: h * 0.43))
            ctx.addLine(to: CGPoint(x: cx + s * 0.35, y: h * 0.29))
            ctx.strokePath()
            ctx.setLineWidth(s * 0.28)
            ctx.addArc(center: CGPoint(x: cx - s * 0.08, y: h * 0.24), radius: s * 0.45, startAngle: .pi * 0.4, endAngle: .pi * 1.45, clockwise: false)
            ctx.strokePath()
        } else {
            // Eighth rest
            let cx = w * 0.5
            let s = h * 0.11
            ctx.setFillColor(inkColor.cgColor)
            ctx.addArc(center: CGPoint(x: cx - s * 0.35, y: h * 0.62), radius: s * 0.36, startAngle: 0, endAngle: .pi * 2, clockwise: false)
            ctx.fillPath()
            ctx.setStrokeColor(inkColor.cgColor)
            ctx.setLineWidth(s * 0.26)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: cx - s * 0.35, y: h * 0.56))
            ctx.addQuadCurve(to: CGPoint(x: cx + s * 0.45, y: h * 0.66), control: CGPoint(x: cx + s * 0.1, y: h * 0.54))
            ctx.addLine(to: CGPoint(x: cx - s * 0.1, y: h * 0.26))
            ctx.strokePath()
        }

    case .symbolRepeat:
        drawStaff(ctx: ctx, left: w * 0.20, right: w * 0.80, bottomY: bottomY, space: space)
        let bx = w * 0.72
        ctx.setFillColor(inkColor.cgColor)
        ctx.fill(CGRect(x: bx, y: bottomY, width: space * 0.36, height: space * 4.0))
        ctx.fill(CGRect(x: bx - space * 0.38, y: bottomY, width: space * 0.14, height: space * 4.0))
        ctx.addArc(center: CGPoint(x: bx - space * 0.9, y: bottomY + space * 1.5), radius: space * 0.22, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.addArc(center: CGPoint(x: bx - space * 0.9, y: bottomY + space * 2.5), radius: space * 0.22, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.fillPath()

    case .symbolFermata:
        let cx = w * 0.5
        let cy = h * 0.42
        let s = h * 0.14
        ctx.setStrokeColor(inkColor.cgColor)
        ctx.setLineWidth(s * 0.26)
        ctx.setLineCap(.round)
        ctx.addArc(center: CGPoint(x: cx, y: cy), radius: s * 1.45, startAngle: 0, endAngle: .pi, clockwise: false)
        ctx.strokePath()
        ctx.setFillColor(inkColor.cgColor)
        ctx.addArc(center: CGPoint(x: cx, y: cy + s * 0.32), radius: s * 0.28, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        ctx.fillPath()

    case .singleNote(let clef, let step, let acc):
        drawStaff(ctx: ctx, left: staffLeft, right: staffRight, bottomY: bottomY, space: space)
        drawClef(clef, ctx: ctx, x: w * 0.23, bottomY: bottomY, space: space)
        let nx = w * 0.58
        let ny = bottomY + CGFloat(step) * (space / 2.0)
        if let acc = acc {
            drawAccidentalGlyph(acc, at: CGPoint(x: nx - space * 1.45, y: ny), fontSize: space * 2.8, ctx: ctx)
        }
        drawLedgerLines(ctx: ctx, x: nx, step: step, bottomY: bottomY, space: space)
        drawNoteHead(ctx: ctx, center: CGPoint(x: nx, y: ny), space: space, filled: false, tilt: true)

    case .timeSignature(let top, let bottom):
        drawStaff(ctx: ctx, left: staffLeft, right: staffRight, bottomY: bottomY, space: space)
        drawClef(.treble, ctx: ctx, x: w * 0.24, bottomY: bottomY, space: space)
        let font = NSFont(name: "Georgia-Bold", size: space * 2.5) ?? NSFont.boldSystemFont(ofSize: space * 2.5)
        drawTextCentered("\(top)", at: CGPoint(x: w * 0.52, y: bottomY + space * 3.05), font: font)
        drawTextCentered("\(bottom)", at: CGPoint(x: w * 0.52, y: bottomY + space * 1.05), font: font)

    case .dynamicMark(let txt):
        let font = NSFont(name: "TimesNewRomanPS-BoldItalicMT", size: h * 0.42) ?? NSFont.boldSystemFont(ofSize: h * 0.42)
        drawTextCentered(txt, at: CGPoint(x: w * 0.5, y: h * 0.5), font: font)

    case .keySignature(let sharps):
        drawStaff(ctx: ctx, left: staffLeft, right: staffRight, bottomY: bottomY, space: space)
        drawClef(.treble, ctx: ctx, x: w * 0.21, bottomY: bottomY, space: space)
        // Sharp positions on treble staff (bottom line = 0): F5(8), C5(5), G5(9), D5(6), A4(3), E5(7)
        let sharpSteps = [8, 5, 9, 6, 3, 7]
        // Flat positions on treble staff: B4(4), E5(7), A4(3), D5(6), G4(2)
        let flatSteps = [4, 7, 3, 6, 2]
        let startX = w * 0.35
        let dx = space * 0.95
        if sharps > 0 {
            for i in 0..<sharps {
                let y = bottomY + CGFloat(sharpSteps[i]) * (space / 2.0)
                drawAccidentalGlyph(.sharp, at: CGPoint(x: startX + CGFloat(i) * dx, y: y), fontSize: space * 2.7, ctx: ctx)
            }
        } else if sharps < 0 {
            for i in 0..<(-sharps) {
                let y = bottomY + CGFloat(flatSteps[i]) * (space / 2.0)
                drawAccidentalGlyph(.flat, at: CGPoint(x: startX + CGFloat(i) * dx, y: y), fontSize: space * 2.7, ctx: ctx)
            }
        }
        // Place double bar at right to frame key signature clearly
        ctx.setFillColor(inkColor.cgColor)
        ctx.fill(CGRect(x: staffRight - space * 0.3, y: bottomY, width: space * 0.14, height: space * 4.0))

    case .interval(let steps, let accs):
        drawStaff(ctx: ctx, left: staffLeft, right: staffRight, bottomY: bottomY, space: space)
        drawClef(.treble, ctx: ctx, x: w * 0.22, bottomY: bottomY, space: space)
        let x1 = w * 0.48
        let x2 = w * 0.66
        for (idx, step) in steps.enumerated() {
            let x = idx == 0 ? x1 : x2
            let y = bottomY + CGFloat(step) * (space / 2.0)
            if let acc = accs[idx] {
                drawAccidentalGlyph(acc, at: CGPoint(x: x - space * 1.4, y: y), fontSize: space * 2.7, ctx: ctx)
            }
            drawLedgerLines(ctx: ctx, x: x, step: step, bottomY: bottomY, space: space)
            drawNoteHead(ctx: ctx, center: CGPoint(x: x, y: y), space: space, filled: false, tilt: true)
        }

    case .tempoMark(let label, let staccato):
        if staccato {
            drawStaff(ctx: ctx, left: staffLeft, right: staffRight, bottomY: bottomY, space: space)
            drawClef(.treble, ctx: ctx, x: w * 0.23, bottomY: bottomY, space: space)
            let nx = w * 0.56
            let ny = bottomY + space * 2.0 // G4
            drawNoteHead(ctx: ctx, center: CGPoint(x: nx, y: ny), space: space, filled: true, tilt: true)
            // Stem up
            ctx.setStrokeColor(inkColor.cgColor)
            ctx.setLineWidth(max(2.0, space * 0.14))
            ctx.move(to: CGPoint(x: nx + space * 0.58, y: ny))
            ctx.addLine(to: CGPoint(x: nx + space * 0.58, y: ny + space * 3.0))
            ctx.strokePath()
            // Prominent staccato dot below notehead
            ctx.setFillColor(NSColor(calibratedRed: 0.78, green: 0.15, blue: 0.20, alpha: 1.0).cgColor)
            ctx.addArc(center: CGPoint(x: nx, y: ny - space * 0.9), radius: space * 0.22, startAngle: 0, endAngle: .pi * 2, clockwise: false)
            ctx.fillPath()
        } else {
            let font = NSFont(name: "Georgia-BoldItalic", size: h * 0.25) ?? NSFont.boldSystemFont(ofSize: h * 0.25)
            drawTextCentered(label, at: CGPoint(x: w * 0.5, y: h * 0.52), font: font)
        }

    case .chord(let steps, let accs):
        drawStaff(ctx: ctx, left: staffLeft, right: staffRight, bottomY: bottomY, space: space)
        drawClef(.treble, ctx: ctx, x: w * 0.22, bottomY: bottomY, space: space)
        let cx = w * 0.58
        for (idx, step) in steps.enumerated() {
            let y = bottomY + CGFloat(step) * (space / 2.0)
            if let acc = accs[idx] {
                let accOffset = space * (1.45 + CGFloat(idx % 2) * 1.15)
                drawAccidentalGlyph(acc, at: CGPoint(x: cx - accOffset, y: y), fontSize: space * 2.5, ctx: ctx)
            }
            drawLedgerLines(ctx: ctx, x: cx, step: step, bottomY: bottomY, space: space)
            drawNoteHead(ctx: ctx, center: CGPoint(x: cx, y: y), space: space, filled: false, tilt: true)
        }
    }

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

func contentsJSON(assetName: String) -> String {
    return """
    {
      "images" : [
        {
          "idiom" : "universal",
          "scale" : "1x"
        },
        {
          "filename" : "\(assetName)@2x.png",
          "idiom" : "universal",
          "scale" : "2x"
        },
        {
          "filename" : "\(assetName)@3x.png",
          "idiom" : "universal",
          "scale" : "3x"
        }
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }
    """
}

let fm = FileManager.default
let outRoot = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Imagea/AssetsV2.xcassets/Music")
try fm.createDirectory(at: outRoot, withIntermediateDirectories: true)

let specs = allMusicSpecs()
var seen = Set<String>()
for spec in specs {
    if seen.contains(spec.key) {
        fatalError("Duplicate music key: \(spec.key)")
    }
    seen.insert(spec.key)
    let dir = outRoot.appendingPathComponent("\(spec.key).imageset")
    try fm.createDirectory(at: dir, withIntermediateDirectories: true)

    guard let data2x = renderMusic(spec: spec, width: 600, height: 360),
          let data3x = renderMusic(spec: spec, width: 900, height: 540) else {
        fatalError("Failed to render \(spec.key)")
    }
    try data2x.write(to: dir.appendingPathComponent("\(spec.key)@2x.png"))
    try data3x.write(to: dir.appendingPathComponent("\(spec.key)@3x.png"))
    try contentsJSON(assetName: spec.key).write(to: dir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
}
print("Generated \(specs.count) music imagesets in \(outRoot.path)")
