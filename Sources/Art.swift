// NaiBreak · 奶break
// 全部插画用 CoreGraphics / NSBezierPath 现场绘制：原创抽象奶娃风格矢量 IP + 抽象场景。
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

func linearGrad(from p0: NSPoint, to p1: NSPoint, stops: [(NSColor, CGFloat)]) {
    guard let ctx = NSGraphicsContext.current?.cgContext, !stops.isEmpty else { return }
    let space = CGColorSpaceCreateDeviceRGB()
    let colors = stops.map { $0.0.cgColor } as CFArray
    let locs = stops.map { $0.1 }
    guard let g = CGGradient(colorsSpace: space, colors: colors, locations: locs) else { return }
    ctx.drawLinearGradient(g, start: p0, end: p1, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
}

func radialGrad(startCenter: NSPoint, startRadius: CGFloat, endCenter: NSPoint, endRadius: CGFloat,
                stops: [(NSColor, CGFloat)], extendAfter: Bool = false) {
    guard let ctx = NSGraphicsContext.current?.cgContext, !stops.isEmpty else { return }
    let space = CGColorSpaceCreateDeviceRGB()
    let colors = stops.map { $0.0.cgColor } as CFArray
    let locs = stops.map { $0.1 }
    guard let g = CGGradient(colorsSpace: space, colors: colors, locations: locs) else { return }
    var opts: CGGradientDrawingOptions = [.drawsBeforeStartLocation]
    if extendAfter { opts.insert(.drawsAfterEndLocation) }
    ctx.drawRadialGradient(g, startCenter: startCenter, startRadius: startRadius,
                           endCenter: endCenter, endRadius: endRadius, options: opts)
}

func fillPathLinear(_ p: NSBezierPath, from p0: NSPoint, to p1: NSPoint, stops: [(NSColor, CGFloat)]) {
    NSGraphicsContext.saveGraphicsState()
    p.addClip()
    linearGrad(from: p0, to: p1, stops: stops)
    NSGraphicsContext.restoreGraphicsState()
}

func fillPathRadial(_ p: NSBezierPath, startCenter: NSPoint, startRadius: CGFloat,
                    endCenter: NSPoint, endRadius: CGFloat, stops: [(NSColor, CGFloat)]) {
    NSGraphicsContext.saveGraphicsState()
    p.addClip()
    radialGrad(startCenter: startCenter, startRadius: startRadius,
               endCenter: endCenter, endRadius: endRadius, stops: stops, extendAfter: true)
    NSGraphicsContext.restoreGraphicsState()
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

// MARK: - Naiwa rig (local coords: feet at origin, up is -y, height ~370)
// 原创抽象奶娃风格矢量 IP：小圆头顺滑连接厚脖与大梨形肚皮、头顶两侧突出的翠绿豆眼、
// 淡定一字嘴、超大奶白拱形肚皮、渐变深灰棕小爪手、锥形外八小长腿与柔和 3D 立体光影。

private let naiContour = hex(0x9A5E14, 0.36)
private let naiShadow = hex(0xC97610)
private let naiHandDark = hex(0x4A423A)
private let naiHandDeep = hex(0x36302B)

private let eyeLeftCenter = NSPoint(x: -40, y: -338)
private let eyeRightCenter = NSPoint(x: 11, y: -335)
private let mouthPos = NSPoint(x: -17, y: -310)

private func naiUnifiedBody(pose: Pose) -> NSBezierPath {
    let p = NSBezierPath()
    // 头顶 → 右太阳穴 → 厚滑右颈 → 右肩 → 浑圆饱满右腹
    p.move(to: NSPoint(x: -5, y: -370))
    p.curve(to: NSPoint(x: 34, y: -340), controlPoint1: NSPoint(x: 17, y: -370), controlPoint2: NSPoint(x: 31, y: -357))
    p.curve(to: NSPoint(x: 68, y: -276), controlPoint1: NSPoint(x: 42, y: -318), controlPoint2: NSPoint(x: 56, y: -296))
    p.curve(to: NSPoint(x: 114, y: -206), controlPoint1: NSPoint(x: 86, y: -252), controlPoint2: NSPoint(x: 105, y: -232))
    p.curve(to: NSPoint(x: 115, y: -132), controlPoint1: NSPoint(x: 124, y: -180), controlPoint2: NSPoint(x: 125, y: -152))
    p.curve(to: NSPoint(x: 88, y: -88), controlPoint1: NSPoint(x: 108, y: -112), controlPoint2: NSPoint(x: 98, y: -98))

    // 下半身与修长锥形外八腿（顺滑过渡无生硬折角）
    switch pose {
    case .sit:
        p.curve(to: NSPoint(x: 0, y: -22), controlPoint1: NSPoint(x: 78, y: -46), controlPoint2: NSPoint(x: 44, y: -22))
        p.curve(to: NSPoint(x: -90, y: -90), controlPoint1: NSPoint(x: -46, y: -22), controlPoint2: NSPoint(x: -78, y: -48))
    case .peek:
        p.curve(to: NSPoint(x: 0, y: -40), controlPoint1: NSPoint(x: 80, y: -56), controlPoint2: NSPoint(x: 44, y: -40))
        p.curve(to: NSPoint(x: -90, y: -90), controlPoint1: NSPoint(x: -44, y: -40), controlPoint2: NSPoint(x: -80, y: -58))
    case .run:
        p.curve(to: NSPoint(x: 112, y: -8), controlPoint1: NSPoint(x: 96, y: -62), controlPoint2: NSPoint(x: 108, y: -32))
        p.curve(to: NSPoint(x: 92, y: -2), controlPoint1: NSPoint(x: 110, y: 1), controlPoint2: NSPoint(x: 99, y: 2))
        p.curve(to: NSPoint(x: 16, y: -80), controlPoint1: NSPoint(x: 72, y: -24), controlPoint2: NSPoint(x: 44, y: -60))
        p.curve(to: NSPoint(x: -20, y: -80), controlPoint1: NSPoint(x: 4, y: -76), controlPoint2: NSPoint(x: -8, y: -76))
        p.curve(to: NSPoint(x: -84, y: -12), controlPoint1: NSPoint(x: -44, y: -54), controlPoint2: NSPoint(x: -66, y: -30))
        p.curve(to: NSPoint(x: -104, y: -20), controlPoint1: NSPoint(x: -91, y: -5), controlPoint2: NSPoint(x: -101, y: -10))
        p.curve(to: NSPoint(x: -88, y: -90), controlPoint1: NSPoint(x: -100, y: -44), controlPoint2: NSPoint(x: -95, y: -68))
    case .dance:
        p.curve(to: NSPoint(x: 120, y: -24), controlPoint1: NSPoint(x: 100, y: -64), controlPoint2: NSPoint(x: 114, y: -44))
        p.curve(to: NSPoint(x: 102, y: -14), controlPoint1: NSPoint(x: 122, y: -16), controlPoint2: NSPoint(x: 111, y: -10))
        p.curve(to: NSPoint(x: 15, y: -82), controlPoint1: NSPoint(x: 76, y: -32), controlPoint2: NSPoint(x: 42, y: -64))
        p.curve(to: NSPoint(x: -18, y: -82), controlPoint1: NSPoint(x: 4, y: -78), controlPoint2: NSPoint(x: -6, y: -78))
        p.curve(to: NSPoint(x: -42, y: -4), controlPoint1: NSPoint(x: -26, y: -54), controlPoint2: NSPoint(x: -34, y: -26))
        p.curve(to: NSPoint(x: -60, y: -5), controlPoint1: NSPoint(x: -45, y: 2), controlPoint2: NSPoint(x: -57, y: 2))
        p.curve(to: NSPoint(x: -88, y: -90), controlPoint1: NSPoint(x: -72, y: -32), controlPoint2: NSPoint(x: -84, y: -62))
    case .float:
        p.curve(to: NSPoint(x: 70, y: -8), controlPoint1: NSPoint(x: 84, y: -58), controlPoint2: NSPoint(x: 78, y: -30))
        p.curve(to: NSPoint(x: 52, y: -8), controlPoint1: NSPoint(x: 67, y: 1), controlPoint2: NSPoint(x: 55, y: 1))
        p.curve(to: NSPoint(x: 14, y: -80), controlPoint1: NSPoint(x: 38, y: -34), controlPoint2: NSPoint(x: 26, y: -60))
        p.curve(to: NSPoint(x: -16, y: -80), controlPoint1: NSPoint(x: 4, y: -77), controlPoint2: NSPoint(x: -6, y: -77))
        p.curve(to: NSPoint(x: -42, y: -10), controlPoint1: NSPoint(x: -24, y: -54), controlPoint2: NSPoint(x: -34, y: -30))
        p.curve(to: NSPoint(x: -60, y: -12), controlPoint1: NSPoint(x: -45, y: -2), controlPoint2: NSPoint(x: -57, y: -4))
        p.curve(to: NSPoint(x: -88, y: -90), controlPoint1: NSPoint(x: -72, y: -38), controlPoint2: NSPoint(x: -82, y: -66))
    default:
        // 参考图同款修长顺滑外八萝卜腿（大腿丰满、脚踝细巧）
        p.curve(to: NSPoint(x: 98, y: -5), controlPoint1: NSPoint(x: 86, y: -60), controlPoint2: NSPoint(x: 92, y: -30))
        p.curve(to: NSPoint(x: 78, y: -5), controlPoint1: NSPoint(x: 95, y: 2), controlPoint2: NSPoint(x: 82, y: 2))
        p.curve(to: NSPoint(x: 16, y: -80), controlPoint1: NSPoint(x: 58, y: -30), controlPoint2: NSPoint(x: 34, y: -60))
        p.curve(to: NSPoint(x: -17, y: -80), controlPoint1: NSPoint(x: 5, y: -76), controlPoint2: NSPoint(x: -6, y: -76))
        p.curve(to: NSPoint(x: -38, y: -4), controlPoint1: NSPoint(x: -24, y: -54), controlPoint2: NSPoint(x: -31, y: -26))
        p.curve(to: NSPoint(x: -57, y: -5), controlPoint1: NSPoint(x: -41, y: 2), controlPoint2: NSPoint(x: -53, y: 2))
        p.curve(to: NSPoint(x: -88, y: -90), controlPoint1: NSPoint(x: -69, y: -32), controlPoint2: NSPoint(x: -82, y: -62))
    }

    // 左腹 → 左肩 → 微微内收的左脖 → 左脸颊 → 头顶闭合
    p.curve(to: NSPoint(x: -115, y: -158), controlPoint1: NSPoint(x: -106, y: -110), controlPoint2: NSPoint(x: -118, y: -130))
    p.curve(to: NSPoint(x: -96, y: -230), controlPoint1: NSPoint(x: -115, y: -186), controlPoint2: NSPoint(x: -108, y: -210))
    p.curve(to: NSPoint(x: -48, y: -286), controlPoint1: NSPoint(x: -80, y: -252), controlPoint2: NSPoint(x: -58, y: -268))
    p.curve(to: NSPoint(x: -44, y: -336), controlPoint1: NSPoint(x: -41, y: -302), controlPoint2: NSPoint(x: -46, y: -320))
    p.curve(to: NSPoint(x: -5, y: -370), controlPoint1: NSPoint(x: -42, y: -358), controlPoint2: NSPoint(x: -25, y: -370))
    p.close()
    return p
}

private func naiBellyPath() -> NSBezierPath {
    // 标志性超大拱形奶白肚皮（留出下方丰满圆润的金橙色小肚腩，完美还原参考图比例）
    let p = NSBezierPath()
    p.move(to: NSPoint(x: -34, y: -258))
    p.curve(to: NSPoint(x: 64, y: -176), controlPoint1: NSPoint(x: 16, y: -258), controlPoint2: NSPoint(x: 60, y: -222))
    p.curve(to: NSPoint(x: 52, y: -130), controlPoint1: NSPoint(x: 68, y: -154), controlPoint2: NSPoint(x: 64, y: -138))
    p.curve(to: NSPoint(x: -34, y: -118), controlPoint1: NSPoint(x: 30, y: -120), controlPoint2: NSPoint(x: 2, y: -117))
    p.curve(to: NSPoint(x: -106, y: -138), controlPoint1: NSPoint(x: -68, y: -119), controlPoint2: NSPoint(x: -96, y: -125))
    p.curve(to: NSPoint(x: -110, y: -182), controlPoint1: NSPoint(x: -114, y: -150), controlPoint2: NSPoint(x: -115, y: -166))
    p.curve(to: NSPoint(x: -34, y: -258), controlPoint1: NSPoint(x: -103, y: -220), controlPoint2: NSPoint(x: -74, y: -258))
    p.close()
    return p
}

/// 绘制一只立体感薄荷绿大圆眼（参考图特征：哑光软胶质感薄荷绿球体 + 大实心黑瞳孔，无生硬黑边）
private func drawGreenEyeBall(center c: NSPoint, rx: CGFloat, ry: CGFloat,
                              pupilDX: CGFloat, pupilDY: CGFloat, pupilScale: CGFloat = 1.0,
                              sparkleOn: Bool = false) {
    // 柔和眼窝暗影，让眼球像是从黄皮肤里自然鼓出
    fillOval(NSRect(x: c.x - rx - 2.2, y: c.y - ry - 1.0, width: (rx + 2.2) * 2, height: (ry + 2.8) * 2),
             hex(0xD48A14, 0.30))

    let ballRect = NSRect(x: c.x - rx, y: c.y - ry, width: rx * 2, height: ry * 2)
    let ball = NSBezierPath(ovalIn: ballRect)
    fillPathRadial(ball,
                   startCenter: NSPoint(x: c.x - rx * 0.25, y: c.y - ry * 0.30), startRadius: 1,
                   endCenter: NSPoint(x: c.x + rx * 0.08, y: c.y + ry * 0.14), endRadius: max(rx, ry) * 1.18,
                   stops: [
                       (hex(0x9DF2A6), 0.0),
                       (hex(0x6EDB7E), 0.44),
                       (hex(0x4FC262), 0.80),
                       (hex(0x349B47), 1.0),
                   ])
    strokePath(ball, hex(0x2E7C3C, 0.32), 1.1)

    // 标志性呆滞大实心黑瞳孔
    NSGraphicsContext.saveGraphicsState()
    ball.addClip()
    let prx = rx * 0.50 * pupilScale
    let pry = ry * 0.52 * pupilScale
    let pc = NSPoint(x: c.x + pupilDX, y: c.y + pupilDY)
    fillOval(NSRect(x: pc.x - prx, y: pc.y - pry, width: prx * 2, height: pry * 2), hex(0x101214))
    // 非常克制的软胶微光（避免动画眼过亮感）
    fillOval(NSRect(x: pc.x - prx * 0.42, y: pc.y - pry * 0.50, width: max(2.4, prx * 0.34), height: max(2.4, pry * 0.34)),
             hex(0xFFFFFF, 0.48))
    if sparkleOn {
        sparkle(c.x + rx * 0.34, c.y - ry * 0.36, 5.0, .white)
    }
    NSGraphicsContext.restoreGraphicsState()
}

private func drawEyes(expr: Expr) {
    let lineCol = hex(0x3B2B18)
    let specs: [(NSPoint, CGFloat, CGFloat, CGFloat)] = [
        (eyeLeftCenter, 12.2, 15.8, -3.4),   // 左眼 3/4 侧凸，黑瞳贴近外沿
        (eyeRightCenter, 16.2, 16.8, -1.6),  // 右眼圆润前视
    ]

    switch expr {
    case .happy, .calm, .enlightened, .chill, .sleep:
        for (c, rx, ry, _) in specs {
            fillOval(NSRect(x: c.x - rx * 0.85, y: c.y - ry * 0.55, width: rx * 1.7, height: ry * 1.1),
                     hex(0x7CE685, 0.42))
            let p = NSBezierPath()
            if expr == .sleep {
                p.move(to: NSPoint(x: c.x - rx * 0.85, y: c.y + 1))
                p.curve(to: NSPoint(x: c.x + rx * 0.85, y: c.y + 1),
                        controlPoint1: NSPoint(x: c.x - rx * 0.35, y: c.y + 10),
                        controlPoint2: NSPoint(x: c.x + rx * 0.35, y: c.y + 10))
            } else {
                p.move(to: NSPoint(x: c.x - rx * 0.85, y: c.y + 3))
                p.curve(to: NSPoint(x: c.x + rx * 0.85, y: c.y + 3),
                        controlPoint1: NSPoint(x: c.x - rx * 0.35, y: c.y - 9),
                        controlPoint2: NSPoint(x: c.x + rx * 0.35, y: c.y - 9))
            }
            strokePath(p, lineCol, 4.0)
        }
        if expr == .sleep {
            drawStr("Z", x: 32, y: -392, w: 30, h: 32, size: 22, weight: .heavy, color: hex(0xA6C8FF))
            drawStr("z", x: 54, y: -408, w: 24, h: 26, size: 16, weight: .bold, color: hex(0xA6C8FF, 0.8))
        }

    case .wiped:
        for (idx, (c, rx, ry, _)) in specs.enumerated() {
            fillOval(NSRect(x: c.x - rx * 0.82, y: c.y - ry * 0.65, width: rx * 1.64, height: ry * 1.3),
                     hex(0x6CE37A, 0.52))
            let dir: CGFloat = idx == 0 ? 1 : -1
            let p = NSBezierPath()
            p.move(to: NSPoint(x: c.x - 7.5 * dir, y: c.y - 9))
            p.line(to: NSPoint(x: c.x + 7.5 * dir, y: c.y))
            p.line(to: NSPoint(x: c.x - 7.5 * dir, y: c.y + 9))
            strokePath(p, lineCol, 4.4)
        }

    case .cry:
        for (c, rx, ry, baseDX) in specs {
            drawGreenEyeBall(center: c, rx: rx, ry: ry, pupilDX: baseDX, pupilDY: 2, pupilScale: 0.90)
            let lid = NSBezierPath()
            lid.move(to: NSPoint(x: c.x - rx, y: c.y - ry * 0.3))
            lid.curve(to: NSPoint(x: c.x + rx, y: c.y - ry * 0.3),
                      controlPoint1: NSPoint(x: c.x - rx * 0.3, y: c.y - ry * 0.9),
                      controlPoint2: NSPoint(x: c.x + rx * 0.3, y: c.y - ry * 0.9))
            strokePath(lid, lineCol, 3.2)
            let stream = NSBezierPath()
            stream.move(to: NSPoint(x: c.x - 4, y: c.y + ry * 0.6))
            stream.curve(to: NSPoint(x: c.x - 9, y: c.y + 50),
                         controlPoint1: NSPoint(x: c.x - 10, y: c.y + 24),
                         controlPoint2: NSPoint(x: c.x - 3, y: c.y + 38))
            strokePath(stream, hex(0x6BC4FF, 0.88), 6.5)
            let d = dropShape(cx: c.x + 2, top: c.y + ry * 0.55, w: 14, h: 22)
            fillPath(d, hex(0x78CDFF))
            strokePath(d, hex(0x2B82C9, 0.75), 1.8)
        }

    default:
        for (idx, (c, rx, ry, baseDX)) in specs.enumerated() {
            var dx = baseDX
            var dy: CGFloat = 0
            var ps: CGFloat = 1.0
            switch expr {
            case .shifty:
                dx = idx == 0 ? 4.2 : 6.8
            case .dazed:
                dx = idx == 0 ? -4.0 : 5.2
                dy = idx == 0 ? -4.2 : 4.2
                ps = 0.72
            case .sweat:
                ps = 0.60
            case .meek:
                dx = baseDX + 2.2
                dy = 1.5
                ps = 0.80
            case .excited:
                ps = 1.12
            case .sleepy, .tired:
                dy = 3.2
                ps = 0.90
            case .angry, .fierce:
                ps = 0.82
            default:
                break
            }
            drawGreenEyeBall(center: c, rx: rx, ry: ry, pupilDX: dx, pupilDY: dy, pupilScale: ps,
                             sparkleOn: expr == .excited)

            if expr == .sleepy || expr == .tired || expr == .emo || expr == .deadpan || expr == .cool {
                let lidFrac: CGFloat = (expr == .emo || expr == .sleepy) ? 0.54 : (expr == .tired ? 0.48 : 0.36)
                let ball = NSBezierPath(ovalIn: NSRect(x: c.x - rx - 1, y: c.y - ry - 1, width: (rx + 1) * 2, height: (ry + 1) * 2))
                NSGraphicsContext.saveGraphicsState()
                ball.addClip()
                let lidH = ry * 2 * lidFrac
                fillRound(NSRect(x: c.x - rx - 3, y: c.y - ry - 2, width: rx * 2 + 6, height: lidH), 0, hex(0xFFE13E))
                NSGraphicsContext.restoreGraphicsState()
                let lidY = c.y - ry + lidH - 2
                line([NSPoint(x: c.x - rx * 0.95, y: lidY), NSPoint(x: c.x + rx * 0.95, y: lidY)], lineCol, 2.8)
            }
            if expr == .tired {
                let bag = NSBezierPath()
                bag.move(to: NSPoint(x: c.x - rx * 0.7, y: c.y + ry + 3))
                bag.curve(to: NSPoint(x: c.x + rx * 0.7, y: c.y + ry + 3),
                          controlPoint1: NSPoint(x: c.x - 4, y: c.y + ry + 8),
                          controlPoint2: NSPoint(x: c.x + 4, y: c.y + ry + 8))
                strokePath(bag, hex(0x8D6248, 0.58), 2.5)
            }
        }

        if expr == .angry || expr == .fierce || expr == .determined {
            let steep: CGFloat = (expr == .angry || expr == .fierce) ? 9 : 4.5
            line([NSPoint(x: eyeLeftCenter.x - 13, y: eyeLeftCenter.y - 17 - steep * 0.5),
                  NSPoint(x: eyeLeftCenter.x + 11, y: eyeLeftCenter.y - 11 + steep * 0.5)], lineCol, 4.4)
            line([NSPoint(x: eyeRightCenter.x + 16, y: eyeRightCenter.y - 18 - steep * 0.5),
                  NSPoint(x: eyeRightCenter.x - 13, y: eyeRightCenter.y - 11 + steep * 0.5)], lineCol, 4.4)
        }
    }
}

private func drawMouth(expr: Expr) {
    let mx = mouthPos.x, my = mouthPos.y
    let lineCol = hex(0x4E3926)
    let dark = hex(0x741E1C)

    switch expr {
    case .normal, .deadpan:
        // 参考图同款：微妙凹陷的小嘴唇柔影 + 精致纤细淡定一字嘴
        fillOval(NSRect(x: mx - 18, y: my - 3.5, width: 32, height: 6.5), hex(0xC98828, 0.24))
        let p = NSBezierPath()
        p.move(to: NSPoint(x: mx - 17, y: my))
        p.curve(to: NSPoint(x: mx + 15, y: my - 1.2),
                controlPoint1: NSPoint(x: mx - 6, y: my + 1.8),
                controlPoint2: NSPoint(x: mx + 5, y: my + 0.8))
        strokePath(p, lineCol, 2.3)

    case .sleepy, .tired:
        line([NSPoint(x: mx - 13, y: my + 1), NSPoint(x: mx + 13, y: my + 1)], lineCol, 2.8)

    case .cool, .shifty:
        fillOval(NSRect(x: mx - 15, y: my - 2, width: 30, height: 5), hex(0xC98828, 0.20))
        let p = NSBezierPath()
        p.move(to: NSPoint(x: mx - 15, y: my + 1.5))
        p.curve(to: NSPoint(x: mx + 16, y: my - 3.5),
                controlPoint1: NSPoint(x: mx - 2, y: my + 2.5),
                controlPoint2: NSPoint(x: mx + 9, y: my - 0.5))
        strokePath(p, lineCol, 2.8)

    case .calm, .enlightened, .chill:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: mx - 13, y: my - 1))
        p.curve(to: NSPoint(x: mx + 13, y: my - 1),
                controlPoint1: NSPoint(x: mx - 4, y: my + 8),
                controlPoint2: NSPoint(x: mx + 4, y: my + 8))
        strokePath(p, lineCol, 3.0)

    case .meek, .emo:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: mx - 16, y: my + 1))
        p.curve(to: NSPoint(x: mx, y: my + 1), controlPoint1: NSPoint(x: mx - 10, y: my - 4.5), controlPoint2: NSPoint(x: mx - 5, y: my - 4.5))
        p.curve(to: NSPoint(x: mx + 16, y: my + 1), controlPoint1: NSPoint(x: mx + 5, y: my + 6.5), controlPoint2: NSPoint(x: mx + 10, y: my + 6.5))
        strokePath(p, lineCol, 3.2)

    case .sleep, .dazed, .sweat, .wiped:
        let w: CGFloat = expr == .sleep ? 13 : 16
        let h: CGFloat = expr == .sleep ? 12 : 15
        let m = NSBezierPath(ovalIn: NSRect(x: mx - w / 2, y: my - h / 2 + 2, width: w, height: h))
        fillPath(m, dark)
        strokePath(m, lineCol, 2.8)

    case .angry, .fierce:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: mx - 21, y: my - 4))
        p.line(to: NSPoint(x: mx + 21, y: my - 4))
        p.curve(to: NSPoint(x: mx - 21, y: my - 4),
                controlPoint1: NSPoint(x: mx + 17, y: my + 23),
                controlPoint2: NSPoint(x: mx - 17, y: my + 23))
        p.close()
        fillPath(p, dark)
        NSGraphicsContext.saveGraphicsState()
        p.addClip()
        fillOval(NSRect(x: mx - 14, y: my + 6, width: 28, height: 17), hex(0xFF7282))
        NSGraphicsContext.restoreGraphicsState()
        fillPoly([NSPoint(x: mx - 16, y: my - 4), NSPoint(x: mx - 8, y: my - 4), NSPoint(x: mx - 12, y: my + 5)], .white)
        fillPoly([NSPoint(x: mx + 16, y: my - 4), NSPoint(x: mx + 8, y: my - 4), NSPoint(x: mx + 12, y: my + 5)], .white)
        strokePath(p, lineCol, 2.8)

    case .cry:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: mx - 17, y: my + 11))
        p.curve(to: NSPoint(x: mx + 17, y: my + 11),
                controlPoint1: NSPoint(x: mx - 13, y: my - 11),
                controlPoint2: NSPoint(x: mx + 13, y: my - 11))
        p.curve(to: NSPoint(x: mx - 17, y: my + 11),
                controlPoint1: NSPoint(x: mx + 7, y: my + 17),
                controlPoint2: NSPoint(x: mx - 7, y: my + 17))
        p.close()
        fillPath(p, dark)
        NSGraphicsContext.saveGraphicsState()
        p.addClip()
        fillOval(NSRect(x: mx - 11, y: my + 5, width: 22, height: 13), hex(0xFF7282))
        NSGraphicsContext.restoreGraphicsState()
        strokePath(p, lineCol, 2.8)

    case .happy, .excited, .determined:
        let hw: CGFloat = expr == .excited ? 23 : 20
        let depth: CGFloat = expr == .excited ? 26 : 20
        let p = NSBezierPath()
        p.move(to: NSPoint(x: mx - hw, y: my - 4))
        p.curve(to: NSPoint(x: mx + hw, y: my - 4),
                controlPoint1: NSPoint(x: mx - hw * 0.45, y: my - 7),
                controlPoint2: NSPoint(x: mx + hw * 0.45, y: my - 7))
        p.curve(to: NSPoint(x: mx - hw, y: my - 4),
                controlPoint1: NSPoint(x: mx + hw * 0.8, y: my + depth),
                controlPoint2: NSPoint(x: mx - hw * 0.8, y: my + depth))
        p.close()
        fillPath(p, dark)
        NSGraphicsContext.saveGraphicsState()
        p.addClip()
        fillOval(NSRect(x: mx - 13, y: my + depth * 0.32, width: 26, height: 17), hex(0xFF7585))
        if expr == .determined {
            fillRound(NSRect(x: mx - 17, y: my - 6, width: 34, height: 7), 3, .white)
        }
        NSGraphicsContext.restoreGraphicsState()
        strokePath(p, lineCol, 2.8)
    }
}

private func drawFace(expr: Expr, prop: Prop) {
    if expr == .angry || expr == .fierce {
        radialGrad(startCenter: NSPoint(x: -10, y: -336), startRadius: 6,
                   endCenter: NSPoint(x: -10, y: -328), endRadius: 56,
                   stops: [(hex(0xFF4B2B, 0.40), 0.0), (hex(0xFF4B2B, 0.0), 1.0)])
    } else if expr == .emo {
        radialGrad(startCenter: NSPoint(x: -8, y: -358), startRadius: 4,
                   endCenter: NSPoint(x: -8, y: -348), endRadius: 48,
                   stops: [(hex(0x3B5998, 0.34), 0.0), (hex(0x3B5998, 0.0), 1.0)])
    }

    drawEyes(expr: expr)
    drawMouth(expr: expr)

    if expr == .sweat || expr == .meek {
        let d = dropShape(cx: 38, top: -364, w: 17, h: 26)
        fillPath(d, hex(0x7CC7FF)); strokePath(d, hex(0x2C7FC4), 2.5)
    }
    if expr == .meek {
        let d = dropShape(cx: -55, top: -354, w: 13, h: 20)
        fillPath(d, hex(0x7CC7FF)); strokePath(d, hex(0x2C7FC4), 2.2)
    }
    if expr == .angry || expr == .fierce {
        for (cx, cy) in [(-66.0, -366.0), (-82.0, -384.0), (58.0, -364.0)] {
            fillOval(NSRect(x: cx - 13, y: cy - 9, width: 26, height: 20), hex(0xFFFFFF, 0.88))
            fillOval(NSRect(x: cx - 3, y: cy - 16, width: 20, height: 20), hex(0xFFFFFF, 0.88))
        }
    }
    if expr == .dazed && prop != .boxes {
        drawStr("?", x: -78, y: -396, w: 34, h: 40, size: 34, weight: .heavy, color: cRed)
        drawStr("?", x: 36, y: -400, w: 34, h: 40, size: 30, weight: .heavy, color: cBlue)
    }
}

private func drawAccessory(acc: Acc, bodyClip: NSBezierPath? = nil) {
    let headOutline = hex(0x523414)
    switch acc {
    case .sunglasses:
        fillRound(NSRect(x: -56, y: -350, width: 36, height: 27), 10, hex(0x191B22))
        fillRound(NSRect(x: -10, y: -349, width: 41, height: 28), 10, hex(0x191B22))
        line([NSPoint(x: -22, y: -338), NSPoint(x: -8, y: -338)], hex(0x191B22), 5.2)
        line([NSPoint(x: 30, y: -338), NSPoint(x: 42, y: -334)], hex(0x191B22), 4.6)
        line([NSPoint(x: -48, y: -341), NSPoint(x: -35, y: -345)], hex(0xFFFFFF, 0.82), 3.0)
        line([NSPoint(x: -1, y: -340), NSPoint(x: 14, y: -345)], hex(0xFFFFFF, 0.82), 3.0)

    case .glasses:
        strokePath(NSBezierPath(ovalIn: NSRect(x: -54, y: -352, width: 28, height: 30)), hex(0x2E261E), 2.8)
        strokePath(NSBezierPath(ovalIn: NSRect(x: -6, y: -351, width: 33, height: 33)), hex(0x2E261E), 2.8)
        line([NSPoint(x: -26, y: -337), NSPoint(x: -6, y: -337)], hex(0x2E261E), 2.8)
        line([NSPoint(x: 27, y: -336), NSPoint(x: 40, y: -332)], hex(0x2E261E), 2.6)

    case .headphones:
        let band = NSBezierPath()
        band.move(to: NSPoint(x: -46, y: -322))
        band.curve(to: NSPoint(x: 44, y: -320), controlPoint1: NSPoint(x: -48, y: -400), controlPoint2: NSPoint(x: 44, y: -400))
        strokePath(band, headOutline, 13)
        strokePath(band, hex(0x5568FF), 7.5)
        outlinedRound(NSRect(x: -60, y: -330, width: 19, height: 36), 9, hex(0x5568FF), headOutline, 3.4)
        outlinedRound(NSRect(x: 34, y: -328, width: 21, height: 38), 9, hex(0x5568FF), headOutline, 3.4)

    case .headband:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: -42, y: -363))
        p.curve(to: NSPoint(x: 34, y: -359), controlPoint1: NSPoint(x: -18, y: -371), controlPoint2: NSPoint(x: 12, y: -369))
        p.line(to: NSPoint(x: 38, y: -348))
        p.curve(to: NSPoint(x: -44, y: -352), controlPoint1: NSPoint(x: 12, y: -357), controlPoint2: NSPoint(x: -18, y: -359))
        p.close()
        fillPath(p, cRed)
        strokePath(p, headOutline, 2.8)
        fillOval(NSRect(x: -14, y: -364, width: 11, height: 9), .white)

    case .tie:
        fillPoly([NSPoint(x: -24, y: -274), NSPoint(x: 0, y: -274), NSPoint(x: -4, y: -254), NSPoint(x: -20, y: -254)], cRed)
        fillPoly([NSPoint(x: -20, y: -254), NSPoint(x: -4, y: -254), NSPoint(x: 6, y: -182), NSPoint(x: -14, y: -162), NSPoint(x: -32, y: -182)], cRed)
        strokePath({
            let p = NSBezierPath()
            p.move(to: NSPoint(x: -24, y: -274)); p.line(to: NSPoint(x: 0, y: -274))
            p.line(to: NSPoint(x: -4, y: -254)); p.line(to: NSPoint(x: 6, y: -182))
            p.line(to: NSPoint(x: -14, y: -162)); p.line(to: NSPoint(x: -32, y: -182))
            p.line(to: NSPoint(x: -20, y: -254)); p.close(); return p
        }(), hex(0x8C231A, 0.65), 2.5)
        line([NSPoint(x: -12, y: -246), NSPoint(x: -14, y: -174)], hex(0xA82E23, 0.45), 2.4)

    case .lanyard:
        line([NSPoint(x: -44, y: -274), NSPoint(x: -16, y: -214)], cBlue, 6.0)
        line([NSPoint(x: 42, y: -272), NSPoint(x: -6, y: -214)], cBlue, 6.0)
        outlinedRound(NSRect(x: -38, y: -218, width: 52, height: 64), 8, .white, headOutline, 3.6)
        fillOval(NSRect(x: -24, y: -205, width: 24, height: 24), hex(0xFFE07A))
        fillOval(NSRect(x: -20, y: -198, width: 6, height: 6), hex(0x46C45B))
        fillOval(NSRect(x: -10, y: -198, width: 6, height: 6), hex(0x46C45B))
        fillRound(NSRect(x: -28, y: -176, width: 32, height: 12), 4, hex(0xC9D6EA))

    case .halo:
        let ring = NSBezierPath(ovalIn: NSRect(x: -50, y: -404, width: 92, height: 22))
        strokePath(ring, hex(0xA86A0A, 0.32), 14)
        strokePath(ring, hex(0xFFD43B, 0.55), 11)
        strokePath(ring, hex(0xFFD43B), 6.0)
        strokePath(ring, hex(0xFFF9D4), 2.4)

    case .visor:
        let v = roundRect(NSRect(x: -56, y: -351, width: 96, height: 31), 13)
        fillPath(v, hex(0x111730))
        strokePath(v, hex(0x3BE8FF, 0.9), 3.0)
        line([NSPoint(x: -46, y: -335), NSPoint(x: 30, y: -335)], hex(0x3BE8FF), 5.2)
        line([NSPoint(x: -46, y: -335), NSPoint(x: 4, y: -335)], hex(0xFFFFFF, 0.85), 2.2)

    case .overalls:
        line([NSPoint(x: -66, y: -234), NSPoint(x: -64, y: -178)], hex(0x3A68D4), 13)
        line([NSPoint(x: 42, y: -232), NSPoint(x: 40, y: -178)], hex(0x3A68D4), 13)
        let bib = NSBezierPath()
        bib.move(to: NSPoint(x: -78, y: -180))
        bib.line(to: NSPoint(x: 52, y: -180))
        bib.curve(to: NSPoint(x: 56, y: -112), controlPoint1: NSPoint(x: 66, y: -158), controlPoint2: NSPoint(x: 66, y: -128))
        bib.curve(to: NSPoint(x: -88, y: -114), controlPoint1: NSPoint(x: 24, y: -96), controlPoint2: NSPoint(x: -52, y: -96))
        bib.curve(to: NSPoint(x: -78, y: -180), controlPoint1: NSPoint(x: -96, y: -136), controlPoint2: NSPoint(x: -92, y: -162))
        bib.close()
        fillPathLinear(bib, from: NSPoint(x: -14, y: -180), to: NSPoint(x: -14, y: -100),
                       stops: [(hex(0x4778E8), 0.0), (hex(0x2F5AC0), 1.0)])
        strokePath(bib, hex(0x203E8C, 0.78), 3.0)
        fillOval(NSRect(x: -70, y: -186, width: 13, height: 13), hex(0xFFD43B))
        fillOval(NSRect(x: 34, y: -186, width: 13, height: 13), hex(0xFFD43B))
        fillRound(NSRect(x: -44, y: -158, width: 58, height: 32), 8, hex(0x2A50AE))
        strokePath(roundRect(NSRect(x: -44, y: -158, width: 58, height: 32), 8), hex(0x7DA7FF, 0.55), 2)

    case .blueHair:
        let hair = NSBezierPath()
        hair.move(to: NSPoint(x: -54, y: -334))
        hair.curve(to: NSPoint(x: -42, y: -378), controlPoint1: NSPoint(x: -60, y: -358), controlPoint2: NSPoint(x: -54, y: -374))
        hair.curve(to: NSPoint(x: 22, y: -384), controlPoint1: NSPoint(x: -18, y: -396), controlPoint2: NSPoint(x: 8, y: -396))
        hair.curve(to: NSPoint(x: 62, y: -322), controlPoint1: NSPoint(x: 50, y: -376), controlPoint2: NSPoint(x: 64, y: -348))
        hair.curve(to: NSPoint(x: 38, y: -344), controlPoint1: NSPoint(x: 52, y: -326), controlPoint2: NSPoint(x: 44, y: -336))
        hair.line(to: NSPoint(x: 16, y: -354))
        hair.line(to: NSPoint(x: -8, y: -342))
        hair.line(to: NSPoint(x: -30, y: -354))
        hair.line(to: NSPoint(x: -54, y: -334))
        hair.close()
        fillPathLinear(hair, from: NSPoint(x: -10, y: -394), to: NSPoint(x: 10, y: -328),
                       stops: [(hex(0x4F90FF), 0.0), (hex(0x265AD6), 1.0)])
        strokePath(hair, hex(0x1B3A8A, 0.72), 2.8)
        fillOval(NSRect(x: 24, y: -372, width: 24, height: 22), hex(0x7FC8FF))
        fillOval(NSRect(x: 30, y: -366, width: 12, height: 10), hex(0xD4EEFF))

    case .catEars:
        let band = NSBezierPath()
        band.move(to: NSPoint(x: -44, y: -354))
        band.curve(to: NSPoint(x: 38, y: -350), controlPoint1: NSPoint(x: -20, y: -378), controlPoint2: NSPoint(x: 16, y: -376))
        strokePath(band, hex(0xFF7AA2), 7.5)
        for (bx, tipX, ix) in [(-40.0, -54.0, -14.0), (34.0, 46.0, 8.0)] {
            let ear = NSBezierPath()
            ear.move(to: NSPoint(x: bx, y: -356))
            ear.line(to: NSPoint(x: tipX, y: -400))
            ear.line(to: NSPoint(x: ix, y: -368))
            ear.close()
            fillPath(ear, hex(0xFFE144))
            strokePath(ear, headOutline, 3.2)
            fillPoly([NSPoint(x: (bx + tipX) * 0.45 + ix * 0.1, y: -362),
                      NSPoint(x: tipX * 0.92, y: -389),
                      NSPoint(x: (ix + tipX) * 0.5, y: -368)], hex(0xFFB1C1))
        }

    case .cap:
        let dome = NSBezierPath()
        dome.move(to: NSPoint(x: -44, y: -356))
        dome.curve(to: NSPoint(x: 36, y: -354), controlPoint1: NSPoint(x: -42, y: -396), controlPoint2: NSPoint(x: 34, y: -396))
        dome.close()
        fillPath(dome, cRed)
        strokePath(dome, headOutline, 3.2)
        outlinedRound(NSRect(x: -74, y: -361, width: 70, height: 14), 7, cRed, headOutline, 3.2)
        fillOval(NSRect(x: -12, y: -390, width: 16, height: 11), hex(0xFFF1BE))

    case .chefHat:
        outlinedRound(NSRect(x: -34, y: -374, width: 60, height: 20), 7, .white, headOutline, 3.2)
        outlinedOval(NSRect(x: -44, y: -400, width: 34, height: 34), .white, headOutline, 3.2)
        outlinedOval(NSRect(x: 0, y: -400, width: 34, height: 34), .white, headOutline, 3.2)
        outlinedOval(NSRect(x: -22, y: -410, width: 38, height: 38), .white, headOutline, 3.2)
        fillRound(NSRect(x: -30, y: -374, width: 52, height: 11), 4, .white)
        fillOval(NSRect(x: -18, y: -404, width: 32, height: 26), .white)

    case .partyHat:
        let tri = NSBezierPath()
        tri.move(to: NSPoint(x: -32, y: -358))
        tri.line(to: NSPoint(x: -4, y: -406))
        tri.line(to: NSPoint(x: 24, y: -356))
        tri.close()
        fillPath(tri, hex(0xFF5B4D))
        NSGraphicsContext.saveGraphicsState()
        tri.addClip()
        line([NSPoint(x: -30, y: -372), NSPoint(x: 24, y: -372)], hex(0xFFD43B), 6.5)
        line([NSPoint(x: -20, y: -388), NSPoint(x: 14, y: -388)], hex(0x5BD1FF), 5.5)
        NSGraphicsContext.restoreGraphicsState()
        strokePath(tri, headOutline, 3.0)
        fillOval(NSRect(x: -12, y: -415, width: 16, height: 16), hex(0xFFD43B))

    case .robe:
        // 裁剪到身体轮廓内，袈裟完美贴合大肚皮不外溢！
        NSGraphicsContext.saveGraphicsState()
        bodyClip?.addClip()
        line([NSPoint(x: -96, y: -242), NSPoint(x: 108, y: -102)], hex(0x8C4312, 0.78), 36)
        line([NSPoint(x: -96, y: -242), NSPoint(x: 108, y: -102)], hex(0xE88928), 28)
        fillOval(NSRect(x: -46, y: -222, width: 34, height: 34), hex(0xFFD43B))
        fillOval(NSRect(x: -36, y: -212, width: 14, height: 14), hex(0xE88928))
        NSGraphicsContext.restoreGraphicsState()

    case .chickenHat:
        fillOval(NSRect(x: -22, y: -392, width: 20, height: 22), cRed)
        fillOval(NSRect(x: -7, y: -400, width: 22, height: 26), cRed)
        fillOval(NSRect(x: 8, y: -390, width: 20, height: 22), cRed)

    case .scarf:
        outlinedRound(NSRect(x: -54, y: -282, width: 112, height: 28), 12, hex(0xFF8A3D), headOutline, 3.4)
        outlinedRound(NSRect(x: 18, y: -264, width: 26, height: 58), 10, hex(0xFF8A3D), headOutline, 3.4)
        line([NSPoint(x: 24, y: -216), NSPoint(x: 24, y: -207)], hex(0xFFD43B), 4.2)
        line([NSPoint(x: 35, y: -216), NSPoint(x: 35, y: -207)], hex(0xFFD43B), 4.2)

    default:
        break
    }
}

/// 丝滑二次贝塞尔包络手臂 + 标志性“黄→深棕灰渐变”圆钝小爪（零折角、肩部与身体无缝融合）
private func drawNaiArm(shoulder p0: NSPoint, elbow p1: NSPoint, hand p2: NSPoint,
                        rShoulder: CGFloat = 24, rMid: CGFloat = 20, rWrist: CGFloat = 13.5,
                        isForeground: Bool = true, showArmpitCrease: Bool = false) {
    let steps = 16
    var leftPts: [NSPoint] = []
    var rightPts: [NSPoint] = []

    func eval(_ t: CGFloat) -> (NSPoint, NSPoint) {
        let u = 1 - t
        let pt = NSPoint(x: u * u * p0.x + 2 * u * t * p1.x + t * t * p2.x,
                         y: u * u * p0.y + 2 * u * t * p1.y + t * t * p2.y)
        let tx = 2 * u * (p1.x - p0.x) + 2 * t * (p2.x - p1.x)
        let ty = 2 * u * (p1.y - p0.y) + 2 * t * (p2.y - p1.y)
        let len = max(0.001, sqrt(tx * tx + ty * ty))
        return (pt, NSPoint(x: tx / len, y: ty / len))
    }

    func radiusAt(_ t: CGFloat) -> CGFloat {
        // 平滑包络：肩部丰满 → 肘部圆润微胖 → 手腕细巧 → 手掌略圆钝
        if t < 0.5 {
            let k = t / 0.5
            let s = k * k * (3 - 2 * k)
            return rShoulder * (1 - s) + rMid * s
        } else {
            let k = (t - 0.5) / 0.5
            let s = k * k * (3 - 2 * k)
            return rMid * (1 - s) + rWrist * s
        }
    }

    for i in 0...steps {
        let t = CGFloat(i) / CGFloat(steps)
        let (pt, tan) = eval(t)
        let n = NSPoint(x: -tan.y, y: tan.x)
        let r = radiusAt(t)
        leftPts.append(NSPoint(x: pt.x + n.x * r, y: pt.y + n.y * r))
        rightPts.append(NSPoint(x: pt.x - n.x * r, y: pt.y - n.y * r))
    }

    let (_, endTan) = eval(1.0)
    let endNorm = NSPoint(x: -endTan.y, y: endTan.x)
    let (_, startTan) = eval(0.0)

    let arm = NSBezierPath()
    arm.move(to: leftPts[0])
    for pt in leftPts.dropFirst() { arm.line(to: pt) }

    // 圆润小爪手尖（带微弧度的肉感小拳/小爪）
    let capSteps = 8
    for i in 1..<capSteps {
        let ang = CGFloat(i) / CGFloat(capSteps) * .pi
        let along = sin(ang) * rWrist * 1.48
        let across = cos(ang) * rWrist
        arm.line(to: NSPoint(x: p2.x + endTan.x * along + endNorm.x * across,
                             y: p2.y + endTan.y * along + endNorm.y * across))
    }

    for pt in rightPts.reversed() { arm.line(to: pt) }
    // 肩根部圆弧封闭，藏入躯干内部
    arm.curve(to: leftPts[0],
              controlPoint1: NSPoint(x: p0.x - startTan.x * rShoulder * 0.55, y: p0.y - startTan.y * rShoulder * 0.55),
              controlPoint2: NSPoint(x: p0.x - startTan.x * rShoulder * 0.55, y: p0.y - startTan.y * rShoulder * 0.55))
    arm.close()

    NSGraphicsContext.saveGraphicsState()
    arm.addClip()
    // 1. 与躯干完全一致的世界坐标明黄→金橙纵向渐变（肩部零色差无缝融合！）
    linearGrad(from: NSPoint(x: -20, y: -372), to: NSPoint(x: 24, y: 0), stops: [
        (hex(isForeground ? 0xFFF159 : 0xFFE846), 0.0),
        (hex(isForeground ? 0xFFE336 : 0xFCD628), 0.28),
        (hex(isForeground ? 0xFFCB24 : 0xF3BC18), 0.60),
        (hex(0xEE9F1C), 0.85),
        (hex(0xDC8B15), 1.0),
    ])
    // 2. 手臂外侧柔和 3D 圆柱高光（增强立体软胶肉感）
    let (midPt, midTan) = eval(0.45)
    let hlCenter = NSPoint(x: midPt.x - midTan.y * 5, y: midPt.y + midTan.x * 5 - 8)
    radialGrad(startCenter: hlCenter, startRadius: 2,
               endCenter: midPt, endRadius: 56,
               stops: [(hex(0xFFFAA6, isForeground ? 0.34 : 0.20), 0.0), (hex(0xFFE336, 0.0), 1.0)])

    // 3. 标志性手腕到小爪的“黄→棕灰→深炭灰”自然渐变
    let gradStart = NSPoint(x: p2.x - endTan.x * 40, y: p2.y - endTan.y * 40)
    let gradEnd = NSPoint(x: p2.x + endTan.x * (rWrist * 1.45), y: p2.y + endTan.y * (rWrist * 1.45))
    linearGrad(from: gradStart, to: gradEnd, stops: [
        (hex(0xA88A40, 0.0), 0.0),
        (hex(0x7C6A47, 0.58), 0.46),
        (naiHandDark.withAlphaComponent(0.95), 0.78),
        (naiHandDeep, 1.0),
    ])
    // 4. 小手指浅浅分界纹
    for k in [-0.30, 0.30] {
        let f0 = NSPoint(x: p2.x + endTan.x * (rWrist * 0.72) + endNorm.x * (rWrist * CGFloat(k)),
                         y: p2.y + endTan.y * (rWrist * 0.72) + endNorm.y * (rWrist * CGFloat(k)))
        let f1 = NSPoint(x: f0.x + endTan.x * 9, y: f0.y + endTan.y * 9)
        line([f0, f1], hex(0x231E1A, 0.52), 2.2)
    }
    NSGraphicsContext.restoreGraphicsState()

    // 只沿外缘与手掌画极细柔边（从 t=0.22 开始，肩部彻底融进躯干，无接缝！）
    let rim = NSBezierPath()
    let startIdx = 4
    rim.move(to: leftPts[startIdx])
    for pt in leftPts[(startIdx + 1)...] { rim.line(to: pt) }
    for i in 1..<capSteps {
        let ang = CGFloat(i) / CGFloat(capSteps) * .pi
        let along = sin(ang) * rWrist * 1.48
        let across = cos(ang) * rWrist
        rim.line(to: NSPoint(x: p2.x + endTan.x * along + endNorm.x * across,
                             y: p2.y + endTan.y * along + endNorm.y * across))
    }
    for pt in rightPts[startIdx...].reversed() { rim.line(to: pt) }
    strokePath(rim, hex(0x7A4F14, 0.28), 1.8)

    if showArmpitCrease {
        // 参考图标志性的柔软腋下暗折痕
        let crease = NSBezierPath()
        crease.move(to: NSPoint(x: p0.x - 16, y: p0.y - 4))
        crease.curve(to: NSPoint(x: p0.x + 2, y: p0.y + 24),
                     controlPoint1: NSPoint(x: p0.x - 10, y: p0.y + 8),
                     controlPoint2: NSPoint(x: p0.x - 2, y: p0.y + 18))
        strokePath(crease, hex(0x9E570E, 0.42), 2.8)
    }
}

private func drawBackArm(pose: Pose) {
    switch pose {
    case .peek:
        break
    case .flex:
        drawNaiArm(shoulder: NSPoint(x: -82, y: -222), elbow: NSPoint(x: -152, y: -206), hand: NSPoint(x: -134, y: -264),
                   rShoulder: 22, rMid: 18, rWrist: 12.5, isForeground: false)
    case .dance:
        drawNaiArm(shoulder: NSPoint(x: -84, y: -222), elbow: NSPoint(x: -136, y: -242), hand: NSPoint(x: -158, y: -292),
                   rShoulder: 22, rMid: 17, rWrist: 12, isForeground: false)
    case .run:
        drawNaiArm(shoulder: NSPoint(x: -84, y: -222), elbow: NSPoint(x: -136, y: -188), hand: NSPoint(x: -154, y: -150),
                   rShoulder: 22, rMid: 17, rWrist: 12, isForeground: false)
    case .float:
        drawNaiArm(shoulder: NSPoint(x: -86, y: -220), elbow: NSPoint(x: -134, y: -232), hand: NSPoint(x: -162, y: -262),
                   rShoulder: 22, rMid: 17, rWrist: 12, isForeground: false)
    case .keyboard:
        drawNaiArm(shoulder: NSPoint(x: -86, y: -214), elbow: NSPoint(x: -130, y: -156), hand: NSPoint(x: -72, y: -124),
                   rShoulder: 22, rMid: 17, rWrist: 12, isForeground: false)
    case .sit:
        drawNaiArm(shoulder: NSPoint(x: -88, y: -216), elbow: NSPoint(x: -126, y: -154), hand: NSPoint(x: -110, y: -102),
                   rShoulder: 22, rMid: 17, rWrist: 12, isForeground: false)
    default:
        // 参考图同款：左臂从左肩后顺滑自然垂落，无肩部凸起
        drawNaiArm(shoulder: NSPoint(x: -76, y: -214), elbow: NSPoint(x: -126, y: -164), hand: NSPoint(x: -108, y: -108),
                   rShoulder: 19, rMid: 17.5, rWrist: 12.5, isForeground: false)
    }
}

private func drawFrontArm(pose: Pose) {
    switch pose {
    case .peek:
        break
    case .wave:
        drawNaiArm(shoulder: NSPoint(x: 78, y: -216), elbow: NSPoint(x: 142, y: -226), hand: NSPoint(x: 152, y: -292),
                   rShoulder: 24, rMid: 19, rWrist: 13, isForeground: true, showArmpitCrease: false)
    case .flex:
        drawNaiArm(shoulder: NSPoint(x: 78, y: -216), elbow: NSPoint(x: 152, y: -206), hand: NSPoint(x: 132, y: -266),
                   rShoulder: 24, rMid: 20, rWrist: 13, isForeground: true, showArmpitCrease: false)
    case .dance:
        drawNaiArm(shoulder: NSPoint(x: 80, y: -216), elbow: NSPoint(x: 140, y: -186), hand: NSPoint(x: 162, y: -144),
                   rShoulder: 24, rMid: 19, rWrist: 13, isForeground: true, showArmpitCrease: true)
    case .run:
        drawNaiArm(shoulder: NSPoint(x: 78, y: -216), elbow: NSPoint(x: 136, y: -226), hand: NSPoint(x: 148, y: -272),
                   rShoulder: 24, rMid: 19, rWrist: 13, isForeground: true, showArmpitCrease: false)
    case .keyboard:
        drawNaiArm(shoulder: NSPoint(x: 80, y: -212), elbow: NSPoint(x: 126, y: -156), hand: NSPoint(x: 68, y: -124),
                   rShoulder: 24, rMid: 18, rWrist: 12, isForeground: true, showArmpitCrease: true)
    case .drink:
        drawNaiArm(shoulder: NSPoint(x: 80, y: -214), elbow: NSPoint(x: 136, y: -204), hand: NSPoint(x: 92, y: -242),
                   rShoulder: 24, rMid: 19, rWrist: 13, isForeground: true, showArmpitCrease: false)
    case .thumbs:
        drawNaiArm(shoulder: NSPoint(x: 78, y: -216), elbow: NSPoint(x: 138, y: -206), hand: NSPoint(x: 146, y: -252),
                   rShoulder: 24, rMid: 19, rWrist: 13, isForeground: true, showArmpitCrease: false)
        // 竖起清晰可爱的深棕灰大拇指（双击 666）
        let thumb = roundRect(NSRect(x: 136, y: -298, width: 20, height: 38), 10)
        fillPath(thumb, naiHandDark)
        strokePath(thumb, hex(0x2B241E, 0.55), 2.2)
    case .float:
        drawNaiArm(shoulder: NSPoint(x: 78, y: -216), elbow: NSPoint(x: 134, y: -230), hand: NSPoint(x: 160, y: -260),
                   rShoulder: 23, rMid: 18, rWrist: 13, isForeground: true, showArmpitCrease: false)
    case .sit:
        drawNaiArm(shoulder: NSPoint(x: 80, y: -214), elbow: NSPoint(x: 128, y: -168), hand: NSPoint(x: 92, y: -116),
                   rShoulder: 24, rMid: 18, rWrist: 13, isForeground: true, showArmpitCrease: true)
    default:
        // 参考图灵魂叉腰姿势：柔润圆弧右肘外拱，深灰小手搭在饱满圆肚皮右下侧！
        drawNaiArm(shoulder: NSPoint(x: 80, y: -216), elbow: NSPoint(x: 144, y: -178), hand: NSPoint(x: 78, y: -120),
                   rShoulder: 25, rMid: 21, rWrist: 14, isForeground: true, showArmpitCrease: true)
    }
}

private func drawSitLegs() {
    for (sx, ex, flip) in [(-52.0, -114.0, -1.0), (52.0, 116.0, 1.0)] {
        let f = CGFloat(flip)
        let leg = NSBezierPath()
        leg.move(to: NSPoint(x: sx, y: -74))
        leg.curve(to: NSPoint(x: ex, y: -22), controlPoint1: NSPoint(x: sx + 28 * f, y: -70), controlPoint2: NSPoint(x: ex - 12 * f, y: -42))
        leg.curve(to: NSPoint(x: ex - 8 * f, y: -4), controlPoint1: NSPoint(x: ex + 7 * f, y: -12), controlPoint2: NSPoint(x: ex + 2 * f, y: -4))
        leg.curve(to: NSPoint(x: sx - 6 * f, y: -26), controlPoint1: NSPoint(x: ex - 34 * f, y: -8), controlPoint2: NSPoint(x: sx + 14 * f, y: -18))
        leg.close()
        fillPathLinear(leg, from: NSPoint(x: sx, y: -74), to: NSPoint(x: ex, y: -4),
                       stops: [(hex(0xF7B91A), 0.0), (hex(0xE89B17), 0.78), (hex(0x8A6C3D), 1.0)])
        strokePath(leg, naiContour, 1.8)
    }
}

private func drawLocalProps(pose: Pose, prop: Prop, bodyClip: NSBezierPath? = nil) {
    switch prop {
    case .whiteFlag:
        // 旗杆稳稳插在右手深灰小爪里
        line([NSPoint(x: 84, y: -116), NSPoint(x: 138, y: -262)], cInk, 5.8)
        let flag = NSBezierPath()
        flag.move(to: NSPoint(x: 136, y: -264))
        flag.line(to: NSPoint(x: 216, y: -250))
        flag.line(to: NSPoint(x: 198, y: -226))
        flag.line(to: NSPoint(x: 216, y: -202))
        flag.line(to: NSPoint(x: 124, y: -198))
        flag.close()
        fillPath(flag, .white)
        strokePath(flag, cInk, 4.5)
        drawStr("老实", x: 134, y: -248, w: 66, h: 38, size: 22, weight: .heavy, color: cRed)

    case .fan:
        let cx: CGFloat = 158, cy: CGFloat = -224
        for i in 0..<6 {
            let ang = CGFloat(i) / 6 * .pi * 2
            let px = cx + cos(ang) * 26, py = cy + sin(ang) * 26
            fillOval(NSRect(x: px - 20, y: py - 20, width: 40, height: 40), hex(0xFFB1C1, 0.95))
        }
        fillOval(NSRect(x: cx - 12, y: cy - 12, width: 24, height: 24), hex(0xFFF1BE))
        strokePath(NSBezierPath(ovalIn: NSRect(x: cx - 50, y: cy - 50, width: 100, height: 100)), cInk, 4.5)
        line([NSPoint(x: cx - 10, y: cy + 44), NSPoint(x: 86, y: -116)], cInk, 8.5)
        line([NSPoint(x: 80, y: -272), NSPoint(x: 116, y: -262)], hex(0xFFFFFF, 0.9), 5)
        line([NSPoint(x: 90, y: -292), NSPoint(x: 124, y: -286)], hex(0xFFFFFF, 0.9), 5)

    case .fish:
        let bx: CGFloat = 136, by: CGFloat = -54
        fillPoly([NSPoint(x: bx + 56, y: by + 20), NSPoint(x: bx + 94, y: by - 2), NSPoint(x: bx + 94, y: by + 40)], hex(0x58B7F0))
        outlinedOval(NSRect(x: bx, y: by, width: 84, height: 42), hex(0x7FC8FF), cInk, 4.5)
        fillOval(NSRect(x: bx + 16, y: by + 13, width: 8, height: 8), cInk)
        let bw = NSBezierPath()
        bw.move(to: NSPoint(x: bx + 24, y: by + 19))
        bw.curve(to: NSPoint(x: bx + 40, y: by + 19), controlPoint1: NSPoint(x: bx + 28, y: by + 28), controlPoint2: NSPoint(x: bx + 36, y: by + 28))
        strokePath(bw, cInk, 3.8)

    case .waterCup:
        outlinedRound(NSRect(x: 128, y: -178, width: 50, height: 66), 12, hex(0xEAF6FF), cInk, 4.5)
        fillRound(NSRect(x: 134, y: -140, width: 38, height: 22), 7, hex(0x6FC2FF))
        line([NSPoint(x: 158, y: -176), NSPoint(x: 172, y: -206)], cRed, 6.5)
        fillOval(NSRect(x: 142, y: -166, width: 8, height: 14), hex(0xFFFFFF, 0.9))

    case .dumbbell:
        let y: CGFloat = (pose == .flex) ? -274 : -34
        let x0: CGFloat = (pose == .flex) ? 94 : 114
        line([NSPoint(x: x0, y: y), NSPoint(x: x0 + 96, y: y)], cInk, 11)
        outlinedRound(NSRect(x: x0 - 10, y: y - 24, width: 22, height: 48), 7, hex(0x5B6478), cInk, 4.5)
        outlinedRound(NSRect(x: x0 + 84, y: y - 24, width: 22, height: 48), 7, hex(0x5B6478), cInk, 4.5)
        outlinedRound(NSRect(x: x0 + 10, y: y - 16, width: 14, height: 32), 5, hex(0x8A94AB), cInk, 3.8)
        outlinedRound(NSRect(x: x0 + 72, y: y - 16, width: 14, height: 32), 5, hex(0x8A94AB), cInk, 3.8)

    case .coffee:
        let cx: CGFloat = (pose == .drink) ? 62 : 122
        let cy: CGFloat = (pose == .drink) ? -286 : -196
        outlinedRound(NSRect(x: cx, y: cy, width: 54, height: 68), 12, .white, cInk, 4.5)
        fillRound(NSRect(x: cx, y: cy + 16, width: 54, height: 30), 5, hex(0xA9714B))
        fillRound(NSRect(x: cx - 4, y: cy - 8, width: 62, height: 14), 6, hex(0x5B3A22))
        fillOval(NSRect(x: cx + 17, y: cy + 25, width: 20, height: 15), hex(0xFFF1BE))
        let s1 = NSBezierPath()
        s1.move(to: NSPoint(x: cx + 16, y: cy - 16)); s1.curve(to: NSPoint(x: cx + 16, y: cy - 40), controlPoint1: NSPoint(x: cx + 6, y: cy - 24), controlPoint2: NSPoint(x: cx + 26, y: cy - 32))
        let s2 = NSBezierPath()
        s2.move(to: NSPoint(x: cx + 38, y: cy - 16)); s2.curve(to: NSPoint(x: cx + 38, y: cy - 40), controlPoint1: NSPoint(x: cx + 28, y: cy - 24), controlPoint2: NSPoint(x: cx + 48, y: cy - 32))
        strokePath(s1, hex(0xFFFFFF, 0.8), 4.2); strokePath(s2, hex(0xFFFFFF, 0.8), 4.2)

    case .milkTea:
        let mx: CGFloat = 60, my: CGFloat = -286
        line([NSPoint(x: mx + 26, y: my + 4), NSPoint(x: mx + 2, y: my - 34)], hex(0xFF6F91), 7.5)
        outlinedRound(NSRect(x: mx, y: my, width: 60, height: 74), 14, hex(0xF7E1BC), cInk, 4.5)
        fillRound(NSRect(x: mx + 6, y: my + 14, width: 48, height: 54), 9, hex(0xE7C28F))
        fillRound(NSRect(x: mx - 4, y: my - 8, width: 68, height: 14), 7, hex(0xFFF6E6))
        strokePath(roundRect(NSRect(x: mx - 4, y: my - 8, width: 68, height: 14), 7), cInk, 4.5)
        for (bx, by) in [(mx + 15, my + 52), (mx + 30, my + 58), (mx + 44, my + 50), (mx + 23, my + 64), (mx + 38, my + 64)] {
            fillOval(NSRect(x: bx - 5.5, y: by - 5.5, width: 11, height: 11), hex(0x4A2C1A))
        }

    case .bucket:
        let p = NSBezierPath()
        p.move(to: NSPoint(x: 146, y: -96)); p.line(to: NSPoint(x: 140, y: -12)); p.line(to: NSPoint(x: 238, y: -12)); p.line(to: NSPoint(x: 232, y: -96)); p.close()
        fillPath(p, .white); strokePath(p, cInk, 4.5)
        NSGraphicsContext.saveGraphicsState(); p.addClip()
        for i in 0..<4 { fillRound(NSRect(x: 156 + CGFloat(i) * 23, y: -100, width: 12, height: 92), 4, cRed) }
        NSGraphicsContext.restoreGraphicsState()
        fillOval(NSRect(x: 142, y: -104, width: 94, height: 22), .white)
        strokePath(NSBezierPath(ovalIn: NSRect(x: 142, y: -104, width: 94, height: 22)), cInk, 4.5)
        drawStr("V我50", x: 148, y: -74, w: 86, h: 38, size: 22, weight: .heavy, color: cRed)

    case .woodenFish:
        outlinedOval(NSRect(x: 68, y: -56, width: 134, height: 52), hex(0xC87832), cInk, 5.2)
        let slit = NSBezierPath()
        slit.move(to: NSPoint(x: 92, y: -32)); slit.curve(to: NSPoint(x: 156, y: -34), controlPoint1: NSPoint(x: 112, y: -20), controlPoint2: NSPoint(x: 136, y: -22))
        strokePath(slit, cInk, 4.2)
        fillOval(NSRect(x: 96, y: -44, width: 9, height: 9), cInk)
        line([NSPoint(x: 94, y: -116), NSPoint(x: 156, y: -72)], cInk, 7.2)
        fillOval(NSRect(x: 144, y: -86, width: 26, height: 26), hex(0xC87832))
        strokePath(NSBezierPath(ovalIn: NSRect(x: 144, y: -86, width: 26, height: 26)), cInk, 4.2)
        // 功德 +1 带清晰暖棕底描影
        drawStr("功德 +1", x: 122, y: -162, w: 130, h: 42, size: 28, weight: .heavy, color: hex(0x6E380B, 0.7))
        drawStr("功德 +1", x: 120, y: -164, w: 130, h: 42, size: 28, weight: .heavy, color: hex(0xFFE55A))

    case .rose:
        line([NSPoint(x: 148, y: -288), NSPoint(x: 168, y: -344)], hex(0x2FA25B), 6.0)
        fillPoly([NSPoint(x: 157, y: -310), NSPoint(x: 184, y: -318), NSPoint(x: 163, y: -328)], hex(0x3EC477))
        let cx: CGFloat = 170, cy: CGFloat = -350
        for i in 0..<5 {
            let ang = CGFloat(i) / 5 * .pi * 2
            fillOval(NSRect(x: cx + cos(ang) * 13 - 17, y: cy + sin(ang) * 13 - 17, width: 34, height: 34), hex(0x3D7BFF))
        }
        fillOval(NSRect(x: cx - 12, y: cy - 12, width: 24, height: 24), hex(0x8FCBFF))
        fillOval(NSRect(x: cx - 5, y: cy - 5, width: 10, height: 10), hex(0x2C5BD8))

    case .basketball:
        let r = NSRect(x: 136, y: -120, width: 76, height: 76)
        fillOval(r, hex(0xF58B2B))
        strokePath(NSBezierPath(ovalIn: r), cInk, 4.5)
        line([NSPoint(x: 136, y: -82), NSPoint(x: 212, y: -82)], cInk, 3.8)
        line([NSPoint(x: 174, y: -120), NSPoint(x: 174, y: -44)], cInk, 3.8)
        let a1 = NSBezierPath(); a1.move(to: NSPoint(x: 152, y: -112)); a1.curve(to: NSPoint(x: 152, y: -52), controlPoint1: NSPoint(x: 166, y: -94), controlPoint2: NSPoint(x: 166, y: -70)); strokePath(a1, cInk, 3.8)
        let a2 = NSBezierPath(); a2.move(to: NSPoint(x: 196, y: -112)); a2.curve(to: NSPoint(x: 196, y: -52), controlPoint1: NSPoint(x: 182, y: -94), controlPoint2: NSPoint(x: 182, y: -70)); strokePath(a2, cInk, 3.8)

    case .bell:
        fillOval(NSRect(x: 126, y: -326, width: 50, height: 50), hex(0xFFD43B))
        strokePath(NSBezierPath(ovalIn: NSRect(x: 126, y: -326, width: 50, height: 50)), cInk, 4.8)
        fillOval(NSRect(x: 143, y: -309, width: 16, height: 16), cInk)
        for i in 0..<2 {
            let rr = NSRect(x: 112 - CGFloat(i) * 12, y: -340 - CGFloat(i) * 12, width: 78 + CGFloat(i) * 24, height: 78 + CGFloat(i) * 24)
            strokePath(NSBezierPath(ovalIn: rr), hex(0xFFFFFF, 0.85 - CGFloat(i) * 0.3), 4.2)
        }

    case .questionMarks:
        fillRound(NSRect(x: -290, y: -372, width: 110, height: 110), 28, hex(0xFFFFFF, 0.92))
        drawStr("?", x: -290, y: -362, w: 110, h: 96, size: 80, weight: .heavy, color: cPurple, align: .center)
        fillRound(NSRect(x: 192, y: -336, width: 92, height: 92), 24, hex(0xFFFFFF, 0.92))
        drawStr("?", x: 192, y: -326, w: 92, h: 78, size: 64, weight: .heavy, color: cBlue, align: .center)
        fillRound(NSRect(x: 188, y: -126, width: 70, height: 70), 20, hex(0xFFFFFF, 0.92))
        drawStr("!", x: 188, y: -120, w: 70, h: 62, size: 50, weight: .heavy, color: cRed, align: .center)

    case .star:
        sparkle(164, -220, 28, hex(0xFFE37A))
        sparkle(216, -150, 15, hex(0xFFFFFF))
        sparkle(-172, -160, 20, hex(0xFFE37A))
        sparkle(-144, -92, 12, hex(0xFFFFFF))

    case .speaker:
        outlinedRound(NSRect(x: 190, y: -190, width: 112, height: 160), 16, hex(0x2A2A38), cInk, 6)
        fillOval(NSRect(x: 212, y: -146, width: 68, height: 68), hex(0x4B4B63))
        fillOval(NSRect(x: 224, y: -134, width: 44, height: 44), hex(0x181822))
        fillOval(NSRect(x: 222, y: -170, width: 48, height: 48), hex(0x4B4B63))
        fillOval(NSRect(x: 234, y: -158, width: 24, height: 24), hex(0x181822))
        drawStr("♪", x: 296, y: -236, w: 60, h: 60, size: 54, weight: .bold, color: cYellow)
        drawStr("♫", x: 160, y: -286, w: 60, h: 60, size: 46, weight: .bold, color: cPink)

    case .sash:
        // 裁剪到身体轮廓内，红绶带贴合饱满圆肚皮！
        NSGraphicsContext.saveGraphicsState()
        bodyClip?.addClip()
        line([NSPoint(x: -96, y: -242), NSPoint(x: 108, y: -102)], hex(0x6B1C14, 0.8), 40)
        line([NSPoint(x: -96, y: -242), NSPoint(x: 108, y: -102)], cRed, 30)
        NSGraphicsContext.saveGraphicsState()
        let rot = NSAffineTransform()
        rot.translateX(by: 0, yBy: -176)
        rot.rotate(byDegrees: 34)
        rot.concat()
        drawStr("抽 象", x: -46, y: -18, w: 92, h: 36, size: 24, weight: .heavy, color: hex(0xFFE37A))
        NSGraphicsContext.restoreGraphicsState()
        NSGraphicsContext.restoreGraphicsState()

    case .grass:
        for i in 0..<5 {
            let dx = CGFloat(i - 2) * 7
            let p = NSBezierPath()
            p.move(to: NSPoint(x: mouthPos.x - 16, y: mouthPos.y + 1))
            p.curve(to: NSPoint(x: mouthPos.x - 44 + dx * 1.4, y: mouthPos.y - 24 - abs(dx)),
                    controlPoint1: NSPoint(x: mouthPos.x - 28, y: mouthPos.y - 6),
                    controlPoint2: NSPoint(x: mouthPos.x - 38 + dx, y: mouthPos.y - 16))
            strokePath(p, hex(0x36AD55), 5)
        }

    case .neon:
        drawStr("下班", x: 230, y: -330, w: 200, h: 100, size: 78, weight: .heavy, color: hex(0x3BE8FF))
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
            fillPath(p, hex(0xFFF3B0, 0.44))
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
        for (bx, by, bw, bh, c) in [(-180.0, -342.0, 94.0, 80.0, UInt32(0x9B7CFF)), (150.0, -326.0, 84.0, 72.0, UInt32(0x3BE8FF))] {
            let r = roundRect(NSRect(x: bx, y: by, width: bw, height: bh), 16)
            fillPath(r, hex(c, 0.35)); strokePath(r, hex(c, 0.95), 5)
            drawStr("?", x: bx, y: by + 8, w: bw, h: bh - 12, size: 48, weight: .heavy, color: hex(c))
        }

    case .pillow, .coconut, .grill, .ringLight, .none:
        break
    }
}

private func drawNaiRig(pose: Pose, expr: Expr, acc: Acc, prop: Prop, shadow: Bool) {
    if shadow && pose != .float && pose != .lie && pose != .peek {
        fillOval(NSRect(x: -92, y: -13, width: 204, height: 26), hex(0x000000, 0.12))
    }

    // 光之奶龙圣光画在背后，人物发光更有层次！
    if prop == .lightBeam {
        drawLocalProps(pose: pose, prop: .lightBeam)
    }

    // 黑化气场
    if acc == .darkAura {
        var pts: [NSPoint] = []
        let n = 18
        for i in 0..<(n * 2) {
            let ang = CGFloat(i) / CGFloat(n * 2) * .pi * 2
            let r: CGFloat = (i % 2 == 0) ? 206 : 154
            pts.append(NSPoint(x: cos(ang) * r, y: -196 + sin(ang) * r * 1.02))
        }
        fillPoly(pts, hex(0x3A1A72, 0.88))
        var inner: [NSPoint] = []
        for i in 0..<(n * 2) {
            let ang = CGFloat(i) / CGFloat(n * 2) * .pi * 2
            let r: CGFloat = (i % 2 == 0) ? 168 : 130
            inner.append(NSPoint(x: cos(ang) * r, y: -196 + sin(ang) * r * 1.02))
        }
        fillPoly(inner, hex(0x7B2CFF, 0.78))
    }

    // 1. 左侧后景手臂
    drawBackArm(pose: pose)

    // 2. 浑圆一体梨形身体 + 锥形小长腿（柔和 3D 黏土光影）
    let body = naiUnifiedBody(pose: pose)
    NSGraphicsContext.saveGraphicsState()
    body.addClip()

    linearGrad(from: NSPoint(x: -20, y: -372), to: NSPoint(x: 24, y: 0), stops: [
        (hex(0xFFF159), 0.0),
        (hex(0xFFE336), 0.28),
        (hex(0xFFCB24), 0.60),
        (hex(0xF0A61E), 0.84),
        (hex(0xE09217), 1.0),
    ])

    // 顶光与肩背柔光
    radialGrad(startCenter: NSPoint(x: -8, y: -356), startRadius: 4,
               endCenter: NSPoint(x: -2, y: -332), endRadius: 72,
               stops: [(hex(0xFFFCA8, 0.62), 0.0), (hex(0xFFF682, 0.0), 1.0)])
    radialGrad(startCenter: NSPoint(x: 28, y: -260), startRadius: 10,
               endCenter: NSPoint(x: 18, y: -230), endRadius: 112,
               stops: [(hex(0xFFF78A, 0.34), 0.0), (hex(0xFFE336, 0.0), 1.0)])

    // 下巴与大肚皮下缘立体阴影
    radialGrad(startCenter: NSPoint(x: -20, y: -288), startRadius: 4,
               endCenter: NSPoint(x: -16, y: -280), endRadius: 54,
               stops: [(hex(0xD88714, 0.26), 0.0), (hex(0xD88714, 0.0), 1.0)])
    radialGrad(startCenter: NSPoint(x: 12, y: -82), startRadius: 18,
               endCenter: NSPoint(x: 12, y: -110), endRadius: 118,
               stops: [(hex(0xCA720E, 0.28), 0.0), (hex(0xCA720E, 0.0), 1.0)])

    // 脚尖极柔和暖棕收尾（克制轻盈，不显脏）
    if pose != .sit && pose != .peek {
        linearGrad(from: NSPoint(x: 0, y: -20), to: NSPoint(x: 0, y: 2), stops: [
            (hex(0x7A5A2B, 0.0), 0.0),
            (hex(0x7A5A2B, 0.28), 0.72),
            (hex(0x5E472D, 0.52), 1.0),
        ])
    }

    // 超大拱形奶白色肚皮
    let belly = naiBellyPath()
    fillPathRadial(belly,
                   startCenter: NSPoint(x: -44, y: -218), startRadius: 12,
                   endCenter: NSPoint(x: -24, y: -178), endRadius: 118,
                   stops: [
                       (hex(0xFCF8EC), 0.0),
                       (hex(0xF5ECD7), 0.58),
                       (hex(0xE8D7B8), 0.88),
                       (hex(0xDAC198), 1.0),
                   ])
    strokePath(belly, hex(0xE0B566, 0.22), 2.8)

    NSGraphicsContext.restoreGraphicsState()

    strokePath(body, naiContour, 2.0)

    // 3. 坐姿伸出的双腿
    if pose == .sit {
        drawSitLegs()
    }

    // 4. 穿戴在身体上的服装配饰
    if acc == .overalls || acc == .robe || acc == .tie || acc == .lanyard || acc == .scarf {
        drawAccessory(acc: acc, bodyClip: body)
    }

    // 5. 脸部
    drawFace(expr: expr, prop: prop)

    // 6. 头部配饰
    if acc != .overalls && acc != .robe && acc != .tie && acc != .lanyard && acc != .scarf && acc != .darkAura {
        drawAccessory(acc: acc, bodyClip: body)
    }

    // 7. 斜挎彩带（裁剪到身体）
    if prop == .sash {
        drawLocalProps(pose: pose, prop: .sash, bodyClip: body)
    }

    // 8. 打字姿势的笔记本
    if pose == .keyboard {
        outlinedRound(NSRect(x: -84, y: -138, width: 164, height: 68), 12, hex(0xD0DCF0), hex(0x523414), 4.0)
        fillOval(NSRect(x: -13, y: -113, width: 22, height: 22), hex(0x8FA6D8))
        outlinedRound(NSRect(x: -94, y: -74, width: 184, height: 13), 6, hex(0xEAEFF8), hex(0x523414), 3.6)
    }

    // 9. 右侧前景手臂
    drawFrontArm(pose: pose)

    // 10. 其余道具
    if prop != .sash && prop != .lightBeam {
        drawLocalProps(pose: pose, prop: prop, bodyClip: body)
    }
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

/// 奶娃头像特写（菜单栏图标、左上角品牌胶囊、图鉴标题）
func drawNaiHead(cx: CGFloat, cy: CGFloat, h: CGFloat, expr: Expr = .normal, acc: Acc = .none) {
    let s = h / 146
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: cx + 6 * s, yBy: cy + 318 * s)
    t.scale(by: s)
    t.concat()
    let clip = NSBezierPath(ovalIn: NSRect(x: -82, y: -390, width: 152, height: 152))
    clip.addClip()
    drawNaiRig(pose: .peek, expr: expr, acc: acc, prop: .none, shadow: false)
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
    for (_, x2, c) in [(500.0, 120.0, 0xFF6BCB), (500.0, 880.0, 0x3BE8FF), (500.0, 300.0, 0xFFE37A)] {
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
        // 工位隔板挡住下半身，露出偷感十足的奶娃小圆头与扶着隔板的两只深灰小手
        let wall = NSRect(x: -20, y: 374, width: 1040, height: 110)
        fillRound(wall, 0, hex(0x86A6D6))
        fillRound(NSRect(x: -20, y: 374, width: 1040, height: 12), 0, hex(0xB5CCEA))
        line([NSPoint(x: -20, y: 374), NSPoint(x: 1020, y: 374)], cInk, 5)
        // 两只小手搭在隔板上沿偷看
        for gx in [454.0, 572.0] {
            let paw = NSBezierPath(ovalIn: NSRect(x: gx - 23, y: 360, width: 46, height: 26))
            fillPathRadial(paw, startCenter: NSPoint(x: gx, y: 368), startRadius: 2,
                           endCenter: NSPoint(x: gx, y: 374), endRadius: 24,
                           stops: [(hex(0x6D6257), 0.0), (naiHandDark, 0.7), (naiHandDeep, 1.0)])
            strokePath(paw, hex(0x2B241E, 0.6), 2.4)
            line([NSPoint(x: gx - 7, y: 373), NSPoint(x: gx - 7, y: 382)], hex(0x231E1A, 0.6), 2.4)
            line([NSPoint(x: gx + 7, y: 373), NSPoint(x: gx + 7, y: 382)], hex(0x231E1A, 0.6), 2.4)
        }
        // 一条摸上来的鱼
        let fish = NSBezierPath()
        fish.move(to: NSPoint(x: 750, y: 356))
        fish.curve(to: NSPoint(x: 820, y: 356), controlPoint1: NSPoint(x: 774, y: 332), controlPoint2: NSPoint(x: 802, y: 332))
        fish.curve(to: NSPoint(x: 750, y: 356), controlPoint1: NSPoint(x: 802, y: 378), controlPoint2: NSPoint(x: 774, y: 378))
        fillPath(fish, hex(0x7FC8FF)); strokePath(fish, cInk, 5)
        fillPoly([NSPoint(x: 816, y: 356), NSPoint(x: 844, y: 340), NSPoint(x: 844, y: 372)], hex(0x58B7F0))
        fillOval(NSRect(x: 772, y: 348, width: 8, height: 8), cInk)
        fillRound(NSRect(x: 250, y: 396, width: 84, height: 52), 8, hex(0xFFE37A))
        drawStr("摸鱼中", x: 250, y: 408, w: 84, h: 32, size: 20, weight: .heavy, color: cInk)
    default:
        break
    }
}

private func drawCardCharacter(_ card: Card) {
    let p = card.prop
    switch card.pose {
    case .peek:
        drawNai(x: 520, y: 576, s: 1.16, pose: .peek, expr: card.expr, acc: card.acc, prop: .none, shadow: false)
    case .lie:
        // 横躺瘫平：脑袋稳稳枕在左侧枕头/沙滩上，大白肚皮朝上理直气壮挺起！
        let y: CGFloat = (card.scene == .bedroom) ? 314 : 334
        let x: CGFloat = (card.scene == .bedroom) ? 620 : 650
        drawNaiTilted(x: x, y: y, s: 1.00, angle: -86, pose: .stand, expr: card.expr, acc: card.acc, prop: .none, shadow: false)
        if p == .coconut {
            // 椰子放在沙滩前侧，绝不遮挡墨镜和脸！
            fillOval(NSRect(x: 182, y: 320, width: 76, height: 76), hex(0x8B5E3C))
            strokePath(NSBezierPath(ovalIn: NSRect(x: 182, y: 320, width: 76, height: 76)), cInk, 5)
            fillOval(NSRect(x: 198, y: 336, width: 44, height: 44), .white)
            line([NSPoint(x: 230, y: 332), NSPoint(x: 260, y: 282)], hex(0xFF6F91), 7.5)
        }
    case .float:
        if card.scene == .cosmos || card.scene == .void || card.scene == .quantum {
            drawNaiTilted(x: 520, y: 440, s: 1.04, angle: -7, pose: .float, expr: card.expr, acc: card.acc, prop: p, shadow: false)
        } else {
            drawNai(x: 520, y: 440, s: 1.04, pose: .float, expr: card.expr, acc: card.acc, prop: p, shadow: false)
        }
    case .run:
        drawNaiTilted(x: 492, y: 438, s: 1.04, angle: -8, pose: .run, expr: card.expr, acc: card.acc, prop: p, shadow: false)
    default:
        let tall: Set<Acc> = [.partyHat, .chefHat, .chickenHat, .halo, .cap, .catEars]
        let isTall = tall.contains(card.acc)
        drawNai(x: 516, y: isTall ? 444 : 434, s: isTall ? 1.00 : 1.06,
                pose: card.pose, expr: card.expr, acc: card.acc, prop: p, shadow: true)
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

/// 状态窗口顶部的横幅：工位 + 招手的奶娃。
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
    drawNai(x: 472, y: 438, s: 1.06, pose: .wave, expr: .normal, acc: .none, prop: .none, shadow: true)
    // 干净圆角对话气泡（与挥手保持清爽留白）
    let bubble = NSRect(x: 656, y: 98, width: 214, height: 74)
    let tail = NSBezierPath()
    tail.move(to: NSPoint(x: 682, y: 168))
    tail.line(to: NSPoint(x: 646, y: 196))
    tail.line(to: NSPoint(x: 710, y: 168))
    tail.close()
    fillPath(tail, .white)
    strokePath(tail, cInk, 5)
    fillRound(bubble, 24, .white)
    strokePath(roundRect(bubble, 24), cInk, 5)
    fillPoly([NSPoint(x: 685, y: 167), NSPoint(x: 655, y: 189), NSPoint(x: 708, y: 167)], .white)
    drawStr("该休息了喂！", x: 660, y: 112, w: 206, h: 48, size: 30, weight: .heavy, color: cInk)
    NSGraphicsContext.restoreGraphicsState()
}

/// App 图标：温暖阳光黄圆角底 + 原创奶娃全身挥手 + 抽象星星。
func drawAppIcon(in rect: NSRect) {
    NSGraphicsContext.saveGraphicsState()
    gradientRound(rect, rect.width * 0.225, 0xFFF3B0, 0xFFC83D)
    // 装饰圆点与光晕
    let s = rect.width / 1024
    fillOval(NSRect(x: rect.minX + 76 * s, y: rect.minY + 92 * s, width: 130 * s, height: 130 * s), hex(0xFFFFFF, 0.28))
    fillOval(NSRect(x: rect.maxX - 220 * s, y: rect.maxY - 250 * s, width: 150 * s, height: 150 * s), hex(0xFFFFFF, 0.22))
    sparkle(rect.minX + 170 * s, rect.minY + 720 * s, 44 * s, hex(0xFFFFFF, 0.92))
    sparkle(rect.maxX - 160 * s, rect.minY + 260 * s, 36 * s, hex(0xFFFFFF, 0.88))
    // 奶娃角色
    let cx = rect.midX
    let feetY = rect.maxY - 178 * s
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: cx, yBy: feetY)
    t.scale(by: 1.72 * s)
    t.concat()
    drawNaiRig(pose: .wave, expr: .normal, acc: .none, prop: .none, shadow: true)
    NSGraphicsContext.restoreGraphicsState()
    // 底部字样
    drawStr("奶break", x: rect.minX, y: rect.maxY - 152 * s, w: rect.width, h: 110 * s, size: 88 * s, weight: .heavy, color: hex(0x3A2412), align: .center)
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
