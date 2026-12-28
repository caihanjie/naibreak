// NaiBreak · 奶break
// 全部插画用 CoreGraphics / NSBezierPath 现场绘制：一只圆滚滚的黄色小奶龙 + 抽象场景。
import AppKit

// MARK: - Palette

let cInk = hex(0x3A2412)
let cCream = hex(0xFFF8E7)
let cPaper = hex(0xFFFDF6)
let cYellow = hex(0xFFD43B)
let cYellowDark = hex(0xF2B705)
let cYellowLight = hex(0xFFE37A)
let cOrange = hex(0xF6A02C)
let cBelly = hex(0xFFF1BE)
let cPink = hex(0xFF9DA6)
let cMouth = hex(0x7B2C18)
let cRed = hex(0xFF5B4D)
let cBlue = hex(0x4D8DFF)
let cDeepBlue = hex(0x2C4B9E)
let cGreen = hex(0x35B86B)
let cPurple = hex(0x6B4EFF)
let cGold = hex(0xFFC83D)
let cWhite = NSColor.white

func hex(_ v: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255.0,
            green: CGFloat((v >> 8) & 0xFF) / 255.0,
            blue: CGFloat(v & 0xFF) / 255.0,
            alpha: a)
}

// MARK: - Drawing primitives

func fillPath(_ p: NSBezierPath, _ c: NSColor) {
    c.setFill()
    p.fill()
}

func strokePath(_ p: NSBezierPath, _ c: NSColor, _ w: CGFloat) {
    c.setStroke()
    p.lineWidth = w
    p.lineCapStyle = .round
    p.lineJoinStyle = .round
    p.stroke()
}

func roundRect(_ r: NSRect, _ radius: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius)
}

func fillRound(_ r: NSRect, _ radius: CGFloat, _ c: NSColor) {
    fillPath(roundRect(r, min(radius, min(r.width, r.height) / 2)), c)
}

func fillOval(_ r: NSRect, _ c: NSColor) {
    fillPath(NSBezierPath(ovalIn: r), c)
}

func outlinedOval(_ r: NSRect, _ fill: NSColor, _ stroke: NSColor, _ w: CGFloat) {
    let p = NSBezierPath(ovalIn: r)
    fillPath(p, fill)
    strokePath(p, stroke, w)
}

func outlinedRound(_ r: NSRect, _ radius: CGFloat, _ fill: NSColor, _ stroke: NSColor, _ w: CGFloat) {
    let p = roundRect(r, min(radius, min(r.width, r.height) / 2))
    fillPath(p, fill)
    strokePath(p, stroke, w)
}

func fillPoly(_ pts: [NSPoint], _ c: NSColor) {
    guard let first = pts.first else { return }
    let p = NSBezierPath()
    p.move(to: first)
    for q in pts.dropFirst() { p.line(to: q) }
    p.close()
    fillPath(p, c)
}

func line(_ pts: [NSPoint], _ c: NSColor, _ w: CGFloat) {
    guard let first = pts.first else { return }
    let p = NSBezierPath()
    p.move(to: first)
    for q in pts.dropFirst() { p.line(to: q) }
    strokePath(p, c, w)
}

func gradientFill(_ rect: NSRect, _ top: UInt32, _ bottom: UInt32) {
    let g = NSGradient(colors: [hex(top), hex(bottom)])!
    g.draw(in: rect, angle: -90)
}

func gradientRound(_ rect: NSRect, _ radius: CGFloat, _ top: UInt32, _ bottom: UInt32) {
    NSGraphicsContext.saveGraphicsState()
    roundRect(rect, radius).addClip()
    gradientFill(rect, top, bottom)
    NSGraphicsContext.restoreGraphicsState()
}

func drawStr(_ str: String, x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat,
             size: CGFloat, weight: NSFont.Weight = .regular, color: NSColor = cInk,
             align: NSTextAlignment = .center, kern: CGFloat = 0, lineSpacing: CGFloat = 2,
             mono: Bool = false) {
    let p = NSMutableParagraphStyle()
    p.alignment = align
    p.lineBreakMode = .byWordWrapping
    p.lineSpacing = lineSpacing
    let font: NSFont = mono ? NSFont.monospacedDigitSystemFont(ofSize: size, weight: weight)
                            : NSFont.systemFont(ofSize: size, weight: weight)
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: p,
        .kern: kern,
    ]
    (str as NSString).draw(with: NSRect(x: x, y: y, width: w, height: h),
                           options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine],
                           attributes: attrs)
}

func cloud(_ cx: CGFloat, _ cy: CGFloat, _ w: CGFloat, _ c: NSColor) {
    fillOval(NSRect(x: cx - w * 0.5, y: cy - w * 0.14, width: w * 0.56, height: w * 0.3), c)
    fillOval(NSRect(x: cx - w * 0.22, y: cy - w * 0.3, width: w * 0.56, height: w * 0.52), c)
    fillOval(NSRect(x: cx + w * 0.02, y: cy - w * 0.12, width: w * 0.46, height: w * 0.28), c)
}

func sparkle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ c: NSColor) {
    let k = r * 0.3
    let p = NSBezierPath()
    p.move(to: NSPoint(x: cx, y: cy - r))
    p.line(to: NSPoint(x: cx + k, y: cy - k))
    p.line(to: NSPoint(x: cx + r, y: cy))
    p.line(to: NSPoint(x: cx + k, y: cy + k))
    p.line(to: NSPoint(x: cx, y: cy + r))
    p.line(to: NSPoint(x: cx - k, y: cy + k))
    p.line(to: NSPoint(x: cx - r, y: cy))
    p.line(to: NSPoint(x: cx - k, y: cy - k))
    p.close()
    fillPath(p, c)
}

func starPoints(cx: CGFloat, cy: CGFloat, outer: CGFloat, inner: CGFloat, n: Int = 5) -> [NSPoint] {
    var pts: [NSPoint] = []
    for i in 0..<(n * 2) {
        let ang = -CGFloat.pi / 2 + CGFloat(i) * .pi / CGFloat(n)
        let r = i % 2 == 0 ? outer : inner
        pts.append(NSPoint(x: cx + cos(ang) * r, y: cy + sin(ang) * r))
    }
    return pts
}

func starburst(cx: CGFloat, cy: CGFloat, outer: CGFloat, inner: CGFloat, n: Int, _ c: NSColor) {
    fillPoly(starPoints(cx: cx, cy: cy, outer: outer, inner: inner, n: n), c)
}

func dropShape(cx: CGFloat, top: CGFloat, w: CGFloat, h: CGFloat) -> NSBezierPath {
    let p = NSBezierPath()
    p.move(to: NSPoint(x: cx, y: top))
    p.curve(to: NSPoint(x: cx + w / 2, y: top + h * 0.68),
            controlPoint1: NSPoint(x: cx + w * 0.1, y: top + h * 0.25),
            controlPoint2: NSPoint(x: cx + w / 2, y: top + h * 0.48))
    p.curve(to: NSPoint(x: cx, y: top + h),
            controlPoint1: NSPoint(x: cx + w / 2, y: top + h * 0.92),
            controlPoint2: NSPoint(x: cx + w * 0.22, y: top + h))
    p.curve(to: NSPoint(x: cx - w / 2, y: top + h * 0.68),
            controlPoint1: NSPoint(x: cx - w * 0.22, y: top + h),
            controlPoint2: NSPoint(x: cx - w / 2, y: top + h * 0.92))
    p.curve(to: NSPoint(x: cx, y: top),
            controlPoint1: NSPoint(x: cx - w / 2, y: top + h * 0.48),
            controlPoint2: NSPoint(x: cx - w * 0.1, y: top + h * 0.25))
    p.close()
    return p
}

// MARK: - Nailong rig (local coords: feet at origin, up is -y, height ~360)

private func drawHead(expr: Expr, acc: Acc) {
    let headFill = (expr == .angry || expr == .fierce) ? hex(0xFF8E62) : cYellow
    if acc == .darkAura {
        // 暗黑气场尖刺
        var pts: [NSPoint] = []
        let n = 18
        for i in 0..<(n * 2) {
            let ang = CGFloat(i) / CGFloat(n * 2) * .pi * 2
            let r: CGFloat = (i % 2 == 0) ? 205 : 150
            pts.append(NSPoint(x: cos(ang) * r, y: -178 + sin(ang) * r * 0.95))
        }
        fillPoly(pts, hex(0x3A1A72, 0.9))
        var inner: [NSPoint] = []
        for i in 0..<(n * 2) {
            let ang = CGFloat(i) / CGFloat(n * 2) * .pi * 2
            let r: CGFloat = (i % 2 == 0) ? 168 : 128
            inner.append(NSPoint(x: cos(ang) * r, y: -178 + sin(ang) * r * 0.95))
        }
        fillPoly(inner, hex(0x7B2CFF, 0.8))
    }

    // 头
    let headRect = NSRect(x: -114, y: -340, width: 228, height: 196)
    let head = NSBezierPath(ovalIn: headRect)
    fillPath(head, headFill)
    // 头顶高光
    fillOval(NSRect(x: -58, y: -330, width: 116, height: 34), hex(0xFFFFFF, 0.20))
    strokePath(head, cInk, 7)

    // 角
    for sign in [-1.0, 1.0] {
        let s = CGFloat(sign)
        let h = NSBezierPath()
        h.move(to: NSPoint(x: 58 * s, y: -324))
        h.curve(to: NSPoint(x: 84 * s, y: -376), controlPoint1: NSPoint(x: 68 * s, y: -342), controlPoint2: NSPoint(x: 76 * s, y: -366))
        h.curve(to: NSPoint(x: 108 * s, y: -318), controlPoint1: NSPoint(x: 100 * s, y: -362), controlPoint2: NSPoint(x: 112 * s, y: -336))
        h.close()
        fillPath(h, cOrange)
        strokePath(h, cInk, 6)
    }

    if acc == .catEars {
        for s in [-1.0, 1.0] {
            let f = CGFloat(s)
            let ear = NSBezierPath()
            ear.move(to: NSPoint(x: 98 * f, y: -326))
            ear.line(to: NSPoint(x: 108 * f, y: -400))
            ear.line(to: NSPoint(x: 44 * f, y: -346))
            ear.close()
            fillPath(ear, headFill)
            strokePath(ear, cInk, 6)
            fillPoly([NSPoint(x: 94 * f, y: -340), NSPoint(x: 100 * f, y: -378), NSPoint(x: 64 * f, y: -350)], hex(0xFFB1C1))
        }
    }

    // 眼睛
    drawEyes(expr: expr)

    // 腮红
    let blushAlpha: CGFloat = (expr == .angry || expr == .fierce) ? 0.95 : 0.8
    fillOval(NSRect(x: -98, y: -226, width: 36, height: 21), hex(0xFF8E9A, blushAlpha))
    fillOval(NSRect(x: 62, y: -226, width: 36, height: 21), hex(0xFF8E9A, blushAlpha))

    // 嘴巴
    drawMouth(expr: expr)

    // 额头小装饰
    if expr == .sweat || expr == .meek {
        let d = dropShape(cx: 84, top: -318, w: 26, h: 38)
        fillPath(d, hex(0x7CC7FF))
        strokePath(d, hex(0x2C7FC4), 4)
    }
    if expr == .meek {
        let d = dropShape(cx: -88, top: -304, w: 20, h: 30)
        fillPath(d, hex(0x7CC7FF))
        strokePath(d, hex(0x2C7FC4), 4)
    }
    if expr == .angry || expr == .fierce {
        // 蒸气
        for (cx, cy) in [(-132.0, -336.0), (-152.0, -368.0)] {
            fillOval(NSRect(x: cx - 16, y: cy - 12, width: 34, height: 26), hex(0xFFFFFF, 0.85))
            fillOval(NSRect(x: cx - 4, y: cy - 22, width: 28, height: 28), hex(0xFFFFFF, 0.85))
        }
    }
    if expr == .dazed {
        // 头顶冒问号
        drawStr("?", x: -70, y: -404, w: 40, h: 46, size: 40, weight: .heavy, color: cRed)
        drawStr("?", x: 40, y: -416, w: 40, h: 46, size: 36, weight: .heavy, color: cBlue)
    }

    // 配饰
    drawAccessory(acc: acc)
}

private func drawEyes(expr: Expr) {
    switch expr {
    case .happy, .calm, .enlightened, .sleep:
        for s in [-1.0, 1.0] {
            let cx = CGFloat(s) * 44
            let p = NSBezierPath()
            if expr == .sleep {
                p.move(to: NSPoint(x: cx - 21, y: -256))
                p.curve(to: NSPoint(x: cx + 21, y: -256), controlPoint1: NSPoint(x: cx - 8, y: -242), controlPoint2: NSPoint(x: cx + 8, y: -242))
            } else {
                p.move(to: NSPoint(x: cx - 21, y: -244))
                p.curve(to: NSPoint(x: cx + 21, y: -244), controlPoint1: NSPoint(x: cx - 10, y: -266), controlPoint2: NSPoint(x: cx + 10, y: -266))
            }
            strokePath(p, cInk, 7)
        }
    case .cry:
        for s in [-1.0, 1.0] {
            let cx = CGFloat(s) * 44
            let p = NSBezierPath()
            p.move(to: NSPoint(x: cx - 20, y: -262))
            p.curve(to: NSPoint(x: cx + 20, y: -262), controlPoint1: NSPoint(x: cx - 6, y: -240), controlPoint2: NSPoint(x: cx + 6, y: -240))
            strokePath(p, cInk, 7)
            let d = dropShape(cx: cx, top: -242, w: 22, h: 34)
            fillPath(d, hex(0x6FC2FF))
            strokePath(d, hex(0x2B7FC4), 3)
            line([NSPoint(x: cx - 7, y: -232), NSPoint(x: cx - 11, y: -212)], hex(0x6FC2FF, 0.85), 6)
        }
    case .wiped:
        for s in [-1.0, 1.0] {
            let cx = CGFloat(s) * 44
            let p = NSBezierPath()
            p.move(to: NSPoint(x: cx - 15 * CGFloat(s), y: -270))
            p.line(to: NSPoint(x: cx + 13 * CGFloat(s), y: -252))
            p.line(to: NSPoint(x: cx - 15 * CGFloat(s), y: -234))
            strokePath(p, cInk, 7)
        }
    default:
        for s in [-1.0, 1.0] {
            let cx = CGFloat(s) * 44
            let eye = NSRect(x: cx - 22, y: -280, width: 44, height: 56)
            outlinedOval(eye, .white, cInk, 5)
            var offX: CGFloat = 0, offY: CGFloat = 0
            var pw: CGFloat = 23, ph: CGFloat = 29
            switch expr {
            case .shifty: offX = 7
            case .dazed: pw = 22; ph = 22
            case .sleepy, .tired: offY = 6; ph = 24
            case .sweat, .meek: pw = 17; ph = 23
            case .excited: pw = 27; ph = 33
            default: break
            }
            if expr == .dazed {
                fillOval(NSRect(x: cx - 11, y: -266, width: 22, height: 22), cInk)
                fillOval(NSRect(x: cx - 4, y: -259, width: 8, height: 8), .white)
            } else {
                fillOval(NSRect(x: cx - pw / 2 + offX, y: -265 + offY, width: pw, height: ph), cInk)
                fillOval(NSRect(x: cx - pw / 2 + 3 + offX, y: -261 + offY, width: 8, height: 8), .white)
                fillOval(NSRect(x: cx + pw / 2 - 8 + offX, y: -253 + offY, width: 4, height: 4), .white)
                if expr == .excited {
                    sparkle(cx + 6, -256, 7, .white)
                }
            }
            if expr == .sleepy || expr == .tired || expr == .emo {
                NSGraphicsContext.saveGraphicsState()
                NSBezierPath(ovalIn: eye).addClip()
                fillRound(NSRect(x: eye.minX - 2, y: eye.minY - 2, width: eye.width + 4, height: expr == .emo ? 30 : 22), 0, cYellow)
                NSGraphicsContext.restoreGraphicsState()
                strokePath(NSBezierPath(ovalIn: eye), cInk, 5)
            }
            if expr == .tired {
                let bag = NSBezierPath()
                bag.move(to: NSPoint(x: cx - 17, y: -216))
                bag.curve(to: NSPoint(x: cx + 17, y: -216), controlPoint1: NSPoint(x: cx - 8, y: -205), controlPoint2: NSPoint(x: cx + 8, y: -205))
                strokePath(bag, hex(0xA9755A, 0.75), 4)
            }
        }
        if expr == .angry || expr == .fierce || expr == .determined || expr == .cool {
            let innerY: CGFloat = (expr == .angry || expr == .fierce) ? -268 : -278
            let outerY: CGFloat = (expr == .angry || expr == .fierce) ? -294 : -272
            line([NSPoint(x: -76, y: outerY), NSPoint(x: -18, y: innerY)], cInk, 7)
            line([NSPoint(x: 76, y: outerY), NSPoint(x: 18, y: innerY)], cInk, 7)
        }
    }
}

private func drawMouth(expr: Expr) {
    switch expr {
    case .deadpan, .sleepy, .tired:
        line([NSPoint(x: -22, y: -200), NSPoint(x: 22, y: -200)], cInk, 6)
    case .meek, .emo:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: -24, y: -200))
        p.curve(to: NSPoint(x: 0, y: -200), controlPoint1: NSPoint(x: -16, y: -192), controlPoint2: NSPoint(x: -8, y: -192))
        p.curve(to: NSPoint(x: 24, y: -200), controlPoint1: NSPoint(x: 8, y: -208), controlPoint2: NSPoint(x: 16, y: -208))
        strokePath(p, cInk, 6)
    case .calm, .enlightened:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: -18, y: -204))
        p.curve(to: NSPoint(x: 18, y: -204), controlPoint1: NSPoint(x: -6, y: -190), controlPoint2: NSPoint(x: 6, y: -190))
        strokePath(p, cInk, 6)
    case .sweat, .wiped:
        outlinedOval(NSRect(x: -15, y: -214, width: 30, height: 28), cMouth, cInk, 5)
    case .angry, .fierce:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: -32, y: -206))
        p.line(to: NSPoint(x: 32, y: -206))
        p.curve(to: NSPoint(x: -32, y: -206), controlPoint1: NSPoint(x: 28, y: -164), controlPoint2: NSPoint(x: -28, y: -164))
        p.close()
        fillPath(p, cMouth)
        NSGraphicsContext.saveGraphicsState()
        p.addClip()
        fillOval(NSRect(x: -22, y: -188, width: 44, height: 30), cPink)
        NSGraphicsContext.restoreGraphicsState()
        // 尖牙
        fillPoly([NSPoint(x: -26, y: -206), NSPoint(x: -14, y: -206), NSPoint(x: -20, y: -190)], .white)
        fillPoly([NSPoint(x: 26, y: -206), NSPoint(x: 14, y: -206), NSPoint(x: 20, y: -190)], .white)
        strokePath(p, cInk, 5)
    case .excited:
        let m = NSBezierPath(ovalIn: NSRect(x: -22, y: -218, width: 44, height: 36))
        fillPath(m, cMouth)
        NSGraphicsContext.saveGraphicsState()
        m.addClip()
        fillOval(NSRect(x: -16, y: -196, width: 32, height: 24), cPink)
        NSGraphicsContext.restoreGraphicsState()
        strokePath(m, cInk, 5)
    default:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: -35, y: -208))
        p.line(to: NSPoint(x: 35, y: -208))
        p.curve(to: NSPoint(x: -35, y: -208), controlPoint1: NSPoint(x: 31, y: -162), controlPoint2: NSPoint(x: -31, y: -162))
        p.close()
        fillPath(p, cMouth)
        NSGraphicsContext.saveGraphicsState()
        p.addClip()
        fillOval(NSRect(x: -25, y: -186, width: 50, height: 34), cPink)
        NSGraphicsContext.restoreGraphicsState()
        if expr == .determined || expr == .cool || expr == .shifty {
            fillRound(NSRect(x: -24, y: -209, width: 48, height: 10), 4, .white)
        }
        strokePath(p, cInk, 5)
    }
}

private func drawAccessory(acc: Acc) {
    switch acc {
    case .sunglasses:
        fillRound(NSRect(x: -82, y: -282, width: 68, height: 44), 15, hex(0x1C1C22))
        fillRound(NSRect(x: 14, y: -282, width: 68, height: 44), 15, hex(0x1C1C22))
        line([NSPoint(x: -14, y: -268), NSPoint(x: 14, y: -268)], hex(0x1C1C22), 8)
        line([NSPoint(x: -96, y: -262), NSPoint(x: -80, y: -274)], hex(0x1C1C22), 7)
        line([NSPoint(x: 80, y: -274), NSPoint(x: 96, y: -262)], hex(0x1C1C22), 7)
        line([NSPoint(x: -64, y: -268), NSPoint(x: -48, y: -276)], hex(0xFFFFFF, 0.85), 5)
        line([NSPoint(x: 32, y: -268), NSPoint(x: 48, y: -276)], hex(0xFFFFFF, 0.85), 5)
    case .headphones:
        let band = NSBezierPath()
        band.move(to: NSPoint(x: -106, y: -262))
        band.curve(to: NSPoint(x: 106, y: -262), controlPoint1: NSPoint(x: -104, y: -432), controlPoint2: NSPoint(x: 104, y: -432))
        strokePath(band, cInk, 21)
        strokePath(band, hex(0x5B6CFF), 13)
        outlinedRound(NSRect(x: -130, y: -288, width: 36, height: 66), 15, hex(0x5B6CFF), cInk, 6)
        outlinedRound(NSRect(x: 94, y: -288, width: 36, height: 66), 15, hex(0x5B6CFF), cInk, 6)
    case .headband:
        outlinedRound(NSRect(x: -114, y: -318, width: 228, height: 32), 10, cRed, cInk, 6)
        fillOval(NSRect(x: -10, y: -310, width: 20, height: 16), .white)
    case .tie:
        fillPoly([NSPoint(x: -14, y: -160), NSPoint(x: 14, y: -160), NSPoint(x: 10, y: -138), NSPoint(x: -10, y: -138)], cRed)
        fillPoly([NSPoint(x: -9, y: -138), NSPoint(x: 9, y: -138), NSPoint(x: 18, y: -82), NSPoint(x: 0, y: -68), NSPoint(x: -18, y: -82)], cRed)
        line([NSPoint(x: 0, y: -132), NSPoint(x: 0, y: -78)], hex(0xA82E23, 0.6), 3)
    case .lanyard:
        line([NSPoint(x: -46, y: -160), NSPoint(x: -6, y: -110)], cBlue, 8)
        line([NSPoint(x: 46, y: -160), NSPoint(x: 6, y: -110)], cBlue, 8)
        outlinedRound(NSRect(x: -26, y: -116, width: 52, height: 66), 8, .white, cInk, 5)
        fillOval(NSRect(x: -12, y: -102, width: 24, height: 24), hex(0xFFD9A8))
        fillRound(NSRect(x: -16, y: -78, width: 32, height: 14), 4, hex(0xC9D6EA))
    case .glasses:
        strokePath(NSBezierPath(ovalIn: NSRect(x: -72, y: -286, width: 56, height: 66)), cInk, 4)
        strokePath(NSBezierPath(ovalIn: NSRect(x: 16, y: -286, width: 56, height: 66)), cInk, 4)
        line([NSPoint(x: -16, y: -258), NSPoint(x: 16, y: -258)], cInk, 4)
    case .halo:
        let ring = NSBezierPath(ovalIn: NSRect(x: -62, y: -396, width: 124, height: 30))
        strokePath(ring, hex(0xFFD43B, 0.35), 22)
        strokePath(ring, hex(0xFFD43B), 10)
        strokePath(ring, hex(0xFFF4B0), 4)
    case .visor:
        outlinedRound(NSRect(x: -106, y: -282, width: 212, height: 46), 20, hex(0x12172E), cInk, 6)
        line([NSPoint(x: -88, y: -258), NSPoint(x: 88, y: -258)], hex(0x3BE8FF), 7)
        line([NSPoint(x: -88, y: -258), NSPoint(x: 40, y: -258)], hex(0xFFFFFF, 0.8), 3)
    case .overalls:
        fillRound(NSRect(x: -64, y: -150, width: 128, height: 18), 6, hex(0x3E6BD8))
        line([NSPoint(x: -50, y: -146), NSPoint(x: -52, y: -100)], hex(0x3E6BD8), 14)
        line([NSPoint(x: 50, y: -146), NSPoint(x: 52, y: -100)], hex(0x3E6BD8), 14)
        fillRound(NSRect(x: -66, y: -106, width: 132, height: 76), 24, hex(0x3E6BD8))
        fillOval(NSRect(x: -58, y: -120, width: 14, height: 14), hex(0xFFD43B))
        fillOval(NSRect(x: 44, y: -120, width: 14, height: 14), hex(0xFFD43B))
        fillRound(NSRect(x: -26, y: -84, width: 52, height: 30), 8, hex(0x2C53B0))
    case .blueHair:
        let hair = NSBezierPath()
        hair.move(to: NSPoint(x: -110, y: -296))
        hair.curve(to: NSPoint(x: -74, y: -360), controlPoint1: NSPoint(x: -110, y: -328), controlPoint2: NSPoint(x: -98, y: -350))
        hair.curve(to: NSPoint(x: 0, y: -374), controlPoint1: NSPoint(x: -52, y: -372), controlPoint2: NSPoint(x: -24, y: -378))
        hair.curve(to: NSPoint(x: 74, y: -360), controlPoint1: NSPoint(x: 24, y: -378), controlPoint2: NSPoint(x: 52, y: -372))
        hair.curve(to: NSPoint(x: 110, y: -296), controlPoint1: NSPoint(x: 98, y: -350), controlPoint2: NSPoint(x: 110, y: -328))
        hair.curve(to: NSPoint(x: 64, y: -300), controlPoint1: NSPoint(x: 96, y: -280), controlPoint2: NSPoint(x: 80, y: -294))
        hair.curve(to: NSPoint(x: 28, y: -316), controlPoint1: NSPoint(x: 52, y: -304), controlPoint2: NSPoint(x: 40, y: -314))
        hair.curve(to: NSPoint(x: -28, y: -312), controlPoint1: NSPoint(x: 8, y: -304), controlPoint2: NSPoint(x: -12, y: -306))
        hair.curve(to: NSPoint(x: -64, y: -300), controlPoint1: NSPoint(x: -44, y: -314), controlPoint2: NSPoint(x: -54, y: -304))
        hair.curve(to: NSPoint(x: -110, y: -296), controlPoint1: NSPoint(x: -80, y: -294), controlPoint2: NSPoint(x: -96, y: -280))
        hair.close()
        fillPath(hair, hex(0x3D7BFF))
        strokePath(hair, cInk, 6)
        // 蓝色妖姬玫瑰发夹
        fillOval(NSRect(x: 66, y: -344, width: 34, height: 30), hex(0x7FC8FF))
        fillOval(NSRect(x: 74, y: -338, width: 18, height: 16), hex(0xBFE4FF))
    case .cap:
        let dome = NSBezierPath()
        dome.move(to: NSPoint(x: -86, y: -328))
        dome.curve(to: NSPoint(x: 86, y: -328), controlPoint1: NSPoint(x: -84, y: -398), controlPoint2: NSPoint(x: 84, y: -398))
        dome.close()
        fillPath(dome, cRed)
        strokePath(dome, cInk, 6)
        outlinedRound(NSRect(x: 0, y: -336, width: 138, height: 24), 12, cRed, cInk, 6)
        fillOval(NSRect(x: -14, y: -392, width: 28, height: 22), hex(0xFFF1BE))
    case .chefHat:
        outlinedRound(NSRect(x: -50, y: -352, width: 100, height: 32), 10, .white, cInk, 6)
        outlinedOval(NSRect(x: -66, y: -404, width: 62, height: 62), .white, cInk, 6)
        outlinedOval(NSRect(x: 4, y: -404, width: 62, height: 62), .white, cInk, 6)
        outlinedOval(NSRect(x: -32, y: -422, width: 66, height: 66), .white, cInk, 6)
        fillRound(NSRect(x: -46, y: -352, width: 92, height: 12), 4, .white)
    case .partyHat:
        fillPoly([NSPoint(x: -52, y: -334), NSPoint(x: 0, y: -428), NSPoint(x: 52, y: -334)], hex(0xFF5B4D))
        line([NSPoint(x: -30, y: -366), NSPoint(x: 30, y: -366)], hex(0xFFD43B), 9)
        line([NSPoint(x: -16, y: -396), NSPoint(x: 16, y: -396)], hex(0x5BD1FF), 8)
        fillOval(NSRect(x: -12, y: -440, width: 24, height: 24), hex(0xFFD43B))
        line([NSPoint(x: -52, y: -334), NSPoint(x: 0, y: -428)], cInk, 5)
        line([NSPoint(x: 52, y: -334), NSPoint(x: 0, y: -428)], cInk, 5)
    case .robe:
        line([NSPoint(x: -62, y: -152), NSPoint(x: 54, y: -68)], cInk, 30)
        line([NSPoint(x: -62, y: -152), NSPoint(x: 54, y: -68)], hex(0xE68A2E), 20)
        fillOval(NSRect(x: -22, y: -142, width: 44, height: 44), hex(0xFFD43B))
        fillOval(NSRect(x: -9, y: -126, width: 18, height: 18), hex(0xE68A2E))
    case .chickenHat:
        fillOval(NSRect(x: -30, y: -372, width: 34, height: 36), cRed)
        fillOval(NSRect(x: -4, y: -386, width: 34, height: 40), cRed)
        fillOval(NSRect(x: 18, y: -372, width: 32, height: 34), cRed)
    case .scarf:
        outlinedRound(NSRect(x: -74, y: -168, width: 148, height: 36), 16, hex(0xFF8A3D), cInk, 6)
        outlinedRound(NSRect(x: 34, y: -148, width: 34, height: 62), 12, hex(0xFF8A3D), cInk, 6)
        line([NSPoint(x: 40, y: -102), NSPoint(x: 40, y: -90)], hex(0xFFD43B), 6)
        line([NSPoint(x: 54, y: -102), NSPoint(x: 54, y: -90)], hex(0xFFD43B), 6)
    default:
        break
    }
}

private func drawArms(pose: Pose) {
    func arm(_ pts: [NSPoint]) {
        line(pts, cInk, 42)
        line(pts, cYellow, 30)
    }
    switch pose {
    case .wave:
        arm([NSPoint(x: -72, y: -128), NSPoint(x: -102, y: -82)])
        arm([NSPoint(x: 72, y: -128), NSPoint(x: 124, y: -176), NSPoint(x: 134, y: -216)])
    case .flex:
        arm([NSPoint(x: -72, y: -128), NSPoint(x: -130, y: -150), NSPoint(x: -116, y: -210)])
        arm([NSPoint(x: 72, y: -128), NSPoint(x: 130, y: -150), NSPoint(x: 116, y: -210)])
        fillOval(NSRect(x: -136, y: -228, width: 42, height: 42), cYellow)
        strokePath(NSBezierPath(ovalIn: NSRect(x: -136, y: -228, width: 42, height: 42)), cInk, 6)
        fillOval(NSRect(x: 94, y: -228, width: 42, height: 42), cYellow)
        strokePath(NSBezierPath(ovalIn: NSRect(x: 94, y: -228, width: 42, height: 42)), cInk, 6)
    case .dance:
        arm([NSPoint(x: -72, y: -128), NSPoint(x: -136, y: -178)])
        arm([NSPoint(x: 72, y: -128), NSPoint(x: 138, y: -112)])
    case .run:
        arm([NSPoint(x: -72, y: -128), NSPoint(x: -122, y: -98)])
        arm([NSPoint(x: 72, y: -128), NSPoint(x: 122, y: -164)])
    case .keyboard:
        arm([NSPoint(x: -72, y: -118), NSPoint(x: -106, y: -76)])
        arm([NSPoint(x: 72, y: -118), NSPoint(x: 106, y: -76)])
    case .drink:
        arm([NSPoint(x: -72, y: -128), NSPoint(x: -102, y: -82)])
        arm([NSPoint(x: 72, y: -122), NSPoint(x: 116, y: -150), NSPoint(x: 96, y: -186)])
    case .thumbs:
        arm([NSPoint(x: -72, y: -128), NSPoint(x: -102, y: -82)])
        arm([NSPoint(x: 72, y: -128), NSPoint(x: 122, y: -178)])
        outlinedOval(NSRect(x: 102, y: -218, width: 48, height: 48), cYellow, cInk, 6)
        outlinedRound(NSRect(x: 118, y: -244, width: 20, height: 34), 10, cYellow, cInk, 6)
    case .float:
        arm([NSPoint(x: -72, y: -128), NSPoint(x: -122, y: -182)])
        arm([NSPoint(x: 72, y: -128), NSPoint(x: 122, y: -182)])
    case .sit:
        arm([NSPoint(x: -72, y: -124), NSPoint(x: -98, y: -86)])
        arm([NSPoint(x: 72, y: -124), NSPoint(x: 98, y: -86)])
    case .peek:
        break
    default:
        arm([NSPoint(x: -72, y: -128), NSPoint(x: -102, y: -82)])
        arm([NSPoint(x: 72, y: -128), NSPoint(x: 102, y: -82)])
    }
}

private func drawLocalProps(pose: Pose, prop: Prop) {
    switch prop {
    case .whiteFlag:
        line([NSPoint(x: 118, y: -200), NSPoint(x: 132, y: -44)], cInk, 7)
        let flag = NSBezierPath()
        flag.move(to: NSPoint(x: 128, y: -208))
        flag.line(to: NSPoint(x: 200, y: -196))
        flag.line(to: NSPoint(x: 184, y: -174))
        flag.line(to: NSPoint(x: 200, y: -152))
        flag.line(to: NSPoint(x: 128, y: -144))
        flag.close()
        fillPath(flag, .white)
        strokePath(flag, cInk, 5)
        drawStr("老实", x: 132, y: -195, w: 58, h: 40, size: 22, weight: .heavy, color: cRed)
    case .fan:
        let cx: CGFloat = 148, cy: CGFloat = -178
        for i in 0..<6 {
            let ang = CGFloat(i) / 6 * .pi * 2
            let px = cx + cos(ang) * 30, py = cy + sin(ang) * 30
            fillOval(NSRect(x: px - 22, y: py - 22, width: 44, height: 44), hex(0xFFB1C1, 0.95))
        }
        fillOval(NSRect(x: cx - 14, y: cy - 14, width: 28, height: 28), hex(0xFFF1BE))
        strokePath(NSBezierPath(ovalIn: NSRect(x: cx - 56, y: cy - 56, width: 112, height: 112)), cInk, 5)
        line([NSPoint(x: cx, y: cy + 50), NSPoint(x: 130, y: -84)], cInk, 10)
        line([NSPoint(x: 80, y: -250), NSPoint(x: 120, y: -236)], hex(0xFFFFFF, 0.9), 6)
        line([NSPoint(x: 92, y: -272), NSPoint(x: 128, y: -266)], hex(0xFFFFFF, 0.9), 6)
    case .fish:
        let bx: CGFloat = 132, by: CGFloat = -22
        fillPoly([NSPoint(x: bx + 56, y: by + 20), NSPoint(x: bx + 96, y: by - 2), NSPoint(x: bx + 96, y: by + 40)], hex(0x58B7F0))
        outlinedOval(NSRect(x: bx, y: by, width: 88, height: 44), hex(0x7FC8FF), cInk, 5)
        fillOval(NSRect(x: bx + 16, y: by + 14, width: 9, height: 9), cInk)
        let bw = NSBezierPath()
        bw.move(to: NSPoint(x: bx + 24, y: by + 20))
        bw.curve(to: NSPoint(x: bx + 40, y: by + 20), controlPoint1: NSPoint(x: bx + 28, y: by + 30), controlPoint2: NSPoint(x: bx + 36, y: by + 30))
        strokePath(bw, cInk, 4)
    case .waterCup:
        outlinedRound(NSRect(x: 116, y: -104, width: 52, height: 68), 12, hex(0xEAF6FF), cInk, 5)
        fillRound(NSRect(x: 122, y: -66, width: 40, height: 24), 8, hex(0x6FC2FF))
        line([NSPoint(x: 146, y: -102), NSPoint(x: 160, y: -132)], cRed, 7)
        fillOval(NSRect(x: 130, y: -92, width: 8, height: 14), hex(0xFFFFFF, 0.9))
    case .dumbbell:
        line([NSPoint(x: 108, y: -26), NSPoint(x: 216, y: -26)], cInk, 12)
        outlinedRound(NSRect(x: 96, y: -52, width: 24, height: 52), 8, hex(0x5B6478), cInk, 5)
        outlinedRound(NSRect(x: 204, y: -52, width: 24, height: 52), 8, hex(0x5B6478), cInk, 5)
        outlinedRound(NSRect(x: 118, y: -44, width: 16, height: 36), 6, hex(0x8A94AB), cInk, 4)
        outlinedRound(NSRect(x: 190, y: -44, width: 16, height: 36), 6, hex(0x8A94AB), cInk, 4)
    case .coffee:
        outlinedRound(NSRect(x: 82, y: -222, width: 60, height: 74), 12, .white, cInk, 5)
        fillRound(NSRect(x: 82, y: -204, width: 60, height: 34), 6, hex(0xA9714B))
        fillRound(NSRect(x: 78, y: -230, width: 68, height: 14), 6, hex(0x5B3A22))
        fillOval(NSRect(x: 102, y: -192, width: 20, height: 16), hex(0xFFF1BE))
        let s1 = NSBezierPath()
        s1.move(to: NSPoint(x: 100, y: -240)); s1.curve(to: NSPoint(x: 100, y: -270), controlPoint1: NSPoint(x: 88, y: -250), controlPoint2: NSPoint(x: 112, y: -260))
        let s2 = NSBezierPath()
        s2.move(to: NSPoint(x: 126, y: -240)); s2.curve(to: NSPoint(x: 126, y: -270), controlPoint1: NSPoint(x: 114, y: -250), controlPoint2: NSPoint(x: 138, y: -260))
        strokePath(s1, hex(0xFFFFFF, 0.8), 5); strokePath(s2, hex(0xFFFFFF, 0.8), 5)
    case .milkTea:
        line([NSPoint(x: 104, y: -206), NSPoint(x: 124, y: -252)], hex(0xFF6F91), 9)
        outlinedRound(NSRect(x: 70, y: -212, width: 68, height: 84), 14, hex(0xF7E1BC), cInk, 5)
        fillRound(NSRect(x: 76, y: -196, width: 56, height: 62), 10, hex(0xE7C28F))
        fillRound(NSRect(x: 66, y: -220, width: 76, height: 16), 8, hex(0xFFF6E6))
        strokePath(roundRect(NSRect(x: 66, y: -220, width: 76, height: 16), 8), cInk, 5)
        for (bx, by) in [(86.0, -150.0), (104.0, -142.0), (120.0, -152.0), (96.0, -132.0), (114.0, -134.0)] {
            fillOval(NSRect(x: bx - 7, y: by - 7, width: 14, height: 14), hex(0x4A2C1A))
        }
    case .bucket:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: 108, y: -92)); p.line(to: NSPoint(x: 102, y: -10)); p.line(to: NSPoint(x: 204, y: -10)); p.line(to: NSPoint(x: 198, y: -92)); p.close()
        fillPath(p, .white); strokePath(p, cInk, 5)
        NSGraphicsContext.saveGraphicsState(); p.addClip()
        for i in 0..<4 { fillRound(NSRect(x: 118 + CGFloat(i) * 24, y: -96, width: 12, height: 90), 4, cRed) }
        NSGraphicsContext.restoreGraphicsState()
        fillOval(NSRect(x: 104, y: -100, width: 98, height: 24), .white)
        strokePath(NSBezierPath(ovalIn: NSRect(x: 104, y: -100, width: 98, height: 24)), cInk, 5)
        drawStr("V我50", x: 112, y: -72, w: 88, h: 40, size: 22, weight: .heavy, color: cRed)
    case .woodenFish:
        outlinedOval(NSRect(x: 30, y: -44, width: 150, height: 58), hex(0xC87832), cInk, 6)
        let slit = NSBezierPath()
        slit.move(to: NSPoint(x: 58, y: -20)); slit.curve(to: NSPoint(x: 128, y: -22), controlPoint1: NSPoint(x: 80, y: -8), controlPoint2: NSPoint(x: 106, y: -10))
        strokePath(slit, cInk, 5)
        fillOval(NSRect(x: 62, y: -32, width: 10, height: 10), cInk)
        line([NSPoint(x: 160, y: -66), NSPoint(x: 206, y: -104)], cInk, 8)
        fillOval(NSRect(x: 194, y: -118, width: 28, height: 28), hex(0xC87832))
        strokePath(NSBezierPath(ovalIn: NSRect(x: 194, y: -118, width: 28, height: 28)), cInk, 5)
        drawStr("+1", x: 182, y: -170, w: 80, h: 44, size: 34, weight: .heavy, color: hex(0xFFD43B))
    case .rose:
        line([NSPoint(x: 116, y: -116), NSPoint(x: 132, y: -216)], hex(0x2FA25B), 7)
        fillPoly([NSPoint(x: 126, y: -160), NSPoint(x: 156, y: -176), NSPoint(x: 134, y: -186)], hex(0x3EC477))
        let cx: CGFloat = 132, cy: CGFloat = -224
        for i in 0..<5 {
            let ang = CGFloat(i) / 5 * .pi * 2
            fillOval(NSRect(x: cx + cos(ang) * 18 - 22, y: cy + sin(ang) * 18 - 22, width: 44, height: 44), hex(0x3D7BFF))
        }
        fillOval(NSRect(x: cx - 16, y: cy - 16, width: 32, height: 32), hex(0x8FCBFF))
        fillOval(NSRect(x: cx - 6, y: cy - 6, width: 12, height: 12), hex(0x2C5BD8))
    case .basketball:
        let r = NSRect(x: 122, y: -88, width: 78, height: 78)
        fillOval(r, hex(0xF58B2B))
        strokePath(NSBezierPath(ovalIn: r), cInk, 5)
        line([NSPoint(x: 122, y: -49), NSPoint(x: 200, y: -49)], cInk, 4)
        line([NSPoint(x: 161, y: -88), NSPoint(x: 161, y: -10)], cInk, 4)
        let a1 = NSBezierPath(); a1.move(to: NSPoint(x: 138, y: -80)); a1.curve(to: NSPoint(x: 138, y: -18), controlPoint1: NSPoint(x: 152, y: -62), controlPoint2: NSPoint(x: 152, y: -36)); strokePath(a1, cInk, 4)
        let a2 = NSBezierPath(); a2.move(to: NSPoint(x: 184, y: -80)); a2.curve(to: NSPoint(x: 184, y: -18), controlPoint1: NSPoint(x: 170, y: -62), controlPoint2: NSPoint(x: 170, y: -36)); strokePath(a2, cInk, 4)
    case .bell:
        fillOval(NSRect(x: 128, y: -206, width: 60, height: 60), hex(0xFFD43B))
        strokePath(NSBezierPath(ovalIn: NSRect(x: 128, y: -206, width: 60, height: 60)), cInk, 6)
        fillOval(NSRect(x: 150, y: -184, width: 16, height: 16), cInk)
        for i in 0..<2 {
            let rr = NSRect(x: 112 - CGFloat(i) * 14, y: -222 - CGFloat(i) * 14, width: 92 + CGFloat(i) * 28, height: 92 + CGFloat(i) * 28)
            let p = NSBezierPath(ovalIn: rr)
            strokePath(p, hex(0xFFFFFF, 0.85 - CGFloat(i) * 0.3), 5)
        }
    case .questionMarks:
        fillRound(NSRect(x: -296, y: -372, width: 116, height: 116), 30, hex(0xFFFFFF, 0.9))
        drawStr("?", x: -296, y: -360, w: 116, h: 100, size: 84, weight: .heavy, color: cPurple, align: .center)
        fillRound(NSRect(x: 196, y: -330, width: 94, height: 94), 26, hex(0xFFFFFF, 0.9))
        drawStr("?", x: 196, y: -320, w: 94, h: 80, size: 66, weight: .heavy, color: cBlue, align: .center)
        fillRound(NSRect(x: 188, y: -112, width: 72, height: 72), 22, hex(0xFFFFFF, 0.9))
        drawStr("!", x: 188, y: -106, w: 72, h: 64, size: 52, weight: .heavy, color: cRed, align: .center)
    case .star:
        sparkle(160, -176, 30, hex(0xFFE37A))
        sparkle(212, -120, 16, hex(0xFFFFFF))
        sparkle(-172, -120, 20, hex(0xFFE37A))
        sparkle(-140, -60, 12, hex(0xFFFFFF))
    case .speaker:
        outlinedRound(NSRect(x: 190, y: -190, width: 112, height: 160), 16, hex(0x2A2A38), cInk, 6)
        fillOval(NSRect(x: 212, y: -146, width: 68, height: 68), hex(0x4B4B63))
        fillOval(NSRect(x: 224, y: -134, width: 44, height: 44), hex(0x181822))
        fillOval(NSRect(x: 222, y: -170, width: 48, height: 48), hex(0x4B4B63))
        fillOval(NSRect(x: 234, y: -158, width: 24, height: 24), hex(0x181822))
        drawStr("♪", x: 296, y: -236, w: 60, h: 60, size: 54, weight: .bold, color: cYellow)
        drawStr("♫", x: 160, y: -286, w: 60, h: 60, size: 46, weight: .bold, color: cPink)
    case .sash:
        line([NSPoint(x: -62, y: -152), NSPoint(x: 54, y: -68)], cInk, 40)
        line([NSPoint(x: -62, y: -152), NSPoint(x: 54, y: -68)], cRed, 30)
        drawStr("抽象", x: -46, y: -146, w: 96, h: 60, size: 28, weight: .heavy, color: hex(0xFFE37A))
    case .grass:
        for i in 0..<5 {
            let dx = CGFloat(i - 2) * 9
            let p = NSBezierPath()
            p.move(to: NSPoint(x: 30, y: -198))
            p.curve(to: NSPoint(x: 30 + dx * 2, y: -236 - abs(dx)), controlPoint1: NSPoint(x: 30 + dx * 0.4, y: -210), controlPoint2: NSPoint(x: 30 + dx * 1.4, y: -226))
            strokePath(p, hex(0x3BB25B), 6)
        }
    case .neon:
        drawStr("下班", x: 240, y: -330, w: 200, h: 100, size: 78, weight: .heavy, color: hex(0x3BE8FF))
        drawStr("准点", x: -330, y: -230, w: 200, h: 100, size: 64, weight: .heavy, color: hex(0xFF6BCB))
    case .confetti:
        for i in 0..<22 {
            let fx = -380 + CGFloat((i * 137) % 760)
            let fy = -410 + CGFloat((i * 89) % 380)
            let c = [cRed, cBlue, cYellow, cGreen, cPink, cPurple][i % 6]
            if i % 3 == 0 { sparkle(fx, fy, 12 + CGFloat(i % 3) * 3, c) }
            else { fillRound(NSRect(x: fx, y: fy, width: 14, height: 8), 3, c) }
        }
    case .lightBeam:
        for i in 0..<9 {
            let ang = -CGFloat.pi * 0.86 + CGFloat(i) * .pi * 0.09
            let p = NSBezierPath()
            let x1 = cos(ang) * 420, y1 = -170 + sin(ang) * 420
            let x2 = cos(ang + 0.035) * 420, y2 = -170 + sin(ang + 0.035) * 420
            p.move(to: NSPoint(x: 0, y: -170)); p.line(to: NSPoint(x: x1, y: y1)); p.line(to: NSPoint(x: x2, y: y2)); p.close()
            fillPath(p, hex(0xFFE37A, 0.4))
        }
    case .lightning:
        let bolt = [NSPoint(x: 214, y: -410), NSPoint(x: 160, y: -250), NSPoint(x: 204, y: -250), NSPoint(x: 176, y: -110), NSPoint(x: 268, y: -280), NSPoint(x: 222, y: -280), NSPoint(x: 270, y: -410)]
        fillPoly(bolt, hex(0xFFE37A))
        line(bolt + [bolt[0]], hex(0xFFFFFF), 4)
    case .stars:
        for (sx, sy, sr) in [(220.0, -300.0, 18.0), (270.0, -210.0, 10.0), (-250.0, -280.0, 14.0), (-200.0, -190.0, 9.0), (160.0, -120.0, 8.0)] {
            sparkle(CGFloat(sx), CGFloat(sy), CGFloat(sr), hex(0xFFE37A))
        }
    case .boxes:
        for (bx, by, bw, bh, c) in [(-160.0, -338.0, 96.0, 82.0, UInt32(0x9B7CFF)), (150.0, -320.0, 84.0, 72.0, UInt32(0x3BE8FF))] {
            let r = roundRect(NSRect(x: bx, y: by, width: bw, height: bh), 16)
            fillPath(r, hex(c, 0.35)); strokePath(r, hex(c, 0.95), 5)
            drawStr("?", x: bx, y: by + 8, w: bw, h: bh - 12, size: 48, weight: .heavy, color: hex(c))
        }
    case .pillow, .coconut, .grill, .ringLight, .none:
        break
    }
}

private func drawNaiRig(pose: Pose, expr: Expr, acc: Acc, prop: Prop, shadow: Bool) {
    if shadow && pose != .float && pose != .lie {
        fillOval(NSRect(x: -96, y: -22, width: 192, height: 36), hex(0x000000, 0.10))
    }

    // 尾巴
    let tail = NSBezierPath()
    tail.move(to: NSPoint(x: 62, y: -72))
    tail.curve(to: NSPoint(x: 160, y: -112), controlPoint1: NSPoint(x: 116, y: -58), controlPoint2: NSPoint(x: 158, y: -74))
    strokePath(tail, cInk, 42)
    strokePath(tail, cYellow, 30)
    let tailTip = NSRect(x: 142, y: -132, width: 48, height: 48)
    outlinedOval(tailTip, cOrange, cInk, 6)

    // 脚
    switch pose {
    case .run:
        outlinedOval(NSRect(x: 30, y: -34, width: 68, height: 36), cOrange, cInk, 6)
        outlinedOval(NSRect(x: -104, y: -22, width: 68, height: 36), cOrange, cInk, 6)
    case .float:
        outlinedOval(NSRect(x: -66, y: 4, width: 56, height: 32), cOrange, cInk, 6)
        outlinedOval(NSRect(x: 8, y: 10, width: 56, height: 32), cOrange, cInk, 6)
    case .sit:
        outlinedOval(NSRect(x: -82, y: -26, width: 72, height: 34), cOrange, cInk, 6)
        outlinedOval(NSRect(x: 10, y: -26, width: 72, height: 34), cOrange, cInk, 6)
    case .peek:
        break
    default:
        outlinedOval(NSRect(x: -76, y: -28, width: 68, height: 36), cOrange, cInk, 6)
        outlinedOval(NSRect(x: 8, y: -28, width: 68, height: 36), cOrange, cInk, 6)
    }

    // 身体
    let bodyRect = NSRect(x: -88, y: -172, width: 176, height: 172)
    fillOval(bodyRect, cYellow)
    strokePath(NSBezierPath(ovalIn: bodyRect), cInk, 7)
    fillOval(NSRect(x: -50, y: -140, width: 100, height: 110), cBelly)

    // 肚子上的小图案
    if acc == .tie || acc == .lanyard {
        // 领带 / 工牌在配饰里画
    } else {
        fillOval(NSRect(x: -14, y: -110, width: 28, height: 28), hex(0xFFFFFF, 0.55))
    }

    // 键盘姿势：面前放一台笔记本电脑
    if pose == .keyboard {
        outlinedRound(NSRect(x: -92, y: -80, width: 184, height: 74), 12, hex(0xC9D6EA), cInk, 6)
        fillOval(NSRect(x: -13, y: -50, width: 26, height: 26), hex(0x8FA6D8))
        fillRound(NSRect(x: -102, y: -12, width: 204, height: 14), 6, hex(0xE6ECF5))
        strokePath(roundRect(NSRect(x: -102, y: -12, width: 204, height: 14), 6), cInk, 5)
    }

    // 手臂
    drawArms(pose: pose)

    // 头 + 脸 + 配饰
    drawHead(expr: expr, acc: acc)

    // 道具
    drawLocalProps(pose: pose, prop: prop)
}

func drawNai(x: CGFloat, y: CGFloat, s: CGFloat, pose: Pose, expr: Expr, acc: Acc, prop: Prop = .none, shadow: Bool = true) {
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: x, yBy: y)
    t.scale(by: s)
    t.concat()
    drawNaiRig(pose: pose, expr: expr, acc: acc, prop: prop, shadow: shadow)
    NSGraphicsContext.restoreGraphicsState()
}

func drawNaiTilted(x: CGFloat, y: CGFloat, s: CGFloat, angle: CGFloat, pose: Pose = .stand, expr: Expr, acc: Acc, prop: Prop = .none, shadow: Bool = false) {
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: x, yBy: y)
    t.rotate(byDegrees: angle)
    t.scale(by: s)
    t.concat()
    drawNaiRig(pose: pose, expr: expr, acc: acc, prop: prop, shadow: shadow)
    NSGraphicsContext.restoreGraphicsState()
}

/// 只画一颗奶龙头，用于菜单栏图标、logo 等。
func drawNaiHead(cx: CGFloat, cy: CGFloat, h: CGFloat, expr: Expr = .happy, acc: Acc = .none) {
    let s = h / 236
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: cx, yBy: cy + 258 * s)
    t.scale(by: s)
    t.concat()
    drawHead(expr: expr, acc: acc)
    NSGraphicsContext.restoreGraphicsState()
}

// MARK: - Scene backdrops (1000 x 460 design space)

private func drawStarsSky(_ n: Int, seed: Int, _ color: NSColor = .white) {
    for i in 0..<n {
        let x = CGFloat((i * 131 + seed * 17) % 980) + 10
        let y = CGFloat((i * 67 + seed * 29) % 250) + 12
        let r = CGFloat((i % 4) + 1) * 0.9
        fillOval(NSRect(x: x - r, y: y - r, width: r * 2, height: r * 2), color)
    }
}

private func drawOffice(dark: Bool) {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), dark ? 0x1B2142 : 0xDDEBFF, dark ? 0x3A3560 : 0xFAF3E4)
    // 地板
    fillRound(NSRect(x: -20, y: 384, width: 1040, height: 100), 0, hex(dark ? 0x27243F : 0xE9D9BE))
    // 窗
    let win = NSRect(x: 56, y: 62, width: 236, height: 196)
    if dark {
        fillRound(win, 18, hex(0x0E1633)); strokePath(roundRect(win, 18), hex(0x8D96C8), 10)
        fillOval(NSRect(x: 206, y: 96, width: 50, height: 50), hex(0xFFF1BE))
        for i in 0..<10 {
            fillOval(NSRect(x: 76 + CGFloat((i * 53) % 190), y: 86 + CGFloat((i * 37) % 120), width: 5, height: 5), .white)
        }
    } else {
        gradientRound(win, 18, 0x8FD4FF, 0xE8F6FF)
        strokePath(roundRect(win, 18), hex(0xFFFFFF), 10)
        fillOval(NSRect(x: 212, y: 88, width: 48, height: 48), hex(0xFFE37A))
        cloud(120, 150, 90, hex(0xFFFFFF, 0.9))
    }
    line([NSPoint(x: 174, y: 66), NSPoint(x: 174, y: 256)], dark ? hex(0x8D96C8) : .white, 8)
    // 便利贴
    for (i, c) in [0xFFE37A, 0xFFB1C1, 0x7FD8FF].enumerated() {
        let r = NSRect(x: 330 + CGFloat(i) * 52, y: 88 + CGFloat(i % 2) * 20, width: 44, height: 44)
        fillRound(r, 6, hex(UInt32(c)))
        line([NSPoint(x: r.minX + 8, y: r.minY + 16), NSPoint(x: r.maxX - 8, y: r.minY + 16)], hex(0x000000, 0.25), 4)
    }
    // 显示器
    if dark {
        fillRound(NSRect(x: 760, y: 214, width: 176, height: 124), 14, hex(0x121730))
        strokePath(roundRect(NSRect(x: 760, y: 214, width: 176, height: 124), 14), hex(0x5B6CFF), 6)
        for i in 0..<5 {
            fillRound(NSRect(x: 778, y: 232 + CGFloat(i) * 18, width: CGFloat([86, 118, 62, 134, 96][i]), height: 8), 4, hex([0x3BE8FF, 0xFF6BCB, 0xFFE37A, 0x7CFFB2, 0x8D96C8][i], 0.9))
        }
    } else {
        outlinedRound(NSRect(x: 760, y: 214, width: 176, height: 124), 14, hex(0xFFFFFF), cInk, 6)
        for i in 0..<5 {
            fillRound(NSRect(x: 778, y: 232 + CGFloat(i) * 18, width: CGFloat([86, 118, 62, 134, 96][i]), height: 8), 4, hex([0x7CC8FF, 0xFFD43B, 0xFF8E9A, 0x7CFFB2, 0xC9D6EA][i]))
        }
        fillRound(NSRect(x: 838, y: 338, width: 20, height: 30), 4, hex(0xC9D2E0))
        fillRound(NSRect(x: 804, y: 366, width: 88, height: 12), 6, hex(0xC9D2E0))
    }
    // 绿植
    fillRound(NSRect(x: 32, y: 336, width: 64, height: 58), 10, hex(0xE08B4C))
    for i in 0..<5 {
        let ang = CGFloat(i - 2) * 0.36
        let p = NSBezierPath()
        p.move(to: NSPoint(x: 64, y: 338))
        p.curve(to: NSPoint(x: 64 + sin(ang) * 78, y: 338 - cos(ang) * 78), controlPoint1: NSPoint(x: 64 + sin(ang) * 24, y: 338 - cos(ang) * 34), controlPoint2: NSPoint(x: 64 + sin(ang) * 64, y: 338 - cos(ang) * 56))
        strokePath(p, hex(0x2FA25B), 14)
    }
}

private func drawCubicle() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xDDEBFF, 0xFAF3E4)
    // 两侧工位隔板
    for x in [-40.0, 760.0] {
        let r = NSRect(x: x, y: 140, width: 280, height: 300)
        fillRound(r, 18, hex(0x9FB8DC))
        strokePath(roundRect(r, 18), hex(0x7B96BF), 8)
        for i in 0..<6 {
            for j in 0..<3 {
                fillOval(NSRect(x: r.minX + 30 + CGFloat(i) * 40, y: 180 + CGFloat(j) * 60, width: 8, height: 8), hex(0x8CA7D0))
            }
        }
    }
    // 中间背景：便利贴与时钟
    fillRound(NSRect(x: 356, y: 70, width: 70, height: 70), 10, hex(0xFFE37A))
    fillRound(NSRect(x: 450, y: 96, width: 60, height: 60), 10, hex(0xFFB1C1))
    fillOval(NSRect(x: 560, y: 70, width: 80, height: 80), .white)
    strokePath(NSBezierPath(ovalIn: NSRect(x: 560, y: 70, width: 80, height: 80)), cInk, 6)
    line([NSPoint(x: 600, y: 110), NSPoint(x: 600, y: 86)], cInk, 6)
    line([NSPoint(x: 600, y: 110), NSPoint(x: 620, y: 118)], cInk, 6)
}

private func drawMeeting() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xE6F0FF, 0xF7F0E4)
    outlinedRound(NSRect(x: 150, y: 44, width: 700, height: 258), 20, .white, cInk, 7)
    drawStr("Q4 抽象汇报", x: 180, y: 62, w: 300, h: 44, size: 28, weight: .heavy, color: cInk, align: .left)
    // 柱状图
    for (i, h) in [70.0, 112.0, 92.0, 150.0, 126.0].enumerated() {
        let c = [cBlue, cYellow, cRed, cGreen, cPurple][i]
        fillRound(NSRect(x: 190 + CGFloat(i) * 52, y: 250 - CGFloat(h), width: 34, height: CGFloat(h)), 8, c)
    }
    // 折线
    let pts = [NSPoint(x: 470, y: 220), NSPoint(x: 530, y: 180), NSPoint(x: 590, y: 200), NSPoint(x: 650, y: 140), NSPoint(x: 710, y: 160), NSPoint(x: 770, y: 108)]
    line(pts, cRed, 6)
    for p in pts { fillOval(NSRect(x: p.x - 8, y: p.y - 8, width: 16, height: 16), cRed) }
    // 会议桌
    fillRound(NSRect(x: -20, y: 382, width: 1040, height: 90), 0, hex(0xC99866))
    fillRound(NSRect(x: -20, y: 382, width: 1040, height: 16), 0, hex(0xE3B98C))
    // 桌上的杯子/名牌
    for x in [110.0, 250.0, 720.0, 860.0] {
        fillRound(NSRect(x: x, y: 350, width: 46, height: 32), 6, .white)
        strokePath(roundRect(NSRect(x: x, y: 350, width: 46, height: 32), 6), cInk, 4)
    }
}

private func drawLava() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xFF5B3A, 0xFFC23C)
    fillOval(NSRect(x: 760, y: 40, width: 120, height: 120), hex(0xFFE37A))
    // 火山
    fillPoly([NSPoint(x: 40, y: 370), NSPoint(x: 200, y: 150), NSPoint(x: 360, y: 370)], hex(0xB8371E))
    fillPoly([NSPoint(x: 150, y: 216), NSPoint(x: 200, y: 150), NSPoint(x: 250, y: 216), NSPoint(x: 226, y: 246), NSPoint(x: 200, y: 224), NSPoint(x: 174, y: 246)], hex(0xFFD43B))
    // 岩浆地面
    fillRound(NSRect(x: -20, y: 372, width: 1040, height: 110), 0, hex(0xFF7A2E))
    for i in 0..<5 {
        fillOval(NSRect(x: 40 + CGFloat(i) * 200, y: 392 + CGFloat(i % 2) * 22, width: 120, height: 28), hex(0xFFD43B, 0.8))
    }
    // 热浪
    for i in 0..<4 {
        let p = NSBezierPath()
        let x = 120 + CGFloat(i) * 220
        p.move(to: NSPoint(x: x, y: 90)); p.curve(to: NSPoint(x: x, y: 190), controlPoint1: NSPoint(x: x - 24, y: 120), controlPoint2: NSPoint(x: x + 24, y: 160))
        strokePath(p, hex(0xFFFFFF, 0.5), 5)
    }
}

private func drawRainWindow() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x1B2346, 0x37426E)
    // 大窗
    let win = NSRect(x: 150, y: 46, width: 700, height: 330)
    fillRound(win, 24, hex(0x2F4270))
    NSGraphicsContext.saveGraphicsState(); roundRect(win, 24).addClip()
    gradientFill(win, 0x24365E, 0x4A5E93)
    // 城市剪影
    for (i, h) in [120.0, 170.0, 90.0, 150.0, 200.0, 110.0, 160.0, 130.0].enumerated() {
        let w = 86.0
        fillRound(NSRect(x: 160 + CGFloat(i) * 86, y: 376 - CGFloat(h), width: w, height: CGFloat(h) + 20), 6, hex(0x182342))
        for j in 0..<4 {
            fillRound(NSRect(x: 176 + CGFloat(i) * 86, y: 376 - CGFloat(h) + 18 + CGFloat(j) * 28, width: 14, height: 12), 3, hex([0xFFE37A, 0x7FD8FF, 0xFFB1C1, 0x7CFFB2][(i + j) % 4], 0.75))
        }
    }
    // 雨丝
    for i in 0..<34 {
        let x = 160 + CGFloat((i * 97) % 680)
        let y = 54 + CGFloat((i * 53) % 260)
        line([NSPoint(x: CGFloat(x), y: y), NSPoint(x: CGFloat(x) - 10, y: y + 44)], hex(0xB8D8FF, 0.4), 4)
    }
    NSGraphicsContext.restoreGraphicsState()
    strokePath(roundRect(win, 24), hex(0x8FA6D8), 12)
    line([NSPoint(x: 500, y: 52), NSPoint(x: 500, y: 370)], hex(0x8FA6D8), 10)
    line([NSPoint(x: 156, y: 214), NSPoint(x: 844, y: 214)], hex(0x8FA6D8), 10)
    // 窗台
    fillRound(NSRect(x: 100, y: 376, width: 800, height: 30), 10, hex(0x9AA8CE))
    fillRound(NSRect(x: -20, y: 420, width: 1040, height: 50), 0, hex(0x252B4A))
    // 窗帘
    for x in [0.0, 900.0] {
        fillRound(NSRect(x: x, y: 20, width: 100, height: 380), 30, hex(0x45407A))
    }
}

private func drawGym() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xE4F7EC, 0xFBF3E3)
    fillRound(NSRect(x: -20, y: 384, width: 1040, height: 90), 0, hex(0xD9C8AC))
    fillRound(NSRect(x: 250, y: 402, width: 500, height: 50), 14, hex(0x3CB371, 0.6))
    // 哑铃架
    fillRound(NSRect(x: 40, y: 180, width: 230, height: 180), 16, hex(0xB6C3D6))
    strokePath(roundRect(NSRect(x: 40, y: 180, width: 230, height: 180), 16), cInk, 6)
    for i in 0..<2 {
        for j in 0..<2 {
            let y = 220 + CGFloat(i) * 70
            let x = 66 + CGFloat(j) * 110
            line([NSPoint(x: x, y: y), NSPoint(x: x + 72, y: y)], cInk, 10)
            fillRound(NSRect(x: x - 8, y: y - 20, width: 20, height: 40), 6, hex(0x5B6478))
            fillRound(NSRect(x: x + 60, y: y - 20, width: 20, height: 40), 6, hex(0x5B6478))
        }
    }
    // 海报
    fillRound(NSRect(x: 780, y: 70, width: 170, height: 220), 16, .white)
    strokePath(roundRect(NSRect(x: 780, y: 70, width: 170, height: 220), 16), cInk, 6)
    drawStr("动起来", x: 790, y: 100, w: 150, h: 100, size: 42, weight: .heavy, color: cRed)
    fillPoly(starPoints(cx: 865, cy: 220, outer: 38, inner: 18, n: 5), cYellow)
}

private func drawBedroom() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x1B2346, 0x333B6E)
    drawStarsSky(26, seed: 3, hex(0xFFFFFF, 0.8))
    // 窗与月亮
    let win = NSRect(x: 760, y: 50, width: 190, height: 170)
    fillRound(win, 18, hex(0x0F1733)); strokePath(roundRect(win, 18), hex(0x8FA6D8), 9)
    fillOval(NSRect(x: 860, y: 86, width: 56, height: 56), hex(0xFFF1BE))
    // 床
    fillRound(NSRect(x: 36, y: 250, width: 44, height: 190), 12, hex(0x7B4A2B))
    fillRound(NSRect(x: 70, y: 330, width: 860, height: 118), 26, hex(0x5A6BC4))
    fillRound(NSRect(x: 70, y: 330, width: 860, height: 44), 22, hex(0x8090E0))
    // 枕头
    fillRound(NSRect(x: 96, y: 292, width: 170, height: 62), 26, .white)
    // 床头柜与台灯
    fillRound(NSRect(x: 790, y: 340, width: 110, height: 100), 12, hex(0x7B4A2B))
    fillPoly([NSPoint(x: 820, y: 300), NSPoint(x: 870, y: 300), NSPoint(x: 858, y: 252), NSPoint(x: 832, y: 252)], hex(0xFFE37A))
    line([NSPoint(x: 845, y: 300), NSPoint(x: 845, y: 342)], cInk, 6)
    fillRound(NSRect(x: 720, y: 404, width: 300, height: 60), 0, hex(0x1E2547))
}

private func drawBeach(sunset: Bool) {
    if sunset {
        gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xFF8B5E, 0xFFD08A)
        fillOval(NSRect(x: 400, y: 190, width: 200, height: 200), hex(0xFFE07A))
        fillRound(NSRect(x: 0, y: 300, width: 1000, height: 90), 0, hex(0x6C5AA8))
        for i in 0..<5 {
            fillRound(NSRect(x: 430 + CGFloat(i % 2) * 24, y: 318 + CGFloat(i) * 14, width: 150 - CGFloat(i) * 20, height: 8), 4, hex(0xFFE07A, 0.8))
        }
        fillRound(NSRect(x: 0, y: 388, width: 1000, height: 90), 0, hex(0xE8B07A))
        // 椰树剪影
        fillRound(NSRect(x: 70, y: 150, width: 22, height: 300), 10, hex(0x4B3358))
        for i in 0..<5 {
            let p = NSBezierPath()
            p.move(to: NSPoint(x: 80, y: 156))
            p.curve(to: NSPoint(x: 80 + CGFloat([-120, -70, 80, 130, 40][i]), y: 156 - CGFloat([20, 80, 80, 20, -10][i]) + 10), controlPoint1: NSPoint(x: 80 + CGFloat([-30, -20, 20, 30, 10][i]), y: 130), controlPoint2: NSPoint(x: 80 + CGFloat([-80, -50, 50, 80, 30][i]), y: 120))
            strokePath(p, hex(0x4B3358), 16)
        }
    } else {
        gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x7FD4FF, 0xDDF5FF)
        fillOval(NSRect(x: 800, y: 54, width: 90, height: 90), hex(0xFFE37A))
        cloud(180, 100, 150, hex(0xFFFFFF, 0.95))
        cloud(620, 70, 110, hex(0xFFFFFF, 0.9))
        fillRound(NSRect(x: 0, y: 286, width: 1000, height: 90), 0, hex(0x45B7E8))
        for i in 0..<4 {
            fillRound(NSRect(x: 60 + CGFloat(i) * 240, y: 310 + CGFloat(i % 2) * 22, width: 120, height: 9), 5, hex(0xFFFFFF, 0.7))
        }
        fillRound(NSRect(x: 0, y: 372, width: 1000, height: 110), 0, hex(0xFFE3A3))
        // 椰树
        let trunk = NSBezierPath()
        trunk.move(to: NSPoint(x: 96, y: 430)); trunk.curve(to: NSPoint(x: 76, y: 150), controlPoint1: NSPoint(x: 120, y: 330), controlPoint2: NSPoint(x: 48, y: 240))
        strokePath(trunk, cInk, 26); strokePath(trunk, hex(0xA9714B), 16)
        for i in 0..<5 {
            let ang = -CGFloat.pi * 0.9 + CGFloat(i) * 0.42
            let p = NSBezierPath()
            p.move(to: NSPoint(x: 76, y: 150))
            p.curve(to: NSPoint(x: 76 + cos(ang) * 130, y: 150 + sin(ang) * 70 + 56), controlPoint1: NSPoint(x: 76 + cos(ang) * 50, y: 150 + sin(ang) * 20 - 30), controlPoint2: NSPoint(x: 76 + cos(ang) * 100, y: 150 + sin(ang) * 50 + 10))
            strokePath(p, hex(0x2FA25B), 18)
        }
    }
}

private func drawAbstract() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xFFF3C4, 0xFFE1F0)
    // 大字背景
    drawStr("抽象", x: 180, y: 40, w: 640, h: 300, size: 220, weight: .heavy, color: hex(0xFFFFFF, 0.55), align: .center)
    // 棋盘地板
    let colors = [hex(0xFF9DC0), hex(0x7FD8FF), hex(0xFFE37A), hex(0x9BE8B0)]
    for r in 0..<2 {
        for c in 0..<10 {
            let r2 = NSRect(x: CGFloat(c) * 100 - 10, y: 340 + CGFloat(r) * 60, width: 104, height: 62)
            fillRound(r2, 0, colors[(r + c) % 4])
        }
    }
    // 漂浮的抽象几何
    fillOval(NSRect(x: 60, y: 70, width: 110, height: 110), cBlue)
    fillRound(NSRect(x: 802, y: 88, width: 110, height: 110), 20, cRed)
    fillPoly([NSPoint(x: 300, y: 20), NSPoint(x: 360, y: 110), NSPoint(x: 240, y: 110)], cGreen)
    let spiral = NSBezierPath()
    for i in 0..<46 {
        let ang = CGFloat(i) * 0.36
        let r = 6 + CGFloat(i) * 1.8
        let p = NSPoint(x: 880 + cos(ang) * r, y: 270 + sin(ang) * r)
        if i == 0 { spiral.move(to: p) } else { spiral.line(to: p) }
    }
    strokePath(spiral, cPurple, 7)
    // 一只抽象的眼睛
    let eye = NSBezierPath(ovalIn: NSRect(x: 96, y: 236, width: 130, height: 76))
    fillPath(eye, .white); strokePath(eye, cInk, 7)
    fillOval(NSRect(x: 142, y: 250, width: 48, height: 48), cInk)
    fillOval(NSRect(x: 154, y: 260, width: 14, height: 14), .white)
}

private func drawCosmos() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x160D3A, 0x3A1C71)
    fillOval(NSRect(x: 120, y: 60, width: 340, height: 340), hex(0xFF6BCB, 0.20))
    fillOval(NSRect(x: 560, y: 160, width: 420, height: 420), hex(0x3BE8FF, 0.16))
    drawStarsSky(40, seed: 7)
    sparkle(150, 110, 26, hex(0xFFE37A))
    sparkle(830, 80, 20, hex(0xFFFFFF))
    sparkle(700, 330, 14, hex(0xFFE37A))
    // 带环行星
    let ring = NSBezierPath(ovalIn: NSRect(x: 760, y: 274, width: 190, height: 46))
    strokePath(ring, hex(0xFFE37A), 10)
    fillOval(NSRect(x: 786, y: 236, width: 128, height: 118), hex(0xFF9F5A))
    // 金色光路
    let path = NSBezierPath()
    path.move(to: NSPoint(x: 20, y: 430))
    path.curve(to: NSPoint(x: 980, y: 400), controlPoint1: NSPoint(x: 300, y: 330), controlPoint2: NSPoint(x: 680, y: 490))
    strokePath(path, hex(0xFFE37A, 0.35), 70)
    strokePath(path, hex(0xFFE37A, 0.8), 20)
    // 星球
    outlinedOval(NSRect(x: 100, y: 300, width: 90, height: 90), hex(0x6BC8FF), hex(0xFFFFFF, 0.8), 5)
    fillOval(NSRect(x: 100, y: 300, width: 90, height: 90), hex(0x6BC8FF, 0.8))
    strokePath(NSBezierPath(ovalIn: NSRect(x: 100, y: 300, width: 90, height: 90)), hex(0xFFFFFF, 0.7), 4)
}

private func drawSubway() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xDCE5F2, 0xF0F4FA)
    fillRound(NSRect(x: 0, y: 0, width: 1000, height: 54), 0, hex(0xC3D2E8))
    // 车窗
    for x in [70.0, 560.0] {
        let r = NSRect(x: x, y: 86, width: 380, height: 178)
        gradientRound(r, 22, 0x8FD4FF, 0xE3F5FF)
        strokePath(roundRect(r, 22), hex(0x7B96BF), 12)
        cloud(x + 110, 170, 110, hex(0xFFFFFF, 0.95))
        fillRound(NSRect(x: x + 16, y: 286, width: 348, height: 14), 7, hex(0xFFFFFF, 0.55))
    }
    // 座椅
    fillRound(NSRect(x: -20, y: 340, width: 1040, height: 140), 0, hex(0x4A7BC8))
    fillRound(NSRect(x: -20, y: 340, width: 1040, height: 26), 0, hex(0x6B98E0))
    // 扶手杆
    line([NSPoint(x: 500, y: 0), NSPoint(x: 500, y: 460)], hex(0x9BA9BF), 18)
    line([NSPoint(x: 60, y: 30), NSPoint(x: 940, y: 30)], hex(0x9BA9BF), 18)
    for x in [200.0, 340.0, 660.0, 800.0] {
        line([NSPoint(x: x, y: 30), NSPoint(x: x, y: 80)], hex(0x9BA9BF), 8)
        let ringP = NSBezierPath(ovalIn: NSRect(x: x - 26, y: 80, width: 52, height: 60))
        strokePath(ringP, hex(0x6B7A93), 10)
    }
    drawStr("早八专线", x: 820, y: 372, w: 160, h: 44, size: 26, weight: .heavy, color: hex(0xFFFFFF, 0.85), align: .center)
}

private func drawPasture() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x9EDCFF, 0xE9F8FF)
    fillOval(NSRect(x: 820, y: 46, width: 86, height: 86), hex(0xFFE37A))
    cloud(160, 90, 150, .white)
    cloud(600, 60, 120, hex(0xFFFFFF, 0.9))
    fillOval(NSRect(x: -100, y: 250, width: 560, height: 300), hex(0x8EDB7A))
    fillOval(NSRect(x: 420, y: 280, width: 760, height: 300), hex(0x6FCF6B))
    fillRound(NSRect(x: 0, y: 390, width: 1000, height: 90), 0, hex(0x54B85E))
    // 栅栏
    for i in 0..<7 {
        let x = 40 + CGFloat(i) * 140
        fillRound(NSRect(x: x, y: 320, width: 18, height: 96), 6, .white)
        strokePath(roundRect(NSRect(x: x, y: 320, width: 18, height: 96), 6), cInk, 4)
    }
    line([NSPoint(x: 20, y: 350), NSPoint(x: 980, y: 350)], .white, 16)
    line([NSPoint(x: 20, y: 384), NSPoint(x: 980, y: 384)], .white, 16)
    line([NSPoint(x: 20, y: 350), NSPoint(x: 980, y: 350)], cInk, 4)
    // 草
    for i in 0..<10 {
        let x = 30 + CGFloat((i * 97) % 950)
        line([NSPoint(x: x, y: 430), NSPoint(x: x - 8, y: 408)], hex(0x2F9A4E), 6)
        line([NSPoint(x: x, y: 430), NSPoint(x: x + 10, y: 404)], hex(0x2F9A4E), 6)
    }
}

private func drawCafe() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xF7E8D0, 0xEAD3AE)
    // 遮阳棚
    for i in 0..<20 {
        fillRound(NSRect(x: CGFloat(i) * 50, y: -4, width: 52, height: 46), 0, i % 2 == 0 ? hex(0xD95A4A) : hex(0xFFF6E8))
    }
    for i in 0..<20 { fillOval(NSRect(x: CGFloat(i) * 50, y: 30, width: 50, height: 30), i % 2 == 0 ? hex(0xD95A4A) : hex(0xFFF6E8)) }
    // 窗
    let win = NSRect(x: 60, y: 100, width: 330, height: 200)
    gradientRound(win, 18, 0x9AD8FF, 0xE8F6FF)
    strokePath(roundRect(win, 18), hex(0x8B5E3C), 12)
    line([NSPoint(x: 225, y: 100), NSPoint(x: 225, y: 300)], hex(0x8B5E3C), 8)
    cloud(140, 160, 90, hex(0xFFFFFF, 0.95))
    // 菜单板
    outlinedRound(NSRect(x: 690, y: 90, width: 250, height: 240), 18, hex(0x2F3A36), hex(0x8B5E3C), 10)
    drawStr("今日续命", x: 700, y: 108, w: 230, h: 50, size: 32, weight: .heavy, color: hex(0xFFE37A))
    drawStr("奶茶 · 咖啡\n美式 · 拿铁\n第二杯半价", x: 700, y: 168, w: 230, h: 140, size: 24, weight: .medium, color: hex(0xFFF6E8))
    // 吧台
    fillRound(NSRect(x: -20, y: 374, width: 1040, height: 100), 0, hex(0x8B5E3C))
    fillRound(NSRect(x: -20, y: 360, width: 1040, height: 26), 0, hex(0xB98254))
    // 吊灯
    for x in [430.0, 600.0] {
        line([NSPoint(x: x, y: 46), NSPoint(x: x, y: 120)], cInk, 5)
        fillPoly([NSPoint(x: x - 40, y: 150), NSPoint(x: x + 40, y: 150), NSPoint(x: x + 24, y: 116), NSPoint(x: x - 24, y: 116)], hex(0xFFD43B))
        fillOval(NSRect(x: x - 16, y: 138, width: 32, height: 20), hex(0xFFF1BE))
    }
}

private func drawKFC() {
    fillRound(NSRect(x: 0, y: 0, width: 1000, height: 460), 0, hex(0xFFE9E4))
    // 两侧红白条纹
    for i in 0..<5 {
        if i % 2 == 0 {
            fillRound(NSRect(x: CGFloat(i) * 40 - 10, y: 0, width: 40, height: 460), 0, hex(0xE23B3B))
            fillRound(NSRect(x: 1000 - 190 + CGFloat(i) * 40, y: 0, width: 40, height: 460), 0, hex(0xE23B3B))
        }
    }
    // 招牌（放左边，别被奶龙的大脑袋挡住）
    outlinedRound(NSRect(x: 34, y: 40, width: 300, height: 194), 26, .white, cInk, 8)
    drawStr("疯狂", x: 44, y: 50, w: 280, h: 80, size: 66, weight: .heavy, color: hex(0xE23B3B))
    drawStr("星期四", x: 44, y: 128, w: 280, h: 80, size: 66, weight: .heavy, color: hex(0xE23B3B))
    outlinedRound(NSRect(x: 70, y: 250, width: 228, height: 54), 16, cYellow, cInk, 5)
    drawStr("V 我 50", x: 70, y: 261, w: 228, h: 36, size: 30, weight: .heavy, color: cInk)
    outlinedRound(NSRect(x: 766, y: 190, width: 190, height: 56), 16, cYellow, cInk, 5)
    drawStr("听我理由", x: 766, y: 202, w: 190, h: 36, size: 30, weight: .heavy, color: cInk)
    // 地面棋盘
    for r in 0..<2 {
        for c in 0..<12 {
            let r2 = NSRect(x: CGFloat(c) * 90 - 10, y: 372 + CGFloat(r) * 46, width: 92, height: 48)
            fillRound(r2, 0, (r + c) % 2 == 0 ? hex(0xE23B3B) : hex(0xFFF6E8))
        }
    }
    sparkle(880, 300, 24, hex(0xFFE37A))
    sparkle(130, 330, 18, hex(0xFFE37A))
}

private func drawTemple() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xFFE7C2, 0xFFD08A)
    fillOval(NSRect(x: 420, y: 40, width: 170, height: 170), hex(0xFFF1BE))
    // 寺庙屋顶剪影
    fillPoly([NSPoint(x: 40, y: 330), NSPoint(x: 40, y: 270), NSPoint(x: 120, y: 220), NSPoint(x: 200, y: 270), NSPoint(x: 200, y: 330)], hex(0xB5503A))
    fillPoly([NSPoint(x: 60, y: 330), NSPoint(x: 60, y: 290), NSPoint(x: 120, y: 250), NSPoint(x: 180, y: 290), NSPoint(x: 180, y: 330)], hex(0xD96B4A))
    fillPoly([NSPoint(x: 100, y: 250), NSPoint(x: 120, y: 214), NSPoint(x: 140, y: 250)], hex(0xFFD43B))
    fillRound(NSRect(x: 82, y: 330, width: 76, height: 130), 0, hex(0x8C3B2B))
    // 香炉与烟
    fillRound(NSRect(x: 740, y: 296, width: 130, height: 76), 16, hex(0xB87333))
    strokePath(roundRect(NSRect(x: 740, y: 296, width: 130, height: 76), 16), cInk, 6)
    for i in 0..<3 {
        let x = 778 + CGFloat(i) * 28
        line([NSPoint(x: x, y: 300), NSPoint(x: x, y: 262)], hex(0xC87832), 7)
        fillOval(NSRect(x: x - 6, y: 252, width: 12, height: 12), hex(0xFF6B4D))
        let smoke = NSBezierPath()
        smoke.move(to: NSPoint(x: x, y: 250))
        smoke.curve(to: NSPoint(x: x + 14, y: 190), controlPoint1: NSPoint(x: x - 20, y: 230), controlPoint2: NSPoint(x: x + 34, y: 210))
        strokePath(smoke, hex(0xFFFFFF, 0.7), 6)
    }
    // 地面
    fillRound(NSRect(x: -20, y: 400, width: 1040, height: 80), 0, hex(0xE2A25A))
    // 莲花
    for i in 0..<7 {
        let ang = -CGFloat.pi / 2 + (CGFloat(i) - 3) * 0.32
        let p = NSPoint(x: 900, y: 430)
        let petal = NSBezierPath()
        petal.move(to: p)
        petal.curve(to: NSPoint(x: p.x + cos(ang) * 84, y: p.y + sin(ang) * 84), controlPoint1: NSPoint(x: p.x + cos(ang - 0.3) * 44, y: p.y + sin(ang - 0.3) * 44), controlPoint2: NSPoint(x: p.x + cos(ang + 0.3) * 70, y: p.y + sin(ang + 0.3) * 70))
        strokePath(petal, hex(0xFF9DC0), 12)
    }
}

private func drawNeonCity() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x120B2E, 0x2A1352)
    drawStarsSky(16, seed: 11, hex(0xFFFFFF, 0.5))
    // 楼房
    for (i, h) in [190.0, 270.0, 140.0, 230.0, 300.0, 170.0, 250.0, 150.0, 210.0].enumerated() {
        let w = 112.0
        let x = -20 + CGFloat(i) * 118
        fillRound(NSRect(x: x, y: 460 - CGFloat(h), width: w, height: CGFloat(h)), 8, hex(i % 2 == 0 ? 0x1A1240 : 0x221658))
        for j in 0..<10 {
            let c: UInt32 = [0xFF6BCB, 0x3BE8FF, 0xFFE37A, 0x9B7CFF][(i * 3 + j) % 4]
            fillRound(NSRect(x: x + 18 + CGFloat((j * 37) % 60), y: 460 - CGFloat(h) + 24 + CGFloat(j) * 22, width: 26, height: 10), 3, hex(c, 0.85))
        }
    }
    // 霓虹地面
    fillRound(NSRect(x: -20, y: 420, width: 1040, height: 60), 0, hex(0x0D0824))
    for i in 0..<8 {
        fillRound(NSRect(x: 40 + CGFloat(i) * 130, y: 438, width: 70, height: 8), 4, hex([0xFF6BCB, 0x3BE8FF, 0xFFE37A][i % 3], 0.8))
    }
    // 雨
    for i in 0..<30 {
        let x = CGFloat((i * 83) % 980)
        let y = CGFloat((i * 61) % 380)
        line([NSPoint(x: x, y: y), NSPoint(x: x - 8, y: y + 34)], hex(0xB8D8FF, 0.25), 3)
    }
}

private func drawStage() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x2B1B66, 0x5B2E9E)
    // 幕布
    for x in [-30.0, 880.0] {
        for i in 0..<4 {
            fillRound(NSRect(x: x + CGFloat(i) * 40, y: 0, width: 44, height: 460), 18, hex(0x7A1E5A))
        }
    }
    // 聚光灯
    let spots: [(CGFloat, CGFloat, UInt32)] = [(130, 0, 0xFFE37A), (500, 0, 0xFF9DC0), (870, 0, 0x5BD1FF)]
    for (x, y, c) in spots {
        let p = NSBezierPath()
        p.move(to: NSPoint(x: x - 26, y: y)); p.line(to: NSPoint(x: 500 + (x - 500) * 0.4, y: 460)); p.line(to: NSPoint(x: 500 + (x - 500) * 0.4 + 210, y: 460)); p.line(to: NSPoint(x: x + 26, y: y)); p.close()
        fillPath(p, hex(c, 0.22))
        fillOval(NSRect(x: x - 26, y: y - 20, width: 52, height: 52), hex(c, 0.9))
    }
    // 舞台地板
    let floor = NSBezierPath(ovalIn: NSRect(x: 130, y: 386, width: 740, height: 90))
    fillPath(floor, hex(0xFFFFFF, 0.16))
    strokePath(floor, hex(0xFFE37A, 0.6), 6)
    // 音符
    drawStr("♪", x: 250, y: 150, w: 60, h: 60, size: 54, weight: .bold, color: hex(0xFFE37A, 0.9))
    drawStr("♫", x: 700, y: 110, w: 60, h: 60, size: 50, weight: .bold, color: hex(0xFF9DC0, 0.9))
    drawStr("♪", x: 760, y: 260, w: 60, h: 60, size: 40, weight: .bold, color: hex(0x5BD1FF, 0.9))
}

private func drawNeonClub() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x140B2A, 0x3B1150)
    // 霓虹条
    for i in 0..<5 {
        let c: UInt32 = i % 2 == 0 ? 0xFF6BCB : 0x3BE8FF
        fillRound(NSRect(x: 40 + CGFloat(i) * 190, y: 30, width: 140, height: 12), 6, hex(c, 0.85))
    }
    // 迪斯科球
    fillOval(NSRect(x: 452, y: 50, width: 96, height: 96), hex(0xC9D6EA))
    strokePath(NSBezierPath(ovalIn: NSRect(x: 452, y: 50, width: 96, height: 96)), cInk, 5)
    line([NSPoint(x: 500, y: 0), NSPoint(x: 500, y: 52)], hex(0xC9D6EA), 6)
    line([NSPoint(x: 452, y: 98), NSPoint(x: 548, y: 98)], hex(0x8D9BB8), 4)
    line([NSPoint(x: 500, y: 50), NSPoint(x: 500, y: 146)], hex(0x8D9BB8), 4)
    let arc = NSBezierPath(ovalIn: NSRect(x: 468, y: 50, width: 60, height: 96)); strokePath(arc, hex(0x8D9BB8), 4)
    // 光束
    for (x1, x2, c) in [(500.0, 120.0, 0xFF6BCB), (500.0, 880.0, 0x3BE8FF), (500.0, 300.0, 0xFFE37A)] {
        let p = NSBezierPath(); p.move(to: NSPoint(x: 500, y: 110)); p.line(to: NSPoint(x: x2, y: 380)); p.line(to: NSPoint(x: x2 + 90, y: 400)); p.line(to: NSPoint(x: 500, y: 110)); p.close()
        fillPath(p, hex(UInt32(c), 0.14))
    }
    // 舞池
    for r in 0..<2 {
        for c in 0..<10 {
            let r2 = NSRect(x: CGFloat(c) * 100 - 10, y: 380 + CGFloat(r) * 42, width: 100, height: 44)
            fillRound(r2, 0, hex([0xFF6BCB, 0x3BE8FF, 0xFFE37A, 0x9B7CFF][(r * 2 + c) % 4], 0.55))
        }
    }
}

private func drawMeadow() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x8FD8FF, 0xDFF6FF)
    fillOval(NSRect(x: 820, y: 46, width: 86, height: 86), hex(0xFFE37A))
    cloud(160, 90, 160, .white)
    cloud(560, 64, 110, hex(0xFFFFFF, 0.92))
    fillOval(NSRect(x: -140, y: 280, width: 700, height: 320), hex(0x8EDB7A))
    fillOval(NSRect(x: 400, y: 300, width: 800, height: 300), hex(0x6FCF6B))
    // 花朵
    for i in 0..<9 {
        let x = 40 + CGFloat((i * 113) % 940)
        let y = 380 + CGFloat((i * 47) % 60)
        line([NSPoint(x: x, y: y), NSPoint(x: x, y: y + 34)], hex(0x2F9A4E), 6)
        for k in 0..<5 {
            let ang = CGFloat(k) / 5 * .pi * 2
            fillOval(NSRect(x: x + cos(ang) * 10 - 9, y: y + sin(ang) * 10 - 9, width: 18, height: 18), [hex(0xFFFFFF), hex(0xFFB1C1), hex(0xFFE37A)][i % 3])
        }
        fillOval(NSRect(x: x - 7, y: y - 7, width: 14, height: 14), hex(0xFFD43B))
    }
    // 蝴蝶
    for (bx, by) in [(270.0, 200.0), (720.0, 230.0)] {
        fillOval(NSRect(x: bx - 22, y: by - 16, width: 24, height: 30), hex(0xFF9DC0))
        fillOval(NSRect(x: bx + 2, y: by - 16, width: 24, height: 30), hex(0xFF9DC0))
        line([NSPoint(x: bx + 2, y: by - 12), NSPoint(x: bx + 2, y: by + 18)], cInk, 4)
    }
}

private func drawStreet() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xCFE8FF, 0xFFE9CE)
    // 左侧小店
    fillRound(NSRect(x: 30, y: 120, width: 280, height: 270), 16, hex(0xFFD9D9))
    strokePath(roundRect(NSRect(x: 30, y: 120, width: 280, height: 270), 16), cInk, 6)
    for i in 0..<5 {
        fillRound(NSRect(x: 40 + CGFloat(i) * 54, y: 150, width: 48, height: 46), 6, i % 2 == 0 ? hex(0xE23B3B) : .white)
    }
    gradientRound(NSRect(x: 70, y: 230, width: 200, height: 110), 12, 0x9AD8FF, 0xE8F6FF)
    strokePath(roundRect(NSRect(x: 70, y: 230, width: 200, height: 110), 12), cInk, 5)
    // 右侧大楼与门铃
    fillRound(NSRect(x: 690, y: 60, width: 280, height: 330), 16, hex(0xCDE7FF))
    strokePath(roundRect(NSRect(x: 690, y: 60, width: 280, height: 330), 16), cInk, 6)
    for i in 0..<2 {
        for j in 0..<2 {
            fillRound(NSRect(x: 720 + CGFloat(i) * 110, y: 90 + CGFloat(j) * 86, width: 80, height: 60), 10, .white)
            strokePath(roundRect(NSRect(x: 720 + CGFloat(i) * 110, y: 90 + CGFloat(j) * 86, width: 80, height: 60), 10), cInk, 4)
        }
    }
    outlinedRound(NSRect(x: 790, y: 268, width: 86, height: 122), 12, hex(0xA9714B), cInk, 6)
    fillOval(NSRect(x: 810, y: 322, width: 14, height: 14), hex(0xFFD43B))
    // 门铃
    fillRound(NSRect(x: 800, y: 176, width: 68, height: 46), 12, hex(0xFFD43B))
    strokePath(roundRect(NSRect(x: 800, y: 176, width: 68, height: 46), 12), cInk, 5)
    drawStr("叮咚", x: 800, y: 184, w: 68, h: 30, size: 22, weight: .heavy, color: cInk)
    // 地面
    fillRound(NSRect(x: -20, y: 388, width: 1040, height: 90), 0, hex(0xD8D3C8))
    for i in 0..<7 {
        fillRound(NSRect(x: 30 + CGFloat(i) * 140, y: 414, width: 80, height: 16), 8, hex(0xFFFFFF, 0.8))
    }
    // 路灯
    line([NSPoint(x: 560, y: 390), NSPoint(x: 560, y: 120)], hex(0x5B6478), 12)
    fillRound(NSRect(x: 532, y: 106, width: 56, height: 40), 12, hex(0xFFE37A))
    strokePath(roundRect(NSRect(x: 532, y: 106, width: 56, height: 40), 12), cInk, 5)
}

private func drawSunrise() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xFF8A5B, 0xFFE9A8)
    // 光芒
    for i in 0..<16 {
        let ang = CGFloat(i) / 16 * .pi * 2
        let p = NSBezierPath()
        p.move(to: NSPoint(x: 500, y: 300))
        p.line(to: NSPoint(x: 500 + cos(ang) * 620, y: 300 + sin(ang) * 620))
        p.line(to: NSPoint(x: 500 + cos(ang + 0.08) * 620, y: 300 + sin(ang + 0.08) * 620))
        p.close()
        fillPath(p, hex(0xFFF1BE, 0.35))
    }
    fillOval(NSRect(x: 380, y: 180, width: 240, height: 240), hex(0xFFE07A))
    fillOval(NSRect(x: 420, y: 220, width: 160, height: 160), hex(0xFFF6D8))
    // 远山
    fillPoly([NSPoint(x: -20, y: 400), NSPoint(x: 200, y: 250), NSPoint(x: 420, y: 400)], hex(0xC56B4A))
    fillPoly([NSPoint(x: 560, y: 400), NSPoint(x: 820, y: 230), NSPoint(x: 1040, y: 400)], hex(0xB25F45))
    cloud(180, 120, 140, hex(0xFFFFFF, 0.8))
    cloud(760, 90, 120, hex(0xFFFFFF, 0.8))
    fillRound(NSRect(x: -20, y: 392, width: 1040, height: 80), 0, hex(0x8C4A3E))
}

private func drawThunder() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x161A34, 0x3B2C60)
    // 乌云
    for (cx, cy, w) in [(120.0, 70.0, 260.0), (400.0, 50.0, 300.0), (700.0, 74.0, 280.0), (900.0, 56.0, 220.0)] {
        cloud(CGFloat(cx), CGFloat(cy), CGFloat(w), hex(0x2B2F52))
    }
    // 雨
    for i in 0..<36 {
        let x = CGFloat((i * 79) % 980)
        let y = CGFloat((i * 53) % 380) + 30
        line([NSPoint(x: x, y: y), NSPoint(x: x - 14, y: y + 42)], hex(0xB8D8FF, 0.3), 4)
    }
    // 地面
    fillRound(NSRect(x: -20, y: 400, width: 1040, height: 80), 0, hex(0x1A1630))
    fillRound(NSRect(x: 60, y: 424, width: 880, height: 14), 10, hex(0x4D8DFF, 0.35))
    // 闪电（右上）
    let bolt = [NSPoint(x: 840, y: 120), NSPoint(x: 760, y: 230), NSPoint(x: 812, y: 230), NSPoint(x: 760, y: 360), NSPoint(x: 880, y: 220), NSPoint(x: 822, y: 220), NSPoint(x: 900, y: 120)]
    fillPoly(bolt, hex(0xFFE37A))
    line(bolt + [bolt[0]], hex(0xFFFFFF), 3)
}

private func drawLivestream() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xFFE9F2, 0xF5E6FF)
    // 环形灯
    strokePath(NSBezierPath(ovalIn: NSRect(x: 330, y: 36, width: 340, height: 340)), hex(0xFFFFFF, 0.5), 46)
    strokePath(NSBezierPath(ovalIn: NSRect(x: 330, y: 36, width: 340, height: 340)), hex(0xFFF6E8), 30)
    line([NSPoint(x: 500, y: 376), NSPoint(x: 500, y: 460)], hex(0xB8B8C8), 16)
    // LIVE
    outlinedRound(NSRect(x: 38, y: 104, width: 130, height: 50), 14, cRed, cInk, 5)
    fillOval(NSRect(x: 54, y: 120, width: 18, height: 18), .white)
    drawStr("LIVE", x: 76, y: 110, w: 84, h: 36, size: 26, weight: .heavy, color: .white, align: .left)
    // 评论气泡
    let bubbles: [(CGFloat, CGFloat, CGFloat, UInt32)] = [(790, 110, 170, 0xFFFFFF), (820, 190, 140, 0xFFF1BE), (800, 270, 150, 0xD8F2FF)]
    for (bx, by, bw, c) in bubbles {
        fillRound(NSRect(x: bx, y: by, width: bw, height: 54), 18, hex(c))
        strokePath(roundRect(NSRect(x: bx, y: by, width: bw, height: 54), 18), cInk, 4)
        fillRound(NSRect(x: bx + 16, y: by + 16, width: bw * 0.5, height: 8), 4, hex(0x9BA9BF))
        fillRound(NSRect(x: bx + 16, y: by + 32, width: bw * 0.34, height: 8), 4, hex(0xC9D2E0))
    }
    // 爱心
    for (hx, hy, hs, c) in [(120.0, 150.0, 1.0, 0xFF6B9A), (210.0, 250.0, 0.7, 0xFF9DC0), (70.0, 300.0, 0.6, 0xFF6B9A)] {
        let s = CGFloat(hs)
        fillOval(NSRect(x: CGFloat(hx) - 22 * s, y: CGFloat(hy) - 18 * s, width: 30 * s, height: 30 * s), hex(UInt32(c)))
        fillOval(NSRect(x: CGFloat(hx) + 6 * s, y: CGFloat(hy) - 18 * s, width: 30 * s, height: 30 * s), hex(UInt32(c)))
        fillPoly([NSPoint(x: CGFloat(hx) - 22 * s, y: CGFloat(hy) + 2 * s), NSPoint(x: CGFloat(hx) + 36 * s, y: CGFloat(hy) + 2 * s), NSPoint(x: CGFloat(hx) + 7 * s, y: CGFloat(hy) + 34 * s)], hex(UInt32(c)))
    }
    // 桌面
    fillRound(NSRect(x: -20, y: 398, width: 1040, height: 80), 0, hex(0xFFB1C1))
}

private func drawBBQ() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x3A2B57, 0xFF9A5C)
    // 小彩灯
    let wire = NSBezierPath()
    wire.move(to: NSPoint(x: 0, y: 40)); wire.curve(to: NSPoint(x: 1000, y: 40), controlPoint1: NSPoint(x: 300, y: 120), controlPoint2: NSPoint(x: 700, y: 120))
    strokePath(wire, hex(0x2B1F40), 6)
    for i in 0..<11 {
        let t = CGFloat(i) / 10
        let x = t * 1000
        let y = 40 + sin(t * .pi) * 52
        fillOval(NSRect(x: x - 11, y: y, width: 22, height: 26), hex([0xFFE37A, 0xFF6B9A, 0x5BD1FF, 0x9BE8B0][i % 4]))
    }
    // 烤炉
    fillRound(NSRect(x: 690, y: 300, width: 240, height: 100), 14, hex(0x2A2A38))
    strokePath(roundRect(NSRect(x: 690, y: 300, width: 240, height: 100), 14), cInk, 6)
    line([NSPoint(x: 720, y: 400), NSPoint(x: 700, y: 456)], cInk, 10)
    line([NSPoint(x: 900, y: 400), NSPoint(x: 920, y: 456)], cInk, 10)
    for i in 0..<4 {
        let x = 720 + CGFloat(i) * 52
        line([NSPoint(x: x, y: 262), NSPoint(x: x, y: 310)], hex(0xC87832), 6)
        fillOval(NSRect(x: x - 22, y: 236, width: 30, height: 30), hex(0xB5503A))
        fillOval(NSRect(x: x - 4, y: 244, width: 28, height: 26), hex(0xE23B3B))
        fillOval(NSRect(x: x - 30, y: 250, width: 18, height: 18), hex(0x7CFFB2))
    }
    // 烟
    for i in 0..<3 {
        let p = NSBezierPath()
        let x = 770 + CGFloat(i) * 36
        p.move(to: NSPoint(x: x, y: 230)); p.curve(to: NSPoint(x: x + 14, y: 110), controlPoint1: NSPoint(x: x - 26, y: 190), controlPoint2: NSPoint(x: x + 40, y: 150))
        strokePath(p, hex(0xFFFFFF, 0.35), 16)
    }
    fillRound(NSRect(x: -20, y: 414, width: 1040, height: 60), 0, hex(0x2B1F40))
    // 左边小桌
    fillRound(NSRect(x: 40, y: 330, width: 170, height: 18), 8, hex(0xB98254))
    line([NSPoint(x: 66, y: 348), NSPoint(x: 66, y: 430)], cInk, 12)
    line([NSPoint(x: 184, y: 348), NSPoint(x: 184, y: 430)], cInk, 12)
    fillOval(NSRect(x: 86, y: 300, width: 80, height: 34), .white)
    fillOval(NSRect(x: 100, y: 296, width: 50, height: 26), hex(0xE23B3B))
}

private func drawQuantum() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0x0E0B2E, 0x2B1A5E)
    drawStarsSky(30, seed: 5)
    // 波动曲线
    for k in 0..<3 {
        let p = NSBezierPath()
        for i in 0...80 {
            let x = CGFloat(i) * 12.5
            let y = 330 + CGFloat(k) * 34 + sin(x / 46 + CGFloat(k) * 1.3) * 22
            if i == 0 { p.move(to: NSPoint(x: x, y: y)) } else { p.line(to: NSPoint(x: x, y: y)) }
        }
        strokePath(p, hex([0x3BE8FF, 0xB18CFF, 0xFF6BCB][k], 0.55), 6)
    }
    // 漂浮的盒子
    let boxes: [(CGFloat, CGFloat, CGFloat, CGFloat, UInt32)] = [(90, 90, 120, 100, 0x6B4EFF), (800, 110, 140, 110, 0xFF6BCB), (140, 270, 90, 80, 0x3BE8FF), (770, 270, 100, 86, 0xFFE37A), (450, 24, 100, 80, 0x9B7CFF)]
    for (x, y, w, h, c) in boxes {
        let r = roundRect(NSRect(x: x, y: y, width: w, height: h), 20)
        fillPath(r, hex(c, 0.3)); strokePath(r, hex(c, 0.9), 6)
        drawStr("?", x: x, y: y + h * 0.12, w: w, h: h * 0.8, size: h * 0.6, weight: .heavy, color: hex(c))
    }
    // 隧道光环
    for i in 0..<4 {
        let r = NSRect(x: 500 - 130 - CGFloat(i) * 70, y: 250 - 80 - CGFloat(i) * 44, width: 260 + CGFloat(i) * 140, height: 160 + CGFloat(i) * 88)
        let p = NSBezierPath(ovalIn: r)
        strokePath(p, hex(0xFFFFFF, 0.16 - CGFloat(i) * 0.03), 6)
    }
}

private func drawVoid() {
    gradientFill(NSRect(x: 0, y: 0, width: 1000, height: 460), 0xFFF4D6, 0xFFE6A8)
    // 黄金光芒
    for i in 0..<18 {
        let ang = CGFloat(i) / 18 * .pi * 2
        let p = NSBezierPath()
        p.move(to: NSPoint(x: 500, y: 230))
        p.line(to: NSPoint(x: 500 + cos(ang) * 700, y: 230 + sin(ang) * 700))
        p.line(to: NSPoint(x: 500 + cos(ang + 0.12) * 700, y: 230 + sin(ang + 0.12) * 700))
        p.close()
        fillPath(p, hex(0xFFD43B, 0.30))
    }
    fillOval(NSRect(x: 240, y: -30, width: 520, height: 520), hex(0xFFD43B, 0.25))
    // 金色棋盘
    let colors = [hex(0xFFE9A8), hex(0xFFD43B)]
    for r in 0..<2 {
        for c in 0..<12 {
            fillRound(NSRect(x: CGFloat(c) * 86 - 20, y: 372 + CGFloat(r) * 46, width: 88, height: 48), 0, colors[(r + c) % 2])
        }
    }
    sparkle(120, 100, 30, hex(0xFFFFFF))
    sparkle(880, 130, 24, hex(0xFFFFFF))
    sparkle(150, 300, 18, hex(0xFFFFFF))
    sparkle(860, 300, 20, hex(0xFFFFFF))
}

private func drawSceneBackground(_ scene: Scene) {
    switch scene {
    case .office: drawOffice(dark: false)
    case .nightOffice: drawOffice(dark: true)
    case .cubicle: drawCubicle()
    case .meeting: drawMeeting()
    case .lava: drawLava()
    case .rainWindow: drawRainWindow()
    case .gym: drawGym()
    case .bedroom: drawBedroom()
    case .beach: drawBeach(sunset: false)
    case .sunset: drawBeach(sunset: true)
    case .abstract: drawAbstract()
    case .cosmos: drawCosmos()
    case .subway: drawSubway()
    case .pasture: drawPasture()
    case .cafe: drawCafe()
    case .kfc: drawKFC()
    case .temple: drawTemple()
    case .neonCity: drawNeonCity()
    case .stage: drawStage()
    case .neonClub: drawNeonClub()
    case .meadow: drawMeadow()
    case .street: drawStreet()
    case .sunrise: drawSunrise()
    case .thunder: drawThunder()
    case .livestream: drawLivestream()
    case .bbq: drawBBQ()
    case .quantum: drawQuantum()
    case .void: drawVoid()
    }
}

private func drawSceneForeground(_ scene: Scene) {
    switch scene {
    case .cubicle:
        // 工位隔板挡住下半身，只露出偷感十足的脑袋
        let wall = NSRect(x: -20, y: 430, width: 1040, height: 60)
        fillRound(wall, 0, hex(0x86A6D6))
        fillRound(NSRect(x: -20, y: 430, width: 1040, height: 12), 0, hex(0xB5CCEA))
        line([NSPoint(x: -20, y: 430), NSPoint(x: 1020, y: 430)], cInk, 5)
        // 一条摸上来的鱼
        let fish = NSBezierPath()
        fish.move(to: NSPoint(x: 760, y: 412))
        fish.curve(to: NSPoint(x: 830, y: 412), controlPoint1: NSPoint(x: 784, y: 388), controlPoint2: NSPoint(x: 812, y: 388))
        fish.curve(to: NSPoint(x: 760, y: 412), controlPoint1: NSPoint(x: 812, y: 434), controlPoint2: NSPoint(x: 784, y: 434))
        fillPath(fish, hex(0x7FC8FF)); strokePath(fish, cInk, 5)
        fillPoly([NSPoint(x: 826, y: 412), NSPoint(x: 854, y: 396), NSPoint(x: 854, y: 428)], hex(0x58B7F0))
        fillOval(NSRect(x: 782, y: 404, width: 8, height: 8), cInk)
        fillRound(NSRect(x: 250, y: 450, width: 70, height: 70), 8, hex(0xFFE37A))
        drawStr("摸鱼中", x: 246, y: 452, w: 78, h: 66, size: 20, weight: .heavy, color: cInk)
    default:
        break
    }
}

private func drawCardCharacter(_ card: Card) {
    let p = card.prop
    switch card.pose {
    case .peek:
        drawNai(x: 520, y: 586, s: 1.10, pose: .peek, expr: card.expr, acc: card.acc, prop: .none, shadow: false)
    case .lie:
        let y: CGFloat = (card.scene == .bedroom) ? 372 : 384
        drawNaiTilted(x: 742, y: y + 58, s: 1.0, angle: -80, expr: card.expr, acc: card.acc, prop: .none, shadow: false)
        // 手上道具 / 椰子
        if p == .coconut {
            fillOval(NSRect(x: 300, y: 300, width: 78, height: 78), hex(0x8B5E3C))
            strokePath(NSBezierPath(ovalIn: NSRect(x: 300, y: 300, width: 78, height: 78)), cInk, 6)
            fillOval(NSRect(x: 316, y: 316, width: 46, height: 46), .white)
            line([NSPoint(x: 352, y: 312), NSPoint(x: 382, y: 262)], hex(0xFF6F91), 8)
        }
    case .float:
        if card.scene == .cosmos || card.scene == .void || card.scene == .quantum {
            drawNaiTilted(x: 522, y: 440, s: 1.06, angle: -7, pose: .float, expr: card.expr, acc: card.acc, prop: p, shadow: false)
        } else {
            drawNai(x: 520, y: 440, s: 1.06, pose: .float, expr: card.expr, acc: card.acc, prop: p, shadow: false)
        }
    case .run:
        drawNaiTilted(x: 480, y: 436, s: 1.06, angle: -9, pose: .run, expr: card.expr, acc: card.acc, prop: p, shadow: false)
    default:
        drawNai(x: 520, y: 434, s: 1.06, pose: card.pose, expr: card.expr, acc: card.acc, prop: p, shadow: true)
    }
}

/// 画一张完整的卡片场景图（自动 aspect-fill 裁剪）。
func drawCardArt(_ card: Card, in rect: NSRect) {
    NSGraphicsContext.saveGraphicsState()
    roundRect(rect, 0).addClip()
    let scale = max(rect.width / 1000, rect.height / 460)
    let ox = rect.midX - 500 * scale
    let oy = rect.midY - 230 * scale
    let t = NSAffineTransform()
    t.translateX(by: ox, yBy: oy)
    t.scale(by: scale)
    t.concat()
    drawSceneBackground(card.scene)
    drawCardCharacter(card)
    drawSceneForeground(card.scene)
    NSGraphicsContext.restoreGraphicsState()
}

/// 状态窗口顶部的横幅：工位 + 招手的奶龙。
func drawBanner(in rect: NSRect, dark: Bool = false) {
    NSGraphicsContext.saveGraphicsState()
    roundRect(rect, 0).addClip()
    let scale = max(rect.width / 1000, rect.height / 460)
    let ox = rect.midX - 500 * scale
    let oy = rect.midY - 230 * scale
    let t = NSAffineTransform()
    t.translateX(by: ox, yBy: oy)
    t.scale(by: scale)
    t.concat()
    drawOffice(dark: dark)
    drawNai(x: 500, y: 438, s: 1.06, pose: .wave, expr: .happy, acc: .none, prop: .none, shadow: true)
    // 对话气泡
    fillRound(NSRect(x: 636, y: 118, width: 210, height: 74), 24, .white)
    strokePath(roundRect(NSRect(x: 636, y: 118, width: 210, height: 74), 24), cInk, 5)
    fillPoly([NSPoint(x: 650, y: 190), NSPoint(x: 610, y: 226), NSPoint(x: 690, y: 190)], .white)
    strokePath({ let p = NSBezierPath(); p.move(to: NSPoint(x: 650, y: 189)); p.line(to: NSPoint(x: 612, y: 226)); p.line(to: NSPoint(x: 688, y: 189)); return p }(), cInk, 5)
    fillRound(NSRect(x: 640, y: 188, width: 60, height: 8), 4, .white)
    drawStr("该休息了喂！", x: 640, y: 130, w: 202, h: 50, size: 30, weight: .heavy, color: cInk)
    NSGraphicsContext.restoreGraphicsState()
}

/// App 图标：黄色圆角底 + 奶龙头 + 抽象星星。
func drawAppIcon(in rect: NSRect) {
    NSGraphicsContext.saveGraphicsState()
    gradientRound(rect, rect.width * 0.225, 0xFFE45C, 0xFFB21E)
    // 装饰圆点
    let s = rect.width / 1024
    fillOval(NSRect(x: rect.minX + 90 * s, y: rect.minY + 110 * s, width: 120 * s, height: 120 * s), hex(0xFFFFFF, 0.22))
    fillOval(NSRect(x: rect.maxX - 230 * s, y: rect.maxY - 240 * s, width: 150 * s, height: 150 * s), hex(0xFFFFFF, 0.20))
    sparkle(rect.minX + 180 * s, rect.minY + 760 * s, 46 * s, hex(0xFFFFFF, 0.9))
    sparkle(rect.maxX - 170 * s, rect.minY + 690 * s, 32 * s, hex(0xFFFFFF, 0.85))
    // 角色
    let cx = rect.midX
    let feetY = rect.maxY - 170 * s
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: cx, yBy: feetY)
    t.scale(by: 1.62 * s)
    t.concat()
    drawNaiRig(pose: .wave, expr: .happy, acc: .none, prop: .star, shadow: true)
    NSGraphicsContext.restoreGraphicsState()
    // 底部字样
    drawStr("奶break", x: rect.minX, y: rect.maxY - 150 * s, w: rect.width, h: 110 * s, size: 86 * s, weight: .heavy, color: hex(0x3A2412), align: .center)
    NSGraphicsContext.restoreGraphicsState()
}

/// 图鉴里未解锁的礼盒
func drawGiftBox(cx: CGFloat, cy: CGFloat, w: CGFloat, hidden: Bool, in view: NSView? = nil) {
    let w2 = w, h2 = w * 0.86
    let body = NSRect(x: cx - w2 / 2, y: cy - h2 / 2 + w2 * 0.08, width: w2, height: h2 * 0.72)
    let lid = NSRect(x: cx - w2 * 0.58, y: cy - h2 / 2, width: w2 * 1.16, height: h2 * 0.26)
    let main: NSColor = hidden ? hex(0x4B2E9E) : hex(0xC9B79A)
    let ribbon: NSColor = hidden ? hex(0xFFD43B) : hex(0xFFF8E7)
    let stroke: NSColor = hidden ? hex(0xFFD43B) : hex(0x8A7A62)
    outlinedRound(body, w2 * 0.1, main, stroke, 4)
    fillRound(NSRect(x: cx - w2 * 0.07, y: body.minY, width: w2 * 0.14, height: body.height), 2, ribbon)
    outlinedRound(lid, w2 * 0.1, main, stroke, 4)
    fillRound(NSRect(x: cx - w2 * 0.07, y: lid.minY, width: w2 * 0.14, height: lid.height), 2, ribbon)
    // 蝴蝶结
    fillOval(NSRect(x: cx - w2 * 0.26, y: lid.minY - w2 * 0.18, width: w2 * 0.26, height: w2 * 0.2), ribbon)
    fillOval(NSRect(x: cx, y: lid.minY - w2 * 0.18, width: w2 * 0.26, height: w2 * 0.2), ribbon)
    fillOval(NSRect(x: cx - w2 * 0.08, y: lid.minY - w2 * 0.12, width: w2 * 0.16, height: w2 * 0.16), ribbon)
    if hidden {
        drawStr("隐藏款", x: cx - w2 * 0.6, y: body.minY + body.height * 0.2, w: w2 * 1.2, h: body.height * 0.6, size: w2 * 0.19, weight: .heavy, color: hex(0xFFE37A))
    } else {
        drawStr("?", x: cx - w2 * 0.5, y: body.minY + body.height * 0.12, w: w2, h: body.height * 0.8, size: w2 * 0.42, weight: .heavy, color: hex(0xFFF8E7))
    }
}
