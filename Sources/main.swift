// NaiBreak · 奶break
// 入口：AppDelegate、定时调度、菜单栏、单实例控制端口、命令行。
import AppKit
import QuartzCore
import CoreGraphics

let kVersion = "1.0.0"
let kPortName = "com.naibreak.control" as CFString

// MARK: - Window

final class NaiPanel: NSWindow {
    var onEsc: (() -> Void)?
    var onLeft: (() -> Void)?
    var onRight: (() -> Void)?
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
    override func cancelOperation(_ sender: Any?) { onEsc?() }
    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 53: onEsc?()
        case 123: onLeft?()
        case 124: onRight?()
        default: super.keyDown(with: event)
        }
    }
}

func screenAtMouse() -> NSScreen {
    let p = NSEvent.mouseLocation
    for s in NSScreen.screens where NSMouseInRect(p, s.frame, false) { return s }
    return NSScreen.main ?? NSScreen.screens[0]
}

// MARK: - AppDelegate

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var root: URL!
    var album: AlbumBox!
    var focus: FocusStore!
    var intervalMinutes = 60
    var deadline = Date().addingTimeInterval(3600)
    var paused = false
    var screenLocked = false
    var resting = false
    var breakEndDate: Date?

    var showStatusOnLaunch = false

    private var statusItem: NSStatusItem!
    private var timer: Timer?
    private var port: CFMessagePort?

    private var statusWin: NaiPanel?
    private var statusView: StatusView?
    private var restWin: NaiPanel?
    private var restView: RestView?
    private var albumWin: NaiPanel?
    private var albumView: AlbumView?
    private var galleryWin: NaiPanel?
    private var settingsWin: NaiPanel?
    private var historyWin: NaiPanel?

    // MARK: lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupStorage()
        setupMenuBar()
        startPort()
        observeSystem()
        let t = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        if showStatusOnLaunch { showStatus() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showStatus()
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        focus?.finishForExit()
    }

    private func setupStorage() {
        root = appSupportDir()
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        album = AlbumBox(path: root.appendingPathComponent("album.json"))
        focus = FocusStore(path: root.appendingPathComponent("focus.tsv"))
        if let text = try? String(contentsOf: root.appendingPathComponent("interval.txt"), encoding: .utf8),
           let n = Int(text.trimmingCharacters(in: .whitespacesAndNewlines)), (1...1440).contains(n) {
            intervalMinutes = n
        }
        deadline = Date().addingTimeInterval(Double(intervalMinutes) * 60)
    }

    private func observeSystem() {
        let dc = DistributedNotificationCenter.default()
        dc.addObserver(forName: NSNotification.Name("com.apple.screenIsLocked"), object: nil, queue: .main) { [weak self] _ in
            self?.screenLockedChanged(true)
        }
        dc.addObserver(forName: NSNotification.Name("com.apple.screenIsUnlocked"), object: nil, queue: .main) { [weak self] _ in
            self?.screenLockedChanged(false)
        }
        let wc = NSWorkspace.shared.notificationCenter
        wc.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.focus.finishForExit()
            if self.restWin != nil { self.closeRestWindow() }
        }
        wc.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            if !self.screenLocked { self.deadline = Date().addingTimeInterval(Double(self.intervalMinutes) * 60) }
            self.refreshStatus()
        }
        wc.addObserver(forName: NSWorkspace.screensDidSleepNotification, object: nil, queue: .main) { [weak self] _ in
            if self?.restWin != nil { self?.closeRestWindow() }
        }
        wc.addObserver(forName: NSWorkspace.screensDidWakeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            if !self.screenLocked { self.deadline = Date().addingTimeInterval(Double(self.intervalMinutes) * 60) }
        }
    }

    // MARK: menu bar

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = menuBarImage()
            button.imagePosition = .imageOnly
            button.toolTip = "奶break · 该休息了喂"
        }
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
    }

    private func menuBarImage() -> NSImage {
        let img = NSImage(size: NSSize(width: 22, height: 22))
        img.lockFocus()
        let t = NSAffineTransform()
        t.translateX(by: 0, yBy: 22)
        t.scaleX(by: 1, yBy: -1)
        t.concat()
        drawNaiHead(cx: 11, cy: 13.5, h: 21, expr: .normal)
        img.unlockFocus()
        img.isTemplate = false
        return img
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let info = NSMenuItem(title: menuStatusLine(), action: nil, keyEquivalent: "")
        info.isEnabled = false
        menu.addItem(info)
        menu.addItem(.separator())
        func entry(_ title: String, _ action: Selector) {
            let it = NSMenuItem(title: title, action: action, keyEquivalent: "")
            it.target = self
            menu.addItem(it)
        }
        if resting && restView?.isPreview == false {
            entry("推迟 5 分钟", #selector(menuSnooze))
            entry("休息好了", #selector(menuDone))
        } else {
            entry("打开奶break", #selector(menuShow))
            entry("抽象图鉴", #selector(menuAlbum))
            entry("提醒设置", #selector(menuSettings))
            entry(focus.isRunning ? "结束专注" : "开始专注", #selector(menuToggleFocus))
            entry("专注记录", #selector(menuHistory))
            menu.addItem(.separator())
            entry(paused ? "恢复提醒" : "暂停提醒", #selector(menuTogglePause))
            entry("现在休息", #selector(menuBreak))
        }
        menu.addItem(.separator())
        entry("退出奶break", #selector(menuQuit))
    }

    @objc private func menuShow() { showStatus() }
    @objc private func menuAlbum() { openAlbum(page: nil) }
    @objc private func menuSettings() { openSettings() }
    @objc private func menuToggleFocus() { toggleFocus() }
    @objc private func menuHistory() { openHistory() }
    @objc private func menuTogglePause() { setPaused(!paused) }
    @objc private func menuBreak() { breakNow() }
    @objc private func menuSnooze() { snoozeBreak() }
    @objc private func menuDone() { finishRestEarly() }
    @objc private func menuQuit() { quitApp() }

    // MARK: control port

    private func startPort() {
        var context = CFMessagePortContext(version: 0,
                                           info: Unmanaged.passUnretained(self).toOpaque(),
                                           retain: nil, release: nil, copyDescription: nil)
        guard let local = CFMessagePortCreateLocal(nil, kPortName, portCallback, &context, nil) else { return }
        CFMessagePortSetDispatchQueue(local, .main)
        port = local
    }

    func reply(to cmd: String) -> String {
        switch cmd {
        case "ping": return "OK"
        case "status": return statusText()
        case "focus-status":
            if focus.isRunning {
                return "专注中 \(formatDuration(focus.elapsed())) · 今日累计 \(formatDuration(focus.todayTotal()))"
            }
            return "未在专注 · 今日累计 \(formatDuration(focus.todayTotal()))"
        case "check":
            guard let exe = Bundle.main.executablePath, FileManager.default.isExecutableFile(atPath: exe) else {
                return "MISSING"
            }
            return Bundle.main.bundlePath
        case "quit":
            DispatchQueue.main.async { [weak self] in self?.quitApp() }
            return "OK"
        default:
            handle(cmd)
            return "OK"
        }
    }

    func handle(_ cmd: String) {
        switch cmd {
        case "show": showStatus()
        case "album": openAlbum(page: nil)
        case "settings": openSettings()
        case "preview": showPreview()
        case "history": openHistory()
        case "focus-start": startFocus()
        case "focus-stop": stopFocus()
        case "focus-toggle": toggleFocus()
        case "pause": setPaused(true)
        case "resume": setPaused(false)
        case "break": breakNow()
        case "snooze": snoozeBreak()
        case "close": finishRestEarly()
        default: break
        }
    }

    func statusText() -> String {
        var s = "奶break \(kVersion) · \(titleText()) · 每 \(intervalMinutes) 分钟提醒"
        if focus.isRunning { s += " · 专注中 \(formatDuration(focus.elapsed()))" }
        return s
    }

    private func menuStatusLine() -> String {
        if paused { return "奶break · 已暂停提醒 · 每 \(intervalMinutes) 分钟" }
        if screenLocked { return "奶break · 屏幕已锁定" }
        if resting { return "奶break · 正在休息" }
        var s = "奶break · 下次提醒 \(formatHM(deadline)) · 每 \(intervalMinutes) 分钟"
        if focus.isRunning { s += " · 专注 \(formatDuration(focus.elapsed()))" }
        return s
    }

    private func titleText() -> String {
        if paused { return "已暂停提醒" }
        if screenLocked { return "屏幕已锁定" }
        if resting { return "正在休息" }
        return "下次提醒 \(formatHM(deadline))"
    }

    // MARK: timer

    private func tick() {
        let now = Date()
        focus.tick(now: now)
        if let rv = restView, let end = breakEndDate, !rv.isPreview {
            let remain = max(0, Int(ceil(end.timeIntervalSinceNow)))
            rv.setCountdown(remain)
            if remain <= 0 {
                finishRestEarly()
                return
            }
        }
        if let rv = restView, focus.isRunning {
            rv.setFocusText("本次专注 \(formatDuration(focus.elapsed()))")
        }
        if !paused && !screenLocked && !resting && now >= deadline {
            checkDue()
        }
        refreshStatus()
    }

    private func checkDue() {
        let idle = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: 0xFFFFFFFF)!)
        if idle >= Double(intervalMinutes * 60) {
            // 整段空闲：跳过本轮，不弹窗、不抽卡。
            deadline = Date().addingTimeInterval(Double(intervalMinutes) * 60)
            return
        }
        let (card, isNew) = album.draw()
        presentFormal(card: card, isNew: isNew)
    }

    // MARK: break scheduling

    func breakNow() {
        if resting { return }
        closePreviewIfNeeded()
        let (card, isNew) = album.draw()
        presentFormal(card: card, isNew: isNew)
    }

    private func reschedule(after seconds: TimeInterval) {
        deadline = Date().addingTimeInterval(seconds)
    }

    private func presentFormal(card: Card, isNew: Bool) {
        closeRestWindow()
        let task = abstractTasks.randomElement() ?? "喝口水"
        let ft = focus.isRunning ? "本次专注 \(formatDuration(focus.elapsed()))" : nil
        let (frame, scale) = fitFrame(design: NSSize(width: 1100, height: 860), frac: 0.86)
        let view = RestView(scale: scale, card: card, isNew: isNew, isPreview: false,
                            pageIndex: cardPage(card), focusText: ft, task: task)
        view.onSnooze = { [weak self] in self?.snoozeBreak() }
        view.onDone = { [weak self] in self?.finishRestEarly() }
        let panel = makePanel(view: view, frame: frame, role: "rest")
        panel.level = .statusBar
        panel.onEsc = { [weak self] in self?.finishRestEarly() }
        restWin = panel
        restView = view
        resting = true
        breakEndDate = Date().addingTimeInterval(30)
        show(panel)
        refreshStatus()
    }

    func snoozeBreak() {
        guard let rv = restView, !rv.isPreview else { closeRestWindow(); return }
        reschedule(after: 5 * 60)
        closeRestWindow()
        refreshStatus()
    }

    func finishRestEarly() {
        guard let rv = restView else { return }
        if rv.isPreview {
            closeRestWindow()
            return
        }
        reschedule(after: Double(intervalMinutes) * 60)
        closeRestWindow()
        refreshStatus()
    }

    private func closeRestWindow() {
        restWin?.orderOut(nil)
        restWin = nil
        restView = nil
        breakEndDate = nil
        resting = false
    }

    private func closePreviewIfNeeded() {
        if let rv = restView, rv.isPreview { closeRestWindow() }
    }

    func showPreview() {
        if resting { return }
        let card = album.preview()
        showPreview(card: card)
    }

    private func showPreview(card: Card) {
        closeRestWindow()
        let task = abstractTasks.randomElement() ?? "喝口水"
        let (frame, scale) = fitFrame(design: NSSize(width: 1100, height: 860), frac: 0.86)
        let view = RestView(scale: scale, card: card, isNew: false, isPreview: true,
                            pageIndex: cardPage(card), focusText: nil, task: task)
        view.onAgain = { [weak self] in self?.showPreview() }
        view.onClose = { [weak self] in self?.closeRestWindow(); self?.refreshStatus() }
        let panel = makePanel(view: view, frame: frame, role: "preview")
        panel.level = .statusBar
        panel.onEsc = view.onClose
        restWin = panel
        restView = view
        show(panel)
    }

    func setPaused(_ flag: Bool) {
        if paused == flag { return }
        paused = flag
        if !flag { reschedule(after: Double(intervalMinutes) * 60) }
        refreshStatus()
    }

    private func screenLockedChanged(_ locked: Bool) {
        if screenLocked == locked { return }
        screenLocked = locked
        if locked {
            focus.finishForExit()
            if restWin != nil { closeRestWindow() }
        } else {
            reschedule(after: Double(intervalMinutes) * 60)
        }
        refreshStatus()
    }

    // MARK: focus

    func startFocus() {
        focus.start()
        refreshStatus()
    }

    func stopFocus() {
        focus.stop()
        refreshStatus()
    }

    func toggleFocus() {
        if focus.isRunning { stopFocus() } else { startFocus() }
    }

    // MARK: status window

    func showStatus() {
        if statusWin == nil {
            let (frame, scale) = fitFrame(design: NSSize(width: 480, height: 660), frac: 0.92)
            let view = StatusView(scale: scale)
            view.onClose = { [weak self] in self?.closeStatus() }
            view.onAlbum = { [weak self] in self?.openAlbum(page: nil) }
            view.onSettings = { [weak self] in self?.openSettings() }
            view.onToggleFocus = { [weak self] in self?.toggleFocus() }
            view.onHistory = { [weak self] in self?.openHistory() }
            view.onPause = { [weak self] in self?.setPaused(!(self?.paused ?? false)) }
            view.onBreak = { [weak self] in self?.breakNow() }
            let panel = makePanel(view: view, frame: frame, role: "status")
            panel.onEsc = { [weak self] in self?.closeStatus() }
            statusWin = panel
            statusView = view
        }
        refreshStatus()
        guard let win = statusWin else { return }
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func closeStatus() {
        statusWin?.orderOut(nil)
    }

    func refreshStatus() {
        guard let v = statusView else { return }
        v.intervalMinutes = intervalMinutes
        v.deadline = deadline
        v.paused = paused
        v.resting = resting
        v.locked = screenLocked
        v.focusRunning = focus.isRunning
        v.focusElapsed = focus.elapsed()
        v.todayTotal = focus.todayTotal()
        v.version = "v\(kVersion)"
        v.refresh()
    }

    // MARK: album / gallery

    private func cardPage(_ card: Card) -> Int {
        (cardIndex(card.key) ?? 0) / pageSize
    }

    func openAlbum(page: Int?) {
        let p: Int
        if let page {
            p = page
        } else if let last = album.snapshot.lastKey, let idx = cardIndex(last) {
            p = idx / pageSize
        } else {
            p = albumView?.page ?? 0
        }
        closeAlbum()
        let (frame, scale) = fitFrame(design: NSSize(width: 980, height: 620), frac: 0.92)
        let view = AlbumView(scale: scale, box: album, initialPage: p)
        view.onClose = { [weak self] in self?.closeAlbum() }
        view.onPreview = { [weak self] in self?.showPreview() }
        view.onOpenCard = { [weak self] c in self?.openGallery(c) }
        let panel = makePanel(view: view, frame: frame, role: "album", movable: false)
        panel.onEsc = view.onClose
        panel.onLeft = { [weak self] in self?.albumView?.go(-1) }
        panel.onRight = { [weak self] in self?.albumView?.go(1) }
        albumWin = panel
        albumView = view
        show(panel)
    }

    private func closeAlbum() {
        albumWin?.orderOut(nil)
        albumWin = nil
        albumView = nil
    }

    private func openGallery(_ card: Card) {
        let pageIdx = cardPage(card)
        let at = album.obtainedAt(card.key) ?? Date().timeIntervalSince1970
        closeAlbum()
        closeGallery()
        let (frame, scale) = fitFrame(design: NSSize(width: 980, height: 720), frac: 0.92)
        let view = GalleryView(scale: scale, card: card, obtainedAt: at, pageIndex: pageIdx)
        let back: () -> Void = { [weak self] in
            self?.closeGallery()
            self?.openAlbum(page: pageIdx)
        }
        view.onBack = back
        view.onClose = back
        let panel = makePanel(view: view, frame: frame, role: "gallery", movable: false)
        panel.onEsc = back
        galleryWin = panel
        show(panel)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self, weak view] in
            guard self?.galleryWin === panel else { return }
            view?.replay()
        }
    }

    private func closeGallery() {
        galleryWin?.orderOut(nil)
        galleryWin = nil
    }

    // MARK: settings / history

    func openSettings() {
        closeSettings()
        let (frame, scale) = fitFrame(design: NSSize(width: 520, height: 470), frac: 0.92)
        let view = SettingsView(scale: scale, interval: intervalMinutes)
        view.onClose = { [weak self] in self?.closeSettings() }
        view.onSave = { [weak self] n in self?.saveInterval(n) }
        let panel = makePanel(view: view, frame: frame, role: "settings", movable: false)
        panel.onEsc = view.onClose
        settingsWin = panel
        show(panel)
    }

    private func closeSettings() {
        settingsWin?.orderOut(nil)
        settingsWin = nil
    }

    func saveInterval(_ n: Int) {
        guard (1...1440).contains(n) else { return }
        intervalMinutes = n
        _ = atomicWrite("\(n)\n", to: root.appendingPathComponent("interval.txt"))
        reschedule(after: Double(n) * 60)
        refreshStatus()
    }

    func openHistory() {
        closeHistory()
        let (frame, scale) = fitFrame(design: NSSize(width: 600, height: 640), frac: 0.92)
        let view = HistoryView(scale: scale, store: focus)
        view.onClose = { [weak self] in self?.closeHistory() }
        let panel = makePanel(view: view, frame: frame, role: "history", movable: false)
        panel.onEsc = view.onClose
        historyWin = panel
        show(panel)
    }

    private func closeHistory() {
        historyWin?.orderOut(nil)
        historyWin = nil
    }

    // MARK: window helpers

    private func fitFrame(design: NSSize, frac: CGFloat) -> (NSRect, CGFloat) {
        let vis = screenAtMouse().visibleFrame
        let scale = min(1.0, vis.width * frac / design.width, vis.height * frac / design.height)
        let w = round(design.width * scale), h = round(design.height * scale)
        let frame = NSRect(x: round(vis.midX - w / 2), y: round(vis.midY - h / 2), width: w, height: h)
        return (frame, scale)
    }

    private func makePanel(view: ScreenView, frame: NSRect, role: String, movable: Bool = true) -> NaiPanel {
        let panel = NaiPanel(contentRect: frame, styleMask: [.borderless], backing: .buffered, defer: false)
        panel.contentView = view
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.isMovableByWindowBackground = movable
        panel.title = "奶break"
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.identifier = NSUserInterfaceItemIdentifier(role)
        return panel
    }

    private func show(_ panel: NaiPanel) {
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        if let layer = panel.contentView?.layer {
            let a = CABasicAnimation(keyPath: "opacity")
            a.fromValue = 0.0
            a.toValue = 1.0
            a.duration = 0.18
            layer.add(a, forKey: "fadeIn")
        }
    }

    func quitApp() {
        focus?.finishForExit()
        NSApp.terminate(nil)
    }
}

// MARK: - Control port callback

func portCallback(_ port: CFMessagePort?, _ msgid: Int32, _ data: CFData?, _ info: UnsafeMutableRawPointer?) -> Unmanaged<CFData>? {
    guard let data, let info else { return nil }
    let s = String(decoding: data as Data, as: UTF8.self)
    let app = Unmanaged<AppDelegate>.fromOpaque(info).takeUnretainedValue()
    let reply = app.reply(to: s)
    return Unmanaged.passRetained(Data(reply.utf8) as CFData)
}

// MARK: - CLI helpers

func sendPort(_ cmd: String, timeout: TimeInterval = 3) -> String? {
    guard let remote = CFMessagePortCreateRemote(nil, kPortName) else { return nil }
    var reply: Unmanaged<CFData>?
    let status = CFMessagePortSendRequest(remote, 0, Data(cmd.utf8) as CFData, timeout, timeout,
                                          CFRunLoopMode.defaultMode.rawValue, &reply)
    guard status == kCFMessagePortSuccess, let r = reply else { return nil }
    let d = r.takeRetainedValue() as Data
    return String(decoding: d, as: UTF8.self)
}

func ensureDaemon() -> Bool {
    if sendPort("ping") != nil { return true }
    let exe = Bundle.main.executablePath ?? CommandLine.arguments[0]
    let p = Process()
    p.executableURL = URL(fileURLWithPath: exe)
    p.arguments = ["--daemon"]
    p.standardInput = FileHandle.nullDevice
    p.standardOutput = FileHandle.nullDevice
    p.standardError = FileHandle.nullDevice
    do { try p.run() } catch { return false }
    for _ in 0..<60 {
        usleep(50_000)
        if sendPort("ping") != nil { return true }
    }
    return false
}

final class DrawView: NSView {
    let drawBlock: (NSRect) -> Void
    init(size: NSSize, draw: @escaping (NSRect) -> Void) {
        self.drawBlock = draw
        super.init(frame: NSRect(origin: .zero, size: size))
    }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }
    override func draw(_ dirtyRect: NSRect) { drawBlock(bounds) }
}

func writeViewPNG(_ view: NSView, to url: URL) {
    view.layoutSubtreeIfNeeded()
    guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
    view.cacheDisplay(in: view.bounds, to: rep)
    if let data = rep.representation(using: .png, properties: [:]) {
        try? data.write(to: url)
    }
}

func exportIcon(to path: String) {
    _ = NSApplication.shared
    let view = DrawView(size: NSSize(width: 1024, height: 1024)) { bounds in
        drawAppIcon(in: bounds.insetBy(dx: 40, dy: 40))
    }
    writeViewPNG(view, to: URL(fileURLWithPath: path))
}

func renderViewPNG(_ view: ScreenView, to url: URL) {
    view.layoutSubtreeIfNeeded()
    guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
    view.cacheDisplay(in: view.bounds, to: rep)
    if let data = rep.representation(using: .png, properties: [:]) {
        try? data.write(to: url)
    }
}

func exportDemo(to dir: String) {
    _ = NSApplication.shared
    let out = URL(fileURLWithPath: dir, isDirectory: true)
    try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
    let s: CGFloat = 2.0

    // 状态窗口
    let sv = StatusView(scale: s)
    sv.intervalMinutes = 60
    sv.deadline = Date().addingTimeInterval(45 * 60 + 12)
    sv.focusRunning = true
    sv.focusElapsed = 1247
    sv.todayTotal = 4853
    sv.version = "v\(kVersion)"
    sv.refresh()
    renderViewPNG(sv, to: out.appendingPathComponent("status.png"))

    // 休息弹窗
    let rv = RestView(scale: s, card: card("laoshi")!, isNew: true, isPreview: false, pageIndex: 0,
                      focusText: "本次专注 00:20:47", task: "学奶龙扭两下腰")
    rv.setCountdown(24)
    renderViewPNG(rv, to: out.appendingPathComponent("rest.png"))

    // 隐藏款休息弹窗
    let hv = RestView(scale: s, card: card("feisheng")!, isNew: true, isPreview: false, pageIndex: 0,
                      focusText: nil, task: "对着窗外发呆 10 秒")
    hv.setCountdown(18)
    renderViewPNG(hv, to: out.appendingPathComponent("rest-hidden.png"))

    // 试抽弹窗
    let pv = RestView(scale: s, card: card("kunkun")!, isNew: false, isPreview: true, pageIndex: 2,
                      focusText: nil, task: "站起来走两步，走出六亲不认的步伐")
    renderViewPNG(pv, to: out.appendingPathComponent("preview.png"))

    // 图鉴
    let box = AlbumBox(path: URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("naibreak-demo-album.json"))
    var snap = AlbumSnapshot()
    let now = Date().timeIntervalSince1970
    let sampleKeys = ["laoshi", "redwen", "tangping", "feisheng", "zaoba", "naicha", "kfc", "konglong", "kunkun", "lanse", "hajimi", "mojing", "guang", "keju"]
    for (i, k) in sampleKeys.enumerated() { snap.obtained[k] = now - 7200 + Double(i) * 480 }
    snap.lastKey = "kunkun"
    box.snapshot = snap
    let av = AlbumView(scale: s, box: box, initialPage: 2)
    renderViewPNG(av, to: out.appendingPathComponent("album.png"))

    // 回放
    let gv = GalleryView(scale: s, card: card("kunkun")!, obtainedAt: now - 3600, pageIndex: 2)
    renderViewPNG(gv, to: out.appendingPathComponent("gallery.png"))

    // 设置
    let setv = SettingsView(scale: s, interval: 60)
    renderViewPNG(setv, to: out.appendingPathComponent("settings.png"))

    // 专注记录
    let fstore = FocusStore(path: URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("naibreak-demo-focus.tsv"))
    let cal = Calendar.current
    let dayStart = cal.startOfDay(for: Date()).timeIntervalSince1970
    fstore.sessions = [
        FocusSession(start: dayStart + 9 * 3600, seconds: 1500),
        FocusSession(start: dayStart + 10 * 3600 + 600, seconds: 2760),
        FocusSession(start: dayStart + 14 * 3600 + 1200, seconds: 1860),
        FocusSession(start: dayStart + 16 * 3600, seconds: 900),
    ]
    let histv = HistoryView(scale: s, store: fstore)
    renderViewPNG(histv, to: out.appendingPathComponent("history.png"))
}

func exportCards(to dir: String) {
    _ = NSApplication.shared
    let out = URL(fileURLWithPath: dir, isDirectory: true)
    try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
    for c in catalog {
        let view = DrawView(size: NSSize(width: 1000, height: 460)) { bounds in
            drawCardArt(c, in: bounds)
        }
        writeViewPNG(view, to: out.appendingPathComponent("\(c.key).png"))
    }
}

func printUsage() {
    print("""
    奶break · NaiBreak v\(kVersion) — 抽象护眼提醒 / 专注计时 / 抽象奶龙盲盒

    用法: NaiBreak [选项]
      --show          打开状态窗口
      --break         现在休息（正式抽一只）
      --preview       试抽一只（不写入图鉴）
      --album         打开抽象图鉴
      --settings      打开提醒设置
      --history       打开专注记录
      --focus-start   开始专注
      --focus-stop    结束专注
      --focus-status  查看本次和今日专注时长
      --pause         暂停提醒
      --resume        恢复提醒
      --status        查看当前状态
      --check         检查后台实例是否响应
      --background    后台常驻（不打开窗口）
      --quit          退出本次运行
      --version       显示版本
      --help          显示帮助
    """)
}

// MARK: - Entry point

let rawArgs = Array(CommandLine.arguments.dropFirst()).filter { !$0.hasPrefix("-psn_") }
let firstArg = rawArgs.first ?? ""

if firstArg == "--version" { print("奶break NaiBreak \(kVersion)"); exit(0) }
if firstArg == "--help" || firstArg == "-h" { printUsage(); exit(0) }
if firstArg == "--export-icon" {
    guard rawArgs.count > 1 else { print("usage: --export-icon <out.png>"); exit(1) }
    exportIcon(to: rawArgs[1]); exit(0)
}
if firstArg == "--export-demo" {
    guard rawArgs.count > 1 else { print("usage: --export-demo <dir>"); exit(1) }
    exportDemo(to: rawArgs[1]); exit(0)
}
if firstArg == "--export-cards" {
    guard rawArgs.count > 1 else { print("usage: --export-cards <dir>"); exit(1) }
    exportCards(to: rawArgs[1]); exit(0)
}

let flagMap: [String: String] = [
    "--show": "show", "--album": "album", "--settings": "settings", "--preview": "preview",
    "--history": "history", "--focus-start": "focus-start", "--focus-stop": "focus-stop",
    "--focus-status": "focus-status", "--pause": "pause", "--resume": "resume",
    "--break": "break", "--snooze": "snooze", "--close": "close", "--status": "status",
    "--check": "check", "--quit": "quit",
]

if let cmd = flagMap[firstArg] {
    switch cmd {
    case "status", "check", "focus-status":
        if let reply = sendPort(cmd) {
            if cmd == "status" { print(reply) } else { print(reply) }
            exit(0)
        }
        print(cmd == "check" ? "✗ 奶break 后台实例没有响应" : "奶break 未运行")
        exit(1)
    case "quit":
        if sendPort("quit") != nil { print("已退出奶break"); exit(0) }
        print("奶break 未运行"); exit(0)
    default:
        if sendPort(cmd) == nil {
            guard ensureDaemon() else { print("启动奶break 失败"); exit(1) }
            _ = sendPort(cmd)
        }
        exit(0)
    }
}

if firstArg == "--background" {
    if sendPort("ping") == nil {
        guard ensureDaemon() else { print("启动奶break 失败"); exit(1) }
    }
    print("奶break 已在后台运行"); exit(0)
}

// 单实例保护：已经有一个奶break 在跑时，不再启动第二个进程。
if sendPort("ping") != nil {
    if firstArg != "--daemon" { _ = sendPort("show") }
    exit(0)
}
// 给同时启动的 --daemon 一点点让步时间，避免两个进程同时抢端口。
if firstArg == "--daemon" {
    usleep(150_000)
    if sendPort("ping") != nil { exit(0) }
}

let app = NSApplication.shared
let delegate = AppDelegate()
delegate.showStatusOnLaunch = (firstArg != "--daemon")
app.delegate = delegate
app.run()
