// NaiBreak · 奶break
// 抽象奶龙图鉴：角色定义、抽卡逻辑与本地存储。
import Foundation

// MARK: - Card definition

enum Scene {
    case office, nightOffice, cubicle, meeting, lava, rainWindow, gym, bedroom, beach
    case abstract, cosmos, subway, pasture, cafe, kfc, temple, neonCity, stage
    case neonClub, meadow, street, sunset, sunrise, thunder, livestream, bbq, quantum, void
}

enum Pose {
    case stand, wave, sit, lie, run, dance, float, peek, flex, keyboard, drink, thumbs
}

enum Expr {
    case normal, happy, cool, shifty, angry, emo, cry, sweat, sleep, sleepy
    case dazed, meek, deadpan, tired, calm, determined, fierce, enlightened, chill, wiped, excited
}

enum Acc {
    case none, sunglasses, headphones, headband, tie, lanyard, glasses, halo, visor
    case overalls, blueHair, catEars, cap, chefHat, partyHat, robe, darkAura, chickenHat, scarf
}

enum Prop {
    case none, whiteFlag, fan, fish, waterCup, dumbbell, pillow, coconut, coffee, milkTea
    case bucket, woodenFish, rose, basketball, bell, lightBeam, lightning, questionMarks
    case ringLight, confetti, grill, star, boxes, speaker, sash, grass, neon, stars
}

struct Card {
    let key: String
    let name: String
    let quote: String
    let scene: Scene
    let pose: Pose
    let expr: Expr
    let acc: Acc
    let prop: Prop
    let hidden: Bool
}

let pageTitles = ["精神状态", "赛博打工", "抽象宇宙", "互联网冲浪"]
let pageBlurbs = [
    "当代奶龙的精神状态，十分良好（确信）",
    "牛马也要吃草，打工人也要休息",
    "万物皆可抽象，唯有健康不可",
    "冲浪可以，别冲过头",
]
let pageSize = 10

// 每页 9 只常规龙 + 1 只隐藏款。
let catalog: [Card] = [
    // MARK: 第 1 页 · 精神状态
    Card(key: "laoshi", name: "已老实龙", quote: "已老实，求放过。先歇会儿再说。",
         scene: .office, pose: .stand, expr: .meek, acc: .none, prop: .whiteFlag, hidden: false),
    Card(key: "redwen", name: "红温龙", quote: "红温了红温了，先降降温再干活。",
         scene: .lava, pose: .stand, expr: .angry, acc: .none, prop: .fan, hidden: false),
    Card(key: "tougan", name: "偷感龙", quote: "偷感很重，偷偷摸一会儿鱼。",
         scene: .cubicle, pose: .peek, expr: .shifty, acc: .none, prop: .fish, hidden: false),
    Card(key: "emo", name: "emo龙", quote: "网抑云时间到，先 emo 五分钟。",
         scene: .rainWindow, pose: .sit, expr: .emo, acc: .headphones, prop: .none, hidden: false),
    Card(key: "pofang", name: "破防龙", quote: "破防了，但没关系，喝口水继续。",
         scene: .office, pose: .stand, expr: .cry, acc: .none, prop: .waterCup, hidden: false),
    Card(key: "hanliu", name: "汗流浃背龙", quote: "汗流浃背了吧，起来动一动。",
         scene: .gym, pose: .stand, expr: .sweat, acc: .headband, prop: .dumbbell, hidden: false),
    Card(key: "tangping", name: "躺平龙", quote: "遇事不决，先躺平。",
         scene: .bedroom, pose: .lie, expr: .sleep, acc: .none, prop: .pillow, hidden: false),
    Card(key: "bailan", name: "摆烂龙", quote: "摆烂不是放弃，是战略性休息。",
         scene: .beach, pose: .lie, expr: .chill, acc: .sunglasses, prop: .coconut, hidden: false),
    Card(key: "jingshen", name: "精神状态良好龙", quote: "精神状态十分良好（确信）。",
         scene: .abstract, pose: .dance, expr: .dazed, acc: .none, prop: .star, hidden: false),
    Card(key: "feisheng", name: "赛博飞升·奶龙之神", quote: "孩子，你已进入抽象领域。",
         scene: .cosmos, pose: .float, expr: .enlightened, acc: .halo, prop: .stars, hidden: true),

    // MARK: 第 2 页 · 赛博打工
    Card(key: "zaoba", name: "早八龙", quote: "早八人，早八魂，喝口水回回神。",
         scene: .subway, pose: .stand, expr: .sleepy, acc: .tie, prop: .coffee, hidden: false),
    Card(key: "niuma", name: "牛马龙", quote: "牛马也要吃草，打工人也要休息。",
         scene: .pasture, pose: .stand, expr: .deadpan, acc: .tie, prop: .grass, hidden: false),
    Card(key: "moyu", name: "摸鱼龙", quote: "带薪休息，才是打工人的福报。",
         scene: .office, pose: .keyboard, expr: .shifty, acc: .tie, prop: .fish, hidden: false),
    Card(key: "naicha", name: "奶茶龙", quote: "秋天的第一杯奶茶，续命中……",
         scene: .cafe, pose: .drink, expr: .happy, acc: .scarf, prop: .milkTea, hidden: false),
    Card(key: "kafei", name: "咖啡龙", quote: "美式加浓，命都是咖啡给的。",
         scene: .cafe, pose: .drink, expr: .wiped, acc: .glasses, prop: .coffee, hidden: false),
    Card(key: "kfc", name: "疯狂星期四龙", quote: "V 我 50，听我讲个休息的理由。",
         scene: .kfc, pose: .wave, expr: .excited, acc: .none, prop: .bucket, hidden: false),
    Card(key: "muyu", name: "电子木鱼龙", quote: "功德 +1，休息 +1，血压 -1。",
         scene: .temple, pose: .sit, expr: .calm, acc: .robe, prop: .woodenFish, hidden: false),
    Card(key: "jiaban", name: "加班龙", quote: "加班可以，命不行。到点就歇。",
         scene: .nightOffice, pose: .keyboard, expr: .tired, acc: .tie, prop: .none, hidden: false),
    Card(key: "kaihui", name: "开会龙", quote: "这个会，我先开个小差。",
         scene: .meeting, pose: .sit, expr: .dazed, acc: .lanyard, prop: .none, hidden: false),
    Card(key: "juexing", name: "赛博牛马·觉醒", quote: "牛马觉醒，从此准点下班。",
         scene: .neonCity, pose: .flex, expr: .fierce, acc: .visor, prop: .neon, hidden: true),

    // MARK: 第 3 页 · 抽象宇宙
    Card(key: "konglong", name: "恐龙抗狼龙", quote: "恐龙抗狼抗狼抗，起身抗两下。",
         scene: .stage, pose: .dance, expr: .happy, acc: .none, prop: .speaker, hidden: false),
    Card(key: "kunkun", name: "坤坤龙", quote: "练习两年半，休息两分半。",
         scene: .stage, pose: .dance, expr: .cool, acc: .overalls, prop: .basketball, hidden: false),
    Card(key: "lanse", name: "蓝色妖姬龙", quote: "蓝色妖姬，不如蓝光眼镜。",
         scene: .neonClub, pose: .wave, expr: .cool, acc: .blueHair, prop: .rose, hidden: false),
    Card(key: "hajimi", name: "哈基米龙", quote: "哈基米曼波，站起来走两步。",
         scene: .meadow, pose: .run, expr: .happy, acc: .catEars, prop: .fish, hidden: false),
    Card(key: "dingdong", name: "叮咚鸡龙", quote: "叮咚鸡，大狗叫，奶龙喊你歇一歇。",
         scene: .street, pose: .wave, expr: .happy, acc: .chickenHat, prop: .bell, hidden: false),
    Card(key: "mojing", name: "墨镜龙", quote: "墨镜一戴，谁都不爱。",
         scene: .sunset, pose: .stand, expr: .cool, acc: .sunglasses, prop: .none, hidden: false),
    Card(key: "guang", name: "光之奶龙", quote: "你相信光吗？先把屏幕调暗点。",
         scene: .sunrise, pose: .flex, expr: .determined, acc: .none, prop: .lightBeam, hidden: false),
    Card(key: "heihua", name: "黑化龙", quote: "黑化三分钟，休息五分钟。",
         scene: .thunder, pose: .stand, expr: .fierce, acc: .darkAura, prop: .lightning, hidden: false),
    Card(key: "keju", name: "科目三龙", quote: "科目三，跳完这段就休息。",
         scene: .stage, pose: .dance, expr: .happy, acc: .none, prop: .sash, hidden: false),
    Card(key: "chouxiang", name: "抽象之神·奶龙", quote: "万物皆可抽象，唯有健康不可。",
         scene: .void, pose: .float, expr: .enlightened, acc: .halo, prop: .stars, hidden: true),

    // MARK: 第 4 页 · 互联网冲浪
    Card(key: "taikula", name: "泰裤辣龙", quote: "泰裤辣！但再酷也要休息。",
         scene: .stage, pose: .stand, expr: .cool, acc: .sunglasses, prop: .star, hidden: false),
    Card(key: "zundu", name: "尊嘟假嘟龙", quote: "尊嘟假嘟？尊嘟要休息了。",
         scene: .abstract, pose: .stand, expr: .dazed, acc: .none, prop: .questionMarks, hidden: false),
    Card(key: "jiaren", name: "家人们龙", quote: "家人们谁懂啊，又该休息了。",
         scene: .livestream, pose: .wave, expr: .excited, acc: .none, prop: .ringLight, hidden: false),
    Card(key: "xianyanbao", name: "显眼包龙", quote: "要做显眼包，也要做健康的显眼包。",
         scene: .abstract, pose: .dance, expr: .happy, acc: .partyHat, prop: .confetti, hidden: false),
    Card(key: "shuanq", name: "栓Q龙", quote: "我真的栓 Q，这班就上到这吧。",
         scene: .street, pose: .stand, expr: .wiped, acc: .tie, prop: .none, hidden: false),
    Card(key: "barbiq", name: "芭比Q龙", quote: "芭比 Q 了，赶紧起来动一动。",
         scene: .bbq, pose: .stand, expr: .sweat, acc: .chefHat, prop: .grill, hidden: false),
    Card(key: "oligei", name: "奥利给龙", quote: "奥利给！干完这口饭就休息。",
         scene: .gym, pose: .flex, expr: .determined, acc: .headband, prop: .dumbbell, hidden: false),
    Card(key: "laotie", name: "老铁龙", quote: "老铁，双击 666，不如起身走两步。",
         scene: .livestream, pose: .thumbs, expr: .happy, acc: .cap, prop: .none, hidden: false),
    Card(key: "juejuezi", name: "绝绝子龙", quote: "绝绝子！这波休息我给满分。",
         scene: .abstract, pose: .wave, expr: .happy, acc: .partyHat, prop: .star, hidden: false),
    Card(key: "xueding", name: "薛定谔的奶龙", quote: "在休息与不休息之间，我选择立刻休息。",
         scene: .quantum, pose: .float, expr: .dazed, acc: .halo, prop: .boxes, hidden: true),
]

let cardsByKey: [String: Card] = Dictionary(uniqueKeysWithValues: catalog.map { ($0.key, $0) })
let regularKeys: [String] = catalog.filter { !$0.hidden }.map(\.key)
let rareKeys: [String] = catalog.filter { $0.hidden }.map(\.key)

func cardIndex(_ key: String) -> Int? { catalog.firstIndex { $0.key == key } }
func card(_ key: String) -> Card? { cardsByKey[key] }

// MARK: - Abstract tasks shown in the break popup

let abstractTasks = [
    "学奶龙扭两下腰",
    "对着窗外发呆 10 秒",
    "站起来走两步，走出六亲不认的步伐",
    "喝口水，给身体续个命",
    "看看 6 米外的东西，让眼睛放个假",
    "伸个懒腰，像奶龙一样理直气壮",
    "深呼吸三次，把班味呼出去",
    "给绿植说一句：辛苦了",
    "眨眨眼 20 下，人工泪液启动",
    "原地踮脚 10 次，假装在等电梯",
    "对着空气比个耶，抽象值 +1",
    "把肩膀转三圈，听见咔咔声就对了",
]

// MARK: - Storage helpers

func appSupportDir() -> URL {
    if let custom = ProcessInfo.processInfo.environment["NAIBREAK_HOME"], !custom.isEmpty {
        return URL(fileURLWithPath: custom, isDirectory: true)
    }
    let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
    return base.appendingPathComponent("NaiBreak", isDirectory: true)
}

func atomicWrite(_ text: String, to url: URL) -> Bool {
    do {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try text.write(to: url, atomically: true, encoding: .utf8)
        return true
    } catch {
        return false
    }
}

// MARK: - Album box (blind draw + collection)

struct AlbumSnapshot: Codable {
    var obtained: [String: Double] = [:]
    var regularBag: [String] = []
    var rareBag: [String] = []
    var sinceRare: Int = 0
    var lastKey: String? = nil
}

final class AlbumBox {
    let path: URL
    var snapshot = AlbumSnapshot()
    private var rng = SystemRandomNumberGenerator()

    init(path: URL) {
        self.path = path
        load()
    }

    private func load() {
        guard let data = try? Data(contentsOf: path),
              let decoded = try? JSONDecoder().decode(AlbumSnapshot.self, from: data) else { return }
        // 清理已不存在的 key，避免图鉴升级后计数错乱。
        var snap = decoded
        snap.obtained = snap.obtained.filter { cardsByKey[$0.key] != nil }
        snap.regularBag = snap.regularBag.filter { cardsByKey[$0] != nil && !(cardsByKey[$0]?.hidden ?? true) }
        snap.rareBag = snap.rareBag.filter { cardsByKey[$0]?.hidden == true }
        snapshot = snap
    }

    func save() {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        _ = atomicWrite(String(data: data, encoding: .utf8) ?? "{}", to: path)
    }

    var collectedCount: Int { snapshot.obtained.count }
    var isComplete: Bool { snapshot.obtained.count >= catalog.count }

    func isCollected(_ key: String) -> Bool { snapshot.obtained[key] != nil }
    func obtainedAt(_ key: String) -> Double? { snapshot.obtained[key] }

    /// 正式抽取：记录图鉴，保证每一轮内不重复，隐藏款最多 10 抽必出。
    @discardableResult
    func draw() -> (card: Card, isNew: Bool) {
        let now = Date().timeIntervalSince1970
        let forceRare = snapshot.sinceRare >= 9
        let rareRoll = Double.random(in: 0..<1) < 0.22
        var pickedKey: String?

        if !snapshot.rareBag.isEmpty && (forceRare || rareRoll) {
            if snapshot.rareBag.isEmpty { snapshot.rareBag = rareKeys.shuffled() }
            pickedKey = snapshot.rareBag.removeFirst()
            snapshot.sinceRare = 0
        } else {
            if snapshot.regularBag.isEmpty { snapshot.regularBag = regularKeys.shuffled() }
            pickedKey = snapshot.regularBag.removeFirst()
            snapshot.sinceRare += 1
        }
        guard let key = pickedKey, let picked = cardsByKey[key] else {
            let fallback = catalog[0]
            return (fallback, false)
        }
        let isNew = snapshot.obtained[key] == nil
        if isNew { snapshot.obtained[key] = now }
        snapshot.lastKey = key
        save()
        return (picked, isNew)
    }

    /// 试抽：只从常规款随机，不写图鉴、不改变抽取顺序。
    func preview(matching key: String? = nil) -> Card {
        if let key, let c = cardsByKey[key] { return c }
        let regular = catalog.filter { !$0.hidden }
        return regular.randomElement() ?? catalog[0]
    }
}

// MARK: - Focus timer & history

struct FocusSession {
    var start: Double
    var seconds: Double
}

final class FocusStore {
    let path: URL
    var sessions: [FocusSession] = []
    var startedAt: Date?
    private var lastCheckpoint: Int = 0

    init(path: URL) {
        self.path = path
        load()
    }

    private func load() {
        guard let text = try? String(contentsOf: path, encoding: .utf8) else { return }
        for line in text.split(separator: "\n") {
            let parts = line.split(separator: "\t")
            guard parts.count == 2, let s = Double(parts[0]), let d = Double(parts[1]),
                  s > 0, d > 0, d < 315360000 else { continue }
            sessions.append(FocusSession(start: s, seconds: d))
        }
    }

    private func save() {
        var lines: [String] = sessions.map { "\(Int64($0.start))\t\(Int64($0.seconds))" }
        if let start = startedAt {
            let d = Date().timeIntervalSince(start)
            if d >= 1 { lines.append("\(Int64(start.timeIntervalSince1970))\t\(Int64(d))") }
        }
        _ = atomicWrite(lines.joined(separator: "\n"), to: path)
    }

    var isRunning: Bool { startedAt != nil }

    func elapsed(now: Date = Date()) -> Double {
        guard let start = startedAt else { return 0 }
        return max(0, now.timeIntervalSince(start))
    }

    func start(now: Date = Date()) {
        if startedAt == nil {
            startedAt = now
            lastCheckpoint = 0
        }
    }

    func tick(now: Date = Date()) {
        guard startedAt != nil else { return }
        let e = Int(elapsed(now: now))
        if e - lastCheckpoint >= 30 {
            lastCheckpoint = e
            save()
        }
    }

    @discardableResult
    func stop(now: Date = Date()) -> Double {
        guard let start = startedAt else { return 0 }
        let e = elapsed(now: now)
        if e >= 1 {
            sessions.append(FocusSession(start: start.timeIntervalSince1970, seconds: e))
        }
        startedAt = nil
        save()
        return e
    }

    /// 退出或休眠时收尾：保存当前专注片段，下次打开不会丢失。
    func finishForExit(now: Date = Date()) {
        _ = stop(now: now)
    }

    func todayTotal(now: Date = Date()) -> Double {
        let cal = Calendar.current
        var total: Double = 0
        for s in sessions {
            let date = Date(timeIntervalSince1970: s.start)
            if cal.isDate(date, inSameDayAs: now) { total += s.seconds }
        }
        if let start = startedAt, cal.isDate(start, inSameDayAs: now) {
            total += elapsed(now: now)
        }
        return total
    }

    func recent(_ limit: Int = 30) -> [FocusSession] {
        var list = Array(sessions.suffix(limit))
        if let start = startedAt {
            list.append(FocusSession(start: start.timeIntervalSince1970, seconds: elapsed()))
            list = Array(list.suffix(limit))
        }
        return list
    }
}

func formatDuration(_ seconds: Double) -> String {
    let total = max(0, Int(seconds))
    let h = total / 3600, m = (total % 3600) / 60, s = total % 60
    return String(format: "%02d:%02d:%02d", h, m, s)
}

func formatClock(_ seconds: Double) -> String {
    let total = max(0, Int(seconds))
    let m = total / 60, s = total % 60
    return String(format: "%02d:%02d", m, s)
}

func formatTimestamp(_ ts: Double) -> String {
    let df = DateFormatter()
    df.locale = Locale(identifier: "en_US_POSIX")
    df.dateFormat = "yyyy-MM-dd HH:mm:ss"
    return df.string(from: Date(timeIntervalSince1970: ts))
}

func formatHM(_ date: Date) -> String {
    let df = DateFormatter()
    df.locale = Locale(identifier: "en_US_POSIX")
    df.dateFormat = "HH:mm"
    return df.string(from: date)
}

func formatShortStart(_ ts: Double) -> String {
    let df = DateFormatter()
    df.locale = Locale(identifier: "en_US_POSIX")
    df.dateFormat = "MM-dd HH:mm"
    return df.string(from: Date(timeIntervalSince1970: ts))
}
