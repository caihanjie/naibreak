# 奶break · NaiBreak

**抽象护眼提醒 · 专注计时 · 抽象奶龙盲盒**

> 该练就练，该睡就睡，该抽象就抽象。  
> 让 AI 跑任务，咱们去歇一会儿。你专注时，奶龙会定时喊你看看远处、起身动一动、喝口水，再顺手送你一张抽象奶龙卡。

灵感来自 [望远喵 · MiaoBreak](https://github.com/Jeffry-wen/miaobreak)，但重新设计、独立实现：从「望远喵」变成「抽象奶龙」，原生 macOS AppKit + Swift，全部插画实时矢量绘制，图鉴扩到 **4 页 40 张**，并把抽象进行到底。

![休息弹窗](docs/reminder.png)

## 它是什么

- **定时抽象**：默认每 60 分钟提醒一次，弹窗出现就开始休息，30 秒后自动消失；可以「推迟 5 分钟」或「休息好了」提前结束。整段空闲会跳过本轮，不弹窗、不抽卡。
- **抽象奶龙盲盒**：每次正式休息都会从礼盒里抽出一只抽象奶龙。**4 页 40 张**卡面（每页 9 只常规款 + 1 只隐藏款），全部用代码手绘，每只都有自己的场景、姿势和抽象台词。隐藏款最多 10 抽必出，同一轮内不重复。
- **抽象任务**：每次休息随机附赠一个抽象小任务，例如「学奶龙扭两下腰」「对着窗外发呆 10 秒」「喝口水，给身体续个命」。
- **抽象图鉴**：未解锁的卡位是礼盒，隐藏款是紫金礼盒；解锁后可点击卡片放大回看场景与初遇时间，并「重播动效」。**试抽一只**不会写入图鉴，也不会改变正式抽取顺序。
- **专注计时**：开始专注后独立计时，不影响护眼提醒；结束专注保存一段记录，可查看今日累计和最近 30 段（时间、时长）。锁屏、休眠或退出会自动保存当前专注。
- **菜单栏常驻**：点击菜单栏上的奶龙头像即可打开状态窗口、图鉴、设置、专注记录，暂停/恢复提醒或「现在休息」。
- **隐私友好**：完全离线，不需要账号；空闲检测只查询系统空闲计数，不监听键盘、不保存输入内容。所有数据都放在本机。

| 状态窗口 | 抽象图鉴 |
| --- | --- |
| ![状态窗口](docs/status.png) | ![抽象图鉴](docs/album.png) |

| 隐藏款 · 赛博飞升 | 图鉴回放 |
| --- | --- |
| ![隐藏款](docs/reminder-hidden.png) | ![回放](docs/gallery.png) |

| 提醒设置 | 专注记录 |
| --- | --- |
| ![设置](docs/settings.png) | ![专注记录](docs/history.png) |

## 抽象奶龙图鉴（4 页 40 只）

- **第 1 页 · 精神状态**：已老实龙、红温龙、偷感龙、emo龙、破防龙、汗流浃背龙、躺平龙、摆烂龙、精神状态良好龙 + 隐藏款「赛博飞升·奶龙之神」
- **第 2 页 · 赛博打工**：早八龙、牛马龙、摸鱼龙、奶茶龙、咖啡龙、疯狂星期四龙、电子木鱼龙、加班龙、开会龙 + 隐藏款「赛博牛马·觉醒」
- **第 3 页 · 抽象宇宙**：恐龙抗狼龙、坤坤龙、蓝色妖姬龙、哈基米龙、叮咚鸡龙、墨镜龙、光之奶龙、黑化龙、科目三龙 + 隐藏款「抽象之神·奶龙」
- **第 4 页 · 互联网冲浪**：泰裤辣龙、尊嘟假嘟龙、家人们龙、显眼包龙、栓Q龙、芭比Q龙、奥利给龙、老铁龙、绝绝子龙 + 隐藏款「薛定谔的奶龙」

![全部 40 张抽象卡面](docs/cards.png)

## 安装与使用

### 先试试（不安装）

下载 release 里的 `NaiBreak-macOS.zip`，解压后直接双击 `NaiBreak.app` 即可体验；这样不会设置登录自启动。

### 一键安装到 `~/Applications` 并登录自启动

```bash
# 从源码构建并安装（需要 macOS 12+ 与 Xcode 命令行工具）
./install.sh
```

安装脚本会：

1. 把 `NaiBreak.app` 复制到 `~/Applications/NaiBreak.app`
2. 在 `~/Library/LaunchAgents/com.caihanjie.naibreak.plist` 创建登录自启动项
3. 在后台启动奶break，并打印状态

验证：

```bash
~/Applications/NaiBreak.app/Contents/MacOS/NaiBreak --version
~/Applications/NaiBreak.app/Contents/MacOS/NaiBreak --status
~/Applications/NaiBreak.app/Contents/MacOS/NaiBreak --check
launchctl print "gui/$(id -u)/com.caihanjie.naibreak"
```

卸载（保留图鉴、专注记录和设置）：

```bash
./uninstall.sh
```

> 构建产物使用临时签名（ad-hoc），没有 Apple Developer ID 签名与公证。如果 macOS 首次打开时拦截，请在「系统设置 → 隐私与安全性」里确认打开，或直接运行 `./install.sh`。不需要关闭系统安全保护。

### 手动构建

```bash
./build.sh
# 生成 dist/NaiBreak.app 与 dist/NaiBreak-macOS.zip（含 SHA-256）
```

只依赖 Xcode 命令行工具（Swift 5.10+ / AppKit / QuartzCore / CoreGraphics），没有第三方依赖，也没有任何运行时需要安装。

## 命令行

```text
NaiBreak --show          打开状态窗口
NaiBreak --break         现在休息（正式抽一只）
NaiBreak --preview       试抽一只（不写入图鉴）
NaiBreak --album         打开抽象图鉴
NaiBreak --settings      打开提醒设置
NaiBreak --history       打开专注记录
NaiBreak --focus-start   开始专注
NaiBreak --focus-stop    结束专注
NaiBreak --focus-status  查看本次和今日专注时长
NaiBreak --pause         暂停提醒
NaiBreak --resume        恢复提醒
NaiBreak --status        查看状态
NaiBreak --check         检查后台实例是否响应
NaiBreak --background    确保后台常驻（不打开窗口）
NaiBreak --quit          退出本次运行
NaiBreak --version       显示版本
NaiBreak --help          查看帮助
```

单实例通过 `CFMessagePort`（`com.naibreak.control`）控制：再次运行 `--show`、`--break` 等命令会直接交给已运行的后台实例处理。

### 图鉴里的快捷键

- `Esc`：关闭窗口 / 提前结束休息
- 图鉴窗口内 `←` / `→`：翻页
- 设置里输入自定义分钟数后按回车保存

## 数据存放

都在 `~/Library/Application Support/NaiBreak/` 下，更新或卸载 App 都会保留：

| 文件 | 内容 |
| --- | --- |
| `album.json` | 图鉴收集进度、初遇时间、抽卡背包与保底计数 |
| `focus.tsv` | 专注记录（每行：开始时间戳 + 时长秒数） |
| `interval.txt` | 提醒间隔（分钟，1–1440） |

## 与 MiaoBreak 的异同

相同的理念：定时护眼提醒 + 盲盒图鉴 + 专注计时 + 原生菜单栏应用。

不同的是：

- **原生 Swift + AppKit** 重新实现，代码量更小，方便继续魔改
- **全部插画实时矢量绘制**（CoreGraphics / NSBezierPath），不依赖任何图片素材文件
- **原创抽象奶娃风格 IP**：全部由 CoreGraphics 实时矢量 + 3D 软胶光影绘制的原创角色——小圆头顺滑连接厚脖与梨形大肚、头顶两侧突出薄荷绿大眼、淡定一字嘴、超大奶白拱形肚皮、渐变深棕灰小爪手与修长外八锥形腿（无商业版权特征），配 40 个抽象场景和台词
- 新增 **抽象任务**、**隐藏款皇冠徽章**、**`--preview` 试抽**、**`←/→` 翻页** 等小细节
- 默认每 60 分钟提醒、弹窗 30 秒自动关闭、整段空闲跳过，这些节奏保持一致

## 目录结构

```text
naibreak/
├── Sources/
│   ├── Catalog.swift      # 40 张卡面定义、抽卡与保底逻辑、图鉴/专注存储、抽象任务
│   ├── Art.swift          # 奶龙矢量绘制 + 28 个场景 + 所有道具/表情/配饰
│   ├── Views.swift        # 状态、休息弹窗、图鉴、回放、设置、专注记录界面
│   └── main.swift         # AppDelegate、调度、菜单栏、控制端口、命令行
├── Resources/Info.plist   # LSUIElement 菜单栏 App 配置
├── docs/                  # README 截图（由 --export-demo 生成）
├── build.sh               # 构建 + 生成图标 + ad-hoc 签名 + 打包
├── install.sh             # 安装到 ~/Applications + LaunchAgent 自启动
├── uninstall.sh           # 卸载（保留个人数据）
└── LICENSE                # MIT
```

## 声明

- 本项目是受 MiaoBreak 启发的个人学习 / 同人作品，与 MiaoBreak 作者无关。
- 本仓库内的角色形象为原创抽象奶娃风格的纯代码矢量绘制 IP（不含外部图片素材，不复用商业动画版权特征），仅供个人学习与娱乐使用。
- 卡面台词与梗来自中文互联网抽象文化，纯属玩梗；如有侵权请联系删除。
- 代码以 MIT 协议开源。
