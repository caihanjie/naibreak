// NaiBreak · 奶break
// AppKit 界面：状态窗口、休息弹窗、抽象图鉴、回放、设置、专注记录。
import AppKit
import QuartzCore

// MARK: - Small vector icons

enum MiniIcon {
    case eye, stretch, cup, grid, gear, close, left, right, play, pause, clock, heart, crown
}

func drawMiniIcon(_ icon: MiniIcon, in r: NSRect, color: NSColor) {
    let w = r.width, h = r.height
    let ox = r.minX, oy = r.minY
    func P(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: ox + x * w, y: oy + y * h) }
    switch icon {
    case .eye:
        let p = NSBezierPath()
        p.move(to: P(0.08, 0.5))
        p.curve(to: P(0.92, 0.5), controlPoint1: P(0.3, 0.12), controlPoint2: P(0.7, 0.12))
        p.curve(to: P(0.08, 0.5), controlPoint1: P(0.7, 0.88), controlPoint2: P(0.3, 0.88))
        strokePath(p, color, w * 0.09)
        fillOval(NSRect(x: ox + w * 0.38, y: oy + h * 0.36, width: w * 0.24, height: h * 0.28), color)
    case .stretch:
        fillOval(NSRect(x: ox + w * 0.37, y: oy + h * 0.14, width: w * 0.26, height: h * 0.26), color)
        line([P(0.5, 0.42), P(0.5, 0.72)], color, w * 0.1)
        line([P(0.5, 0.48), P(0.16, 0.26)], color, w * 0.09)
        line([P(0.5, 0.48), P(0.84, 0.26)], color, w * 0.09)
        line([P(0.5, 0.72), P(0.28, 0.96)], color, w * 0.09)
        line([P(0.5, 0.72), P(0.72, 0.96)], color, w * 0.09)
    case .cup:
        outlinedRound(NSRect(x: ox + w * 0.22, y: oy + h * 0.28, width: w * 0.46, height: h * 0.56), w * 0.1, color, color, 0)
        let handle = NSBezierPath(ovalIn: NSRect(x: ox + w * 0.60, y: oy + h * 0.40, width: w * 0.24, height: h * 0.3))
        strokePath(handle, color, w * 0.08)
        line([P(0.34, 0.2), P(0.54, 0.2)], color, w * 0.08)
    case .grid:
        for i in 0..<4 {
            let x = ox + w * (i % 2 == 0 ? 0.14 : 0.54)
            let y = oy + h * (i < 2 ? 0.14 : 0.54)
            fillRound(NSRect(x: x, y: y, width: w * 0.32, height: h * 0.32), w * 0.08, color)
        }
    case .gear:
        for i in 0..<8 {
            let a = CGFloat(i) / 8 * .pi * 2
            let cx = ox + w * 0.5 + cos(a) * w * 0.34, cy = oy + h * 0.5 + sin(a) * h * 0.34
            fillOval(NSRect(x: cx - w * 0.09, y: cy - h * 0.09, width: w * 0.18, height: h * 0.18), color)
        }
        fillOval(NSRect(x: ox + w * 0.24, y: oy + h * 0.24, width: w * 0.52, height: h * 0.52), color)
        fillOval(NSRect(x: ox + w * 0.4, y: oy + h * 0.4, width: w * 0.2, height: h * 0.2), hex(0xFFFFFF))
    case .close:
        line([P(0.26, 0.26), P(0.74, 0.74)], color, w * 0.11)
        line([P(0.74, 0.26), P(0.26, 0.74)], color, w * 0.11)
    case .left:
        line([P(0.62, 0.2), P(0.34, 0.5), P(0.62, 0.8)], color, w * 0.12)
    case .right:
        line([P(0.38, 0.2), P(0.66, 0.5), P(0.38, 0.8)], color, w * 0.12)
    case .play:
        fillPoly([P(0.3, 0.16), P(0.82, 0.5), P(0.3, 0.84)], color)
    case .pause:
        fillRound(NSRect(x: ox + w * 0.26, y: oy + h * 0.18, width: w * 0.16, height: h * 0.64), w * 0.05, color)
        fillRound(NSRect(x: ox + w * 0.58, y: oy + h * 0.18, width: w * 0.16, height: h * 0.64), w * 0.05, color)
    case .clock:
        let p = NSBezierPath(ovalIn: NSRect(x: ox + w * 0.12, y: oy + h * 0.12, width: w * 0.76, height: h * 0.76))
        strokePath(p, color, w * 0.09)
        line([P(0.5, 0.5), P(0.5, 0.28)], color, w * 0.09)
        line([P(0.5, 0.5), P(0.66, 0.6)], color, w * 0.09)
    case .heart:
        fillOval(NSRect(x: ox + w * 0.12, y: oy + h * 0.2, width: w * 0.4, height: h * 0.4), color)
        fillOval(NSRect(x: ox + w * 0.48, y: oy + h * 0.2, width: w * 0.4, height: h * 0.4), color)
        fillPoly([P(0.14, 0.42), P(0.86, 0.42), P(0.5, 0.88)], color)
    case .crown:
        fillPoly([P(0.1, 0.74), P(0.06, 0.28), P(0.3, 0.5), P(0.5, 0.16), P(0.7, 0.5), P(0.94, 0.28), P(0.9, 0.74)], color)
    }
}

// MARK: - Buttons

final class NaiButton: NSButton {
    enum Style { case primary, dark, secondary, ghost, choice }
    var style: Style = .primary
    var onClick: (() -> Void)?
    var isSelected: Bool = false
    var fontSize: CGFloat = 15
    var k: CGFloat = 1

    init(title: String, designFrame: NSRect, scale: CGFloat, style: Style = .primary,
         fontSize: CGFloat = 15, selected: Bool = false, onClick: @escaping () -> Void) {
        self.style = style
        self.fontSize = fontSize
        self.isSelected = selected
        self.k = scale
        self.onClick = onClick
        super.init(frame: NSRect(x: designFrame.minX * scale, y: designFrame.minY * scale,
                                 width: designFrame.width * scale, height: designFrame.height * scale))
        self.title = title
        self.isBordered = false
        self.setButtonType(.momentaryChange)
        self.target = self
        self.action = #selector(fire)
        self.focusRingType = .none
        self.wantsLayer = true
    }

    required init?(coder: NSCoder) { fatalError() }

    override var isFlipped: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func highlight(_ flag: Bool) {
        super.highlight(flag)
        needsDisplay = true
    }
    override func resetCursorRects() {
        if isEnabled { addCursorRect(bounds, cursor: .pointingHand) }
    }
    @objc private func fire() { onClick?() }

    override func draw(_ dirtyRect: NSRect) {
        let down = isHighlighted
        let radius = min(bounds.height / 2, 18 * k)
        var bg = NSColor.clear
        var fg = cInk
        var border: NSColor? = nil
        switch style {
        case .primary:
            bg = down ? hex(0xF2B705) : cYellow
            fg = cInk
            border = cInk
        case .dark:
            bg = down ? hex(0x4A3220) : cInk
            fg = .white
            border = cInk
        case .secondary:
            bg = down ? hex(0xFFE3A0) : hex(0xFFF1C9)
            fg = cInk
            border = hex(0xE5CF95)
        case .ghost:
            bg = down ? hex(0x000000, 0.06) : NSColor.clear
            fg = cInk
        case .choice:
            if isSelected {
                bg = down ? hex(0xF2B705) : cYellow
                fg = cInk
                border = cInk
            } else {
                bg = down ? hex(0xFFF1C9) : .white
                fg = cInk
                border = hex(0xE5CF95)
            }
        }
        let p = roundRect(bounds, radius)
        if bg != .clear { fillPath(p, bg) }
        if let border {
            strokePath(p, border, max(1.5, 2.5 * k))
        }
        if !isEnabled {
            fillPath(p, NSColor.white.withAlphaComponent(0.45))
        }
        let font = NSFont.systemFont(ofSize: fontSize * k, weight: style == .primary || style == .dark ? .bold : .semibold)
        let para = NSMutableParagraphStyle()
        para.alignment = .center
        para.lineBreakMode = .byTruncatingTail
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: fg.withAlphaComponent(isEnabled ? 1 : 0.45), .paragraphStyle: para]
        let h = (title as NSString).size(withAttributes: [.font: font]).height
        (title as NSString).draw(with: NSRect(x: 0, y: (bounds.height - h) / 2, width: bounds.width, height: h + 2),
                                 options: [.usesLineFragmentOrigin], attributes: attrs)
    }
}

final class CircleIconButton: NSButton {
    var icon: MiniIcon = .close
    var onClick: (() -> Void)?
    var k: CGFloat = 1
    var bgColor: NSColor = NSColor.white.withAlphaComponent(0.92)
    var iconColor: NSColor = cInk

    init(icon: MiniIcon, designFrame: NSRect, scale: CGFloat, bg: NSColor = NSColor.white.withAlphaComponent(0.92),
         fg: NSColor = cInk, onClick: @escaping () -> Void) {
        self.icon = icon
        self.k = scale
        self.bgColor = bg
        self.iconColor = fg
        self.onClick = onClick
        super.init(frame: NSRect(x: designFrame.minX * scale, y: designFrame.minY * scale,
                                 width: designFrame.width * scale, height: designFrame.height * scale))
        self.isBordered = false
        self.title = ""
        self.setButtonType(.momentaryChange)
        self.target = self
        self.action = #selector(fire)
        self.focusRingType = .none
        self.wantsLayer = true
    }

    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func highlight(_ flag: Bool) {
        super.highlight(flag)
        needsDisplay = true
    }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .pointingHand) }
    @objc private func fire() { onClick?() }

    override func draw(_ dirtyRect: NSRect) {
        let down = isHighlighted
        fillOval(bounds, bgColor.withAlphaComponent(down ? 0.7 : bgColor.alphaComponent))
        strokePath(NSBezierPath(ovalIn: bounds.insetBy(dx: 1, dy: 1)), hex(0x000000, 0.06), max(1, 1.5 * k))
        let inset = bounds.width * 0.28
        drawMiniIcon(icon, in: bounds.insetBy(dx: inset, dy: inset), color: iconColor)
    }
}

// MARK: - Base screen view

class ScreenView: NSView {
    let design: NSSize
    let scale: CGFloat
    let radius: CGFloat
    let bgColor: NSColor

    init(design: NSSize, scale: CGFloat, bg: NSColor, radius: CGFloat = 28) {
        self.design = design
        self.scale = scale
        self.radius = radius
        self.bgColor = bg
        super.init(frame: NSRect(x: 0, y: 0, width: round(design.width * scale), height: round(design.height * scale)))
        wantsLayer = true
        layer?.backgroundColor = bg.cgColor
        layer?.cornerRadius = radius * scale
        layer?.masksToBounds = true
    }

    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }
    var k: CGFloat { scale }

    func S(_ r: NSRect) -> NSRect {
        NSRect(x: r.minX * scale, y: r.minY * scale, width: r.width * scale, height: r.height * scale)
    }

    override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        // 自己画圆角底色，这样离屏导出 / cacheDisplay 也能得到正确的圆角背景。
        fillPath(roundRect(bounds, radius * scale), bgColor)
        let t = NSAffineTransform()
        t.scale(by: scale)
        t.concat()
        drawScreen()
        NSGraphicsContext.restoreGraphicsState()
    }

    func drawScreen() {}

    @discardableResult
    func addButton(_ title: String, _ rect: NSRect, style: NaiButton.Style = .primary,
                   fontSize: CGFloat = 16, selected: Bool = false, onClick: @escaping () -> Void) -> NaiButton {
        let b = NaiButton(title: title, designFrame: rect, scale: scale, style: style,
                          fontSize: fontSize, selected: selected, onClick: onClick)
        addSubview(b)
        return b
    }

    func addCircle(_ icon: MiniIcon, _ rect: NSRect, bg: NSColor = NSColor.white.withAlphaComponent(0.92),
                   fg: NSColor = cInk, onClick: @escaping () -> Void) -> CircleIconButton {
        let b = CircleIconButton(icon: icon, designFrame: rect, scale: scale, bg: bg, fg: fg, onClick: onClick)
        addSubview(b)
        return b
    }
}

// MARK: - Status window

final class StatusView: ScreenView {
    var intervalMinutes = 60
    var deadline = Date()
    var paused = false
    var resting = false
    var locked = false
    var focusRunning = false
    var focusElapsed: Double = 0
    var todayTotal: Double = 0
    var version = "v1.0"

    var onClose: (() -> Void)?
    var onAlbum: (() -> Void)?
    var onSettings: (() -> Void)?
    var onToggleFocus: (() -> Void)?
    var onHistory: (() -> Void)?
    var onPause: (() -> Void)?
    var onBreak: (() -> Void)?

    private var focusButton: NaiButton!
    private var pauseButton: NaiButton!

    init(scale: CGFloat) {
        super.init(design: NSSize(width: 480, height: 660), scale: scale, bg: cPaper, radius: 28)
        addCircle(.grid, NSRect(x: 330, y: 18, width: 36, height: 36)) { [weak self] in self?.onAlbum?() }
        addCircle(.gear, NSRect(x: 374, y: 18, width: 36, height: 36)) { [weak self] in self?.onSettings?() }
        addCircle(.close, NSRect(x: 418, y: 18, width: 36, height: 36)) { [weak self] in self?.onClose?() }
        focusButton = addButton("开始专注", NSRect(x: 300, y: 366, width: 136, height: 44), style: .dark, fontSize: 16) { [weak self] in self?.onToggleFocus?() }
        addButton("专注记录 ›", NSRect(x: 300, y: 440, width: 136, height: 32), style: .ghost, fontSize: 14) { [weak self] in self?.onHistory?() }
        pauseButton = addButton("暂停提醒", NSRect(x: 24, y: 528, width: 210, height: 56), style: .secondary, fontSize: 19) { [weak self] in self?.onPause?() }
        addButton("现在休息", NSRect(x: 246, y: 528, width: 210, height: 56), style: .primary, fontSize: 19) { [weak self] in self?.onBreak?() }
    }

    required init?(coder: NSCoder) { fatalError() }

    func refresh() {
        focusButton.title = focusRunning ? "结束专注" : "开始专注"
        pauseButton.title = paused ? "恢复提醒" : "暂停提醒"
        focusButton.style = focusRunning ? .primary : .dark
        needsDisplay = true
    }

    override func drawScreen() {
        drawBanner(in: NSRect(x: 0, y: 0, width: 480, height: 250), dark: false)
        // 品牌胶囊
        fillRound(NSRect(x: 20, y: 16, width: 150, height: 40), 20, hex(0xFFF8E7, 0.94))
        drawNaiHead(cx: 44, cy: 36, h: 30, expr: .normal)
        drawStr("奶break", x: 66, y: 23, w: 100, h: 28, size: 20, weight: .heavy, color: cInk, align: .left)
        // 专注中胶囊
        if focusRunning {
            fillRound(NSRect(x: 20, y: 64, width: 176, height: 32), 16, hex(0xFFF8E7, 0.92))
            fillOval(NSRect(x: 32, y: 76, width: 10, height: 10), cRed)
            drawStr("专注中  \(formatDuration(focusElapsed))", x: 48, y: 69, w: 140, h: 24, size: 14, weight: .bold, color: cInk, align: .left, mono: true)
        }

        // 标题
        let title: String
        if locked {
            title = "屏幕已锁定"
        } else if paused {
            title = "已暂停提醒"
        } else if resting {
            title = "正在休息"
        } else {
            title = "下次提醒  \(formatHM(deadline))"
        }
        drawStr(title, x: 0, y: 262, w: 480, h: 46, size: 32, weight: .heavy, color: cInk)
        let sub: String
        if paused {
            sub = "提醒已暂停 · 点「恢复提醒」继续 · 专注计时不受影响"
        } else if locked {
            sub = "解锁后按原间隔重新计时"
        } else {
            sub = "每 \(intervalMinutes) 分钟抽象一下 · 弹窗 30 秒后自动消失 · 整段空闲就跳过"
        }
        drawStr(sub, x: 20, y: 310, w: 440, h: 22, size: 13, weight: .medium, color: hex(0x8A7A62))

        // 专注卡片
        fillRound(NSRect(x: 24, y: 346, width: 432, height: 160), 24, hex(0xFFF3D6))
        drawStr("本次专注", x: 46, y: 358, w: 200, h: 20, size: 13, weight: .semibold, color: hex(0x9A8568), align: .left)
        drawStr(formatDuration(focusElapsed), x: 44, y: 378, w: 240, h: 54, size: 40, weight: .heavy, color: cInk, align: .left, mono: true)
        drawStr("今日专注 \(formatDuration(todayTotal))", x: 46, y: 450, w: 240, h: 24, size: 14, weight: .medium, color: hex(0x7C6A50), align: .left, mono: true)

        // 底部说明
        drawStr("该练就练 · 该睡就睡 · 该抽象就抽象", x: 0, y: 606, w: 480, h: 20, size: 12.5, weight: .medium, color: hex(0x9A8A74))
        drawStr("奶break \(version) · 抽象护眼提醒", x: 0, y: 626, w: 480, h: 18, size: 11, weight: .regular, color: hex(0xB5A791))
    }
}

// MARK: - Rest / preview window

final class RestView: ScreenView {
    let card: Card
    let isNew: Bool
    let isPreview: Bool
    let pageIndex: Int
    var countdown: Int = 30
    var task: String
    var focusText: String?
    var onSnooze: (() -> Void)?
    var onDone: (() -> Void)?
    var onAgain: (() -> Void)?
    var onClose: (() -> Void)?

    init(scale: CGFloat, card: Card, isNew: Bool, isPreview: Bool, pageIndex: Int,
         focusText: String?, task: String) {
        self.card = card
        self.isNew = isNew
        self.isPreview = isPreview
        self.pageIndex = pageIndex
        self.focusText = focusText
        self.task = task
        super.init(design: NSSize(width: 1100, height: 860), scale: scale, bg: cPaper, radius: 32)
        if isPreview {
            addButton("再抽一只", NSRect(x: 305, y: 778, width: 230, height: 56), style: .secondary, fontSize: 20) { [weak self] in self?.onAgain?() }
            addButton("关闭", NSRect(x: 565, y: 778, width: 230, height: 56), style: .primary, fontSize: 20) { [weak self] in self?.onClose?() }
        } else {
            addButton("推迟 5 分钟", NSRect(x: 305, y: 778, width: 230, height: 56), style: .secondary, fontSize: 20) { [weak self] in self?.onSnooze?() }
            addButton("休息好了", NSRect(x: 565, y: 778, width: 230, height: 56), style: .primary, fontSize: 20) { [weak self] in self?.onDone?() }
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    func setCountdown(_ s: Int) {
        if countdown != s {
            countdown = s
            needsDisplay = true
        }
    }

    func setFocusText(_ t: String?) {
        focusText = t
        needsDisplay = true
    }

    func setTask(_ t: String) {
        task = t
        needsDisplay = true
    }

    override func drawScreen() {
        // 场景插画
        drawCardArt(card, in: NSRect(x: 0, y: 0, width: 1100, height: 500))

        // 左上角品牌
        fillRound(NSRect(x: 24, y: 20, width: 152, height: 42), 21, hex(0xFFF8E7, 0.94))
        drawNaiHead(cx: 50, cy: 41, h: 30, expr: .normal)
        drawStr("奶break", x: 74, y: 28, w: 96, h: 28, size: 20, weight: .heavy, color: cInk, align: .left)

        // 右上角专注 / 预览
        if let focusText, !focusText.isEmpty {
            let w: CGFloat = 236
            fillRound(NSRect(x: 1100 - 24 - w, y: 20, width: w, height: 42), 21, hex(0xFFF8E7, 0.94))
            fillOval(NSRect(x: 1100 - 24 - w + 16, y: 36, width: 10, height: 10), cRed)
            drawStr(focusText, x: 1100 - 24 - w + 34, y: 28, w: w - 46, h: 28, size: 15, weight: .bold, color: cInk, align: .left, mono: true)
        }
        if isPreview {
            fillRound(NSRect(x: 900, y: 20, width: 176, height: 42), 21, hex(0x3A2412, 0.78))
            drawStr("试抽 · 不写入图鉴", x: 900, y: 30, w: 176, h: 24, size: 14, weight: .bold, color: .white)
        }

        // 卡片归属胶囊
        let pageTitle = pageTitles[pageIndex]
        let badgeW: CGFloat = card.hidden ? 264 : 196
        let badgeX = (1100 - badgeW) / 2
        let badgeY: CGFloat = 514
        if card.hidden {
            fillRound(NSRect(x: badgeX, y: badgeY, width: badgeW, height: 32), 16, hex(0x3A2377))
            strokePath(roundRect(NSRect(x: badgeX, y: badgeY, width: badgeW, height: 32), 16), cGold, 2.5)
            drawMiniIcon(.crown, in: NSRect(x: badgeX + 16, y: badgeY + 7, width: 20, height: 18), color: cGold)
            drawStr("隐藏款 · 第 \(pageIndex + 1) 页 · \(pageTitle)", x: badgeX + 40, y: badgeY + 6, w: badgeW - 52, h: 22, size: 14, weight: .heavy, color: hex(0xFFE37A), align: .left)
        } else {
            fillRound(NSRect(x: badgeX, y: badgeY, width: badgeW, height: 32), 16, hex(0xFFF1C9))
            drawStr("第 \(pageIndex + 1) 页 · \(pageTitle)\(isNew ? " · NEW" : "")", x: badgeX, y: badgeY + 6, w: badgeW, h: 22, size: 14, weight: .heavy, color: hex(0x8A6A2E))
        }

        // 名字与台词
        drawStr("「\(card.name)」", x: 0, y: 550, w: 1100, h: 34, size: 24, weight: .bold, color: card.hidden ? hex(0x5A35C8) : hex(0xC97A12))
        drawStr(card.quote, x: 60, y: 586, w: 980, h: 56, size: 36, weight: .heavy, color: cInk)
        drawStr("抽象任务：\(task)", x: 60, y: 648, w: 980, h: 26, size: 16, weight: .medium, color: hex(0x8A7A62))

        // 三个小动作
        let items: [(MiniIcon, String)] = [(.eye, "看看远处"), (.stretch, "起身动动"), (.cup, "喝口水")]
        let widths: [CGFloat] = [128, 128, 110]
        let total = widths.reduce(0, +) + 44
        var x = (1100 - total) / 2
        for (i, it) in items.enumerated() {
            fillOval(NSRect(x: x, y: 686, width: 32, height: 32), hex(0xFFF1C9))
            drawMiniIcon(it.0, in: NSRect(x: x + 7, y: 693, width: 18, height: 18), color: hex(0x8A6A2E))
            drawStr(it.1, x: x + 38, y: 690, w: widths[i] - 36, h: 26, size: 17, weight: .bold, color: cInk, align: .left)
            x += widths[i]
            if i < 2 {
                fillRound(NSRect(x: x - 10, y: 696, width: 2, height: 12), 1, hex(0xE0CFA8))
                x += 22
            }
        }

        // 倒计时与进度条
        if isPreview {
            drawStr("点「再抽一只」继续试抽 · 不消耗正式抽取次数", x: 0, y: 724, w: 1100, h: 22, size: 14, weight: .medium, color: hex(0x8A7A62))
        } else {
            drawStr("\(countdown) 秒后自动消失", x: 0, y: 724, w: 1100, h: 22, size: 14, weight: .medium, color: hex(0x8A7A62))
            let bar = NSRect(x: 150, y: 752, width: 800, height: 8)
            fillRound(bar, 4, hex(0xEFE3CC))
            let frac = max(0, min(1, CGFloat(countdown) / 30))
            fillRound(NSRect(x: 150, y: 752, width: max(8, 800 * frac), height: 8), 4, cRed)
        }
    }
}

// MARK: - Album

final class AlbumView: ScreenView {
    let box: AlbumBox
    var page: Int = 0
    var message: String = ""
    var onClose: (() -> Void)?
    var onPreview: (() -> Void)?
    var onOpenCard: ((Card) -> Void)?
    private var prevButton: NaiButton!
    private var nextButton: NaiButton!
    private var previewButton: NaiButton!

    init(scale: CGFloat, box: AlbumBox, initialPage: Int) {
        self.box = box
        self.page = max(0, min(AlbumView.pageCount - 1, initialPage))
        super.init(design: NSSize(width: 980, height: 620), scale: scale, bg: hex(0xFFF9EC), radius: 28)
        addCircle(.close, NSRect(x: 920, y: 28, width: 36, height: 36)) { [weak self] in self?.onClose?() }
        prevButton = addButton("‹ 上一页", NSRect(x: 36, y: 504, width: 146, height: 52), style: .secondary, fontSize: 17) { [weak self] in self?.go(-1) }
        nextButton = addButton("下一页 ›", NSRect(x: 798, y: 504, width: 146, height: 52), style: .secondary, fontSize: 17) { [weak self] in self?.go(1) }
        previewButton = addButton("试抽一只", NSRect(x: 424, y: 504, width: 132, height: 52), style: .primary, fontSize: 17) { [weak self] in self?.onPreview?() }
    }

    required init?(coder: NSCoder) { fatalError() }

    static var pageCount: Int { (catalog.count + pageSize - 1) / pageSize }

    func go(_ delta: Int) {
        page = (page + delta + AlbumView.pageCount) % AlbumView.pageCount
        message = ""
        needsDisplay = true
        window?.invalidateCursorRects(for: self)
    }

    private func tileRect(_ indexInPage: Int) -> NSRect {
        let col = indexInPage % 5
        let row = indexInPage / 5
        return NSRect(x: 32 + CGFloat(col) * (172 + 14), y: row == 0 ? 160 : 302, width: 172, height: 100)
    }

    override func mouseDown(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        let dp = NSPoint(x: p.x / scale, y: p.y / scale)
        for i in 0..<pageSize {
            let idx = page * pageSize + i
            guard idx < catalog.count else { break }
            if tileRect(i).contains(dp) {
                let c = catalog[idx]
                if box.isCollected(c.key) {
                    onOpenCard?(c)
                } else {
                    message = c.hidden ? "隐藏款还没解锁——继续正式休息，最晚第 10 抽遇见它！" : "还没解锁，正式休息的时候来抽它吧～"
                    needsDisplay = true
                }
                return
            }
        }
    }

    override func resetCursorRects() {
        for i in 0..<pageSize {
            let idx = page * pageSize + i
            guard idx < catalog.count, box.isCollected(catalog[idx].key) else { continue }
            addCursorRect(S(tileRect(i)), cursor: .pointingHand)
        }
    }

    override func drawScreen() {
        // 顶部
        drawNaiHead(cx: 52, cy: 50, h: 50, expr: .normal)
        drawStr("抽象图鉴", x: 86, y: 26, w: 240, h: 44, size: 32, weight: .heavy, color: cInk, align: .left)
        let hiddenHave = rareKeys.filter { box.isCollected($0) }.count
        drawStr("已收集 \(box.collectedCount) / \(catalog.count) · 隐藏款 \(hiddenHave) / \(rareKeys.count) · 点击已收集的卡片回看，试抽不写入图鉴",
                x: 36, y: 78, w: 860, h: 22, size: 13.5, weight: .medium, color: hex(0x8A7A62), align: .left)

        // 当前页标题
        fillRound(NSRect(x: 36, y: 114, width: 8, height: 30), 4, cRed)
        drawStr(pageTitles[page], x: 54, y: 112, w: 200, h: 34, size: 24, weight: .heavy, color: cInk, align: .left)
        drawStr(pageBlurbs[page], x: 210, y: 120, w: 520, h: 24, size: 14, weight: .medium, color: hex(0x8A7A62), align: .left)
        drawStr("第 \(page + 1) / \(AlbumView.pageCount) 页", x: 780, y: 120, w: 160, h: 24, size: 14, weight: .bold, color: hex(0x8A6A2E), align: .right)

        // 10 张卡位
        for i in 0..<pageSize {
            let idx = page * pageSize + i
            guard idx < catalog.count else { break }
            let c = catalog[idx]
            let r = tileRect(i)
            let have = box.isCollected(c.key)
            if have {
                NSGraphicsContext.saveGraphicsState()
                roundRect(r, 16).addClip()
                drawCardArt(c, in: r)
                NSGraphicsContext.restoreGraphicsState()
                if c.hidden {
                    strokePath(roundRect(r, 16), cGold, 4.5)
                    fillOval(NSRect(x: r.maxX - 30, y: r.minY + 8, width: 22, height: 22), cGold)
                    drawMiniIcon(.crown, in: NSRect(x: r.maxX - 25, y: r.minY + 13, width: 12, height: 11), color: hex(0x3A2377))
                } else {
                    strokePath(roundRect(r, 16), hex(0x000000, 0.10), 2)
                }
                drawStr(c.name, x: r.minX - 8, y: r.maxY + 8, w: r.width + 16, h: 24, size: 15.5, weight: .bold,
                        color: c.hidden ? hex(0x5A35C8) : cInk)
            } else {
                if c.hidden {
                    fillRound(r, 16, hex(0x33235F))
                    strokePath(roundRect(r, 16), cGold, 3)
                } else {
                    fillRound(r, 16, hex(0xF1E6CF))
                    strokePath(roundRect(r, 16), hex(0xDCCBA8), 2)
                }
                drawGiftBox(cx: r.midX, cy: r.midY, w: 46, hidden: c.hidden)
                drawStr("？？？", x: r.minX, y: r.maxY + 8, w: r.width, h: 24, size: 15, weight: .bold,
                        color: c.hidden ? hex(0x8A6A2E) : hex(0xA89475))
            }
        }

        // 页码圆点
        let dotsW = CGFloat(AlbumView.pageCount) * 22
        var dx = (980 - dotsW) / 2 + 11
        for i in 0..<AlbumView.pageCount {
            let rr: CGFloat = i == page ? 7 : 5
            fillOval(NSRect(x: dx - rr, y: 580 - rr, width: rr * 2, height: rr * 2),
                     i == page ? cRed : hex(0xDCCBA8))
            dx += 22
        }

        // 提示信息
        if !message.isEmpty {
            drawStr(message, x: 60, y: 468, w: 860, h: 24, size: 14.5, weight: .bold, color: cRed)
        } else {
            drawStr("每页 9 只常规款 + 1 只隐藏款 · 隐藏款最晚第 10 抽遇见", x: 60, y: 468, w: 860, h: 24, size: 13.5, weight: .medium, color: hex(0xA89475))
        }
    }
}

// MARK: - Card art subview (supports pop animation)

final class CardArtBox: NSView {
    let card: Card
    var corner: CGFloat = 22
    init(card: Card, frame: NSRect, corner: CGFloat = 22) {
        self.card = card
        self.corner = corner
        super.init(frame: frame)
        wantsLayer = true
    }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        roundRect(bounds, corner).addClip()
        drawCardArt(card, in: bounds)
        NSGraphicsContext.restoreGraphicsState()
        if card.hidden {
            strokePath(roundRect(bounds.insetBy(dx: 3, dy: 3), corner), cGold, 6)
        }
    }

    func pop() {
        let a = CAKeyframeAnimation(keyPath: "transform.scale")
        a.values = [0.9, 1.04, 0.985, 1.0]
        a.keyTimes = [0, 0.45, 0.8, 1]
        a.duration = 0.55
        a.timingFunction = CAMediaTimingFunction(name: .easeOut)
        layer?.add(a, forKey: "pop")
    }
}

// MARK: - Gallery (collected card detail / replay)

final class GalleryView: ScreenView {
    let card: Card
    let obtainedAt: Double
    let pageIndex: Int
    var onBack: (() -> Void)?
    var onClose: (() -> Void)?
    private var artBox: CardArtBox!

    init(scale: CGFloat, card: Card, obtainedAt: Double, pageIndex: Int) {
        self.card = card
        self.obtainedAt = obtainedAt
        self.pageIndex = pageIndex
        super.init(design: NSSize(width: 980, height: 720), scale: scale, bg: hex(0xFFF9EC), radius: 28)
        artBox = CardArtBox(card: card, frame: S(NSRect(x: 56, y: 28, width: 868, height: 446)))
        addSubview(artBox)
        addCircle(.close, NSRect(x: 908, y: 16, width: 36, height: 36)) { [weak self] in self?.onClose?() }
        addButton("‹ 返回图鉴", NSRect(x: 56, y: 636, width: 190, height: 52), style: .secondary, fontSize: 18) { [weak self] in self?.onBack?() }
        addButton("重播动效", NSRect(x: 760, y: 636, width: 164, height: 52), style: .primary, fontSize: 18) { [weak self] in self?.replay() }
    }

    required init?(coder: NSCoder) { fatalError() }

    func replay() {
        artBox.pop()
        needsDisplay = true
    }

    override func drawScreen() {
        let nameColor = card.hidden ? hex(0x5A35C8) : cInk
        drawStr("「\(card.name)」", x: 56, y: 490, w: 700, h: 42, size: 32, weight: .heavy, color: nameColor, align: .left)
        if card.hidden {
            fillRound(NSRect(x: 800, y: 498, width: 124, height: 32), 16, hex(0x3A2377))
            strokePath(roundRect(NSRect(x: 800, y: 498, width: 124, height: 32), 16), cGold, 2.5)
            drawStr("✦ 隐藏款", x: 800, y: 504, w: 124, h: 22, size: 15, weight: .heavy, color: hex(0xFFE37A))
        }
        drawStr(card.quote, x: 56, y: 540, w: 868, h: 34, size: 22, weight: .semibold, color: hex(0x6B5A44), align: .left)
        let info = "初遇时间 \(formatTimestamp(obtainedAt))   ·   第 \(pageIndex + 1) 页 · \(pageTitles[pageIndex])"
        drawStr(info, x: 56, y: 590, w: 868, h: 24, size: 14, weight: .medium, color: hex(0x9A8A74), align: .left)
    }
}

// MARK: - Settings

final class SettingsView: ScreenView {
    var intervalMinutes: Int
    var onSave: ((Int) -> Void)?
    var onClose: (() -> Void)?
    private var field: NSTextField!
    private var choiceButtons: [NaiButton] = []
    private var message: String = ""

    init(scale: CGFloat, interval: Int) {
        self.intervalMinutes = interval
        super.init(design: NSSize(width: 520, height: 470), scale: scale, bg: cPaper, radius: 28)
        addCircle(.close, NSRect(x: 464, y: 24, width: 36, height: 36)) { [weak self] in self?.onClose?() }
        let presets = [20, 30, 45, 60]
        for (i, n) in presets.enumerated() {
            let b = addButton("\(n) 分钟", NSRect(x: 36 + CGFloat(i) * 114, y: 116, width: 106, height: 46),
                              style: .choice, fontSize: 16, selected: n == interval) { [weak self] in
                self?.pick(n)
            }
            choiceButtons.append(b)
        }
        field = NSTextField(frame: S(NSRect(x: 36, y: 196, width: 130, height: 46)))
        field.stringValue = "\(interval)"
        field.font = NSFont.monospacedDigitSystemFont(ofSize: 20 * scale, weight: .bold)
        field.alignment = .center
        field.isBordered = false
        field.isBezeled = false
        field.drawsBackground = true
        field.backgroundColor = .white
        field.textColor = cInk
        field.focusRingType = .none
        field.wantsLayer = true
        field.layer?.cornerRadius = 12 * scale
        field.layer?.borderWidth = 2 * scale
        field.layer?.borderColor = hex(0xE5CF95).cgColor
        field.target = self
        field.action = #selector(saveFromField)
        addSubview(field)
        addButton("保存设置", NSRect(x: 330, y: 196, width: 154, height: 46), style: .primary, fontSize: 17) { [weak self] in
            self?.saveFromField()
        }
        message = "当前：每 \(interval) 分钟提醒一次"
    }

    required init?(coder: NSCoder) { fatalError() }

    private func pick(_ n: Int) {
        intervalMinutes = n
        field.stringValue = "\(n)"
        for (i, b) in choiceButtons.enumerated() {
            b.isSelected = ([20, 30, 45, 60][i] == n)
            b.needsDisplay = true
        }
        message = "已选择每 \(n) 分钟"
        needsDisplay = true
    }

    @objc private func saveFromField() {
        let text = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let n = Int(text), (1...1440).contains(n) else {
            message = "请输入 1 - 1440 之间的整数"
            needsDisplay = true
            return
        }
        intervalMinutes = n
        for (i, b) in choiceButtons.enumerated() {
            b.isSelected = ([20, 30, 45, 60][i] == n)
            b.needsDisplay = true
        }
        onSave?(n)
        message = "已保存：每 \(n) 分钟提醒一次"
        needsDisplay = true
    }

    override func drawScreen() {
        drawStr("提醒设置", x: 36, y: 28, w: 300, h: 44, size: 32, weight: .heavy, color: cInk, align: .left)
        drawStr("多久抽象一次？", x: 36, y: 78, w: 300, h: 24, size: 15, weight: .medium, color: hex(0x8A7A62), align: .left)

        drawStr("自定义", x: 36, y: 168, w: 100, h: 22, size: 14, weight: .bold, color: hex(0x8A7A62), align: .left)
        drawStr("分钟（1 - 1440）", x: 178, y: 200, w: 150, h: 36, size: 14, weight: .medium, color: hex(0x8A7A62), align: .left)

        let lines = [
            "· 默认每 60 分钟提醒一次，休息弹窗 30 秒后自动消失。",
            "· 整段空闲会跳过本轮；保存后从现在重新计时。",
            "· 暂停提醒时保存设置会保持暂停，专注计时不受影响。",
            "· 输入后按回车或点「保存设置」即可生效。",
        ]
        for (i, l) in lines.enumerated() {
            drawStr(l, x: 36, y: 282 + CGFloat(i) * 28, w: 450, h: 24, size: 14, weight: .medium, color: hex(0x8A7A62), align: .left)
        }
        fillRound(NSRect(x: 36, y: 402, width: 448, height: 44), 14, hex(0xFFF3D6))
        drawStr(message, x: 36, y: 413, w: 448, h: 24, size: 15, weight: .bold, color: cInk)
    }
}

// MARK: - History

final class HistoryListView: NSView {
    let rows: [FocusSession]
    let scale: CGFloat
    init(rows: [FocusSession], scale: CGFloat, frame: NSRect) {
        self.rows = rows
        self.scale = scale
        super.init(frame: frame)
    }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform(); t.scale(by: scale); t.concat()
        let width = bounds.width / scale
        if rows.isEmpty {
            drawStr("还没有专注记录，去开始一段吧～", x: 0, y: 40, w: width, h: 30, size: 16, weight: .medium, color: hex(0x9A8A74))
        } else {
            let reversed = Array(rows.reversed())
            for (i, s) in reversed.enumerated() {
                let y = CGFloat(i) * 42
                if i % 2 == 0 {
                    fillRound(NSRect(x: 0, y: y + 2, width: width, height: 38), 12, hex(0xFFF3D6))
                }
                fillOval(NSRect(x: 12, y: y + 10, width: 22, height: 22), hex(0xFFD43B))
                drawStr("\(rows.count - i)", x: 12, y: y + 12, w: 22, h: 18, size: 12, weight: .heavy, color: cInk)
                drawStr(formatShortStart(s.start), x: 46, y: y + 10, w: 200, h: 24, size: 15, weight: .semibold, color: cInk, align: .left, mono: true)
                let m = Int(s.seconds) / 60, sec = Int(s.seconds) % 60
                let dur = m > 0 ? "\(m) 分 \(String(format: "%02d", sec)) 秒" : "\(sec) 秒"
                drawStr(dur, x: width - 190, y: y + 10, w: 176, h: 24, size: 15, weight: .bold, color: hex(0x8A6A2E), align: .right, mono: true)
            }
        }
        NSGraphicsContext.restoreGraphicsState()
    }
}

final class HistoryView: ScreenView {
    let store: FocusStore
    var onClose: (() -> Void)?
    private var scroll: NSScrollView!

    init(scale: CGFloat, store: FocusStore) {
        self.store = store
        super.init(design: NSSize(width: 600, height: 640), scale: scale, bg: cPaper, radius: 28)
        addCircle(.close, NSRect(x: 544, y: 24, width: 36, height: 36)) { [weak self] in self?.onClose?() }
        let rows = store.recent(30)
        scroll = NSScrollView(frame: S(NSRect(x: 36, y: 196, width: 528, height: 408)))
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        let docH = max(240, CGFloat(rows.count) * 42 + 16)
        let list = HistoryListView(rows: rows, scale: scale, frame: NSRect(x: 0, y: 0, width: 528 * scale, height: docH * scale))
        scroll.documentView = list
        addSubview(scroll)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func drawScreen() {
        drawStr("专注记录", x: 36, y: 28, w: 300, h: 44, size: 32, weight: .heavy, color: cInk, align: .left)
        drawStr("每一段专注，都值得被奶龙记住", x: 36, y: 78, w: 400, h: 24, size: 14.5, weight: .medium, color: hex(0x8A7A62), align: .left)
        let rect = NSRect(x: 36, y: 112, width: 528, height: 64)
        fillRound(rect, 18, hex(0xFFF3D6))
        drawStr("今日累计", x: 56, y: 128, w: 120, h: 32, size: 15, weight: .bold, color: hex(0x8A6A2E), align: .left)
        drawStr(formatDuration(store.todayTotal()), x: 180, y: 122, w: 220, h: 42, size: 32, weight: .heavy, color: cInk, align: .left, mono: true)
        let n = store.recent(30).count
        drawStr("最近 \(n) 段", x: 392, y: 132, w: 156, h: 24, size: 14, weight: .semibold, color: hex(0x8A6A2E), align: .right)
    }
}
