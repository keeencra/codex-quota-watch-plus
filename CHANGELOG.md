# 更新日志

产品发布相对**上一次公开版本**记录变化；仅日志、介绍、配图或维护文档的更新合并到所属版本，不分配新版本号。当前版本见 [VERSION](VERSION)；版本号用于仓库迭代记录，与 App 构建号和 Python 包版本独立。新增、Bug 修复和改进分开说明；没有变化时明确写「无」。后续维护规范见 [AGENTS.md](AGENTS.md)。

## 码伴 4.9（v4.9.0）· 2026-12-30 · 小更新正式版 · 第 43 次迭代

相比 [v4.8.1](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.8.1)（[主页提交 fb027c0](https://github.com/keeencra/codex-quota-watch-plus/commit/fb027c0cbc83fb3e2ddf4de03d571d4db220ddeb)），本次在保持现有配对协议、本地配置、App Group 与小组件标识 100% 向后兼容的前提下，围绕 Mac 灵动岛深度交互、纯第一方三模型重置预告 2.0 与桌面 AI 工作流闭环新增七项能力，并修复未绑定 AI 服务在灵动岛占位及异步连接状态同步问题，按常规兼容功能混合 Bug 修复升次版本。

### 新增内容

- **Mac 灵动岛「AI 额度全模型 Bento 总览首屏」、触控板水平双指切页与瞬态平滑插值**：展开灵动岛默认进入 `总览` 首屏，按已绑定服务同屏绘制 Bento 双环额度网格、掉电微标、今日堆叠总 Token 消耗条、一键余量冲刺、7 日战报入口与临期智能选模建议（点击任意小卡或顶栏双环直达对应单模型详情页）；支持在额度面板内通过触控板水平双指轻扫顺滑切换模型页签，并在展开态提供 `0.24s` 缓出数字与圆环插值（收起态严格保持 `0 Hz` 零背景重绘）。
- **灵动岛一键「图钉驻留（Pin）」与三档防误触触发策略**：展开工作台右上角新增 `📌` 图钉驻留按钮，开启后保持 `.nonactivatingPanel` 零抢焦点常驻桌面（手动收起或切换全屏空间自动解钉）；「设置 → 外观与横条」新增三档悬停触发策略——`标准悬停`、`贴顶深推 2.5pt`（需指针紧贴屏幕最顶端 `<= 2.5pt` 持续 `120ms`，彻底避免全屏浏览器顶部切标签页误触展开）与 `仅点击或快捷键（⌃⌥M）`。
- **灵动岛 `42pt`「无焦点滑出事件微胶囊」**：无需打断当前输入焦点，以连续刘海凹肩弹簧胶囊承载待审批、异常告警、短时掉电激增、官方重置动态与后台长任务完成 5 类 AI 边沿事件；内置高优先级抢占、同类事件原地合并计数、鼠标悬停自动暂停倒计时、夜间免打扰门控及空闲态 `0 Hz` 零常驻定时器。
- **Mac 灵动岛「零切窗原地安全审批台」（覆盖 Codex 与 Claude Code）**：新增 `LocalApprovalBridge` 使用系统原生 `SQLite3` C API 直连本机 `approvals.sqlite3`，强制 `lstat` 校验当前登录用户所有权、严格 `0600` 文件权限（`st_mode & 0o077 == 0`，拒绝 `0644` 越权可读库文件）、`8s` 守护进程在线心跳、`<= 16KB` 载荷上限及 `BEGIN IMMEDIATE` 事务内常量时间比对 `nonce` 与 SHA-256 参数指纹；在额度工作台顶部内嵌审批卡与点击横条弹出的审批浮层双入口展示完整命令参数，支持零切窗一键 **`✓ 允许本次` / `✕ 拒绝`**，并与 iPhone / Apple Watch 远程审批实时互锁核销。
- **纯本机「AI 上下文投喂暂存架」与快捷 Prompt 胶囊**：支持拖拽文件、截图或报错文本触碰灵动岛自动展开暂存架并驻留（最多暂存 12 项，100% 纯本机内存/沙盒处理、零网络上传，支持设置页按需启用）；支持 `NSDraggingSource` 批量拖出到终端/IDE，一键复制 POSIX 单引号安全转义路径、`@路径` 或 Markdown 上下文包；`0700` 临时截图目录在移除或清空时立即物理销毁（绝不触碰用户原始文件），并内置 `0600` 权限持久化的自定义快捷 Prompt 胶囊。
- **顶岛 ⇄ 桌宠「双生协同」**：桌宠开启番茄专注倒计时（`🍅 MM:SS`）或防休眠护航时，Mac 顶部灵动岛紧凑横条动态胶囊与 iPad `:8790` 工作台顶栏实时同频显示；支持直接将文件或截图拖拽「喂给桌宠」，触发桌宠欢呼跳跃反馈、直存顶岛暂存架并自动将安全转义 CLI 引用写入剪贴板。
- **额度重置预告 2.0（纯第一方三模型监测 + 近 90 天节律统计 + 双栏核实 Bento 卡）**：坚持零第三方受限数据源依赖，在码伴第一方官方 X 动态巡检链路新增 **Claude** 官方账号（`claudeai`、`AnthropicAI` 等 5 个官方源）重置与双倍扩容识别及 `GET /public/v1/claude-notices` 公开端点（联动本机 `ClaudeQuotaSession` 到账核实）；新增 18 小时波次去重聚合的 **近 90 天重置节律 4 宫格统计**（仅统计已实际发生的重置与发卡/扩容波次，输出 `近 90 天额度重置`、`近 90 天发重置卡/扩容`、`典型间隔`、`上次额度重置`）；Mac 工作台与 iPad `:8790` 看板同步升级为 **`Codex | Antigravity | Claude` 三模型内联切换 + 左栏官方公开动态（含直点 `在 X 查看原帖 ↗`）⇄ 右栏本机真实额度恢复核实**双栏 Bento 卡片。

v4.9.0 · 原生视图离屏渲染，使用虚构演示数据。

![码伴 4.9 Mac 灵动岛 Bento 全模型总览首屏、已绑定自动过滤、图钉驻留、无焦点事件微胶囊与额度重置预告 2.0](docs/assets/v4.9.0-island-bento-overview-and-reset-forecast.png)

### Bug 修复

- **修复未绑定个人账号的 AI 服务仍出现在灵动岛顶部模型页签与个人统计中，以及首次异步刷新后 Bento 总览未实时同步全部已绑定服务的问题**。触发条件：当用户未连接某项 AI 服务（例如未绑定本机 `Claude`）或客户端刚启动完成异步 `refreshAntigravity` / `showBalance` / `refreshCodex` 采样时，此前灵动岛展开面板顶部模型 Tab 仍固定渲染未绑定的 `Claude` 页签，且 `island.quota.connectedProviders` 仅在初始化时赋值一次导致异步返回后 `总览` 网格未及时补齐全部 4 家已绑定卡片。现已新增 `visibleProviders` 与 `syncConnectedProvidersToIslands()`，在紧凑横条、顶部模型 Tab（误选未绑定项自动安全回退 `总览`）、`总览` Bento 网格、`今日总消耗`、`智能选模`、`7 日战报` 与重置微胶囊提醒全链路严格按已连接状态实时过滤并重排均分宽度。
- **修复个人账号绑定过滤误隐藏未绑定模型的官方公开重置预告切换入口的问题**。触发条件：在隐藏未绑定个人额度 Tab 后，若将「额度重置预告」卡片顶栏胶囊一并按个人绑定过滤，会导致未绑定本机 `Claude` 账号的用户无法在重置预告卡内查阅无需登录的 `Claude` 官方公开重置/扩容预告。现已将个人额度层与公开重置预告层解耦：个人额度层继续严格隐藏未绑定 AI，而「额度重置预告 2.0」卡片固定开放 **`Codex | Antigravity | Claude`** 三枚公开预告切换胶囊并保持后台常态拉取，切换至未绑定模型时右栏清晰提示「未绑定本机 Claude · 左侧官方公开预告与近 90 天统计正常更新；未连接个人账号，不读取本机额度」。

之前（v4.8.1 桌面审批需切回终端、指针移开即收起、未绑定模型占顶部页签、重置预告超 7 天空白且缺 Claude 公开源） → 之后（v4.9.0 岛内直连 0600 SQLite 零切窗安全审批、图钉驻留 + 三档防误触、个人额度隐藏未绑定模型 + 重置预告 2.0 三模型近 90 天统计、纯本机拖拽暂存架与顶岛⇄桌宠协同）。v4.9.0 原生视图离屏渲染，使用虚构演示数据。

![之前（v4.8.1）→ 之后（v4.9.0）零切窗原地安全审批台、纯本机 AI 上下文投喂暂存架与顶岛⇄桌宠双生协同对比](docs/assets/v4.9.0-inline-approval-and-context-shelf.png)

### 改进

- **向后兼容协议与旧配置无损迁移**：`:8789` 第一方公开预告服务在新增顶层 `stats90d` 与 `/public/v1/claude-notices` 的同时，严格保持 `posts` 列表 `<= 7 天 / <= 32 条` 结构不变，确保现网旧版 Mac、iPhone 与 Apple Watch 客户端 100% 兼容；升级老用户本地 plist 解码时保持「暂存架」默认按需启用，不打乱既有「AI 额度 / 系统性能 / 设备电量」三页顺序。

### 验证与升级说明

`CodeCompanion-v4.9.0-universal.dmg`（16,655,633 字节，SHA-256 `62104032a08c8ef34d5b2fdb008c17c478c1559baeca553f23b2ca2eee69a8a2`）

本包使用个人开发签名，未经 Apple 公证。应用内自动安装要求通过公证检查，请手动安装本包。

支持 Apple 芯片及 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。核对文件大小和 SHA-256 后，退出旧版，打开 DMG，将「码伴」拖到「应用程序」并替换旧版。包内含最新 iPad 工作台前端资源与 33 张 3D 桌宠精灵资源，不含移动端源码。

五项本地回归全部通过（Python 后端与 iPad 看板单测 327 项、共享 Swift 测试 132 项、Mac `check.sh` 通用构建与组件核验、双屏灵动岛交互 `test_notch.sh` 单测［含图钉驻留、Bento 总览与未绑定 Tab 隐藏回退断言］、公开文件隐私扫描 91 项）。已验证通用 DMG、主程序与小组件的双架构（`arm64` + `x86_64`）、严格签名、只读挂载、零本机路径隐私门禁与零移动源码；本机 Mac 客户端、`:8789` 第一方三模型预告服务与 `:8790` iPad 看板均已完成实装联调。本轮未单独实测付费公证线上自动替换。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.9.0/CodeCompanion-v4.9.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

## 码伴 4.8.1（v4.8.1）· 2026-12-30 · Bug 修复正式版 · 第 42 次迭代

相比 [v4.8.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.8.0)（[主页提交 6aecc28](https://github.com/keeencra/codex-quota-watch-plus/commit/6aecc28ecbc49a9ca523f292ac403e2228fd703d)），本次为针对 `v4.8.0` 的紧急 Bug 修复与 iPad 工作台额度版式改进，保持现有配对协议、本地配置、App Group 与小组件标识完全向后兼容，按 Bug 修复升修订号。

### 新增内容

- 无（本次为针对 `v4.8.0` 的紧急 Bug 修复与 iPad 工作台额度版式改进）。

### Bug 修复

- **修复 Mac 客户端 `CodexUsageReader` 读取超长会话标题时触发管道死锁导致额度长期停更的问题，并补齐 `45s` 刷新看门狗自愈**。触发条件：当 `~/.codex/state_5.sqlite` 存在超长多行 `threads.title` 时，此前派生 `/usr/bin/sqlite3` 子进程先 `waitUntilExit()` 后读管道会写满 `16KB` 管道缓冲永久死锁，导致 `quotaRefreshing` 持续锁死为 `true` 阻塞后续每 60 秒自动刷新与手动刷新，面板长期停留在旧缓存百分比。现已改用系统原生只读 `SQLite3` C API（`SQLITE_OPEN_READONLY | SQLITE_OPEN_NOMUTEX` + `sqlite3_busy_timeout(1500)` + SQL 层 `substr(..., 1, 240)` 截断），彻底消除子进程与管道死锁；同时将 `AccountUsageReader.readFromServer` 升级为 `O_NONBLOCK` 非阻塞排空与 `defer` 兜底 `terminate → SIGKILL + waitUntilExit()` 回收，并在 `AppDelegate.refresh()` / `changeAccount` 引入 `quotaRefreshGeneration` 世代防串扰与 `45s` 超时自愈看门狗。
- **修复 iPad 工作台（`:8790` 与 Mac 内置看板）卡片挤压穿模、7 日战报弹窗背景全透明叠字、项目账单进度条不显示与底栏胶囊撑高的问题**。触发条件：在总览页同时展示冲刺规划条与项目算力账单、或在 `1024×668` 矮横屏与竖屏浏览及打开 7 日战报弹窗时，此前 `#overview` 固定 `overflow: hidden` 且 `#cards` 未设行高下限，将 4 张核心卡片压扁至约 `103px` 导致圆环穿模叠字；`.digestModal` / `.awakeBtn` / `.awakePill` 误用未定义变量 `var(--panel)` / `var(--border)` 且缺失根级 `--accent`，导致战报弹窗全透明叠字、项目进度条隐形、底栏防休眠胶囊被全局 `button { min-height: 40px }` 撑高至 `52px`，且其余主标签页 `overflow: hidden` 裁切矮屏内容。现已补齐根级 `--accent`（含 `.claude` 暖橙色），全部替换为 `var(--surface)` / `var(--line)` 并补充弹窗阴影，收敛底栏与工具条按钮最小高度，开放四主标签页纵向顺滑滚动，并将 `#cards` 锁定 `flex: 1 0 auto` 与横竖屏 `minmax(188px/210px/176px)` 行高保护（全程兼容 iPadOS 15.8 Safari，零 `:has()` / `color-mix()` / `dvh` / CSS 嵌套）。

之前（v4.8.0 Mac 端 sqlite3 子进程 16KB 管道死锁停更旧缓存；iPad 端 1024×668 压扁穿模、战报弹窗全透明与单窗口留白过多） → 之后（v4.8.1 原生只读 SQLite3 + 45s 看门狗自愈；iPad 变量补全、行高保护与 Bento 单窗口紧凑齐平）。v4.8.1 原生视图离屏渲染行为对比示意，使用虚构演示数据。

![之前（v4.8.0）→ 之后（v4.8.1）Mac 原生 SQLite3 与 iPad 看板排版修复对比](docs/assets/v4.8.1-mac-sqlite-and-ipad-layout-fix.png)

### 改进

- **iPad 工作台 AI 额度 Bento 紧凑版式与详情页双栏等高齐平**：针对单窗口套餐（如 Codex `prolite` 仅 `7 天` 窗口）在总览卡片留白过多、与四窗口 `Antigravity` 视觉密度失衡的问题，将单窗口 `Codex` 总览卡重构为 `1.32fr / 0.96fr` 左右 Bento 三块结构（左跨两行 `.heroMeter` 大圆环 + 内嵌进度条 + 精简 `已用 X%` / 倒计时 / 重置时刻 / 续航估算，右上 `今日 Token` 统计块，右下 `近 7 日` 总量 + 7 根迷你微柱 `.miniBars`），双窗口套餐自动铺满标准 `2×2`；为 `Kimi`、`DeepSeek` 总览卡补齐进度条与底部对齐 `.cardMeta` 胶囊。同时重构「AI 额度」详情页双栏布局：将 `Codex` 的 `重置预报 · 北京时间`（2×2）移入左栏底部，右栏专注 `今日 Token + 24 小时分时图 + 近 7 天每日图`；为 `Kimi` / `DeepSeek` 左栏补充双格周期/账户摘要、右栏补充 `用量概览` 4 宫格与无记录 7 日基线坐标槽，`1024×768` 下四模型详情页左右精确等高（`528px = 528px`）一屏齐平。

v4.8.1 · WebKit 真实 iPad 看板前端资源离屏渲染，全部数字与项目名为虚构演示数据。

![v4.8.1 iPad 工作台总览页 Codex Bento 单窗口与 AI 额度双栏 528px 等高齐平实测渲染](docs/assets/v4.8.1-ipad-bento-overview-and-detail.png)

### 验证与升级说明

`CodeCompanion-v4.8.1-universal.dmg`（16,240,667 字节，SHA-256 `107692e69e1075d4dfe4eb624531be03f7fb29182cc8ad19d9d84d5ac8615552`）

本包使用个人开发签名，未经 Apple 公证。应用内自动安装要求通过公证检查，请手动安装本包。

支持 Apple 芯片及 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。核对文件大小和 SHA-256 后，退出旧版，打开 DMG，将「码伴」拖到「应用程序」并替换旧版。包内含最新 iPad 工作台前端资源与 33 张 3D 桌宠精灵资源，不含移动端源码。

五项本地回归全部通过（Python 后端与 iPad 看板单测 326 项、共享 Swift 测试、Mac `check.sh` 与双屏灵动岛交互 `test_notch.sh` 单测、50,000+ 字符多行标题原生 `SQLite3` 防死锁单测、公开文件检查 87 项）。已验证通用 DMG、主程序与小组件的双架构（`arm64` + `x86_64`）、严格签名、零本机路径隐私门禁与零移动源码；本机 Mac 客户端与 `:8790` iPad 看板已完成升级与 `WKWebView` 实测复核。本轮未单独实测付费公证线上自动替换。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.8.1/CodeCompanion-v4.8.1-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

## 码伴 4.8（v4.8.0）· 2026-12-29 · 小更新正式版 · 第 41 次迭代

相比 [v4.7.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.7.0)（[主页提交 fbfe134](https://github.com/keeencra/codex-quota-watch-plus/commit/fbfe13435a861016222fb755c73cc9232f92dd84)），本次在保持现有配对协议、本地配置、App Group 与小组件标识完全向后兼容的前提下，将 AI 额度扩展至五模型（新增 Claude 全链路支持）并重构设置页「已连接 / 未连接」统一账号工作台，推出码伴桌宠 2.0（8 款 3D 粘土人 AI 拟人角色多动作剧场、点击弹出当前账号额度卡、工作/空闲双对话框与番茄专注伴侣），新增余量冲刺规划器、项目级多 AI 算力账单、每日预算护栏与早晚报、夜间免打扰、短窗突发掉电告警、Claude Code 远程审批、白名单安全工作区远程新建 Codex 任务、长任务卡死看门狗优雅中断、Cursor/Windsurf 任务观测、iPad 远程防休眠与六主题战报卡、iOS 18 控制中心三件套及四端独立外观开关，同时修复 Codex 浮动 100% 误核销明日预告、Kimi/Claude 标题冗余与移动端 7 天描述文件频繁轮换掉信任等问题并完成全链路性能减负，按小更新升次版本。

### 新增内容

- **五模型 AI 额度全链路扩展（新增 Claude）、已连接/未连接分区与多账号档案快切**。新增 `ClaudeQuotaSession` 支持本机 Claude Code OAuth 免密码弹窗自动识别与 `claude.ai` 独立数据容器网页登录，打通 Mac 灵动岛暖橙双环（外环 `5h` + 内环 `7d`）、悬停工作台 `5h / 7d / Sonnet / Opus` 窗口与 7 日 Token 趋势、低余量与掉电预警及智能选模联动（iPad 看板同步按需透传 Claude 动态与 7 日趋势）。Mac「设置 → AI 额度」合并为单一卡片并拆分为 **「已连接服务」**（统一简洁名称 `Codex / Claude / DeepSeek / Antigravity / Kimi` + 状态圆点 + 全部获取方式分段选择器 + 一致的 `[刷新] [按需配置/网页登录] [断开连接]` 底部按钮栏）与紧凑 **「未连接 · 可添加服务」**（未连接服务不占位，断开连接同步隐藏灵动岛横条并停止后台轮询且绝不触碰终端 CLI 凭据）；`+ 添加账号` 弹窗支持 5 家全部方式现场验证连接（含 Kimi 兼容官方 `proper-lockfile` 原子锁自动续期的本机 CLI OAuth、独立钥匙串 API Key 与主站网页）；`QuotaProfileStore` 支持保存最多 5 份 Codex（`0600` 快照）与 DeepSeek 命名档案并一键快切。
- **码伴桌宠 2.0：8 款 3D 粘土人 AI 拟人角色多动作剧场、点击弹出额度卡与双对话框随机发言**。升级为 **8 款 3D 潮玩/粘土人级透明精灵角色**——置顶 5 款社区公认 AI 拟人角色（`鲸鱼女仆娘 · DeepSeek`、`橙发圣女 · Claude`、`白龙娘前辈 · ChatGPT`、`异色瞳猫娘 · Gemini`、`月光长卷姬 · Kimi`）与下方 3 款萌宠/经典（`赛博橘猫`、`柴犬督军`、`经典阿码`），支持随活跃 AI 自动幻化；动作按角色分化（仅水平翻转朝向后的经典阿码保留左右自适应镜像飞脚踢击，其余 7 款全部采用友好互动）。5 款 AI 桌宠各自具备 **5 种点击趣味动作**（开心双跳、3D 华丽旋身、害羞歪头双腮红、角色招牌绝技、连点 4 次过载晕圈）、**4 幕动态运行剧场**（专注推演/灵光一闪跃起/左右巡航检视/超频冲刺）与配色工作特效、**5 幕清醒挂机小剧场**（含 5 款专属摸鱼微表情）、边缘蹦跳巡逻、呼吸梦泡打盹、惊醒伸懒腰及拖拽悬吊落地弹性物理。**左键点击桌宠即弹出当前账号实时额度卡**（支持一键跳转灵动岛或设置页，脚下 `5h + 7d` 全息双环实时跟随当前账号），配备深色终端工作对话框与柔和云朵空闲对话框及防连复随机发言；内置 25m / 45m / 5m 番茄专注钟（联动防休眠与完成礼花庆典）、3 款算力零食投喂与 `Lv.1`～`Lv.10` 本地 `0600` 成长羁绊档案，并将吸附目标扩展至 `Claude Code`、`Cursor`、`Windsurf` 与「桌面常驻（目标窗口关闭/最小化自动落回桌面边缘）」。
- **重置前「余量冲刺规划器」、项目级多 AI 算力账单、每日预算护栏与主动守护体系**。新增 `QuotaSprintPlanner` 融合常规周期重置与官方提前重置（含日期级 `plannedDay`）取最早清零锚点，精算可冲刺净余量、建议小时消耗速率与预计可承载任务轮次，四端一键开启冲刺模式自动联动 `SmartAwake` 防休眠护航并在距重置 `12h / 4h` 余量 `>= 35%` 时主动提醒；新增项目级多 AI 算力归因排行（跨 Codex / Claude Code / Kimi CLI / Antigravity / DeepSeek 按脱敏单层项目名聚合近 7 日算力并支持导出 2x Retina 匿名账单卡 PNG）；新增每日 Token 与 DeepSeek 费用预算护栏（80%/100% 阈值分流与重置/充值基线免疫）及可选定时零隐私早晚报；新增北京时间夜间免打扰（静默降级 + 审批/耗尽紧急穿透）、短窗异常掉电主动告警与速率徽章，以及四端「与其他端同步外观」独立开关（关闭后本端独立生效，Mac/iPhone 仍透明中继其他设备）。
- **移动端远程指挥扩展（Claude Code 审批 / 白名单建任务 / 看门狗中断）与多端生态升级**。手机与手表远程实时审批扩展至 **Claude Code**（Mac 一键无损合并 `~/.claude/settings.json` Hook）；iPhone 新增白名单安全工作区远程新建 Codex 任务启动器（仅下发不透明 `workspace_id` 与固定参数数组，零任意路径与零 Shell 拼接）；新增 AI 长任务卡死/报错死循环看门狗并在手机、手表与 iPad 支持二次确认一键优雅中断当前 Turn；新增 Cursor / Windsurf 本地零凭据任务观测、防休眠护航与边沿提醒（未安装自动隐藏）；iPad 副屏新增 `X-Board-Token` 鉴权远程防休眠控制与兼容 iPadOS 15.8 Canvas 的六主题 7 日战报卡导出；iPhone 新增锁屏 Live Activity 深链直达审批箱、iOS 18+ 控制中心三件套（刷新额度 / Mac 防休眠 / 待审批直达）、单手续聊快捷短语胶囊与重置周期利用率微回执。

v4.8.0 · 原生视图离屏渲染，使用虚构演示数据。

![码伴桌宠 2.0：8 款 3D 粘土人 AI 拟人角色多动作剧场、点击弹出当前账号额度卡与工作/空闲双对话框](docs/assets/v4.8.0-ai-pets-choreography-and-quota-card.png)

### Bug 修复

- **修复 Codex 浮动 100% 满额窗口误造周期恢复记录导致吞掉明日重置预告，并打通无具体钟点的日期级官方重置预告（`plannedDay`）**。触发条件：当 7 天窗口长时间停留在 100% 且仅发生时间窗口微漂移时，此前 `LocalNoticeVerifier.observe` 误将其记为周期恢复并核销后续官方预告；且官方发布无具体钟点的「明日再次重置」时缺乏日期级字段承接。现已引入 `NoticeHistory.fullSince` 满额驻留校验与启动自愈清理，清除伪造周期补核记录，并全端打通 `plannedDay: "YYYY-MM-DD"` 跨北京午夜自动滚动展示与英文复合转折句正则切分。
- **修复 Mac 设置页 Kimi / Claude 额度标题冗余后缀、已连接操作按钮不统一及非网页模式常驻冗余网页登录按钮的问题**。触发条件：使用本机 Kimi Code OAuth 或 Claude Code OAuth 连接时，此前标题显示 `Kimi · Kimi Code` / `Claude · Claude Code`，Codex/DeepSeek 仅展示链接样式「移出已连接」而 Kimi/Claude 仍保留网页登录按钮。现已统一净化显示名为简洁的 `Kimi` / `Claude`（兼容清理旧磁盘缓存冗余后缀），统一 5 家已连接服务操作栏为标准按钮并按当前所选接入方式隐藏无关登录按钮。
- **修复移动设备常规更新构建频繁轮换 7 天个人开发描述文件触发 iOS「不受信任的开发者」重置，以及 iPad 关闭外观同步时污染远端时间戳的问题**。触发条件：使用免费个人 Apple ID 在 7 天周期内重编覆盖安装手机/手表 App 时，此前无条件传 `-allowProvisioningUpdates` 易提前换新描述文件导致 iOS 重置信任；iPad 关闭跨端外观同步时仍回写时间戳。现已在剩余有效期 `>24h` 时自动锁定复用既有本机描述文件与签名身份实现同周期零换证安装，并修复 iPad 独立外观隔离逻辑。

之前（v4.7.0 标题冗余、服务卡片分散、20Hz 固定窗口轮询空闲 CPU 14%~15% 与满额误核销） → 之后（v4.8.0 五模型已连接/未连接统一工作台、简洁命名、自适应省电引擎空闲 CPU 1.9%~3.5% 与满额自愈/日期级预告）。v4.8.0 原生离屏渲染，使用虚构演示数据。

![五模型 AI 额度（新增 Claude）、已连接/未连接统一设置工作台与 v4.7.0→v4.8.0 优化修复对比](docs/assets/v4.8.0-five-ai-quotas-and-connected-accounts.png)

![重置前余量冲刺规划器、项目级多 AI 算力账单、Claude Code 远程审批、白名单新建任务与看门狗安全中断](docs/assets/v4.8.0-sprint-ledger-and-remote-command.png)

### 改进

- **全链路性能与资源占用深度减负（`P10.16`）**：将桌宠窗口追踪由 24/7 固定 `20 Hz`（`0.05s`）全量 `CGWindowListCopyWindowInfo` 轮询重构为自适应频率调度（窗口移动/切应用/巡逻 `0.08s`、静止窗口 `0.50s` 减少 10× WindowServer IPC、桌面常驻 `1.0s` 零窗口列表查询、显示器休眠 `0 Hz` 停表），并以 `MainActor.assumeIsolated` 消除定时 `Task` 堆分配；新增空闲满 3 分钟或夜间静默 `4fps` 打盹省电档与 `timer.tolerance` 唤醒合并；移除重复预加载的 5 张 `.classic` 精灵字典、收紧 `NSCache`（`10`/`18`）并在关闭设置 15s 后与休眠时自动释放非活跃缓存，进程排行图标下采样为 `32×32` 缩略图避免驻留 `1024×1024` `.icns`；为多 AI 本地活跃探测与 Mac/Python Claude 7 日用量补齐线程安全 `(mtime, size)` 文件级缓存，并跳过已手动断开服务的 60s 后台轮询。本机实测 `CodexUsageBar` 桌面空闲 CPU 由 `14.0%～15.2%` 降至 **`1.9%～3.5%`**（降幅约 **75%～87%**）。
- **7 天个人签名无线自动续签可达预检**：`scripts/renew_signing.py` 新增 `--preflight-devices` 在线可达预检（设备离线跳过耗时构建），支持优先 USB、未插线时探测同局域网 CoreDevice Wi-Fi 自动续签回退。

### 验证与升级说明

`CodeCompanion-v4.8.0-universal.dmg`（16,238,371 字节，SHA-256 `67a80644863ded2ba5360a6e2c011b328459a037dd4b07a3b98f9e4b0480c4f4`）

本包使用个人开发签名，未经 Apple 公证。应用内自动安装要求通过公证检查，请手动安装本包。

支持 Apple 芯片及 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。核对文件大小和 SHA-256 后，退出旧版，打开 DMG，将「码伴」拖到「应用程序」并替换旧版。包内含 iPad 工作台资源与 33 张 3D 桌宠精灵资源，不含移动端源码。

五项本地回归全部通过（Mac `check.sh` 与双屏灵动岛交互 `test_notch.sh` 单测、共享 Swift 测试 132 项、iOS 与 watchOS 双模拟器构建、Python 后端与看板测试 325 项、公开文件检查 86 项）。已验证通用 DMG、主程序与小组件的双架构（`arm64` + `x86_64`）、严格签名、零本机路径隐私门禁、五项 iPad 看板资源与零移动源码；本机 Mac 客户端与后台服务已完成升级与实机低占用复核。本轮未单独实测付费公证线上自动替换。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.8.0/CodeCompanion-v4.8.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

## 码伴 4.7（v4.7.0）· 2026-12-26 · 小更新正式版 · 第 40 次迭代

相比 [v4.6.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.6.0)（[主页提交 ae231eb](https://github.com/keeencra/codex-quota-watch-plus/commit/ae231ebfa8b10b8605386d96d66658a46e94eda4)），本次新增兼容的 iPad 工作台六套统一皮肤可视化选择器与四端（Mac / iPad / iPhone / Apple Watch）双向同步、双轮连续官方重置跨波次识别与同屏并列预告、固定 `:8790` `.local` 本机名 IPv6/IPv4 双栈配对二维码及单模型缓存溯源徽章，并修复 iPad 主屏幕图标（WebClip）每次打开需重新配对、单时间戳核销吞掉次日第二轮重置预告、iPad 顶栏按钮误锁极暗外观及 Mac Kimi 后台轮询断链停更等问题，按小更新升次版本。

### 新增内容

- **iPad 工作台六套统一皮肤可视化选择与四端（Mac / iPad / iPhone / Apple Watch）双向 LWW 同步**。iPad 看板设置面板新增 2×3 六款官方皮肤色卡网格（`码伴经典`、`黑曜石`、`摩卡丝绒`、`北欧极光`、`复古暖炭`、`纸墨晨光`）与「与其他端同步皮肤」开关（默认开启），顶栏 `☾/☀` 按钮升级为一键轮换六套皮肤；`:8790` 独立常驻看板与 Mac 内置看板同步新增 `X-Board-Token` 严格鉴权的 `POST /api/theme` 接口（`<= 1024B` 枚举与有限时间戳校验），切换皮肤后即时写回 `theme.json` 并唤醒 `selected.sock` 触发 Mac 灵动岛横条与 4 款桌面小组件毫秒级重绘，同时与 iPhone、Apple Watch 共用同一时间戳（LWW）同步链路双向互改；极暗护眼模式拆分为独立覆盖开关，不再锁死跨端同步皮肤。
- **双轮连续官方重置跨波次识别与全端同屏并列预告**。当官方连续发布当日与次日两轮额度重置时，iPad 工作台、Mac 灵动岛工作台、iPhone、Apple Watch 与桌面/表盘小组件按波次独立核销：在 24 小时内已有本机核实到账且仍存在下一轮未核销预告时，全端按北京时间同屏高亮提示 **「今日重置已到账 · 明日 HH:mm 前还有一次重置」**（桌面小组件与手表表盘紧凑位显示「今日已到账 · 明日 HH:mm 前再重置」，保持 `active` 高亮并自动点亮新波次未读提醒），iPad 详情页未来预告文案统一规范为 `预计 北京时间 MM-dd HH:mm 前`。
- **固定 `:8790` `.local` 双栈配对二维码、过重置点自动强刷与单模型缓存溯源**。Mac「设置 → 通用 → iPad 工作台」在检测到本机 `:8790` 独立看板在线时，直接展示固定 `:8790` 配对二维码与一键复制链接（默认优先采用稳定的 `<本机名>.local` 域名，保留局域网数字 IP 切换开关）；`:8790` 独立看板默认升级为 `AF_INET6`（`IPV6_V6ONLY=0`）IPv6 + IPv4 双栈监听，路由器 DHCP 换 IP 或有线/Wi-Fi 切换均无需重配对。iPad 看板在线时对单模型陈旧快照展示 `缓存 MM-DD HH:mm` 徽章，任一额度窗口跨过重置时间进入「等待更新」时按 30 秒节流自动发起 `/api/board?force=1` 唤醒 Mac 后台静默采样；离线回退缓存时在底栏直接提示当前失联主机地址。

v4.7.0 · 原生视图离屏渲染，使用虚构演示数据。

![iPad 工作台 2×3 六套统一皮肤色卡选择器与 Mac / iPad / iPhone / Apple Watch 四端双向 LWW 同步](docs/assets/v4.7.0-ipad-themes-and-four-end-sync.png)

### Bug 修复

- **修复 iPad 添加到主屏幕（WebClip）或后台划掉重开后每次都要重新配对的问题**。当用户在 Safari 扫码配对后通过「分享 → 添加到主屏幕」生成独立桌面图标（或处于 Safari 无痕浏览 / iPadOS 15.8 后台划掉重开）时，此前前端首次加载瞬间即调用 `history.replaceState` 剥离 URL 中的 `#token=` 片段且 `manifest.json` 写死 `"start_url": "/"`，导致生成的桌面图标起始地址丢失令牌（而 iPadOS 独立 WebClip 与 Safari 存储完全隔离，再次拿相机扫码只会跳回 Safari），同时手动配对框此前不识别整段配对链接（粘贴完整 URL 会触发 `401` 清空令牌）。现已移除 `manifest.json` 写死的 `start_url`，在已配对态保留只读 `#token=` 片段（`#fragment` 不随 HTTP 请求或 Referer 外发），使新添加的主屏幕图标直接固化令牌永久免重复扫码；同时新增 `localStorage` + 1 年期同源 `SameSite=Strict` Cookie + `IndexedDB` 三重本地持久化兜底，并支持在配对框直接粘贴整段配对链接自动提取令牌。
- **修复双日连续两轮官方重置场景下本机首轮采样时间晚于次轮推文导致明日重置预告被误核销吞掉的问题**。当今日首轮重置已生效、但本机轮询核实额度恢复（`0% → 100%`）的采样时刻比官方发布的明日第二轮重置推文晚数十秒时，此前各端与推送服务仅按单时间戳 `recovered.at >= reset.at` 判定，误将尚未发生的明日第二轮重置一并标为已核销，界面仅显示 `重置已到账 · 本机已核实` 并抑制了次轮 Bark / ntfy 推送，且 iPad 总览底部预告胶囊单行截断长文本。现已引入跨波次核销判别（计划重置时间距最近恢复 `> 12 小时`，或存在前序公开重置且仅发生过单波恢复时不误核销下一轮预告），恢复次轮 Bark / ntfy 时效性通知，并在全端同屏并列输出「今日重置已到账 · 明日 HH:mm 前还有一次重置」，同时放开 iPad 总览预告胶囊自适应完整换行。
- **修复 Mac 端 Kimi 后台额度轮询在防休眠长跑期间提前毫秒触发早退断链的问题**。在 Mac 长期不进入休眠（如开启 Smart Awake 防休眠护航、不触发系统唤醒事件）期间，此前 `KimiSubscriptionSession` 仅靠单次 `Timer(repeats: false)` 自驱且严格要求 `Date() >= nextRead`，一旦计时器提前毫秒级触发或系统时钟微调即直接早退且不再重挂下一次 Timer，加之主循环周期刷新与手动刷新未调用 Kimi 会话，造成 Kimi 额度读数长时间停更。现已放宽到期容差并在未到期早退时自动重设 Timer，新增 42s/45s 离屏 WebKit 超时看门狗与 WebContent 进程崩溃自愈，并将 Kimi 纳入主循环周期刷新、手动刷新与不抢焦点的 `codexusagebar://background-refresh` 看板静默强刷链路。
- **修复 iPad 看板顶栏外观按钮在多端同步皮肤激活时点击一次即锁死极暗模式的问题**。此前当多端同步主题（如「复古暖炭」）生效时，点击 iPad 顶栏 `☾` 按钮会强制写入 `night` 并关闭跨端同步，导致界面只能停留在单一极暗外观；现改为顺次轮换六套官方皮肤并同步多端，启动时自动解除旧版误锁状态。

之前（v4.6.0 单时间戳核销吞掉明日第二轮重置预告、数字 IP 漂移与 WebClip 剥离 `#token` 导致反复重配对、Kimi 单次 Timer 早退停更） → 之后（v4.7.0 跨波次同屏预告今日已到账与明日重置时间、固定 `:8790` `.local` 双栈与主屏幕令牌固化永久免重配、Kimi 轮询看门狗自愈）。v4.7.0 原生离屏渲染，使用虚构演示数据。

![双轮连续官方重置跨波次识别前后对比，以及 iPad、Mac 与 iPhone / Apple Watch / 小组件同屏并列展示](docs/assets/v4.7.0-dual-wave-reset-forecast.png)

![Mac 设置固定 8790 .local 双栈配对码、iPad 主屏幕图标令牌固化三重持久化与 Kimi 后台轮询自愈](docs/assets/v4.7.0-ipad-local-pairing-and-kimi-healing.png)

### 改进

- `scripts/run-ipad-board.sh` 终端提示默认优先输出 `<本机名>.local:8790` 稳定配对链接，同时列出当前局域网数字 IP 备用；同步更新 Mac 内置「iPad 工作台」离线连接教程中的主屏幕免重配对与六套皮肤双向同步说明。

### 验证与升级说明

`CodeCompanion-v4.7.0-universal.dmg`（11,898,299 字节，SHA-256 `02352d90ecf4e3c9556f84baffd22187e9b062da7582dc5e7d6f648b54de89f3`）

本包使用个人开发签名，未经 Apple 公证。应用内自动安装要求通过公证检查，请手动安装本包。

支持 Apple 芯片及 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。核对文件大小和 SHA-256 后，退出旧版，打开 DMG，将「码伴」拖到「应用程序」并替换旧版。包内含 iPad 工作台资源，不含移动端源码。

五项本地回归全部通过（Mac 检查与双屏灵动岛交互单测、共享 Swift 测试 129 项、iOS 与 watchOS 双模拟器构建、Python 后端与看板测试 308 项、公开文件检查 78 项）。已验证通用 DMG、主程序与小组件的双架构（`arm64` + `x86_64`）、严格签名及五项 iPad 看板资源；本机 Mac、`8790` 双栈看板、物理 iPhone（含桌面与锁屏小组件）与物理 Apple Watch（含表盘组件）已完成更新与实测核验。在 iPad 上用 Safari 重新扫描一次 `.local:8790` 二维码并重新添加到主屏幕替换旧数字 IP 图标后，即可获得永久免重复配对与路由器换 IP 不断联体验。本轮未单独实测付费公证线上自动替换。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.7.0/CodeCompanion-v4.7.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

## 码伴 4.6（v4.6.0）· 2026-12-23 · 小更新正式版 · 第 39 次迭代

相比 [v4.5.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.5.0)（[主页提交 3d6d492](https://github.com/keeencra/codex-quota-watch-plus/commit/3d6d4922077abeb15ae4b1e2b1c1e38145c22d3d)），本次适配 Kimi 官方月度与 5 小时双周期及 30 天续航估算，将 Mac、iPhone、Apple Watch 与桌面/表盘小组件统一升级为「外环短周期 + 内环长周期」同构双环，补齐 Apple Watch 首页智能选模建议、Mac 状态内存/磁盘/网络与 iPhone Codex 今日 Token 三列分项卡片，统一 iPad 工作台看板四模型横向胶囊格排版与常驻重置卡/重置预告位，并修复 iPhone 浅色主题卡片白字发虚、Kimi 残留失效 7 天占位、Mac 跨标签页顶栏任务状态隐藏及 iPadOS 15.8 Safari 圆环重叠等问题，按小更新升次版本。

### 新增内容

- **Kimi 月度重置/30 天续航适配与全端「外环短周期 + 内环长周期」同构双环**。自动采集 Kimi 主站按订单日刷新的月度重置时间（兼容同源会员接口与 DOM 回退，严格排除短周期与年费到期日干扰），联动智能选模建议、低余量预警、月度 `距重置` 倒计时与 30 天周期线性续航估算。当 Kimi 官方未返回 7 天窗口时，Mac 灵动岛横条、iPhone 与 Apple Watch 应用卡片、「所有额度」组件、圆形锁屏/表盘（`.accessoryCircular`）及中/大号桌面小组件统一绘制 **「外环 Code 5 小时 + 内环 主站月度总额」双环**；双窗口 Codex（Mac 灵动岛、手机/手表首页与圆形组件）及 Mac Antigravity 中/大号小组件同步升级为 `5 小时 + 7 天` 双环（单窗口套餐自动保持单环）。
- **Apple Watch 首页高密度升级与「Mac 状态」扩展**。手表首页接入紧凑型「智能选模建议」卡片（点击直达推荐模型详情），顶栏右上角改显全局同步或缓存时间；首页 Codex、Kimi、Antigravity 三张概览卡首屏同时展示 `5 小时` 剩余百分比、套餐标识与双窗口重置时间，DeepSeek 首页显示真实采集时间，「运行中 / 待审批」改为左右并排双列微卡片；手表「Mac 状态」内存条补齐 `GB` 用量读数并新增「磁盘 / 网络」状态卡，7 日每日 Token 趋势图新增 `今日 / 峰值` 紧凑读数。
- **iPhone Codex 详情卡片栈统一、今日 Token 分项与快捷生态美化**。iPhone 首页「AI 额度」标题行新增最近同步时间与离线缓存胶囊；Codex 详情页重构为与其余三模型一致的圆角描边卡片栈，并在「今日用量」新增 `输入 / 输出 / 缓存` 三列分项胶囊与今日 24 小时分布节奏条；锁屏实时活动灵动岛展开态补齐右侧状态胶囊，Siri / 快捷指令额度卡片新增主题色微双环与 `5h` 读数。
- **iPad 工作台看板四模型统一横向胶囊格与常驻重置卡/重置预告位**。iPad 看板补齐 Kimi「月度总额」高亮格、重置日期、跳秒倒计时与 30 天续航估算；全部四张总览卡与详情页统一为「左 `1:1` 固定圆环 + 右侧文字」横向圆角胶囊格，Codex 与 Antigravity 卡片底部及 Codex 详情页左侧新增常驻「重置卡」「重置预告」展示位。

v4.6.0 · 原生视图离屏渲染，使用虚构演示数据。

![Mac 灵动岛横条三枚同构双环、Kimi 与 Antigravity 中号双环小组件及手表/锁屏同心双环组件](docs/assets/v4.6.0-dual-rings-ribbon-and-widgets.png)

### Bug 修复

- **修复 iPhone 首页 Codex 卡片在浅色主题下文字发白难以辨认的问题**。当界面风格切换为「纸墨晨光（Flexoki）」或系统浅色模式下的「码伴经典」时，此前 `PhoneQuotaCard` 硬编码了暗色环境（`.colorScheme == .dark`），导致在浅色卡片底板上绘制浅白色主文字、对比度严重不足。现已移除硬编码暗色环境，改用主题色板标准前景与次级色，六套深浅主题下均清晰可读。
- **修复 Kimi 官方取消 7 天窗口后各端残留「7 天 · 官网未提供」空槽位及锁屏/小号组件信息缺失**。Kimi 官方调整订阅限额结构不再下发 `ratelimitCode7d` 后，此前 Mac 工作台、小组件与手机/手表详情页仍固定渲染 `7 天 · 官网未提供` 与虚线空环，且 iPhone 锁屏矩形组件空置第三行、小号组件缺少重置时间。现已改为按实际返回窗口动态展示（旧套餐仍返回 `code7d` 时自动兼容），并补齐 iPhone 锁屏矩形「`月` + `5h`」双行与小号底部重置时间。
- **修复 Mac 工作台切换模型标签页时顶栏全局任务状态消失、折叠审批弹窗固定跳转 Codex 及 7 日图表底部数字挤压的问题**。此前切换到 Antigravity、Kimi 或 DeepSeek 标签页时，工作台顶栏右侧的「运行中 / 需要你」全局状态指示被隐藏；折叠审批弹窗底部按钮固定写死「查看 Codex 额度」；7 日每日 Token 柱状图底部第三层完整整数在窄列内缩成极小字号造成视觉杂乱。现已在全部四个 AI 标签页顶栏保持全局任务状态可见，审批弹窗按钮按待处理事项所属模型动态显示并跳转，柱状图精简为清晰的「柱顶紧凑读数 + 底部日期」（完整数值保留无障碍朗读）。
- **修复 iPadOS 15.8 Safari 下额度圆环在弹性布局压缩时与右侧文字重叠的问题**。此前部分总览格圆环未锁定 `1:1` 固定宽高与 `flex: none`，在旧版 Safari 窄列下会发生横向挤压重叠；现已统一锁定圆环几何尺寸，在物理 iPad Air 2（iPadOS 15.8）实机核验排版稳定。

之前（v4.5.0 iPhone 浅色主题硬编码暗色环境）浅色纸底绘制浅白字对比度不足 → 之后（v4.6.0）改用主题标准墨色前景并升级 `5h + 7d` 双环（同图展示 Codex 详情卡片栈今日 Token 三列分项与 Apple Watch 首页高密度布局）。v4.6.0 原生离屏渲染，使用虚构演示数据。

![iPhone 浅色主题修复前后对比、Codex 详情卡片栈与今日 Token 分项、Apple Watch 首页高密度与 Mac 状态扩展](docs/assets/v4.6.0-mobile-light-theme-and-watch-density.png)

### 改进

- Mac 工作台 Kimi 已登录视图将「本月总额度」与「Code · 5 小时」整合为紧凑双格卡片（节省约 `92pt` 垂直高度），并将 Codex 页底部刷新频率卡片压缩为单行状态条，使任务动态与 7 日 Token 趋势图在首屏更完整露出。
- Mac Codex 中/大号桌面小组件的 5 小时短窗口补齐 `距重置` 倒计时；清理 Mac 设置与桌面/手机小组件描述中残留的过时「7 天限额」字样，并更新移动端 Antigravity 状态页的主题背景与边沿推送说明。

![Mac Kimi 紧凑双窗与 30 天续航、跨标签顶栏任务状态及 iPad 四模型横向胶囊格看板](docs/assets/v4.6.0-kimi-workspace-and-ipad-board.png)

### 验证与升级说明

`CodeCompanion-v4.6.0-universal.dmg`（11,834,519 字节，SHA-256 `e6efcec316acad7d145c73b50ac398dc06a28a90c8c989d25ae91cd937b8645d`）

本包使用个人开发签名，未经 Apple 公证。应用内自动安装要求通过公证检查，请手动安装本包。

支持 Apple 芯片及 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。核对文件大小和 SHA-256 后，退出旧版，打开 DMG，将「码伴」拖到「应用程序」并替换旧版。包内含 iPad 工作台资源，不含移动端源码。

五项本地回归全部通过（Mac 检查与双屏灵动岛交互单测、共享 Swift 测试 129 项、iOS 与 watchOS 双模拟器构建、Python 后端与看板测试 304 项、公开文件检查 76+ 项）。已验证通用 DMG、主程序与小组件的双架构（`arm64` + `x86_64`）、严格签名及五项 iPad 看板资源；本机 Mac、物理 iPhone（含桌面与锁屏小组件）、物理 Apple Watch（含表盘组件）及物理 iPad Air 2 看板已完成真机验证。本轮未单独实测付费公证线上自动替换。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.6.0/CodeCompanion-v4.6.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

## 码伴 4.5（v4.5.0）· 2026-12-22 · 小更新正式版 · 第 38 次迭代

相比 [v4.4.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.4.0)（[主页提交 4353ae8](https://github.com/keeencra/codex-quota-watch-plus/commit/4353ae8dcdbda743825d155f38b6755af51ecd15)），本次新增兼容的 AI 任务智能防休眠护航（Mac 与手机/手表联动）、临期余量智能选模建议与六套主题零隐私 7 日开发战报分享卡、Mac 全局快捷键与悬浮桌宠监工省电态、图形化远程推送中心与离线服务一键拉起，以及 Siri / 快捷指令 / 控制中心与 Claude Code 本地自动适配，并修复移动端小组件与手表表盘单色/着色渲染模式进度条不可辨认及安装版续签脚本路径解析问题，按小更新升次版本。

### 新增内容

- **AI 任务智能防休眠护航（Smart Awake · Mac 与手机/手表远程联动）**。检测到活跃或待确认 AI 任务时，自动通过系统 `IOPMAssertion` 阻止 Mac 空闲休眠断联（可选同时保持显示器常亮）；全部任务结束后空闲满 3 分钟，或 MacBook 未插电源且电量 `<= 20%` 时自动释放护航；支持 30 / 45 / 60 / 120 分钟定时护航模式，并可在 iPhone 与 Apple Watch「Mac 状态」页远程查看和切换。
- **临期余量智能选模建议条与六套主题零隐私「7 日 AI 开发战报」分享卡**。Mac 展开工作台、iPad 看板总览与 iPhone 首页新增智能选模建议，优先提示 12 小时内即将重置且剩余 `>= 40%` 的高余量窗口防止清零浪费（自动跳过同服务其他窗口已耗尽的受限情况），其次在窗口 `<= 15%` 时推荐余量充足的备选模型（可在设置中关闭）。Mac（`1440×880` 2x Retina 换肤预览窗）与 iPhone 支持按 6 套跨端主题离线生成并一键复制或导出零隐私脱敏的 7 日 AI 开发战报 PNG（仅含模型名称、聚合 Token 占比与日期刻度，不含项目名、文件路径、会话标题与账号标识）。
- **Mac 全局键盘快捷键与悬浮桌宠「AI 监工伴随态」**。基于系统原生 `RegisterEventHotKey`（无需辅助功能或输入监控权限）提供可自定义全局快捷键，支持在全屏自动隐藏状态下随时呼出或收起灵动岛工作台（默认 `⌃⌥M`，收起后恢复全屏隐藏）及一键前置当前待确认 AI 客户端窗口（默认 `⌃⌥↩`）。悬浮桌宠新增活跃任务 `⏱ MM:SS` 实时计时微胶囊、任务完成 3.5 秒提示气泡与右键「专注防休眠护航 45 分钟」快捷开关。
- **Mac 图形化远程推送中心、离线服务一键拉起与 `<48h` 自动后台续签**。「设置 → AI 额度」新增免命令行推送配置面板，支持校验并按 `0600` 权限保存 Bark 推送地址/Key（界面仅显示末尾 4 位掩码）、一键生成 128 位随机 ntfy 订阅主题、一键发送测试推送，以及图形化开关「提醒附带项目目录短名」「长任务完成提醒附带会话标题」。配套服务自检面板支持对已安装但离线的本机服务（`8787` / `8788` / `8790`）一键调用 `launchctl kickstart` 拉起，并在移动设备个人签名剩余不足 48 小时且已启用自动续签时按 6 小时冷却后台静默尝试续签。
- **Siri / 快捷指令 / 操作按钮 / iOS 18+ 控制中心控件与多 AI 跨端扩展**。iPhone 接入 `AppIntents`、`AppShortcutsProvider` 与 iOS 18+ 控制中心一键刷新控件（`ControlWidget`），支持通过 Siri 语音或操作按钮直接弹出 AI 额度概览卡片、查询待审批任务或远程切换 Mac 防休眠。新增 Claude Code（`~/.claude/projects`）近 7 天按 `message.id` 流式去重的每日 token、活跃/工具权限等待状态与 Bark / ntfy 边沿提醒自动适配（本机未安装时全端自动隐藏零打扰），扩展识别 Kimi CLI `wire.jsonl` 会话状态，并为 DeepSeek Harness 待确认/提问提供手机与手表任务详情脱敏只读摘要；Mac 与 iPhone 的 Kimi 中号、大号小组件补齐 `距重置` 倒计时，Mac 工作台与 iPad 看板补齐 Antigravity / Kimi 7 天续航估算及 iPad 低余量徽章，Mac 四模型标签页全面支持动态展示本端任务卡片并点击唤醒客户端。

v4.5.0 · 原生视图离屏渲染，使用虚构演示数据。

![临期余量智能选模建议条与六套主题零隐私 7 日 AI 开发战报分享卡](docs/assets/v4.5.0-advisor-and-weekly-digest.png)

![AI 任务智能防休眠护航（Mac 与手机/手表联动）、图形化远程推送中心与离线服务自愈](docs/assets/v4.5.0-smart-awake-and-push-center.png)

### Bug 修复

- **iPhone 5 款小组件与 Apple Watch 表盘组件在单色/着色渲染模式下进度条恢复清晰可辨**。当 iOS 桌面处于着色/透明模式、待机显示（StandBy）或 watchOS 单色表盘进入非全彩渲染模式（`widgetRenderingMode != .fullColor`）时，此前移动端小组件与表盘组件的进度底轨及内层卡片底板仍使用不透明色（`alpha = 1.0`），导致已填充进度与未用轨道在系统单色映射下叠成同色块、0% 圆环残留圆头亮斑。现已按系统渲染模式切换 `22%` 半透明轨道与 `10%` 半透明卡片底板，为已填充进度启用 `.widgetAccentable()` 系统强调着色，并在 `0%` 时跳过圆弧与圆点绘制；全彩模式配色保持不变。
- **修复 `~/Applications` 安装版点击「立即检查并续签」找不到续签脚本及悬浮桌宠顶部胶囊点击盲区**。从「应用程序」目录启动的 Mac 客户端默认工作目录为 `/`，此前点击健康面板「立即检查并续签」时相对路径 `scripts/renew_signing.py` 失效导致无法执行；现改为优先从续签配置文件及安装器自动写入的 `0600` 路径指针解析真实脚本位置。同时修复悬浮桌宠头顶状态/计时胶囊超出角色主体框上半部分时被 `hitTest` 忽略导致点击无响应的问题。

之前（v4.4.0 移动端非全彩模式）不透明轨道与进度填充叠成同色块 → 之后（v4.5.0）切换 22% 半透明轨道与强调着色、0% 零残影（同图展示全局快捷键、桌宠监工省电引擎、Siri/控制中心及 Kimi 小组件新增距重置倒计时）。v4.5.0 原生离屏渲染，使用虚构演示数据。

![全局快捷键、桌宠监工省电引擎、Siri 快捷生态、移动端单色组件修复前后对比与 Kimi 距重置倒计时](docs/assets/v4.5.0-pet-supervisor-shortcuts-and-widgets.png)

### 改进

- 悬浮桌宠底层重构为按需帧率省电引擎：踢击、悬停、拖拽与气泡弹出期运行 `60fps`，常规空闲呼吸降为 `12fps`，开启系统「减少动画」时静态停表（仅在显示活跃任务计时胶囊时按 `1fps` 刷新秒数），隐藏面板或显示器休眠期间降至 `0fps` 完全停止重绘。
- 公开预告服务（`8789`）新增已验证版本信号 6 小时软缓存、本机回环代理可选支持与冷启动回退信号文件，避免瞬时连接 `api.github.com` 超时期间丢失客户端更新提示头；离屏画廊脚本输出目录隔离至 `macos/build/gallery/`，避免覆盖已归档历史配图。

### 验证与升级说明

`CodeCompanion-v4.5.0-universal.dmg`（11,758,148 字节，SHA-256 `79a2cffe878987aceb74fbbde7868f194d61d7e8c860ac177400226e080d02f1`）

本包使用个人开发签名，未经 Apple 公证。应用内自动安装要求通过公证检查，请手动安装本包。

支持 Apple 芯片及 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。核对文件大小和 SHA-256 后，退出旧版，打开 DMG，将「码伴」拖到「应用程序」并替换旧版。包内含 iPad 工作台资源，不含移动端源码。

五项本地回归全部通过（Mac 检查与灵动岛单测、共享 Swift 测试 127 项、iOS 与 watchOS 双模拟器构建、Python 后端测试 304 项、公开文件检查 76 项）。已验证通用 DMG、主程序与小组件的双架构（`arm64` + `x86_64`）、严格签名及五项 iPad 看板资源；本机 Mac、物理 iPhone（含桌面与控制中心小组件）与物理 Apple Watch（含表盘组件）已完成真机覆盖安装验证。本轮未单独实测实体 iPad Air 2 刷新与付费公证线上自动替换。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.5.0/CodeCompanion-v4.5.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

## 码伴 4.4（v4.4.0）· 2026-12-21 · 小更新正式版 · 第 37 次迭代

相比 [v4.3.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.3.0)（[主页提交 88f661e](https://github.com/keeencra/codex-quota-watch-plus/commit/88f661ef55940fd4ca6378708da849a34f5ad149)），本次新增兼容的四模型低余量与多 AI 状态边沿提醒、手机与手表四模型近 7 天每日 token 及多模型续航估算、配套服务与 7 天个人签名自检面板、只读待确认摘要与 Antigravity 小组件距重置倒计时，并修复桌面小组件在单色/着色模式下进度条全白不可辨认的问题，按小更新升次版本。

### 新增内容

- **四模型低余量主动预警、多 AI 状态边沿提醒与一键唤起客户端**。Mac「设置 → AI 额度」新增「额度预警与多端提醒」，支持 Codex、Antigravity、Kimi 窗口低余量分级提醒（可选 `20% / 15% / 10%` 预警线加 `5%` 紧急线）以及可选 DeepSeek 余额提醒线（`¥5 / $1` 至 `¥50 / $10`），同一重置或充值周期内去重提醒一次，已配置 Bark 或 ntfy 时可同步推送到手机与手表。Antigravity、DeepSeek Harness、Kimi 新增防刷屏状态边沿提醒（仅在进入等待确认或持续运行满 60 秒后结束时推送一次，支持按模型独立开关，Antigravity 提取脱敏单层工作目录短名）。点击 Mac 灵动岛「需要你」待处理条目、折叠态审批提示窗或悬浮桌宠头顶「待处理 ›」胶囊，可一键唤醒并前置对应 AI 客户端窗口。
- **手机与手表补齐四款 AI 近 7 天每日 token 与多模型续航估算，小组件新增 Antigravity 距重置倒计时**。iPhone 与 Apple Watch 现同步显示 Codex、Antigravity、Kimi、DeepSeek 的「近 7 天 · 每日 token」柱状图与七日合计；7 天窗口预计用尽时间（续航估算）从 Codex 扩展至 Antigravity 与 Kimi Code；Mac 与 iPhone 的 Antigravity 中号、大号小组件各窗口重置时间右侧新增 `距重置 X天Y小时 / X小时内` 倒计时。
- **配套服务与 7 天个人签名健康自检面板、到期前 24 小时提醒及双 iPad 看板协同**。Mac「设置 → 通用 → 手机与手表」顶部新增自检面板，集中显示局域网加密同步、iPad 工作台看板、`8787` 本机任务服务、`8788` 远程 HTTPS 网关、远程通知通道，以及 iPhone 与 Apple Watch 7 天个人签名剩余天数和临期一键续签入口，并在个人签名剩余不足 24 小时发送一次 Bark 时效性（`timeSensitive`）或 ntfy 高优先级提醒。Mac 内置 iPad 看板自动识别 `8790` 独立看板共存状态并提示共享只读令牌关系。
- **Codex 文件变更与结构化选择题脱敏只读安全摘要**。在保持原生文件变更审批与结构化选择题绝不进入远程放行队列的前提下，手机与手表任务详情新增脱敏只读摘要（仅保留单层文件名或题目与选项标题，提示回到 Mac 审阅确认，任务继续或结束后自动清理）。

v4.4.0 · 原生视图离屏渲染，使用虚构演示数据。

![设置 → AI 额度预警、分来源提醒、配套服务与签名健康自检及一键唤起客户端](docs/assets/v4.4.0-settings-alerts-and-health.png)

![手机与手表四款 AI 近 7 天每日 token、Antigravity 与 Kimi 续航估算及脱敏只读待确认摘要](docs/assets/v4.4.0-mobile-runway-and-prompt.png)

### Bug 修复

- **桌面小组件在单色/褪色/透明玻璃或着色模式下进度条恢复清晰可辨**。当桌面小组件处于非全彩渲染模式（WidgetKit `.vibrant` / `.accented`）时，系统依据透明通道而非 RGB 亮度绘制前景；此前自定义主题的轨道色及大号 DeepSeek 内层卡片底板均为不透明色（`alpha = 1.0`），导致已填充进度与未用轨道在单色渲染下全部叠成纯白，无法区分 Codex 分段条及 Kimi、Antigravity 圆环与线性进度条的剩余比例。现已按系统渲染模式切换 `22%` 半透明轨道与 `10%` 半透明内层底板，为已填充进度启用系统强调着色，并在 `0%` 时跳过进度弧与前景胶囊绘制；全彩模式配色保持不变。

之前（v4.3.0）不透明轨道在单色模式下与已用进度混成纯白 → 之后（v4.4.0）切换 22% 半透明轨道与强调着色，剩余比例清晰可辨（左侧同时展示 Antigravity 中号、大号小组件新增距重置倒计时）。v4.4.0 原生离屏渲染，使用虚构演示数据。

![Antigravity 距重置倒计时与桌面小组件单色渲染模式修复前后对比](docs/assets/v4.4.0-widgets-countdown-monochrome.png)

### 改进

- Mac 构建、单测与离屏渲染脚本在默认 CommandLineTools 缺少新版 `SwiftUIMacros` 时自动回退至 Xcode `macosx` SDK；打包脚本 `build_dmg.py` 新增 `--preflight-json` 零敏感信息公证就绪度自检输出。

### 验证与升级说明

`CodeCompanion-v4.4.0-universal.dmg`（11,299,412 字节，SHA-256 `b7542be76f1ba0d794c5728227b09696942050e8fe7449e8969100c7003b0873`）

本包使用个人开发签名，未经 Apple 公证。应用内自动安装要求通过公证检查，请手动安装本包。

支持 Apple 芯片及 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。核对文件大小和 SHA-256 后，退出旧版，打开 DMG，将「码伴」拖到「应用程序」并替换旧版。包内含 iPad 工作台资源，不含移动端源码。

五项本地回归全部通过（Mac 检查与灵动岛单测、共享 Swift 测试 125 项、Python 后端测试 299 项、公开文件检查 72 项）。已验证通用 DMG、主程序与小组件的双架构（`arm64` + `x86_64`）、严格签名及五项 iPad 看板资源；本机 Mac、物理 iPhone（含桌面小组件）与物理 Apple Watch（含手表小组件）已完成真机覆盖安装验证。本轮未单独实测实体 iPad Air 2 刷新与付费公证线上自动替换。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.4.0/CodeCompanion-v4.4.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

## 码伴 4.3（v4.3.0）· 2026-12-15 · 小更新正式版 · 第 36 次迭代

相比 [v4.2.1](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.2.1)（[主页提交 e22e2a3](https://github.com/keeencra/codex-quota-watch-plus/commit/e22e2a317bf71770c4833dd0b29937f6f49e7313)），本次新增兼容的 Mac 自动更新选项，并调整局部图标、修复显示问题，按小更新升次版本。

### 新增内容

在 Mac「设置 → 关于」中，自动检查默认开启，自动安装默认关闭。打开「发现新版本后自动下载并安装更新」，码伴会在发现新版后下载，校验 SHA-256、签名和公证，通过后安装并重启。也可从「设置 → 通用」切换自动更新。

v4.3.0 · Mac 原生离屏渲染，使用虚构演示数据。

![设置 → 关于，默认开启自动检查、关闭自动安装](docs/assets/v4.3.0-auto-update-settings.png)

### Bug 修复

- 灵动岛里，Antigravity 标志原先偏离双环中心，现已调整绘制位置，使标志居中。
- MacBook 或无线外设有电量读数时，横条原先可能因缺少进度值而画不出相应电量。现在圆环按剩余百分比绘制。

### 改进

- CPU、GPU 和内存改用 270° 开口仪表。设备电量改用 360° 圆环，剩余 15% 及以下显示琥珀色，10% 及以下显示红色。
- Mac 唤醒时会检查是否到了更新检查时间。开启自动安装会同时开启自动检查，关闭自动检查也会关闭自动安装。一次运行中，同一版本和摘要自动安装失败后不再反复尝试，可手动点「检查更新」重试。

![三种主题下的 Antigravity 双环、性能仪表与电量环及四倍特写](docs/assets/v4.3.0-ribbon-icons.png)

### 验证与升级说明

`CodeCompanion-v4.3.0-universal.dmg`（11,022,200 字节，SHA-256 `341181de9cc4fc8ac16a2c6411b0bca77ebd96d96f9623d4aac73d8b5e50c88b`）

本包使用个人开发签名，未经 Apple 公证。应用内安装要求通过公证检查，请手动安装本包。

支持 Apple 芯片及 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。核对文件大小和 SHA-256 后，退出旧版，打开 DMG，将「码伴」拖到「应用程序」并替换旧版。包内含 iPad 工作台资源，不含移动端源码。

五项本地回归通过，含 Swift 122 项和 Python 44 项。已验证 DMG、主程序与小组件的双架构、严格签名及五项 iPad 资源。自动安装触发经过离线测试，未验证线上下载、替换和重启全流程。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.3.0/CodeCompanion-v4.3.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

## 码伴 4.2.1（v4.2.1）· 2026-12-14 · 小更新正式版 · 第 35 次迭代

相比 [v4.2.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.2.0)（[上一版主页提交 a603bdc](https://github.com/keeencra/codex-quota-watch-plus/commit/a603bdcc22508bf247b27b90be9befb5ba226aa7)），本次扩展兼容功能并修复显示问题，按小更新发布，版本号由所有者指定为 `4.2.1`。

### 新增内容

- **Mac 内置 iPad 工作台和离线连接教程**。在「设置 → 通用 → iPad 工作台」开启看板，同一可信 Wi-Fi 下用 iPad 相机扫码，在 Safari 打开即可导入令牌。也可查看局域网地址、复制配对链接、本机预览或重置令牌。离线教程分为准备、连接、主屏幕与常亮、安全与排查四页。

  Mac 随包提供基于 NWListener 的局域网只读服务和完整网页资源，无需另装 Python 或运行脚本。端口占用时自动换端口，独立令牌文件权限为 `0600`。看板仅展示任务状态与计数，隐藏标题、项目名、路径和私人设备名。

- **六套主题在 Mac、iPhone 和 Apple Watch 双向同步**。参考 Obsidian 社区的经典配色，可选码伴经典、黑曜石（Obsidian）、摩卡丝绒（Catppuccin Mocha）、北欧极光（Nord）、复古暖炭（Gruvbox）和纸墨晨光（Flexoki Paper）。

  主题覆盖 Mac 灵动岛横条与材质、展开工作台、设置和 4 款桌面小组件，iPhone 主 App、5 款桌面或锁屏小组件与锁屏实时活动，以及 Apple Watch 主 App、表盘复杂功能和智能叠放。iPad 看板跟随显示。离线修改先在本机生效，重连自动补传，冲突时以时间戳较新的选择为准（LWW）。

- **四款 AI 统一展示近 7 天每日 token 和合计**。Mac 展开工作台和 iPad 看板均可查看 Codex、Antigravity、Kimi、DeepSeek 的「近 7 天 · 每日 token」柱状图。Antigravity 从本地 `transcript.jsonl`、Kimi 从本地 `wire.jsonl` 的 `usage.record` 汇总每日增量。各图独立刻度，DeepSeek 仅统计本机工具记录。

### Bug 修复

- **Codex 单窗口套餐在 Mac 灵动岛横条恢复额度圆环**。此前只有存在 5 小时窗口才绘制外圈，导致仅有 7 天窗口的套餐（如 `prolite`）看不到圆环。现在缺少 5 小时窗口时按主窗口剩余比例绘制，与 Antigravity、Kimi 的显示方式一致。

### 改进

此前需要单独启动看板服务 → 现在可在 Mac 设置中开启并扫码连接。四个用量页面统一了日期、每日读数和七日合计的位置。

v4.2.1 Mac 原生视图离屏渲染，使用虚构演示数据。

![设置 → 通用中的 iPad 工作台与离线教程](docs/assets/v4.2.1-ipad-settings-guide.png)

![六套主题原生色卡](docs/assets/v4.2.1-themes-showcase.png)

![黑曜石主题下四款 AI 的每日用量与七日合计](docs/assets/v4.2.1-daily-tokens-4models.png)

### 验证与升级说明

Mac 检查、122 项 Swift 测试、44 项 Python 测试与公开文件检查通过。DMG 已校验并只读挂载，主程序与组件均含 arm64 和 x86_64，严格验签通过。包内含 5 个 iPad 看板资源，无 MobileSource.zip。本轮未实测三端双向同步或实体 iPad。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.2.1/CodeCompanion-v4.2.1-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) · `CodeCompanion-v4.2.1-universal.dmg`（11,009,631 字节，SHA-256 `5cf61e1517cff34941327ba839804f7098bdf4aec68b51ab379a361fb69da202`）

支持 Apple 芯片和 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。先核对文件大小和 SHA-256，退出旧版，打开 DMG，将「码伴」拖入「应用程序」，升级时替换旧版。此包使用个人开发签名，未经 Apple 公证。若首次启动被拦截，请确认下载来源与校验值后，在「系统设置 → 隐私与安全性」中选择「仍要打开」。

本包只提供 Mac 通用二进制客户端，不含移动端源码或安装包。跨端同步需配合支持主题同步的 iPhone 和 Apple Watch 版本。使用 iPad 时保持 Mac 唤醒并运行码伴，配对链接请勿外传。

## 码伴 4.2（v4.2.0）· 2026-12-14 · 小更新正式版 · 第 34 次迭代

相比 [v4.1.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.1.0)（主页提交 [d700229](https://github.com/keeencra/codex-quota-watch-plus/commit/d700229cc62eea2e8869416fcb6b6b6e40eb5c1d)），本次增加兼容的局域网看板并修复额度核实问题，按小更新升次版本。公开渠道继续仅发行纯二进制 Mac 双架构通用安装包（[`CodeCompanion-v4.2.0-universal.dmg`](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.2.0/CodeCompanion-v4.2.0-universal.dmg) · [夸克网盘高速分流](https://pan.quark.cn/s/0ecb55591729)，`9,592,417` 字节，SHA-256 `e0814001a6619b4c4a52488c07328dde3d9340cb1763496370ade3fdfb04bb59`）。

#### 新增内容

- **iPad 码伴灵动岛工作台**。同一可信局域网内，用 iPadOS 15.8 及以上的 Safari 或局域网浏览器打开独立看板，可添加到主屏幕。顶部胶囊常驻显示北京时间、吉祥物、四款 AI 的额度或余额、运行状态和 Mac 性能摘要。
- 总览可切换到 AI 额度、系统性能、AI 动态或专注时钟。额度页并排显示窗口余量、四栏重置预报与用量趋势。AI 动态只显示状态和计数，不能审批或操作任务。

看板需另行运行只读服务（默认端口 8790），使用独立令牌配对。看板不传任务标题、项目名、路径、自定义设备名或电量。Mac 安装包不含看板服务、iPhone 或 Apple Watch 安装包。

v4.2.0 看板页面由 WebKit 离屏渲染，1024 × 768，全部为虚构演示数据。

![码伴 4.2 iPad 总览与悬浮胶囊，演示数据](docs/assets/v4.2.0-ipad-overview.png)

![码伴 4.2 iPad Codex 双窗口、四栏重置预报与分时用量，演示数据](docs/assets/v4.2.0-ipad-workspace.png)

#### Bug 修复

- **Mac 漏记 Codex 额度恢复**。重置时 Mac 休眠、应用未运行或原有余量较高时，连续采样可能看不到余量跳变，导致仍显示「近 7 天未检测到本机额度恢复」。现在若近 7 天有公开重置动态、周额度剩余至少 90%，且新周期起点符合该动态的时间条件，Mac 会补记尚未核实的恢复。超过 1 小时的记录静默补入。

#### 改进

- Mac、iPhone 和 Apple Watch 的「官方公开动态」在发帖时间外补充计划重置时间。带计划时间的预告显示「预计 北京时间 MM-dd HH:mm」，过点后显示「原定 北京时间 MM-dd HH:mm（已过点）」。原文有截止或约数含义时保留「前」或「约」。实际恢复请看「本机到账核实」。

#### 验证与升级说明

Mac 检查通过，Swift 测试 118 项、看板测试 24 项通过，JavaScript 与 Bash 语法检查通过。通用 DMG 已校验并只读挂载，应用验签通过，版本 4.2.0，包含 arm64 和 x86_64，无 MobileSource.zip。未验证实体 iPad 或旧版客户端更新。

`CodeCompanion-v4.2.0-universal.dmg` · `9,592,417` 字节 · SHA-256 `e0814001a6619b4c4a52488c07328dde3d9340cb1763496370ade3fdfb04bb59`

主程序支持 macOS 13 及以上，桌面小组件需 macOS 14 及以上。核对文件大小和 SHA-256 后打开 DMG，将「码伴」拖入「应用程序」。升级前退出旧版，再替换应用。此包采用个人开发签名，未获 Apple 公证，系统可能阻止首次打开。

## 码伴 4.1（v4.1.0）· 2026-12-12 · 小更新正式版 · 第 33 次迭代

上一公开版本为 [v4.0.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.0.0)。本次为兼容功能与问题修复汇总（按版本规则升次版本）：新增多端 AI 窗口吸附桌宠、强化三端重置与预告时效性提醒、全端统一按北京时间显示重置预告、客户端更新推送直接展示新增内容与 Bug 修复；同步修复 Codex 自动续费误报到期、iPhone 小组件 App Group 失配、非公历日期选择器及过期/已到账重置预告滞留问题。公开渠道继续仅发行纯二进制 Mac 双架构通用安装包（[`CodeCompanion-v4.1.0-universal.dmg`](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.1.0/CodeCompanion-v4.1.0-universal.dmg) · [夸克网盘高速分流](https://pan.quark.cn/s/0ecb55591729)，`9,586,943` 字节，SHA-256 `12bc7b8457d71cfec465852bf25da1c9c1b3b5e010a56af00b873a98ac624e3d`）。

#### 新增内容

- **多 AI 客户端窗口吸附桌宠**：Mac 端新增透明无边框悬浮伴随桌宠，支持在 **Codex、Antigravity、Kimi、DeepSeek Harness** 四个桌面客户端间自由切换或自动跟随，各端独立记忆相对停靠锚点并支持分屏遮挡检测、边缘磁吸、5 套 3D 踢屁股互动表情及独立「桌宠」设置页与右键菜单切换。
- **三端重置与预告强提醒**：Mac 重置预告、官方已重置、本机恢复及重置卡到账系统通知补充默认提示音（含前台展示），灵动岛横条新增 Antigravity `· 重置预告` / `· 已恢复` 角标；iPhone / Apple Watch 推送链路升级为时效性提醒（Bark `timeSensitive` 可穿透专注模式，ntfy `priority: 4`），正文明确标注北京时间。
- **全端重置预告固定按北京时间显示**：Mac、iPhone、Apple Watch 与各端小组件/表盘统一按北京时间（UTC+8）格式化重置预告并显式标注「北京时间」，消除太平洋时间/UTC 歧义。
- **客户端更新推送展示更新明细**：客户端系统更新通知与「关于」更新卡片现直接解析并展示本次正式版的「新增内容」与「Bug 修复」摘要。

以下为 v4.1.0 原生视图离屏渲染，使用演示数据：

<img src="docs/assets/v4.1.0-pet-expressions.png" width="640" alt="v4.1.0 多 AI 客户端窗口吸附桌宠 5 套 3D 互动表情，原生资源离屏渲染">

<img src="docs/assets/v4.1.0-mac-pet-settings.png" width="440" alt="v4.1.0 原生桌宠设置页离屏渲染，展示四端切换、开关与快捷停靠"> <img src="docs/assets/v4.1.0-mac-about-update.png" width="440" alt="v4.1.0 原生关于页更新明细卡片离屏渲染，展示新增内容与 Bug 修复摘要">

#### Bug 修复

- **Codex 自动续费后误报「订阅已到期」**：此前 OpenAI OAuth 刷新不更新旧 `id_token` JWT 中的到期字段；现接入实时 `subscriptions` 接口按账号作用域缓存查询，接口不可用且付费额度正常时抑制旧 JWT 误报，并补齐局域网 `/watch` 透传。
- **iPhone 桌面小组件显示「等待 Mac 同步额度」**：此前共享模型中 `AppConstants.appGroupID` 与后台刷新任务 ID 硬编码为模板值导致小组件与主 App 容器失配；现动态读取 `Info.plist` 或按签名 Bundle ID 推导并核验实际 App Group 容器权限。
- **非公历系统区域下订阅到期日选择器显示异常**：在波斯历等非公历系统区域下显式锁定公历（Gregorian），确保订阅到期日选择与展示一致。
- **过期重置预告与已到账后仍滞留显示「重置预告 / 待核实」**：预告发布后本机已核实额度恢复时，全端立即收口为「重置已到账 · 本机已核实」（小组件/表盘转为非活跃状态不再橙色高亮占屏）；未核实但已过约定时间仅保留 2 小时宽限期，超时自动回退暂无预告，Mac 横条在过期后立即隐藏 `· 重置预告` 角标；同步修复本地验收版 Codex 核实停摆、增强官方全局清零回满识别并过滤后端过期预告推送。

#### 改进

- **三端统一发布与本地落地规范**：明确正式版本统一同步 GitHub、夸克网盘、爱发电三端，且每次客户端推送更新均明确写明新增内容与 Bug 修复。

#### 验证与升级说明

- 本轮已完成 `bash macos/scripts/check.sh`（69 项公开文件检查、全套 Mac 单元测试、0 告警双架构构建与签名/App Group 校验）、`118` 项共享 Swift 测试、`261` 项 Python 后端回归测试，以及本机 Mac、物理 iPhone 与物理 Apple Watch 真机覆盖安装验证；零源码通用 DMG 通过签名、时间戳、`hdiutil verify` 与只读挂载核验。
- 老用户升级无需手动迁移配置，直接拖入 `/Applications` 覆盖或在「设置 → 关于」点击「更新并重启」即可；首次打开若遇独立开发者签名提示，在「系统设置 → 隐私与安全性」点击「仍要打开」或执行 `xattr -cr "/Applications/码伴.app"`。

## 码伴 4.0（v4.0.0）· 2026-12-10 · 大更新正式版 · 第 32 次迭代

上一公开版本为 [v3.11.0](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.11.0)。本次正式命名为 **码伴 4.0** 并升级主版本：从安装、更新到日常监测的核心使用流程均收敛至开箱即用的 Mac 双架构通用客户端，并将额度监测、公开重置预报、桌面组件与只读任务态势扩展为 **Codex、Antigravity、Kimi、DeepSeek 四模型体系**。本版本起公开渠道仅发行编译后的 Mac 通用二进制安装包（[`CodeCompanion-v4.0.0-universal.dmg`](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.0.0/CodeCompanion-v4.0.0-universal.dmg) · [夸克网盘高速分流](https://pan.quark.cn/s/0ecb55591729)，`8,767,333` 字节，SHA-256 `bd4f3cc08338e5a424c39ed026665e553e09b592fdefffd7ba7311b8ce412b99`），不再公开上传 4.0 客户端及后端源码。以下汇总相对 `v3.11.0` 的全部变化并保留开发阶段演示图。

### 相对 v3.11.0 变更汇总

#### 新增内容

- **Mac 通用安装包与正式版安全升级**：提供 Apple 芯片与 Intel 双架构通用 DMG（主程序支持 macOS 13 起、桌面小组件 macOS 14 起）；内置 GitHub 正式版版本信号轮询、SHA-256 与 Developer ID／Apple 公证校验、原子换包及主线程回执超时自动回滚。
- **Mac 内置移动端部署、分步教程与加密配对**：「设置 → 通用」内置 iPhone 与 Apple Watch 有线部署、签名到期前 47 小时提醒与可选接线自动续签、五页离线部署教程、局域网一次性加密配对及 HTTPS 远程配对（默认只读，续聊与审批可分别授权和随时撤销）。
- **四模型跨端额度、排序同步与订阅到期提醒**：在 Codex 与 DeepSeek 基础上新增 Kimi（主站会员档位、月总额度与 Kimi Code 5h／7d 双窗口）与 Antigravity（CLI `statusLine` 只读桥接、5 分钟无感保活刷新、Gemini 与第三方模型 5h／7d 四窗口、套餐档位配置）；Mac 常驻模块顺序经 `quota_order` 自动同步至 iPhone 与 Apple Watch；三端展示 Codex、Antigravity、Kimi 订阅到期日（跨年自动显示 `yyyy-MM-dd`）并提供 7 天／3 天／1 天／刚到期去重提醒，新增 Kimi／Antigravity 近 7 天使用趋势与 DeepSeek Harness 真实日用 token 统计。
- **Codex 与 Antigravity 多账号公开重置预报**：客户端默认通过独立只读公开入口订阅 Codex（Tibo 及 OpenAI 官方补充账号）与 Antigravity（Varun Mohan 等 4 个官方账号，`r.jina.ai` 主通道加 `syndication` 兜底）重置与发卡动态；Mac、iPhone 与 Apple Watch 统一采用「重置预告、官方公开动态（真实作者原帖直达）、本机到账核实、最近采样」四栏视图，个人额度恢复与重置卡到账仅由本机连续读数核实。
- **多端小组件与表盘复杂功能扩展**：Mac 桌面扩展为 Codex、Antigravity、Kimi、DeepSeek 四款独立三尺寸小组件；iPhone 扩展为「码伴 · 所有额度」（含 Antigravity Gemini 与 `AG三方` 第三方模型双环）及四款单模型共 5 款桌面／锁屏小组件；Apple Watch 新增 Antigravity 矩形与圆形表盘复杂功能，并在四端组件同步显示活跃重置预告与订阅到期标签。
- **多 AI 只读工作台与灵动岛交互增强**：零凭据只读汇入 Antigravity、DeepSeek Harness（`turnBoundary`／`approvalState`／`userQuestions`）与 Kimi 桌面端（`running-turns`）实时运行与待确认状态，统一驱动三端收件箱来源徽章及灵动岛码伴吉祥物表情与主题色光环；灵动岛支持左右停靠竖向侧栏、右键「快速打开 AI 客户端」及「关于 → 支持作者」离线赞赏码与爱发电入口。

#### Bug 修复

- **符号链接目录更新误回滚**：安装路径包含符号链接（如 `/tmp` 与 `/private/tmp`）时，新版健康启动仍因路径字符串不等被误判回滚；规范化真实路径并同时校验进程号、版本号与主线程回执后，直接目录与别名目录均正常保留新版。
- **移动源码包缺少许可证文件**：随 Mac 应用打包的 `MobileSource.zip` 解压后缺少根目录许可证与来源说明；打包与构建校验现同步强制核对外层应用与移动源码包内的四份许可与来源文档。
- **大体量历史会话导致手机 `/watch` 刷新超时**：本机 `~/.codex/sessions` 累积数 GB 历史文件时，每次 `/watch` 全量解析耗时约 20 秒触发 iPhone 请求超时并回退旧缓存；改为跳过早于今日的文件、字节流预过滤加 `(path, ino, mtime_ns, size, today_date)` 内存缓存与 `.jsonl` 尾部增量续读，冷读降至约 1.6 秒、热读降至约 9 毫秒。
- **Antigravity 额度停留在旧缓存与 `1970-01-01` 重置时间**：`agy` 启动阶段空 `conversation_id` 的有效额度事件此前被采集器拒收，且未开启对话时不刷新；放宽有效额度入库条件并加入 5 分钟无感只读保活同步，同时将未开始计时的纪元零值窗口统一显示为「首次使用后开始计时」。
- **公开预告轮询间隔触发 503 与上游 429 断流**：多账号错峰睡眠超过 90 秒曾导致 `8789 /public/v1/antigravity-notices` 周期性返回 `503`，且 `syndication.twitter.com` 限流导致公开采样停滞；补充 45 秒轻量导出心跳并切换 `r.jina.ai` 主通道（校验作者白名单与 Snowflake 时间戳）后恢复持续 `200`。
- **小组件裁剪、网络抖动闪烁与换号残留**：修复 Mac 大号 Antigravity 小组件在 4 窗口加长套餐名下裁剪头尾、手表端长模型后缀截断、重启后局域网配对端口与密钥不一致断连、双窗口账号在移动端只显示单条额度，以及 Codex／Kimi 切换或退出账号后残留旧缓存和 DeepSeek 网络抖动导致横条余额闪烁消失的问题。

#### 改进

- **隐私与统计最小化**：移除客户端统计开关与安装标记上报，旧统计接口返回 `404`；公共服务仅对码伴通用 User-Agent 的成功查询按分钟汇总总次数，不记录设备或用户标识，作者本机自动走 `127.0.0.1:8789` 回环不计入外部查询。
- **工作台与视觉一致性**：Mac 悬浮面板与设置改为顶部直达导航，Antigravity（2×2）与 Kimi（1×2）采用紧凑圆环网格并将重置预报置于 7 日趋势上方；精简 `Google One AI`／`Google AI` 等冗长套餐前缀；移动端四模型切换器统一画框与主题柔光底板；手表连接凭据迁入系统钥匙串；Mac 与 iOS／watchOS 全工程清理 Swift 编译弃用告警至零告警。

#### 验证与升级说明

- **本轮实测范围**：全仓敏感模式扫描、`257` 项 Python 后端测试、`116` 项共享 Swift 测试、`macos/scripts/check.sh`、`test_notch.sh`（多屏、四边停靠、审批与吉祥物状态机）、`CodexNotices.swift` 全部零告警通过；本机 6 项常驻服务与公网 HTTPS 安全边界（公开接口 `200`、私人接口 `401/404`、鉴权头访问公共服务 `403`、探测过程外部统计增量 `0`）核验通过；最新双架构通用验收 DMG 只读挂载验签、包内 `MobileSource.zip`（75 个文件）独立解压无签名编译四端 Target（0 告警）、沙盒空白首装／断网／恢复重连（Codex 与 Antigravity 双预告去重一致、个人记录为 0）及 `ReleaseInstaller` 截断包／错摘要／开发签名拦截与四场景崩溃卡死自动回滚全部通过。物理 iPhone 与 Apple Watch 已在此前开发阶段完成真机有线签装与配对同步核验。
- **已知边界与待办**：当前验收 DMG 为本地开发签名（Gatekeeper 公开发行评估按预期拒绝）；正式公开分发仍需配置 `Developer ID Application` 证书与 Apple 公证凭据（`build_dmg.py --preflight`）、在从未安装过码伴的独立 Mac（含 Intel 或最低系统版本）验证首装体验，并在恢复 GitHub 同步后验证正式 Release 的客户端在线升级闭环。Antigravity、DeepSeek Harness 与 Kimi 桌面端任务接入均为本机零凭据只读状态观测，远程续聊与逐项审批回传仍仅限已授权的 Codex 会话。
- **升级与首次打开说明**：公开分发包为纯二进制双架构 `CodeCompanion-v4.0.0-universal.dmg`（不含任何客户端或移动端源码）。由于当前安装包采用独立开发者签名、尚未接入 Apple 付费公证，其他 Mac 拖入 `/Applications` 后首次打开若提示「无法验证开发者」，可在「系统设置 → 隐私与安全性」底部点击「仍要打开」，或执行 `xattr -cr "/Applications/码伴.app"` 放行。老用户无需手动迁移历史配置，桌面原混合小组件自动保留为 Codex 小组件，其余模型小组件可按需添加。

### 配对权限、账号缓存与升级恢复

- 新装 Mac 客户端通过独立 HTTPS 入口接收 Codex 重置与发卡动态。正式版更新提醒由 GitHub 公开发行和通用安装包共同决定。公开预告源中断时仍可检查版本。私人网关只服务配对设备，旧主令牌入口默认关闭。
- 手机和手表默认只读。Mac 可分别授权续聊、逐项审批。手表连接凭据迁入钥匙串。
- Codex 额度与重置卡按成员和工作区隔离。登录变更后丢弃旧查询和无法确认归属的缓存。Kimi 重新登录时清除旧读数。
- 客户端更新等待新版主线程确认启动，失败时恢复旧程序，成功后保留上个版本。
- 修复从带符号链接的安装目录更新时，新版本成功启动仍可能被回滚的问题。启动核验现在识别同一目录的两种写法，同时核对进程、版本和主线程回执。本机临时应用已验证正常启动、提前退出和主线程卡住三种结果。

### 服务统计与发行预检

2026-12-07，客户端自愿上报安装标记 → 公共服务按分钟汇总成功查询。Mac 删除旧标记和统计开关。作者 Mac 直接读取本机预告服务。作者插件从显示的统计起点开始计算外部在线台数估值和三个时间段的外部查询次数。下图为作者插件的原生离屏渲染，使用演示数据。

<img src="docs/assets/v4.0.0-external-statistics.png" width="380" alt="作者插件显示外部在线台数估值和近 24 小时、7 天、30 天的成功查询次数">

正式版打包前检查 Developer ID Application 和 Apple 公证凭据。主程序、小组件和镜像校验发行签名与安全时间戳，Apple 接受公证后再附加票据并验证 Gatekeeper。

### 在 Mac 部署手机和手表

修复随 Mac 附带的移动工程解压后缺少许可证及来源说明的问题。打包时同时核对外层应用和移动源码包中的四份文件；从修订版镜像解出的工程已在本机编译出 iPhone、手表和两端的小组件。

2026-12-06，下载工程、修改标识并手动编译 → 在「设置 → 通用 → 有线部署与续签」选择自己的 Xcode 团队、iPhone 和可选的 Apple Watch。按已确认的安装回执安排到期提醒。用户可单独启用接线后自动续签。

下图为 v4.0.0 在 Mac 上首次打开部署窗口的实拍。

<img src="docs/assets/v4.0.0-mac-install.png" width="560" alt="有线部署窗口提供团队、设备、小组件和自动续签选项">

2026-12-06，部署窗口的一段简要提示 → 「通用 → 手机与手表」和「有线部署与续签」均可打开分步教程。可离线查阅安装、局域网配对、外网访问和续签步骤。另有 Mac 服务、HTTPS 网关、续聊和审批的在线配置文档。

下图为 v4.0.0 教程原生视图在 Mac 上的离屏渲染。

<img src="docs/assets/v4.0.0-mobile-guide.png" width="560" alt="部署教程的外网访问页说明 HTTPS 网关、手机连接设置和任务操作授权">

手动输入外网地址和令牌 → Mac 设置验证本机 HTTPS 网关后生成一次性远程配对码。手机扫码后将连接同步给手表。可在同一页面撤销这对设备的权限。上图为早期教程，下图为 v4.0.0 新版教程在 Mac 上的原生离屏渲染。[远程配对与使用](docs/enhancements.md)

<img src="docs/assets/v4.0.0-remote-pairing.png" width="560" alt="远程配对教程说明 Mac 验证网关、手机扫码、手表同步和撤销授权">

### Mac 拖放安装包

2026-12-06，从源码安装 → 打开通用 DMG，把「码伴」拖入「应用程序」。安装包内含灵动岛和桌面小组件。修正主程序最低系统版本随构建机变化的问题，主程序和小组件分别以 macOS 13 和 14 为编译目标。下图为 v3.12.0 开发版在 Mac 上挂载后的 Finder 实拍。当前仅供本地验收。

<img src="docs/assets/v3.12.0-dev-dmg.jpg" width="480" alt="码伴开发版安装窗口，左侧是码伴应用，右侧是应用程序文件夹">

### 首次启动、客户端更新和局域网配对

2026-12-06，首次安装后手动配置预告、下载源码更新 → 启动即可读取公开重置与发卡预告，个人额度恢复和重置卡到账由本机核实。允许系统通知后可接收预告和新版本提醒。

v4.0.0 本地验收中修正了源码版也可能触发更新提示的问题。每日检查 → 通过预告服务同步 GitHub 发布信号，由客户端核实最新正式版及通用 DMG 附件。每个版本最多提醒一次。点击「更新并重启」时重新核实发布状态，已撤回或变更的附件会停止安装。

下图为 v4.0.0 在 Mac 上首次安装的实拍。GitHub 当时的最新正式版只提供源码。

<img src="docs/assets/v4.0.0-github-releases.png" width="560" alt="关于页已启用 GitHub 正式版更新提醒，显示暂无可安装的 Mac 更新">

「通用 → 手机与手表 → 开启配对」生成三分钟有效的一次性二维码。新版手机扫码后将配置同步给已关联的新版手表。局域网加密通道提供额度、预告和 Mac 状态。修复重启后端口与密钥不一致导致的断连，以及双窗口账号在移动端只显示一条额度的问题。

下图为 v3.12.0 开发版在 Mac 上的首次启动界面和更新提示。第二张使用虚构版本号 v3.12.999 演示「更新并重启」。

<img src="docs/assets/v3.12.0-dev-first-launch.png" width="480" alt="首装通用设置提供开启配对、通知设置和更新设置">
<img src="docs/assets/v3.12.0-dev-update-preview.png" width="480" alt="模拟新版到达时关于页显示版本号和更新并重启按钮">

### 三端 Kimi 会员档位和双环额度

2026-12-06，Kimi 额度仅在 Mac 展示 → 配对的 iPhone 和 Apple Watch 首页及额度详情也能查看。薄荷色外环表示 Code 5 小时剩余，蓝色内环表示 7 天剩余，旁边的数字是主站月剩余。点开查看精确读数和重置时间。Mac、手机和手表随采样显示官网可识别的会员档位。额度用尽、窗口未提供和缓存分别用红点、虚线和灰环表示。

下图为 v3.12 开发版手机详情卡在 iOS 模拟器的原生离屏渲染，使用演示数据。

<img src="docs/assets/v3.12.0-dev-kimi-mobile.png" width="315" alt="Kimi Moderato 演示账号月剩余 81.75%，5 小时外环剩余 73%，7 天内环剩余 41%">

### 安装后自动接收 Codex 预告

2026-12-06，用户自行运行采样器 → 本地开发版启动后自动读取重置与发卡预告。公开接口仅返回帖子编号、事件类型和时间。个人恢复和重置卡到账由本机单独核实。灵动岛展示未读提醒，可按需允许系统通知。以下是 v3.12 开发版使用演示数据的原生离屏渲染。

<img src="docs/assets/v3.12.0-dev-reset_planned.png" width="140" alt="Codex 剩余百分比旁显示重置预告">
<img src="docs/assets/v3.12.0-dev-card_planned.png" width="140" alt="Codex 剩余百分比旁显示发卡预告">

### Mac 小组件可按模型单独添加

2026-12-06，Codex 和 DeepSeek 共用一张卡片 → Codex、Kimi、DeepSeek 各提供小、中、大号。原组件自动沿用为 Codex，另两款可按需添加。各模型独立标注同步时间和缓存。点按可打开对应的额度页。以下是 v3.12 开发版中号组件的原生离屏渲染，使用演示数据。

<img src="docs/assets/v3.12.0-dev-widget-codex.png" width="300" alt="Codex 周额度、5 小时剩余额度环及重置卡">
<img src="docs/assets/v3.12.0-dev-widget-kimi.png" width="300" alt="Kimi 主站月额度与 Code 的 5 小时、7 天限额">
<img src="docs/assets/v3.12.0-dev-widget-deepseek.png" width="300" alt="DeepSeek 人民币和美元的可用、充值与赠送余额">

### Mac 灵动岛精简额度显示

Codex 图标下的周额度横线 → 居中的 GPT 图标和周剩余百分比。有 5 小时窗口时，图标外环显示该窗口的剩余比例。Kimi 图标旁的「月 82%」简化为「82%」，双环分别显示 5 小时和 7 天剩余。下图使用 v3.12 开发版原生离屏渲染的演示数据。

<img src="docs/assets/v3.12.0-dev-codex-week.png" width="180" alt="Codex 只有周额度时显示居中的 GPT 图标和 73%，Kimi 双环旁显示 82%">

<img src="docs/assets/v3.12.0-dev-plus-ring.png" width="200" alt="Codex 的五小时单环与 Kimi 双环并排显示">

### Mac 新增 Kimi 主站会员与 Kimi Code 额度

2026-12-06，Mac 的 AI 额度从 Codex、DeepSeek 两页扩展为三页。可在「设置 → AI 额度 → 连接 Kimi」登录主站。码伴每约 3 分钟自动同步会员月总额度。灵动岛横条显示剩余百分比，展开可查看已用、剩余和最近同步时间。查询失败时标记缓存并自动重试，登录失效时提示重新连接。

本地开发版早期的 Kimi 图标在横条上渲染成黄色方块，现改用官网原色图标。主站月额度下方新增 Kimi Code 的 5 小时与 7 天限额，分别显示已用、剩余、进度条和重置时间。设置页同步显示两个窗口。

调整横条顺序后，额度页原先仍按固定顺序显示模型。现在各屏标签会立即跟随手动排序，保留选中模型和滚动位置。Kimi 横条采用双环加月剩余百分比。5 小时额度由内环移到薄荷色外环，7 天额度移到蓝色内环。详情页与语音朗读同步标明对应关系。下图为 v3.12 开发版的原生离屏渲染，使用演示数据。

<img src="docs/assets/v3.12.0-dev-kimi-rings.png" width="140" alt="Kimi 外环显示 5 小时剩余量，内环显示 7 天剩余量，右侧显示月剩余比例">

<img src="docs/assets/v3.12.0-dev-kimi-code.png" width="320" alt="调整前的固定标签顺序，Kimi 在第三位">
<img src="docs/assets/v3.12.0-dev-quota-order.png" width="320" alt="调整后 Kimi 跟随常驻模块顺序移动到第二位，详情显示月、5 小时和 7 天额度">

v3.12 本地开发版，Mac 原生界面，使用演示数据。

### 界面改进

2026-12-06，Mac 悬浮页从两侧翻页改为顶部直达，当前页用绿金短线标记。设置分类从侧栏移至顶部。性能页将三列仪表排成三行，便于对照当前值、趋势、峰值和逐核负载。横条上的系统图标下方显示负载刻度。

<img src="docs/assets/v3.12.0-dev-brand-performance.png" width="548" alt="Mac 顶部三个分类和三行系统性能仪表">
<img src="docs/assets/v3.12.0-dev-brand-settings.png" width="548" alt="Mac 设置顶部分类、五种材质和码伴表情">

v3.12 开发版。性能图为 Mac 原生视图，使用虚构读数和进程。设置为实机截图，预览百分比为示例。

三端额度和设备电量从连续圆环改为码伴图标中的分段圆弧。普通额度使用薄荷绿和三段金色刻度，低额度和缓存使用独立提示色。手机首页突出深蓝色 Codex 卡片，手表表盘组件保留横条。桌面和手机小组件同步采用新的深蓝底色、金色重置卡与圆角刻度。

<img src="docs/assets/v3.12.0-dev-brand-phone.png" width="230" alt="浅色 iPhone 首页中的深蓝额度卡与重置卡">
<img src="docs/assets/v3.12.0-dev-brand-watch.png" width="186" alt="Apple Watch 的模型切换和十四段额度环">
<img src="docs/assets/v3.12.0-dev-brand-widget.png" width="340" alt="账户总览小组件的横向刻度、余额和重置卡">

v3.12 开发版，手机和手表为模拟器截图，小组件为原生视图离屏渲染，均使用虚构数据。

### 新增内容

2026-12-06，iPhone 和 Apple Watch 原先从首页分别打开额度和余额，现在两张卡直达同一个「AI 额度」页，可切换 Codex 和 DeepSeek。手表的今日用量、小时分布和输入输出统计移入 Codex 页。未配置 DeepSeek 时只显示 Codex。

<img src="docs/assets/v3.12.0-dev-phone-models.png" width="256" alt="iPhone 的 Codex 页显示额度、重置卡和今日用量">
<img src="docs/assets/v3.12.0-dev-watch-models.png" width="196" alt="Apple Watch 的 DeepSeek 页顶部可切回 Codex">

本次视觉改版前的模型页，iPhone 与 Apple Watch 模拟器截图，使用虚构账户数据。[手机页面](ios-watch/Sources/iPhoneApp/ContentView.swift) · [手表页面](ios-watch/Sources/WatchApp/WatchContentView.swift)

2026-12-06，Mac 灵动岛的 AI 额度由按信息类型分页改为「Codex」和「DeepSeek」。Codex 集中显示剩余额度、重置时间、预计用尽、距重置、重置预告、卡片到期时间和任务。DeepSeek 优先显示人民币余额，并列出各币种的充值和赠送金额。两页各自显示近 7 天的用量图和精确数值。点按横条上的模型图标即可进入对应页。

<img src="docs/assets/v3.12.0-dev-mac-codex.png" width="368" alt="Codex 额度、两张重置卡的到期时间和每日用量">
<img src="docs/assets/v3.12.0-dev-mac-deepseek.png" width="368" alt="DeepSeek 人民币与美元余额及每日用量">

本次视觉改版前的模型页，Mac 原生视图离屏渲染，使用虚构数据。

吉祥物在「随任务」模式下运行时圆环旋转，收到本轮完成事件时跳跃庆祝 2 秒，收到出错事件时轻摇并显示红色表情 4 秒。随后按最新任务状态显示。待审批会打断临时表情，解除后直接恢复当前状态。

<img src="docs/assets/v3.12.0-dev-mac-mascot-tasks.gif" width="360" alt="运行中的转圈、完成庆祝和审批打断出错表情">

v3.12 开发版 Mac 原生横条录屏，三个放大视图使用隔离数据。

2026-12-05，Mac「关于」新增正式版检查、可选每日检查、源码下载与本地诊断导出。灵动岛的「关于码伴」直接打开这页。

通用页移除「高级」折叠栏，悬停延迟和减少动画可直接调整。吉祥物换成码伴标志，有待审批时显示可点按的数量角标。

2026-12-06，Mac「关于 → 支持作者」可直接查看原微信、支付宝收款码，或点击「爱发电」在默认浏览器打开码伴创作者主页。码伴所有功能免费，赞赏自愿。移除开发版感谢墙、昵称申请、到账核对和名单同步，同时下线对应的公开接口。[爱发电主页](https://afdian.com/a/codecompanion)

灵动岛吉祥物由深色方底改成透明圆环。表情可随任务切换，也可在「外观」固定为原标志、微笑、眨眼或专注。待审批时优先显示金色提醒表情，结束后恢复所选模式。

<img src="docs/assets/v3.12.0-dev-mac-mascot.png" width="300" alt="改动前带方底的标志与模拟审批角标">
<img src="docs/assets/v3.12.0-dev-mac-faces.png" width="500" alt="透明圆环和五种表情在深浅背景下的效果">

v3.12 开发版前后对比，使用 Mac 原生视图离屏绘制。[表情绘制源码](macos/Sources/Host/MascotFace.swift)

静态表情增加了眨眼、待审批圆环呼吸和可中断的渐变。快速切换时，下一段从当前显示状态接续。数字角标的位置与亮度在呼吸期间保持稳定。开启「减少动画」或隐藏横条时暂停动效。

<img src="docs/assets/v3.12.0-dev-mac-mascot-motion.gif" width="360" alt="微笑眨眼、连续切换表情和两条待审批时的圆环呼吸">

v3.12 开发版 Mac 原生横条录屏，三个状态放大并排演示，审批为隔离数据。[动画源码](macos/Sources/Host/MascotView.swift)

Mac 实机截图，左为本地更新前，右为 v3.12.0 开发版。此前需打开发布记录自行核对，现在可在「关于」比较本机与最新正式版。[界面源码](macos/Sources/Host/AboutSettings.swift)

<img src="docs/assets/v3.12.0-dev-mac-about-before.png" width="360" alt="更新前的关于页和发布记录入口"> <img src="docs/assets/v3.12.0-dev-mac-about.png" width="360" alt="开发版的版本检查、诊断与支持作者卡片">

### Bug 修复

通过 Mac 手动部署时，若手表连接超时，使用同一份签名包重试一次。持续超时会提示检查设备距离、解锁和 Wi-Fi。

手机首次在局域网扫码时会等待本地网络授权。局域网或远程配对成功后，立即同步连接给手表并返回首页，额度单独刷新。修复蜂窝网络下额度查询超时导致手机停留在配对页的问题。Mac 的有线部署窗口用公历显示签名到期日，并从系统通知中心读回提前 47 小时的提醒时间。

部分已连接的 Magic Keyboard 在蓝牙报告里缺少电量，码伴一直显示「未上报电量」。现在通过设备地址匹配 macOS 输入设备的电量读数，并用于灵动岛、常驻横条和移动端同步。键盘改名也能匹配。

<img src="docs/assets/v3.12.0-dev-hid-before.png" width="400" alt="补读前，键盘显示未上报电量">
<img src="docs/assets/v3.12.0-dev-hid-after.png" width="400" alt="补读后，同一键盘显示百分比和绿色分段圆环">

v3.12 本地开发版，Mac 原生视图离屏渲染。之前 → 之后，同一组虚构设备数据分别模拟仅有蓝牙报告和补读输入设备电量。[读取与匹配](macos/Sources/Host/MacMetrics.swift) · [视图](macos/main.swift)

接口或缓存缺少可用张数时，先前会显示 0 张。现在隐藏该项，只有明确返回零时才显示 0 张。

系统性能页的「可用」内存条原先按已用容量填充。现在横条和可用容量读数一致，主进度条显示内存使用率。

### 改进

「Mac 状态」的 CPU、GPU 和内存指示器从静态分段条改为渐变填充，沿用 Mac 的过渡曲线，进场 0.56 秒，采样更新 0.85 秒。三端现在都使用横向分段刻度。切到后台、手表进入低亮度模式或开启「减少动态效果」时静态显示。

<img src="docs/assets/v3.12.0-dev-phone-meters.gif" width="368" alt="iPhone 上的三根负载柱随采样平滑升降">
<img src="docs/assets/v3.12.0-dev-watch-meters.gif" width="196" alt="Apple Watch 上的三条横向指示器随采样平滑伸缩">

本次视觉改版前，两端模拟器的性能区域录屏，使用虚构读数。[性能页源码](ios-watch/Sources/Shared/MacStatus.swift)

旁白可朗读卡数和到期时间。仅有部分日期时注明「已知最早到期」，没有日期时注明「到期时间未知」。缓存或已到期的记录会标明状态。

2026-12-06，系统性能页原先在采样时直接跳到新值。现在 CPU、GPU、内存负载柱、逐核灯、容量条和进程排行条会平滑过渡。收到新值时从屏幕上的当前位置接续。收起、切走或开启「减少动画」时停止。

<img src="docs/assets/v3.12.0-dev-mac-performance-motion.gif" width="548" alt="负载上升和回落时，逐核灯、负载柱、容量条与排行条平滑变化">

本次视觉改版前，Mac 原生性能页录屏，使用虚构读数和进程。[动画源码](macos/Sources/Host/PerformanceBars.swift)

2026-12-05，Mac 设置的「常驻模块」扩展为「页面管理」。除了横条图标，还可调整 AI 额度、系统性能和设备电量的翻页顺序，暂停页面、隐藏入口。新增五款皮肤、四边停靠、拖动对齐、常用浏览器及自选应用避让。通用页提供设置语言、主题、登录启动、全屏及兼容截图工具的隐藏选项。时间、日期和吉祥物默认关闭。

下图为本次视觉改版前的 Mac 设置窗口实机截图，外观预览的百分比为示例。[设置视图源码](macos/Sources/Host/IslandSettingsView.swift)

<img src="docs/assets/v3.12.0-dev-mac-pages.png" width="550" alt="三张悬浮页的顺序、显隐控制和横条预览">
<img src="docs/assets/v3.12.0-dev-mac-skins.png" width="550" alt="五种皮肤预览、极简细线、形状与缩放">

### 验证与升级说明

Mac 回归、签名与灵动岛交互检查通过，离屏核对默认尺寸与 80% 缩放。任务完成与出错表情需要配套的本地任务服务。[Mac 实测记录](docs/maintenance.md)

## v3.11.0 · 小更新 · 2026-12-03 · 第 31 次迭代 — Mac 灵动岛与三端设备监测

相比 [v3.10.0](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.10.0...v3.11.0)，本版新增 Mac 顶部灵动岛和移动端只读监测，兼容原有配对，按小更新提升次版本。

### 新增内容

- Mac 从菜单栏入口改为屏幕顶部常驻横条。可选指定屏幕或所有屏幕，支持内屏刘海和外屏。悬停切换 AI 额度、系统性能、无线设备，设置中可调整毛玻璃、大小、模块顺序和常驻设备。
- 性能页显示逐核负载、活动均频、GPU 温度、内存、磁盘、网络和进程排行。设备页按类型显示图标，支持 MacBook 电池和蓝牙耳机左右耳、充电盒分项。
- iPhone 和 Apple Watch 首页新增「Mac 状态」，通过已配对的 HTTPS 服务查看系统性能与设备电量。手机还展示磁盘读写和网络收发。进程列表、设备地址和自定义名称留在 Mac。

此前查看 Mac 性能和外设电量需要回到电脑。现在可以在手机或手表打开相应读数。下图依次为 Mac 原生卡片离屏渲染（真实读数、通用设备名）、iPhone 和 Apple Watch 真机截图。

<img src="docs/assets/v3.11.0-mac-earbuds.png" width="490" alt="Mac 耳机圆环和分项电量">

<img src="docs/assets/v3.11.0-iphone-status.png" width="300" alt="iPhone 系统性能和设备电量"> <img src="docs/assets/v3.11.0-watch-batteries.png" width="200" alt="手表电量环与鼠标、键盘图标">

### Bug 修复

- 审批请求过期或被其他端处理时，关闭失效的确认界面。多条待审批事项按请求标识选择，列表更新后仍对应原请求。
- 本版实测发现，耳机重连时系统可能同时返回主体和单耳辅助记录。仅在同名主体唯一、蓝牙服务和分项读数匹配时去掉冗余记录。
- 调整手表滚动页底部留白，让设备电量标题可见，充电盒独占一行。DeepSeek 返回美元在前时，三端仍优先显示人民币。

### 改进

Mac 展开和收起动画可随鼠标移动反向播放。多屏共享采样，移动端退出页面或熄屏后暂停轮询。AI 额度分为总览、每日明细、账户详情和任务。手机和手表首页将 Codex 额度和 DeepSeek 余额相邻排列，使用蓝鲸标志。CPU、GPU 和内存沿用 Mac 的青、紫、金配色。手机使用竖向刻度，手表采用横向刻度。设备图标放进电量环，低电量变色。表盘沿用横向额度条。

### 验证与升级说明

234 项 Python 测试和 101 项共享 Swift 测试通过。Mac 构建、签名与交互检查通过。已在 Mac、iPhone 和 Apple Watch 核对真实蓝牙鼠标、键盘和耳机图标及电量。测试时鼠标与左右耳均为 100%，充电盒为 99%。最后一轮外观调整后，真机复核了鼠标、键盘和 Mac 电池，耳机分项布局与低电量配色用模拟器验证。其他型号的电量、频率和温度取决于系统上报。

先更新并启动 Mac 显示端，再升级 Python 后端并重启 HTTPS 网关，最后用原签名配置更新手机和手表。沿用现有配对。移动端仅在页面活跃时刷新，外设电量约每 30 秒采样。下载包为源码。[部署说明](https://github.com/keeencra/codex-quota-watch-plus/blob/v3.11.0/README.md#开始部署)

## v3.10.0 · 小更新 · 2026-12-02 · 第 30 次迭代 — iPhone 额度续航估算

相比 [v3.9.0](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.9.0...v3.10.0)，本版在既有额度页增加兼容的预测功能，按小更新提升次版本。

### 新增内容

在 iPhone 首页打开「剩余额度」，可查看官方返回的 5 小时或 7 天窗口。码伴按本窗口自开始至采样时的平均消耗速度，估算额度能否用到重置；预计会提前用尽时显示日期与时间。刚开始采样、数据不足或采样超过 15 分钟时，页面说明原因或提示刷新。

![iPhone 7 天额度的预计用尽时间与缺失窗口说明，虚构数据示意图](docs/assets/v3.10.0-iphone-quota.svg)

此前只能查看剩余额度和重置倒计时，现在可以据此判断是否需要调整接下来的使用节奏。

### Bug 修复

多组额度同时返回时，旧详情页只列前四项，可能遗漏首页展示的窗口。现在详情页优先展示首页使用的额度组，其他窗口单独列出。

### 改进

用中文显示标准窗口名称和预测日期。主额度组只返回一个标准窗口时，页面说明另一个窗口本次未返回。

### 验证与升级说明

99 项 Swift 共享测试通过。iPhone 16 Pro Max 真机验证了 7 天预测、中文日期及缺失 5 小时窗口的提示。5 小时预测通过自动化测试，当前账户此次仅返回 7 天主额度。更新 iPhone App 后，从首页「剩余额度」进入。

## v3.9.0 · 小更新 · 2026-12-01 · 第 29 次迭代 — Apple Watch 智能叠放任务卡

相比 [v3.8.0](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.8.0...v3.9.0)，本次增加兼容已有额度组件的任务入口，按小更新提升次版本。

### 新增内容

Apple Watch 智能叠放新增「码伴 · 任务状态」。卡片显示最高优先级的任务类别、对应数量及最近同步时间。有效空闲快照显示「当前空闲」；没有有效数据或数据过期时显示「等待同步」。后台刷新由 watchOS 调度。

![手表任务卡从显示运行数量切换为等待同步，虚构数据示意图](docs/assets/v3.9.0-watch-tasks.svg)

此前需打开手表 App 查看任务，现在可直接查看智能叠放卡片。

### Bug 修复

无。

### 改进

手表 App 可选开启「前台待处理触感」。在前台从其他有效状态转为需要用户处理时提醒一次，首次打开、重复刷新和过期数据均保持安静。

### 验证与升级说明

在 watchOS 26.5 模拟器安装并启动开发版，系统组件服务已识别任务卡及原有额度组件。已安装到配对的 Apple Watch，使用镜像在智能叠放中添加原生任务卡，核对了运行数量与最近同步时间，并观察到数据过期后旧数量切换为「等待同步」。佩戴者触感待验收。 升级手表 App 后，在智能叠放中添加「码伴 · 任务状态」。

## v3.8.0 · 小更新 · 2026-12-01 · 第 28 次迭代 — iPhone 锁屏实时活动与灵动岛

相比 [v3.7.0](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.7.0...v3.8.0)，新增可选的 iPhone 系统展示入口，按兼容功能更新提升次版本。

### 新增内容

在「任务提醒」开启「锁屏与灵动岛显示任务状态」，可在锁屏卡片和支持灵动岛的 iPhone 查看优先状态与数量。开关默认关闭。

![码伴 v3.8.0 锁屏状态与过期提示，虚构数据示意图](docs/assets/v3.8.0-live-status.svg)

此前需要打开码伴查看任务；现在可在锁屏看到数量和最近同步时间。

### Bug 修复

无。

### 改进

活动沿用任务总览的优先级。快照有效期为一分钟，系统刷新后显示「等待同步」并隐藏紧凑灵动岛的旧数量。收到有效空闲快照后结束活动。

### 验证与升级说明

已在 iPhone 核对锁屏卡片、紧凑和展开的灵动岛、最近同步时间与过期提示。空闲结束已在 iOS 26.5 模拟器验证。锁屏后的更新取决于 iOS 后台调度，当前采用本机更新。升级 iPhone App 后，需允许系统实时活动。

## v3.7.0 · 小更新 · 2026-12-01 · 第 27 次迭代 — iPhone 原聊天续聊与结果审核

相比 [v3.6.1](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.6.1...v3.7.0)，本次在已有任务详情增加可选的手机续聊入口，按兼容功能更新提升次版本。

### 新增内容

- 在 iPhone 的「回复与续聊」向桌面原聊天追加消息，查看排队、送达和新回复。
- 从回复查看本轮文件差异、测试或构建的状态和退出码。对已识别的失败显示简短原因，可将修复要求追加到草稿，编辑后发送。

![从手机查看状态到在原聊天继续处理，虚构数据流程示意](docs/assets/v3.7.0-conversation.svg)

### Bug 修复

- 后台子任务曾以「未命名任务」出现在手机任务目录；现在过滤后台会话，保留尚未命名的用户聊天。

### 改进

- 以同一请求标识核对回执，断线后可继续查询；迟到的旧回执不能覆盖新请求或让已回复状态倒退。
- 多行输入提供「完成」按钮，收起键盘后可继续查看本轮结果。

### 验证与升级说明

- Python 234 项、Swift 93 项及 iPhone／Watch 未签名构建通过。已在 iPhone 和桌面隔离聊天核对失败记录、追加草稿、提交和对应的新回复。断线防重通过自动化测试。
- Mac 须启用续聊服务，iPhone 须更新。兼容范围及配置见[部署说明](docs/conversation-development.md)。

## v3.6.1 · Bug 修复 · 2026-12-01 · 第 26 次迭代 — 收件箱状态与菜单栏辨识度

对比 [v3.6.0 → v3.6.1](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.6.0...v3.6.1)。修复终态丢失导致的历史任务误报及状态点叠在额度圆环上的辨识问题，不新增能力，按 Bug 修复提升修订号。

### 新增内容

- 无。

### Bug 修复

- 已中断任务不再持续计入“需要你”的异常数量，仍保留任务历史。
- 修复历史记录超过保留窗口后，结束状态被删除而旧运行记录仍保留，导致已结束聊天重新显示为运行／状态过旧的问题。清理改为保留每个聊天的最新状态，仅淘汰窗口外被新轮次替代的记录。

### 改进

- Mac 状态点从额度圆环右上角移到左侧，改为独立的 5 pt 圆点并留出约 5 pt 间距，避免状态颜色与额度图形重叠。

![v3.6.1 菜单栏状态点前后对比，AppKit 离屏渲染、虚构数据，非实机截图](docs/assets/v3.6.1-menubar-status-preview.png)

图中每行左侧为 v3.6.0、右侧为 v3.6.1 修复，覆盖四种状态及深浅色外观。

- 服务端与移动端回退摘要统一排除终态；真实待审批、待回复和停滞状态继续保留。

### 验证与升级说明

- 198 项 Python、90 项共享 Swift 测试通过，覆盖终态筛选、历史保留窗口及移动端回退摘要。
- Mac 检查脚本、构建、签名与 App Group 校验通过；状态点配图使用实际绘图代码离屏渲染。本机显示端与后端已更新；手机／手表继续使用后端摘要，Swift 离线回退变更尚未做真机安装验收。

## v3.6.0 · 小更新 · 2026-11-22 · 第 25 次迭代 — “需要你”收件箱与三端状态灯

对比 [v3.5.1 → v3.6.0](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.5.1...v3.6.0)。新增兼容 Mac、iPhone 与 Apple Watch 的状态优先级和待处理收件箱，保留原有额度、任务、审批、通知与组件流程，按常规功能小更新提升次版本。Mac CLI、移动端配对协议、最低系统版本和现有应用数据格式未改变。

### 新增内容

- 新增“需要你”收件箱：待审批和等待文字回复显示红色并排在最前；停滞、中断、旧状态或无法远程确认的任务显示橙色；当前运行任务显示蓝色；没有上述状态时显示绿色空闲。
- Mac 菜单栏在额度圆环右上角显示状态点，展开面板顶部列出最多三项最高优先级任务。
- iPhone 与 Apple Watch 首页增加相同状态卡，并可进入按优先级排列的收件箱；点击审批项进入现有审批流程，点击任务项进入任务详情。
- 认证 `/tasks` 接口新增 `needs_you` 摘要。Mac App 从权限受限的本机快照读取状态，不持有远程审批 Token、命令参数或完整审批详情。

![v3.6.0 三端状态灯与需要你收件箱功能示意图，虚构数据，非实机截图](docs/assets/v3.6.0-needs-you.svg)

本次图片展示三端统一的状态层级，全部数值与任务名均为虚构，不代表真实账号、设备或待审批内容。

### Bug 修复

- 无独立的既有版本 Bug 修复。连接失败时进入橙色“需要查看”、过旧运行任务不再继续显示为运行中，属于新状态收件箱的边界处理。

### 改进

- 已完成、已归档和未监测任务不进入“需要你”；摘要最多保留 20 项，限制标题、项目、阶段与状态长度，避免把完整对话或审批参数带到状态展示。
- Mac 每 10 秒读取本机只读快照并标注缓存超时；手机与手表刷新任务时同步更新状态卡，连接失败与真实空闲分开显示。
- README 项目定位、功能表、文档入口和展示图同步到 v3.6.0；新增[状态优先级与隐私说明](docs/needs-you-inbox.md)。

### 验证与升级说明

- Python 196 项测试、共享 Swift 89 项测试、Mac 公开文件／解析／组件检查、Mac 构建与签名／App Group 校验通过。
- iPhone 与 watchOS 无签名模拟器构建通过。用户已在 Mac、iPhone 和 Apple Watch 上验收新状态卡与收件箱显示正常。
- 真机验收覆盖三端布局和基本导航；不记录真实任务标题、审批内容、额度数值、Token 或设备标识。后台轮询时效仍由 macOS、iOS 与 watchOS 调度决定，不承诺固定秒级实时。
- 更新 Mac、iPhone 与 Apple Watch 后使用现有配对和配置即可；不需要迁移额度快照、应用数据或审批凭据。

## v3.5.1 · Bug 修复 · 2026-11-21 · 第 24 次迭代 — 手表同步可靠性

对比 [v3.5.0-beta.2 → v3.5.1](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.5.0-beta.2...v3.5.1)。本次只修复已有 iPhone／Apple Watch 同步行为，不改变额度口径、配对协议或界面布局，按 Bug 修复升修订号。v3.5.0 系列已经发布的纯 Codex 三端适配、四行表盘组件和实验性 Antigravity 只读状态保持不变。

### 新增内容

- 无。本版将 v3.5.0-beta.1／beta.2 已验收的产品能力继续作为稳定版内容提供。

### Bug 修复

- 修复手机重新安装或续签后，系统仍可能短暂报告“手表 App 未安装”，导致额度快照被静默丢弃的问题。发送不再依赖这一滞后的安装标志，并在 WatchConnectivity 激活、手机回到前台和手表重新可达时重发最新快照。
- 手表直连 Mac 超时或失败时，会再次请求手机中继，不再只依赖打开页面时发出的一次请求；中继消息无法立即送达时使用系统排队传输，恢复连接后可继续投递。
- 手表可能收到延迟的旧 `applicationContext`。现在按快照更新时间拒绝旧数据覆盖新数据，避免已经直连刷新成功后又被排队消息回写为缓存。
- 手机收到新快照后同步重载手表表盘组件，减少 App 已更新而表盘仍停留旧值的情况。

### 改进

- 手机连接诊断将滞后的“手表 App 未安装”改为“手表已配对，安装状态待刷新”，不再把系统状态缓存误报为实际未安装。
- 汇总 v3.5.0-beta.2 之后的真机验收与范围说明：纯 Codex 布局、四行表盘和恢复 DeepSeek 后的显示均已记录；同步修复增加不可见行为说明，界面没有视觉改版，因此不新增伪截图。
- 同步 README、仓库简介、下载索引和维护记录到 v3.5.1。

### 验证与升级说明

- 192 项 Python 测试、87 项共享 Swift 测试通过；新增回归覆盖旧快照不能覆盖新快照，以及未知时间格式仍可用于恢复。
- Mac 检查与构建、iPhone／watchOS 无签名构建通过。使用原签名标识完成 iPhone 和 Apple Watch 覆盖安装，安装回执均为 success，现有配对和 App 数据保留。
- 真机验收：手机刷新后，手表 App 的 Codex 剩余额度与 DeepSeek 余额更新到同一快照；此前停留在旧余额的手表在修复版中完成更新。发布文档不记录真实账户数值或设备标识。
- 更新手机与手表即可获得本次修复；Mac 后端接口与配对协议未变化。最低系统版本未提高。后台调度仍由 watchOS／iOS 决定，本版改善的是重连和失败恢复，不承诺固定秒级实时刷新。

## v3.5.0-beta.2 · Bug 修复预发布 · 2026-10-18 · 第 23 次迭代

对比 [v3.5.0-beta.1 → v3.5.0-beta.2](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.5.0-beta.1...v3.5.0-beta.2)。修复 DeepSeek 作为可选服务时仍显示占位的跨端不一致，不新增功能范围；沿用 3.5.0 预发布序列递增 beta 编号。稳定版仍为 v3.3.3。

### 新增内容
- 无。

### Bug 修复
- 未配置 DeepSeek 时，Mac 菜单栏、主面板与每日用量明细、手机/手表首页、账户总览组件和手表表盘组件不再保留 DeepSeek 占位；Codex 内容使用释放的空间。
- 已配置但查询失败时保留异常提示，零余额不作为未配置处理；手机账户组件保留错误状态，避免丢失查询失败信息。

### 改进
- 表盘纯 Codex 模式增加行间距，保留独立的缓存提示；Mac 面板高度与滚动导航随内容调整。

### 验证与升级说明
- 192 项 Python 测试与 85 项共享 Swift 测试、Mac 检查与构建、iPhone/watchOS 模拟器构建通过，完成原生视图离屏布局检查。
- 2026-10-18 发布后验收补充：最新版已安装至 Mac、iPhone 和 Apple Watch（含表盘组件），保留原配对与数据；临时停用 DeepSeek 后，用户确认三端纯 Codex 布局显示正常。验收后已恢复原配置，Mac 与移动端接口余额读取正常。后台刷新时效、常显和真实账号网络故障场景未单独验收。本次仅补充文档，不升级版本或增加迭代。详见[纯 Codex 验证记录](docs/codex-only.md)。

未配置：原先保留余额占位 → 现在仅展示 Codex；已配置查询失败仍保留异常。以下为本项目原生视图离屏渲染、虚构数据，非真机截图。

| 纯 Codex · Mac | 已配置查询失败 · Mac |
| --- | --- |
| <img src="docs/assets/v3.5.0-beta.2-codex-only/mac-none.png" width="300" alt="v3.5.0-beta.2 纯 Codex 面板"> | <img src="docs/assets/v3.5.0-beta.2-codex-only/mac-error.png" width="300" alt="v3.5.0-beta.2 查询失败保留异常"> |

## v3.5.0-beta.1 · 小更新预发布 · 2026-10-18 · 第 22 次迭代

对比 [v3.4.0-beta.2 → v3.5.0-beta.1](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.4.0-beta.2...v3.5.0-beta.1)。新增兼容的表盘显示入口，提升次版本；保留 Antigravity 实验性预发布边界，稳定版仍为 v3.3.3。

### 新增内容

- 新增 watchOS 矩形表盘复杂功能「码伴 · 额度与余额」：重置日期、剩余额度百分比、独占整行进度条、DeepSeek 分币种余额四行展示。
- 复用现有配对和共享存储，支持手表组件直连 Mac 网关；手机转发或手表直连数据更新后请求重载组件。

### Bug 修复

- 无独立的既有版本 Bug 修复。本次缺失数据、缓存和重置时间边界处理属于新组件能力。

### 改进

- 百分比紧跟「剩余额度」，使用等宽数字；完整显示 DeepSeek 名称，紧凑行距适配中央矩形槽位。
- 重置时间与进度条使用同一额度窗口，固定公历与 24 小时制；时间已过时提示待刷新，不推算满额。离线、未配置和零余额分别处理。
- 新增扩展嵌入及个人部署标识配置，保持原有应用、组件和 App Group 标识。

![v3.5.0-beta.1 手表组件四行布局示意，虚构数据](docs/assets/v3.5.0-beta.1-watch-complication.svg)

之前需要打开手表 App 查看 → 现在可在表盘中央直接查看。图为已实现布局的示意，非实机截图，全部数值虚构。

### 验证与升级说明

- 84 项共享 Swift 测试通过，iOS／watchOS 构建及扩展嵌入检查通过；私有配置签名构建、验签和两端安装回执均成功，用户已确认四行表盘显示正常。
- watchOS 实际后台刷新频率与常显效果未单独验证；15 分钟是请求刷新间隔，不保证实时刷新。Antigravity 真实账号接入仍未验证。
- 更新并签名安装手机与手表，首次为新增表盘扩展生成签名；打开码伴同步后在表盘编辑里选择矩形组件。最低 watchOS 10，已有配对保留。源码包不含个人签名或凭据。

## v3.4.0-beta.2 · Bug 修复预发布 · 2026-10-18 · 第 21 次迭代

对比 [v3.4.0-beta.1 → v3.4.0-beta.2](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.4.0-beta.1...v3.4.0-beta.2)。修复当前预发布中的既有额度刷新问题，仅递增预发布序号；稳定版仍为 v3.3.3，Antigravity 仍为未完成真实接入验收的实验性功能。

### 新增内容

- 无。

### Bug 修复

- ChatGPT 更新并迁移内置 Codex CLI 后，Mac 菜单栏仍查找旧位置，无法启动额度读取服务，重置额度后继续显示旧百分比。现在兼容新的嵌套程序路径，保留 `CODEX_BINARY` 显式配置和旧路径，并在启动服务时重新查找可执行文件。
- 读取失败而使用缓存时，菜单栏追加“缓存”并在提示中说明需要刷新确认，避免将旧数据误认为实时额度。不会根据时间推测或强制写入 100%。

### 改进

- 回归覆盖新路径、显式覆盖和程序缺失；公开文件检查兼容 alpha／beta／rc 版本号。
- 同步首页介绍、下载入口和说明。手机、手表与小组件布局未改动，沿用标注版本的历史展示图。

![v3.4.0-beta.2 菜单栏刷新修复行为示意，虚构数据，非实机截图](docs/assets/v3.4.0-beta.2-quota-refresh.svg)

之前读取失败仍展示旧百分比 → 现在恢复读取最新额度，失败时明确标注缓存。图中数值为虚构示例，SVG 即可编辑源文件。

### 验证与升级说明

- Mac 全套解析与小组件检查、签名构建、签名与共享容器验证通过；本机已安装，更新后的额度读取结果与账户接口一致。未完成菜单栏实机截图验收，不把服务返回等同于视觉验收。
- 仅更新 Mac 显示端即可使用本次修复，无需重新安装手机或手表。Antigravity 真实账号与设备端到端验收仍未完成。

## v3.4.0-beta.1 · 实验性预发布 · 2026-09-30 · 第 20 次迭代

对比 [v3.3.3 → v3.4.0-beta.1](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.3.3...v3.4.0-beta.1)。兼容功能扩展，采用次版本预发布；稳定推荐仍为 v3.3.3。

### 新增内容

- 被动采集官方 AGY CLI statusLine 输出，提供已配对客户端可读的模型额度、重置时间、会话阶段与等待确认状态。
- 手机和手表新增原生只读页面及离线虚构演示；附本地安装、脱敏诊断与验收说明。小尺寸手表采用简短提示和合并的会话卡片。

### Bug 修复

- 本地调试修复小于 1% 的非零额度被显示成 0%、小数秒重置时间不显示、相对状态目录读不到数据，以及异常可选字段导致整份采集失败。修复均属于本批预发布功能；Bark 通知修复已在 v3.3.3 单独发布。

### 改进

- 不保存账号邮箱、项目路径、会话原文和未知字段；状态过期明确显示，不把空闲当作完成。
- 不提供尚未验证的现金余额、任务回复、审批回传或通知；手机官方网页入口不代表手表支持远程操作。

![Antigravity 数据流行为示意，非实机截图](docs/assets/v3.4.0-antigravity-flow.svg)

之前无 Antigravity 数据入口 → 现在可选择状态采集或离线演示。示意图源文件即 SVG，非真实账号或设备数据。

<img src="docs/assets/v3.4.0-antigravity-phone-demo.jpg" width="270" alt="iOS 27 模拟器虚构演示：正常、耗尽及过期状态">
<img src="docs/assets/v3.4.0-antigravity-watch-demo.jpg" width="220" alt="watchOS 27 模拟器虚构演示：精简顶部说明">

截图使用隔离工程及虚构数据，生成源码见 `docs/gallery/antigravity.py`。

### 验证与升级说明

- 测试与构建结果见 [接入说明](docs/antigravity.md)；真实 Google 账号、手机和手表端到端联调尚未完成。
- 本次为实验性源码预发布，未更新生产服务、重装设备或修改签名。真实账号和真机联调未完成，不提供任务回复、审批回传或现金余额。

## v3.3.3 · Bug 修复 · 2026-09-30 · 第 19 次迭代 — 历史结束提醒过滤

对比上一正式版本 [v3.3.2 → v3.3.3](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.3.2...v3.3.3)。本版不含 Antigravity 接入。

### 新增内容

- 无。

### Bug 修复

- 日志复制、迁移或补读时，旧的结束／中断记录可能重新入队成为当前通知。观察器现在携带来源标记，超过 15 分钟的结束记录只更新历史、不发送新提醒；缺少原始时间或异常未来时间也不推送。
- 发布前移除本地临时方案的一分钟限流，避免同一分钟内不同任务正常结束却漏报；同一事件仍保持幂等。

### 改进

- 不改手机、手表界面；无可见界面变化，不新增配图。不把登录方式切换认定为已证实的唯一触发原因。

### 验证与升级说明

- 独立稳定版运行 Python 回归测试，覆盖旧记录、正常并发完成、重复事件与 Hook 兼容；未发送真实 Bark 测试通知。
- 仅需更新 Mac agent 并重启任务通知进程，不要求重装手机或手表。本次发布不自动部署本机服务。

## v3.3.2 · Bug 修复 · 2026-09-15 · 第 18 次迭代 — 分区识别与系统兼容

**对比上一正式版本：** [v3.3.1 → v3.3.2](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.3.1...v3.3.2)。修复既有分组遗漏并明确 iOS 26／27 兼容，升修订号；开发工具升级不单独计次。

### 新增内容

- 无。

### Bug 修复

- Mac 侧栏创建自定义分区后，手机「全部任务」仍只按项目排序，分区名称、分区顺序及独立任务的位置丢失。现在读取当前账户的侧栏配置，按分区展示项目与独立任务，保留空项目与默认项目分区。
- 处理迁移前后的项目 ID、分区重排、重命名、置顶、重复项目引用及已归档任务；每次刷新重新读取。旧接口没有分区字段时保留项目列表，配置更新期间遗漏的任务仍然可见。

### 改进

- 分区内项目采用文件夹标题，独立任务直接显示；「进行中与待处理」按同一层级过滤，不重复显示任务。

<img src="docs/assets/v3.3.2-sidebar-sections.png" width="330" alt="v3.3.2 分区修复：模拟器中按投资、创作、项目分区展示虚构任务">

之前仅有项目分组 → 现在保留分区与项目层级。iOS 模拟器截图，全部数据虚构；生成源码见 `docs/gallery/sidebar_sections.py`，不是用户真机截图。

### 验证与升级说明

- 169 项 Python、76 项共享 Swift 测试通过；Xcode 26.6 签名构建与 Xcode 27 手机／手表构建通过。最低版本保持 iOS 17／watchOS 10，不强制升级到 27；[兼容范围与实际验证](docs/compatibility.md)。
- Mac 网关已部署，真实鉴权接口返回有序分区并禁用缓存。iPhone 与 Apple Watch 安装回执确认成功，保留配对与数据；用户确认真机已显示分区。
- 设备升级 iOS／watchOS 27 后，Xcode 26.6 无法挂载手表开发者映像。Mac 更新到 Xcode 27.0 并完成系统组件初始化后，手表安装回执确认成功；属于本地开发环境适配，不另计产品版本。

## v3.3.1 · Bug 修复 · 2026-09-15 · 第 17 次迭代 — 旧任务停滞误报

**对比上一正式版本：** [v3.3.0 → v3.3.1](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.3.0...v3.3.1)。仅修复既有通知误报，升修订号，不增加功能。

### 新增内容

- 无。

### Bug 修复

- 聊天归档后，日志路径改变触发历史重读，分段扫描还没读到结束事件就向 Bark 连续发送旧轮次的“可能停滞”。归档日志现在不参与运行监控，活跃日志尚未读完时不判停滞，旧轮次计时与未发送提醒失效。
- 同一聊天的多个日志乱序读取，或旧工具结果晚于新轮次返回时，不再重新启动旧轮次的停滞计时。
- 停滞判断不再覆盖原事件时间，后续读到的真实结束／中断事件能够纠正状态；拒绝过期事件后不重建计时器。历史结束记录超过通知有效期时不补发通知。

### 改进

- 无。通知文字与界面未改动，无新增配图。

### 验证与升级说明

- 166 项 Python 测试通过，覆盖归档移动、超过扫描预算的日志积压、晚读结束事件、新轮次取代旧计时器、过期完成提醒及既有通知行为；测试使用模拟网络，不发送 Bark 测试通知。
- 本机通知模块已部署并恢复运行，依据真实日志纠正旧状态；无待发送停滞提醒。现有配对、凭据和通知偏好保留，无需重装手机和手表。

### 文档与维护补充 · 2026-09-15

- 产品新增与 Bug 修复：无。本次修正项目首页只更新版本摘要、正文与展示图滞后的问题；补齐 Mac 统一滚动面板、每日 token、三种尺寸组件、通知行为及 Mac 独立安装入口。
- README 采用已发布的 v3.3.0 面板和 v3.2.0 组件图片，标明原生离屏渲染、虚构数据与沿用关系；旧组件图库保留为历史资料。增加首页正文与图片的发布核对规范。
- 沿用 v3.3.1、第 17 次有效迭代；不移动标签、不重写原始源码包。检查本地图片与链接，并在推送后读取 GitHub 实际渲染页面。

## v3.3.0 · 小更新 · 2026-09-15 · 第 16 次迭代 — 每日 token 与统一滚动面板

**对比上一正式版本：** [v3.2.1 → v3.3.0](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.2.1...v3.3.0)。新增兼容的每日用量趋势与局部面板交互改进，升次版本，计一次有效迭代。

### 新增内容

- Mac 菜单栏展开新增最近 7 个公历日（含今天）的 竖向 token 柱状图，Codex 与 DeepSeek 分开展示、独立刻度，标注每日数值及 7 天合计；向下滚动至「每日 token · 精确数值」可查看未缩写的整数。
- Codex 读取本机会话用量事件的增量，含缓存输入但不重复相加；DeepSeek 只读本机工具调用数据库，不包含其他软件或其他设备的消耗，不调用付费模型。0 表示无已记录用量，记录不可用显示 —，缺失调用用量明确提示。

之前只有最近 8 个任务累计用量 → 现在新增按日期、按提供方区分的用量趋势，原任务详情仍保留。下图为当前 AppKit 原生视图离屏渲染、虚构数据，展示滚动面板的不同位置，不是桌面截图；渲染源文件为 `macos/scripts/render_daily_tokens.py`。

<img src="docs/assets/v3.3.0-daily-tokens-plus.png" width="368" alt="v3.3.0：Plus 额度、DeepSeek 双币余额以及近七天每日 token 独立柱状图，演示数据" />

### Bug 修复

- 无。

### 改进

- 历史统计独立后台加载，未改变的会话文件使用缓存；追加事件增量读取。额度卡片压缩留白、DeepSeek 双币余额并排显示，减少面板高度；较短屏幕仍可滚动，充值／赠送拆分与任务详情整合进同一个滚动面板。

- 展开入口统一为深色滚动面板，移除两个独立详情子菜单。顶部快捷定位、底部操作按钮统一样式，刷新保留滚动位置，任务标题完整换行。

<img src="docs/assets/v3.3.0-daily-tokens-detail.png" width="368" alt="统一面板的每日精确用量与账户详情，原生离屏演示数据" />
<img src="docs/assets/v3.3.0-daily-tokens-tasks.png" width="368" alt="统一面板的完整任务标题与用量，原生离屏演示数据" />

### 验证与升级说明

- 回归覆盖公历／跨午夜、缓存输入、重复事件与归档副本去重、累计计数重置、文件缓存更新、DeepSeek 缺失／未来记录与 token 字段回退；原生 Plus／Pro 面板离屏检查通过。本机数据读取成功，统计不保证已删除或未落盘记录的完整性。
- Mac 完整检查、签名构建和安装通过（构建 32），确认进程运行；原生控制器定位、刷新保留滚动偏移和回到顶部验证通过；实际连续滚动体验待用户查看。无需改动手机和手表，本批同步 v3.3.0 源码与 Release。

## v3.2.1 · Bug 修复 · 2026-09-14 · 第 15 次迭代 — Mac 面板公历日期

**对比上一正式版本：** [v3.2.0 → v3.2.1](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.2.0...v3.2.1)。仅修正已有日期显示错误，升修订号，不增加功能或改变核心流程。

### 新增内容

- 无。

### Bug 修复

- Mac 额度面板在系统历法为波斯历时，将公历 09-14、09-19 显示为 06-23、06-28；统一重置时间、额度更新时间与 DeepSeek 采集时间为公历，保留本地时区。只修显示转换，不改变原始时间戳或用户系统设置。

![公历日期修复示意，示例时间，非截图](docs/assets/v3.2.1-calendar-fix.svg)

### 改进

- 无。

### 验证与升级说明

- 已复现系统波斯历输出 06-23；补充公历显示、时区转换及空时间回归检查。Mac 全套检查、签名构建与安装通过（构建 29）；实际面板显示待用户确认。手机与手表代码未变，本次无需重新安装移动端。

## v3.2.0 · 小更新 · 2026-09-13 · 第 14 次迭代 — 大号布局与菜单栏双币种

**对比上一正式版本：** [v3.1.0 → v3.2.0](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.1.0...v3.2.0)。包含小时级时间提示与局部排版改进，升次版本；不改变核心流程。

### 新增内容

- 无。

### Bug 修复

- DeepSeek 同时有人民币和美元余额时，菜单栏原先优先人民币并省略美元；现在按 CNY／USD 顺序并列显示所有非零余额，不换算或合并币种。只有一种币种有余额时保持紧凑显示；全部为零时保留各币种零值。

![菜单栏双币种修复行为示意，虚构数据](docs/assets/v3.2.0-menubar-currencies.svg)

之前只显示人民币 → 修复后分别显示人民币和美元；此图为行为示意，不是真机截图。

### 改进

- 大号组件上半区垂直居中，缩短竖线、放大重置与到期时间；新增距额度重置、重置卡到期的小时级提示。倒计时按组件时间线计算，不承诺即时刷新。
- DeepSeek 固定人民币在左、美元在右；兼容 Plus 双窗口、多卡和未配置余额场景。大号展示总卡数与最早到期的 2 张明细，更多记录见菜单栏。
- 本批包含局部界面与兼容信息展示改进，按次版本 v3.2.0 发布，不升主版本。

![新版大号布局，原生离屏渲染及虚构数据](docs/assets/v3.2.0-widget-large-pro.png)


### 验证与升级说明

- 增加双币种、仅人民币、仅美元、零余额、空数据及完整菜单栏标题回归检查；Mac 全套检查、签名构建和安装通过（构建 27）；菜单栏 UI 自动读取超时，最终屏幕显示待用户确认。大号排版另通过 Mac 全套检查、iOS 模拟器构建及 Pro／Plus／多卡／无 DeepSeek 离屏检查，Mac 构建 28 已安装；手机签名构建及安装通过，最终显示待用户确认。本批统一计为第 14 次迭代。

## v3.1.0 · 小更新 · 2026-09-13 · 第 13 次迭代 — Mac 显示端与统一小组件

**对比上一正式产品版本：** [v3.0.1](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.0.1...v3.1.0)。本次为可选显示模块与局部界面改进，保留手机／手表服务协议及核心流程，升次版本；不因多次本地提交单独增加产品版本。

### 新增内容

- 集成原生 Mac 菜单栏、额度面板及桌面 WidgetKit 显示模块，可只在 Mac 使用；保留 MIT 许可、共享容器和安装入口。手机／手表按需部署。
- Mac 和 iPhone 均通过一个「码伴」入口提供小／中／大三种尺寸；iPhone 新增大号账户总览，跨端共用界面实现。
- 新增重置卡数量、到期时间只读展示。手机鉴权接口仅返回数量与时间等白名单字段，不包含卡片标识、不提供兑换；兼容旧快照，未知不当成零张。

### Bug 修复

- Mac 的 `Pro Lite` 套餐在共享视图显示成「套餐未知」：兼容空格、连字符与下划线变体，正确显示 Pro。
- 组件进入系统单色模式时出现浅色整块、空进度段看似全部点亮：移除内容层不透明背景，并通过透明度区分空段与已用段。代码与构建已验证，实际窗口切换效果仍待实机确认。
- Codex token 统计重复加上已包含在输入内的缓存 token，且重复累计未变化事件：按非缓存输入＋缓存＋输出及累计差值统计，正式会话目录存在时不再扫描备份；十亿级计数使用 B。
- 更新后旧扩展进程继续显示旧界面：安装时重新注册扩展、退出本应用旧扩展；移除重复启动应用的操作。
- Mac 签名产物改在本地缓存目录生成，避免云同步目录附加属性造成签名失败。

### 改进

- 原先两套组件入口与中号信息结构，统一为一个入口：中号左侧额度、右侧 DeepSeek 余额、底部用量与卡数；未配置 DeepSeek 时右侧显示重置卡。移除贯穿竖线，降低辅助信息字号。
- 大号上半区为额度与右侧重置卡，下半区为 DeepSeek 余额；按窗口数量分配高度，减少留白并放大关键数字。
- 各尺寸统一绿色额度进度条（低余额转黄／红）、蓝色 DeepSeek 和紫色重置卡，并保留单色模式透明度层次。
- Mac 用量明确标为近期任务 token，手机为今日 token；不同采样时刻与统计口径不混称实时一致。

以下均为本项目原生 SwiftUI 离屏渲染、虚构数据，并非真实账户或实机截图。

| 中号：余额与额度 | 未配置 DeepSeek |
| --- | --- |
| <img src="docs/assets/v3.1.0-classic-medium-pro.png" width="420" alt="中号 Pro 与 DeepSeek，演示数据"> | <img src="docs/assets/v3.1.0-classic-medium-no-deepseek.png" width="420" alt="未配置 DeepSeek 时右侧显示重置卡，演示数据"> |

大号：之前重置卡挤在额度下方、余额占据右列 → 现在重置卡在额度右侧、余额位于下方。

| 调整前 | 调整后 |
| --- | --- |
| <img src="docs/assets/v3.1.0-mac-widget-large-before-layout.png" width="300" alt="大号调整前，虚构数据"> | <img src="docs/assets/v3.1.0-mac-widget-large.png" width="300" alt="大号调整后，虚构数据"> |

[完整尺寸与场景展示](docs/widgets.md) · [Mac 安装说明](macos/README.md)

### 验证与升级说明

- 159 项 Python、74 项 Swift 测试通过，Mac 检查及两端签名构建、安装成功；最新套餐解析增加 Pro Lite 别名回归断言。
- Plus／Pro、有／无 DeepSeek 排版经离屏检查。安装成功不等于实机视觉验收；最终组件选择器和窗口切换仍待用户确认。
- 保留 Mac `CodexUsageWidget` 与 iPhone `CodingQuotaWidget`。此前本地预览的旧 Mac「额度速览」和旧 iPhone「账户总览」入口已移除，相关桌面组件需重新添加一次，配对与 App 数据不变。
- 原有 HTTPS、提醒和审批配置不变；仅使用手机／手表的用户无需安装 Mac 显示模块。刷新由系统调度，不能保证即时更新。
- 来源 Mac 模块依赖非稳定本机接口；账号切换缓存隔离与后台生命周期仍为已知待办，不将本次合并描述为已修复。

## v3.0.1 · Bug 修复 · 2026-09-13 · 更新 11 — 完整项目列表与排序同步

**对比上一正式产品版本：** [v3.0.0 `8c8ff1a`](https://github.com/keeencra/codex-quota-watch-plus/commit/8c8ff1abb70b439d20de70778acf0f127f88313e)。本次为第 12 次有效迭代；[查看版本差异](https://github.com/keeencra/codex-quota-watch-plus/compare/v3.0.0...v3.0.1)。

**分级理由：** 恢复既有的 Mac 项目分组与顺序同步，修正遗漏项目和旧排序覆盖；属于修订号更新，不升级主版本。

### 新增内容

- 无独立新功能。

### Bug 修复

- Codex 项目迁移至新版数据库后，旧全局配置仍可能覆盖数据库的项目顺序及名称；改为使用当前数据库排序，保留置顶顺序，并兼容未迁移的旧版配置。每次请求重新读取，Mac 调整后无需重启服务。
- 之前仅从任务反推分组，无本地 Codex 任务的项目被省略；现在单独同步完整项目列表，手机与手表「全部任务」保留这些分组并显示空状态。不会把 ChatGPT 对话或空项目伪装成正在运行的 Codex 任务。
- 两端按 Mac 项目列表排序，任务活动变化及「进行中与待处理」筛选不会改变项目的相对顺序；未分组任务保留在末尾。

### 改进

- 新接口保留原有任务数组排序，兼容旧客户端；新客户端也兼容无项目列表字段的旧服务。项目清单只包含 ID 与名称，不包含目录路径。

![v3.0.1 项目顺序同步行为示意图：手机和手表跟随 Mac 排序并保留空项目，虚构数据，非实机截图](docs/assets/v3.0.1-project-order.svg)

### 验证与升级说明

- 152 项 Python、72 项共享 Swift 测试通过；手机与手表签名构建通过。覆盖空项目、迁移前后排序、置顶／取消置顶、连续请求重读、旧接口兼容及活动筛选。源码与安装方式见[版本下载](docs/downloads.md)。
- 本地 Mac 服务已更新，手机与手表安装回执均成功；最终真机显示待所有者查看。
- 更新 Mac 服务及两端 App。App 前台约每 10 秒自动刷新，重新打开 App 或点击「刷新任务」也会更新；不承诺 App 后台持续刷新。旧客户端可接收任务顺序修复，完整空项目展示需要新版客户端。

## v3.0.0 · 大更新 · 2026-09-13 · 更新 10 — 码伴品牌与 DeepSeek 余额

**对比上一正式产品版本：** [v2.0.0 `e878afd`](https://github.com/keeencra/codex-quota-watch-plus/commit/e878afd33fe09d50f8b329b14717b43584cbb8b2)；上一版文档补充截止 `366c202`。本次为第 11 次有效迭代。

### 新增内容

- 项目以「码伴 · CodeCompanion」品牌维护，统一手机、手表和小组件名称与绿黄额度环图标。手机新增「关于码伴」，明确 Mac＋iPhone 即可使用、Apple Watch 可选。
- 手机、手表和小号／中号小组件接入 DeepSeek API 账户余额；分币种显示总余额、充值余额、赠送余额、可用状态和采集时间。API Key 仅保存在 Mac，通过本地隐藏输入配置。
- 项目首页加入本版完整界面图库，覆盖 Plus／Pro、有／无 DeepSeek、小号／中号组件、正常／空列表／查询失败等情况。图为原生界面的虚构数据演示，不代表新添了所有被展示的功能。

### Bug 修复

- 修复手表首页品牌图标因资源加载方式不匹配而空白，改为从已打包的独立图片资源读取。
- 本地接入 DeepSeek 后，小号组件一度丢失 Codex 进度条；恢复每个额度窗口的分段条。
- 修复双余额内容集中顶部、下方留白过多；重新分配各区域间距。修复小号双窗口挤掉底部刷新时间的问题。
- 未配置 DeepSeek 时自动恢复 Codex 专用布局，保留重置时间及中号今日 token 用量图；配置后的零余额和临时查询失败不切换版式。
- 修正将手表描述为必需设备的连接与通知文案；无配对手表时跳过 WatchConnectivity 转发，手机功能继续独立工作。

### 改进

- DeepSeek 查询有独立超时，失败不影响 Codex；金额按字符串传输，币种不相加，未配置／失败不显示成零余额。兼容无新增字段的旧快照。
- 手机、手表分开打包的图标统一来自同一母版，并增加一致性检查。保留签名标识、App Group、Keychain、配对协议及现有用户数据。
- 保留原仓库地址 `keeencra/codex-quota-watch-plus`，首页注明旧名称，方便小红书旧帖访客继续找到项目；许可证与上游致谢保留。

### 改动演示

旧版以 Codex Quota 展示额度；新版统一码伴品牌，手机／手表增加 DeepSeek，组件按配置分两套布局。

| 新品牌与手机独立使用 | 手机 DeepSeek 详情 | Pro 双余额小组件 |
| --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/iphone-about-pro-ok.jpg" width="240" alt="v3.0.0 关于码伴，模拟器截图"> | <img src="docs/assets/gallery/v3.0.0/iphone-balance-pro-ok.jpg" width="240" alt="v3.0.0 DeepSeek 双币种详情，虚构余额"> | <img src="docs/assets/gallery/v3.0.0/iphone-widgets-pro-ok.jpg" width="240" alt="v3.0.0 Pro 与 DeepSeek 组件，模拟器宿主"> |

以上均为 v3.0.0 原生视图在隔离模拟器中渲染，使用虚构数据；小组件为固定尺寸宿主展示，非桌面截图。所有情况见[完整图库](docs/gallery.md)。

### 验证与升级说明

- 149 项 Python、70 项共享 Swift 测试通过；公开 iPhone 模拟器独立构建、手机／手表图库构建、私有签名构建通过。已检查图标打包、两套组件布局、手机和手表安装成功回执。
- 用户此前已确认手机、手表、小组件均能显示真实 DeepSeek 余额；码伴最终图标与布局已安装，真机视觉效果待用户查看。图库不代替真机端到端验收。
- Mac 更新 Python 包后重启服务；使用自己的签名更新 iPhone，Apple Watch 用户可同时更新手表。已有配对信息兼容，DeepSeek 为可选配置。
- 所有者指定将本次实际产品更新编号为 v3.0.0；旧文档误发的撤回 Release 与标签已清理，误发不计入迭代。此前下载过误发源码的用户，请重新下载本次正式 v3.0.0；v2.0.0 及更早有效版本保持不变。


### 文档与维护补充 · 2026-09-13（版本分级调整，不升版本）

- **对比本版原发布规则**：由“任意新增功能升第一位、中间位固定为 0”改为三级编号；重大升级升主版本，常规兼容功能／局部改进升次版本，Bug 修复升修订号。
- **新增内容**：新增版本管理文档，给出重大升级门槛、项目具体例子、混合改动与数字进位规则。产品新增功能：无。
- **Bug 修复**：无 App／Mac 产品 Bug 修复；纠正维护规则中主版本增长过快的分类方式。
- **改进**：同步维护约定、首页、下载说明及长期维护计划；要求记录分级理由，同一批相关改动统一发布，默认从严判断。
- **验证与升级说明**：检查文档链接、规则一致性与 Git 差异；未修改产品代码，当前仍为 v3.0.0、第 11 次有效迭代。无需重新构建、签名或安装，不改写历史版本与已发布下载包。本次没有界面变化，无需配图。

## v2.0.0 · 大更新 · 2026-09-13 · 更新 9 — 手表导航修复与长期维护

**对比上一版：** [v1.0.0 `6ee2638`](https://github.com/keeencra/codex-quota-watch-plus/commit/6ee263839d0ff5a76a28220768b2d920adeaa580)。第 10 次迭代；保留已确认的版本号与历史分类，后续按下方修订后的规则发布。

### 新增内容
- 增加长期维护计划，明确每周检查范围、修复与发布流程、真机验证和维护记录要求。

### Bug 修复
- 修复手表首页进入任务、待审批或额度后，仍可横向滑到相同额度与今日用量页的问题：将导航栈移到首页分页外层，保留首页的「总览、额度、今日用量」三页；进入任务、待审批或额度详情后只显示对应内容，不再带着首页后两页。
- 修复手表额度页的 Codex / 套餐标题与返回按钮重叠：去除旧分页沿用的负顶部偏移，标题移入右侧导航栏，正文回到安全区域内。
- 统一手表任务、待审批、额度和详情页的左上角返回按钮，返回当前导航的上一页；首页三页仅靠左右滑动切换，不显示返回按钮。仅手表端应用此设置，iPhone 继续使用原有导航。

### 改动图解

**进入功能后不再出现重复分页。** 首页仍有「总览、额度、今日用量」三页；点击任务、待审批或额度入口后，只显示对应功能。

![v1.0.0 与 v2.0.0 导航行为对比：保留首页三页，功能页独立显示](docs/assets/v2-navigation-comparison.png)

**额度标题避开返回按钮。** 功能页左侧返回、右侧显示 Codex / 套餐；首页三页不显示返回按钮，依靠滑动切换。

![v1.0.0 与 v2.0.0 标题布局对比：左侧返回、右侧标题，避免遮挡](docs/assets/v2-header-comparison.png)

*以上为本项目 v1.0.0 → v2.0.0 的行为／布局示意，非设备截图；于 2026-09-13 补充，仅完善本版说明，不改变 App 或版本号。可编辑源图：[导航](docs/assets/v2-navigation-comparison.svg) · [标题](docs/assets/v2-header-comparison.svg)。*

### 改进
- 在项目维护约定中加入长期维护入口，沿用已有自动续签流程。

### 验证与升级说明
- 公开工程与本地部署工程的三处 Swift 修改一致；133 项 Python 测试、66 项共享 Swift 测试、公开工程无签名 Xcode 构建及私有部署签名构建通过，公开内容敏感模式扫描与脚本语法检查通过。
- 已更新 iPhone（含小组件）与 Apple Watch，两个设备的安装成功回执均已确认，保留原应用标识和配对数据。手表初次安装遇网络连接超时，在恢复同一 Wi-Fi 连接后重试成功；界面和返回行为的真机交互仍待用户验收。
- 使用自己的签名重新构建并更新 iPhone 与 Apple Watch；无需改变 Mac 服务、HTTPS、通知或审批配置。源码下载不包含个人签名和配对信息。

### 文档与维护补充 · 2026-09-13（不升版本）

- 补充上方两张导航与标题的前后对比示意图，保留文字、替代文字及 SVG 源文件；建立后续界面更新配图规范。
- 更正本次误升版本的记录：产品仍为 **v2.0.0、第 10 次迭代**；仅文档更新不再升版本。误发的 v3.0.0 发布说明标记为撤回，不作为有效产品版本。
- 图片已静态渲染核查，SVG、文档链接与版本信息已检查。没有 App／Mac 运行代码变化，无需重新签名、安装或修改配置；不新增真机验收结论。

## 版本索引

当前项目版本 **码伴 4.9（v4.9.0）· 小更新正式版 · 第 43 次迭代**。历史 v0.1.0～v0.8.0 使用旧编号并保持不变，下表按内容补充更新类型；前 5 个编号由已有日志追溯补齐，不代表当时已有同名标签或 Release。

### 版本号规则

采用 `v主版本.次版本.修订号`，2026-09-13 按所有者最新要求收紧主版本升级门槛。完整判断标准与发布流程见 [版本号与发布规则](docs/versioning.md)。

- **大更新（第一位）**：必要的不兼容升级、核心使用方式实质扩展，或整体核心流程重大改版；例如 `v3.4.2 → v4.0.0`。须在日志中写明重大变化与分级理由，不能把普通新增功能算作大更新。
- **小更新（第二位）**：兼容的新功能、局部界面和交互改进；例如 `v3.0.2 → v3.1.0`。常规功能同时修 Bug 仍按小更新。
- **Bug 修复（第三位）**：修复缺陷、恢复既定行为；例如 `v3.1.0 → v3.1.1`。进度条消失、标题遮挡、错误分页、同步失败等均属于此类。
- **不升版本**：日志、介绍、截图、宣传材料、维护规则，以及不改变产品行为的内部重构、测试与构建检查；并入所属版本的“文档与维护补充”，不新增有效迭代、标签或 Release。
- 默认从严判断，不依据提交次数、文件数量或累计小功能数量升主版本。数字可以超过 9，不因 `3.9.x` 自动跳到 `4.0.0`；提高某一位时仅将其右侧归零。
- 只有有效产品发布才累计一次迭代。历史 v0.1.0～v3.0.0 的编号、分类、累计 11 次记录、标签和源码包保留；过去的文档误发不计数，历史条目中的旧规则不再作为后续发布依据。

| 迭代 | 项目版本 | 更新类型 | 日期 | 主要变化 |
| --- | --- | --- | --- | --- |
| 43 | v4.9.0 | 小更新正式版 | 2026-12-30 | Mac 灵动岛已绑定全模型 Bento 总览首屏（隐藏未绑定 AI）、图钉驻留与三档防误触、42pt 无焦点事件微胶囊、原生 SQLite 零切窗原地安全审批台、纯本机 AI 上下文投喂暂存架、顶岛⇄桌宠专注同频，以及纯第一方三模型（含 Claude）重置预告 2.0 与近 90 天节律统计 |
| 42 | v4.8.1 | Bug 修复正式版 | 2026-12-30 | 紧急修复 Mac 端 sqlite3 管道死锁导致额度停更（改原生只读 SQLite3 + 45s 看门狗）、修复 iPad 端 CSS 变量缺失/卡片压扁穿模与战报透明，重构单窗口 Codex Bento 紧凑版式与详情页双栏等高齐平 |
| 41 | v4.8.0 | 小更新正式版 | 2026-12-29 | 五模型 AI 额度（新增 Claude）与已连接/未连接统一设置工作台、码伴桌宠 2.0（8 款 3D AI 拟人多动作剧场与点击查额度卡）、余量冲刺与项目算力账单、Claude Code 远程审批/白名单建任务/看门狗中断、四端独立外观与全链路性能减负 |
| 40 | v4.7.0 | 小更新正式版 | 2026-12-26 | iPad 六套皮肤选择器与四端双向同步、双轮连续重置跨波次同屏预告、固定 8790 .local 双栈与主屏幕免重复配对、Mac Kimi 后台轮询自愈 |
| 39 | v4.6.0 | 小更新正式版 | 2026-12-23 | Kimi 月度与 30 天续航适配、全端同构双环、手表首页选模建议与高密度升级、iPhone 浅色主题修复与 Codex 卡片栈统一、iPad 横向胶囊格重构 |
| 38 | v4.5.0 | 小更新正式版 | 2026-12-22 | AI 任务智能防休眠护航、临期选模建议与 7 日零隐私战报卡、全局快捷键与桌宠省电监工态、图形化推送中心、Siri/控制中心与 Claude Code 自动适配，修复移动端单色组件与安装版续签路径 |
| 37 | v4.4.0 | 小更新正式版 | 2026-12-21 | 四模型低余量与多 AI 边沿提醒、移动端四模型 7 日用量与续航、服务与签名健康自检、只读提示摘要及单色小组件修复 |
| 36 | v4.3.0 | 小更新正式版 | 2026-12-15 | Mac 自动更新、性能仪表与电量环、双环居中和电量进度修复 |
| 35 | v4.2.1 | 小更新正式版 | 2026-12-14 | 内置 iPad 服务与教程、六主题同步、四款 AI 每日用量、单窗口圆环修复 |
| 34 | v4.2.0 | 小更新正式版 | 2026-12-14 | iPad 只读工作台、计划时间说明、周额度恢复补记 |
| 33 | v4.1.0 | 小更新正式版 | 2026-12-12 | 吸附桌宠、重置提醒与更新明细 |
| 32 | v4.0.0 | 大更新正式版 | 2026-12-10 | 码伴 4.0：Mac 通用 DMG 安装包、四模型额度与重置预报、四款桌面小组件及多 AI 状态联动 |
| 31 | v3.11.0 | 小更新稳定版 | 2026-12-03 | Mac 多屏灵动岛与三端设备监测 |
| 30 | v3.10.0 | 小更新稳定版 | 2026-12-02 | iPhone 额度续航估算与完整窗口列表 |
| 29 | v3.9.0 | 小更新稳定版 | 2026-12-01 | Apple Watch 智能叠放任务卡 |
| 28 | v3.8.0 | 小更新稳定版 | 2026-12-01 | iPhone 锁屏实时活动与灵动岛 |
| 27 | v3.7.0 | 小更新稳定版 | 2026-12-01 | iPhone 原聊天续聊与结果审核 |
| 26 | v3.6.1 | Bug 修复稳定版 | 2026-12-01 | 历史任务误报与菜单栏状态点辨识度修复 |
| 25 | v3.6.0 | 小更新稳定版 | 2026-11-22 | “需要你”收件箱与 Mac／iPhone／Apple Watch 统一状态灯 |
| 24 | v3.5.1 | Bug 修复稳定版 | 2026-11-21 | 手表重装、续签与重连后的同步恢复，旧快照防回写 |
| 23 | v3.5.0-beta.2 | Bug 修复预发布 | 2026-10-18 | 纯 Codex 跨端布局、配置失败状态保留 |
| 22 | v3.5.0-beta.1 | 小更新预发布 | 2026-10-18 | 手表表盘四行额度与余额组件 |
| 21 | v3.4.0-beta.2 | Bug 修复预发布 | 2026-10-18 | Mac CLI 路径兼容与额度缓存提示 |
| 20 | v3.4.0-beta.1 | 实验性预发布 | 2026-09-30 | Antigravity CLI 只读状态与两端演示，真实接入未验证 |
| 19 | v3.3.3 | Bug 修复 | 2026-09-30 | 过期结束提醒过滤，保留正常并发通知 |
| 18 | v3.3.2 | Bug 修复 | 2026-09-15 | 侧栏分区与混合任务排序，iOS 26／27 兼容验证 |
| 17 | v3.3.1 | Bug 修复 | 2026-09-15 | 归档重读、日志积压与跨轮次停滞误报修复 |
| 16 | v3.3.0 | 小更新 | 2026-09-15 | Mac 每日 token 趋势与统一滚动面板 |
| 15 | v3.2.1 | Bug 修复 | 2026-09-14 | Mac 面板公历日期修复 |
| 14 | v3.2.0 | 小更新 | 2026-09-13 | 大号居中与倒计时、菜单栏双币种修复 |
| 13 | v3.1.0 | 小更新 | 2026-09-13 | Mac 显示端、统一组件、重置卡及套餐／统计修复 |
| 12 | v3.0.1 | Bug 修复 | 2026-09-13 | 完整项目列表、空项目显示、Mac 排序同步 |
| 11 | v3.0.0 | 大更新 | 2026-09-13 | 码伴品牌、手机优先、DeepSeek 余额与双布局组件 |
| 10 | v2.0.0 | 大更新 | 2026-09-13 | 手表导航修复与长期维护计划 |
| 9 | v1.0.0 | 大更新 | 2026-09-12 | 大／小更新分类与版本规则 |
| 8 | v0.8.0 | 大更新 | 2026-09-12 | 结束提醒显示项目名与任务标题 |
| 7 | v0.7.0 | 大更新 | 2026-09-12 | 所有版本下载与 Release 入口 |
| 6 | v0.6.0 | 大更新 | 2026-09-12 | 版本编号、版本索引及发布规范 |
| 5 | v0.5.0 | 大更新 | 2026-09-12 | Codex 项目分组与侧栏任务标题同步 |
| 4 | v0.4.0 | 大更新 | 2026-09-12 | 界面图库与功能导览 |
| 3 | v0.3.0 | 小更新 | 2026-09-12 | 修复 iPhone 总览三个入口跳转 |
| 2 | v0.2.0 | 大更新 | 2026-09-12 | 任务总览与逐项远程审批 |
| 1 | v0.1.0 | 大更新 | 2026-09-11 | 首次公开功能汇总 |

全部版本的固定源码下载入口见 [所有版本下载](docs/downloads.md)。

## v1.0.0 · 大更新 · 2026-09-12 · 更新 8 — 区分大更新与小更新

**对比上一版：** [v0.8.0 `a7e2919`](https://github.com/keeencra/codex-quota-watch-plus/commit/a7e2919e087df0c656515a75be8455547e89a8b5)。

### 新增内容

- 新增大更新／小更新的项目版本规则，首页、版本索引与下载列表显示更新类型。
- 为历史 8 个版本补充类型，保留既有版本号、标签和下载链接。

### Bug 修复

- 无新增 App Bug 修复，本次为版本规则及文档内容更新。

### 改进

- 迭代次数与版本号分开维护；新增内容按主版本递增，仅修 Bug 按修订号递增。
- 明确混合更新、必要修复文档和回归测试的分类，避免后续编号不一致。

### 验证与升级说明

- 核对首页、VERSION、日志及下载列表的版本／类型／累计次数一致，检查文档链接、历史下载映射和 Git 差异；发布后验证版本源码包及远端内容。
- 没有 App 或 Mac 服务代码变化，无需重新签名或安装。v1.0.0 是新编号规则的起点，不表示新增了兼容性或稳定性保证。

## v0.8.0 · 2026-09-12 · 更新 7 — 按项目与任务区分结束提醒

**对比上一版：** [v0.7.0 `105aaf7`](https://github.com/keeencra/codex-quota-watch-plus/commit/105aaf7f5581cafdadb96f3cc3a88522871081b3)。

### 新增内容

- 可开启「项目名 · 任务标题 · 本轮已结束」，Bark 与 ntfy 共用同一套身份匹配逻辑。
- 按结束事件所属会话读取 Codex 侧栏项目与标题；名称不可用时使用项目短名和任务短标识回退。

### Bug 修复

- **多任务提醒无法区分：** 多个任务同时结束时，此前都显示「Codex 本轮已结束」，即使附带目录名，同项目任务仍无法识别；开启新选项后显示对应项目与任务标题。

### 改进

- 发送和重试时读取最新侧栏名称，不依赖当前活跃任务；保留原有去重、过期和静音设置。
- 更新通知数据说明与启用步骤；标题只在开启选项时发送，不新增写入事件数据库或额度缓存。

### 验证与升级说明

- 133 项 Python 测试通过；新增测试覆盖两个并行任务、Bark／ntfy、去重、重试改名、缺失名称、长标题与默认关闭行为。
- 个人 Mac 后端已安装并重启通知服务，新选项已开启；使用本机元数据核对实际项目与任务标题。模拟投递测试不等于设备已收到新样式通知，设备展示需由后续真实任务结束确认。
- 只需更新 Mac Python 包、重启通知服务并启用 `include_task_identity`；iPhone／Watch App 无需重新安装。公开配置默认保持状态提醒。

## v0.7.0 · 2026-09-12 · 更新 6 — 所有版本下载入口

**对比上一版：** [v0.6.0 `b868fb5`](https://github.com/keeencra/codex-quota-watch-plus/commit/b868fb5ce06917ea4214558357b4113343ac796d)。

### 新增内容

- 新增所有版本下载页面，为历史 v0.1.0～v0.6.0 提供固定提交源码 ZIP。
- v0.7.0 提供同名 Git 标签和 GitHub Release；首页与更新日志增加下载导航。

### Bug 修复

- 无新增 App Bug 修复；本次为版本分发入口与文档更新。

### 改进

- 区分固定版本下载与持续变化的 main 下载，说明源码构建、签名及历史版本配套要求。
- 发布规范补充下载映射、固定版本入口及下载可用性检查。

### 验证与升级说明

- 核对历史版本对应提交，检查源码 ZIP 响应和文件格式、版本号一致性、文档链接及 Git 差异；发布后验证当前版本下载和远端内容。
- 无运行代码变化，已安装的手机、手表和 Mac 服务无需升级。

## v0.6.0 · 2026-09-12 · 更新 5 — 版本编号与迭代索引

**对比上一版：** [v0.5.0 `330c9b0`](https://github.com/keeencra/codex-quota-watch-plus/commit/330c9b0)。

### 新增内容

- 新增 `VERSION` 文件记录当前项目版本，README 顶部显示版本号和累计迭代次数。
- 为已有 5 个发布阶段补充连续版本号，并新增版本索引表，方便对照每次变化。

### Bug 修复

- 无新增 App Bug 修复；本次为版本记录与文档更新。

### 改进

- 将每次 GitHub 发布递增版本号、同步首页与日志写入维护规范；保留旧日期和更新序号，方便对照历史记录。

### 验证与升级说明

- 核对版本编号连续、VERSION 与 README／日志一致、文档链接有效，并检查 Git 差异格式及公开内容；发布后核对远端文件一致。
- 本次不改运行代码、App 签名或 Python 包版本，已安装用户无需重新安装。

## v0.5.0 · 2026-09-12 · 更新 4 — 按 Codex 项目分组并同步任务标题

**对比上一版：** [更新 3 `3d35e0e`](https://github.com/keeencra/codex-quota-watch-plus/commit/3d35e0e9c828ae3b2306a414e9ac769f34258fdc)。

### 新增内容

- 手机与手表任务列表按 Codex 项目分组，并显示每组任务数量；同名项目使用独立标识，不混到一起。
- 默认展示本机全部未归档任务，保留「进行中与待处理」筛选；没有采集到活动的任务标注「尚未监测」。
- 只读同步 Codex 原生项目归属，兼容桌面旧版的项目分配及目录匹配；项目和任务名称在刷新时更新。
- 更新手机任务列表截图，新增手表项目分组截图与使用说明，均使用虚构演示数据。

### Bug 修复

- **标题与侧栏不一致：** 此前仅读默认 `title`，用户重命名后仍可能看到最初的提示词／链接；现在优先读侧栏的 `name`，回退默认标题。标题缺失时显示带短标识的未命名任务。
- **项目归属不准确：** 此前只用工作目录最后一级作为项目名，任务移动到 Codex 项目或运行在工作树时容易分错；现在优先使用显式项目归属。
- **旧任务残留：** 此前旧活动记录可能继续显示已经归档或移除的任务；本机任务目录可读取时过滤这些记录，元数据不可用时才使用活动记录回退。

### 改进

- 已存在但尚未观察到活动的任务也可在列表中识别；它们不会被推断为运行中或已结束。
- 项目分组参考本机侧栏项目顺序，组内按最近活动／任务更新时间排序；只显示有可见任务的项目。
- 项目名、标题和归属只经认证任务接口送到自己的 App；不返回工作目录，不写入额度缓存或推送。

### 验证与升级说明

- Python 测试覆盖重命名、旧版归属、同名项目、目录边界、未监测状态、归档与删除过滤、元数据损坏回退；Swift 测试覆盖分组、筛选、标题和旧接口兼容。
- 124 项 Python 测试与 66 项 Swift 测试通过，个人签名构建通过；在本机认证接口核对了实际侧栏标题与项目归属。
- 模拟器验证分组、标题、进行中筛选及任务详情跳转；新版已安装并启动到个人 iPhone 与 Apple Watch，Mac 网关已更新。本地数据接口升级后仍需复验兼容性，不代表支持其他主机或云端项目。
- 更新 Mac 后端、重新安装 Python 包并重启 HTTPS 网关；重新构建和安装 iPhone／Watch App。通知服务不需要为项目显示重新配置。

## v0.4.0 · 2026-09-12 · 更新 3 — 界面图库与功能导览

**对比上一版：** [更新 2 的主分支提交 `8b20906`](https://github.com/keeencra/codex-quota-watch-plus/commit/8b20906ff1a0fc262eaea970882daa631f4951e9)。本轮为文档与展示更新，App 运行代码沿用上一版。

### 新增内容

- 新增 9 张本项目模拟器界面截图：手机总览、任务列表、任务详情与审批详情，以及手表总览、任务进展、待审批列表、审批详情与额度页。
- README 增加界面图库、从 Mac 开始任务到手表处理审批的使用流程，以及手机／手表／Mac 功能对照表。
- 新增 [界面与功能导览](docs/feature-tour.md)，说明三个入口、任务筛选、审批步骤、额度、小组件、通知与外网使用条件。
- 新增仓库维护规范，要求今后每次同步说明比较基线、新增内容、Bug 修复和验证结果。

### Bug 修复

- **无新增 App Bug 修复。** iPhone 三个入口的导航修复已在上一版发布，见下方更新 2；本轮继续包含该修复。

### 改进

- 此前首页主要是文字与一张示意横幅；现在可以直接对照手机和手表截图了解实际操作。
- 将此前同一天混合记录的功能更新与导航修复拆开，补充旧表现／新表现及历史比较链接。
- 所有新截图明确标注模拟器与虚构演示数据，不使用个人任务、Token 或借鉴项目的截图。

### 验证与升级说明

- 演示构建在 iOS / watchOS 26.5 模拟器运行，逐页核对截图与实际页面；审批数据在展示构建中只读，不执行真实命令。
- 检查文档本地链接、图片完整性及 `git diff --check`；发布前后核对 Git 文件内容一致。
- 本轮不改 App 或 Mac 服务代码；上一版已安装的用户无需重新签名或安装。演示构建只用于截图，不安装到实体设备。

## v0.3.0 · 2026-09-12 · 更新 2 — 修复 iPhone 总览跳转

**对比上一版：** [`bf05152` → `8b20906`](https://github.com/keeencra/codex-quota-watch-plus/compare/bf05152a7338bb2f410b4e416c7067a640bf7d18...8b20906ff1a0fc262eaea970882daa631f4951e9)。

### 新增内容

- 无新增功能。

### Bug 修复

- **触发条件：** 在 iPhone 总览点击「运行中」「待审批」或「剩余额度」。
- **之前：** 三个 NavigationLink 放在同一个 Form 行中，点击区域相互干扰，三个入口都可能进入剩余额度页。
- **现在：** 每个入口各占独立表单行，「运行中」进入任务列表，「待审批」进入审批列表，「剩余额度」进入额度详情。

### 改进

- 保留三种卡片颜色与分组外观，隐藏组内分隔线；手表原有独立跳转不变。

### 验证与升级说明

- 在 iPhone 模拟器逐项点击，确认分别显示「任务」「待审批」「剩余额度」。
- iOS 模拟器构建和个人签名构建成功；修复版已安装并启动到项目所有者的 iPhone。模拟器路由验证不代表所有真实审批请求均已端到端测试。
- 使用旧版的其他用户需要重新构建并安装 iPhone App；Mac 服务无需因这项导航修复重启。

## v0.2.0 · 2026-09-12 · 更新 1 — 任务总览与逐项远程审批

**对比上一版：** [`f6bdab0` → `bf05152`](https://github.com/keeencra/codex-quota-watch-plus/compare/f6bdab02cf9cd1bb8988b977ce8c3f256534fe22...bf05152a7338bb2f410b4e416c7067a640bf7d18)。

### 新增内容

- **任务总览首页**：手机与手表集中显示运行中任务、实时待审批及剩余额度，分别进入详情。
- **任务详情**：显示任务标题、项目、实际活动阶段、状态与最近五次阶段变化；支持进行中／全部任务筛选。
- **独立任务接口**：新增认证 `/tasks`，按会话取最新一轮统计，不再依赖额度快照中的最近十条记录；过旧状态单独提示。
- **逐项远程审批**：接入适用的桌面原生命令审批与 `PermissionRequest` Hook，手机／手表查看完整操作后批准本次或拒绝本次。
- **审批生命周期保护**：一次性凭据与操作指纹校验，等待进程心跳、到期失效、消费回执及重复提交处理；不提供永久允许或离线批准。
- **提醒补充检查**：增量日志观察器与 Hooks 去重，补充结束、中断和等待回复状态；长时间无活动时提醒可能停滞。
- **项目名提醒选项**：可在通知标题附上项目目录名，继续使用静音推送。
- **项目首页与更新日志**：以本项目的任务、审批、额度及外出使用场景重写 README，加入独立绘制的功能示意图与文档导航。

### Bug 修复

- **超长日志行阻塞：** 工具结果超过单次读取预算时，观察器可能停在同一位置；改为分块跳过超长行，再继续读取后续任务事件。
- **任务标题缺失：** `CODEX_HOME` 使用 `~` 路径时无法定位日志；展开用户目录并规范化路径后可读取标题。

### 改进

- 手机将配对、通知和诊断设置折叠收纳，统一首页入口。
- 调整手表卡片间距，使 Ultra 尺寸首页可同时显示三项总览；改善手机浅色模式对比度及导航箭头。
- 连接失败显示未知数量并提示旧记录，避免把缓存状态当成实时运行数。
- 任务标题与审批详情不进入额度缓存、小组件和推送；阶段使用固定活动描述。

### 验证与升级说明

- 发布检查通过：118 项 Python 测试、64 项 Swift 测试及未签名 Xcode 构建。


1. 更新 Mac 后端，重新安装 Python 包，重启任务通知进程与 HTTPS 网关。
2. 用 Xcode 重新构建、签名并安装 iPhone／Watch App。
3. 基础额度配对不能自动启用所有任务功能，请按 [任务总览](docs/task-dashboard.md) 和 [远程审批](docs/remote-approval.md) 配置。

远程审批目前支持范围有限，原生文件变更审批、文字问答等仍需在 Mac 处理；Codex 升级后需要复验本机接口兼容性。任务结束表示一轮处理结束，不等于整个项目完成。

## v0.1.0 · 2026-09-11 — 首次公开功能汇总

**比较基线：** 此前公开代码的首次汇总。本次按已有发布阶段追溯编号为 v0.1.0，不补造更早的发布记录。

### 新增内容

- Plus / Pro 等套餐标签与实际额度窗口识别。
- 认证 HTTPS 网关与固定 ngrok 地址部署，支持外网读取额度。
- iPhone、Apple Watch 额度同步，以及手机小号／中号小组件独立刷新与离线缓存提示。
- Codex Hooks 任务记录，Bark 静音提醒及 ntfy 兼容；推送失败重试与过期处理。
- 自动签名检查及续签安装工具、私有配置模板和定时运行说明。
- 清理个人部署配置后公开源码，保留 AGPL-3.0 及任务通知相关 MIT 声明。

### Bug 修复

- 额度窗口显示：按实际返回的窗口渲染，避免仅依据套餐名称推断限制。
- 小组件刷新：加入独立读取与刷新入口，缓解只依赖手机 App 缓存造成的旧数值展示；后台更新时间仍由系统安排。

### 改进

- 默认使用 Bark 静音通知，保留通知镜像与状态展示。

### 验证与升级说明

- 此条目整理自当日已公开的代码与提交记录；具体功能验证见对应提交与部署文档，不补写无法核实的测试结果。
- 首次使用按 README 安装 Mac 服务，并构建、签名、安装手机和手表 App。
