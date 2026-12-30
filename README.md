<div align="center">

> **码伴 4.9 正式版（v4.9.0 · 小更新）** 全面升级 Mac 灵动岛深度交互与 AI 工作流闭环：新增**已绑定全模型 Bento 总览首屏**（未绑定 AI 自动隐藏、触控板水平双指切页与 `0.24s` 平滑插值）、**图钉驻留（Pin）与三档防误触展开策略**（含贴顶深推 `2.5pt`）、**`42pt` 无焦点滑出事件微胶囊**、**零切窗原地安全审批台**（原生 `SQLite3` 直连本机 `0600` 审批库校验 `nonce` 与 SHA-256 指纹，岛内一键允许/拒绝 Codex 与 Claude Code 请求）、**纯本机 AI 上下文投喂暂存架**（拖拽触岛/喂桌宠即存，一键复制 POSIX 安全转义路径/`@路径`/Markdown 包与快捷 Prompt 胶囊）、**顶岛 ⇄ 桌宠番茄专注同频**，以及纯第一方 **额度重置预告 2.0**（扩展支持 **Codex / Antigravity / Claude** 三模型公开预告切换、近 90 天重置节律 4 宫格统计、直达 `在 X 查看原帖 ↗` 与本机真实额度到账双核实）。 [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.9.0/CodeCompanion-v4.9.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729)

# 码伴 · CodeCompanion

**当前正式版：码伴 4.9（v4.9.0 · 小更新 · 第 43 次迭代）**。4.0 正式版起发行 Mac 双架构通用 DMG 安装包（不含 4.0+ 客户端及后端源码；v3.11.0 及更早历史版本归档保留在[所有版本下载](docs/downloads.md)）。[首次打开放行说明](#开始部署) · [查看各版本变化](CHANGELOG.md#版本索引)

重大升级才升第一位；常规功能与局部改进升第二位，Bug 修复升第三位；日志、介绍与配图等文档修改不升版本。详见[版本规则](docs/versioning.md)。

### 桌面看额度，出门看任务。

Mac 灵动岛 Bento 总览 · 零切窗原地安全审批 · 重置预告 2.0（三模型 + 近 90 天节律） · AI 上下文投喂暂存架 · iPad 工作台 · 五模型同构双环 · 3D AI 拟人桌宠剧场 · 余量冲刺与项目算力账单 · 远程审批（Codex & Claude Code） · 四端独立外观 · 防休眠护航 · 7 日零隐私战报卡 · 控制中心三件套

[所有版本下载](docs/downloads.md) · [界面展示](#界面展示) · [开始部署](#开始部署) · [更新日志](CHANGELOG.md) · [功能文档](#功能文档) · [反馈问题](https://github.com/keeencra/codex-quota-watch-plus/issues)

<img src="docs/assets/brand/codecompanion-master-v3.0.0.png" alt="码伴新图标：绿黄额度环、终端符号和任务确认勾" width="180">

<img src="docs/assets/brand/codecompanion-hero-v3.0.0.svg" alt="码伴：手机独立使用，Apple Watch 可选，Mac 提供数据" width="100%">

*功能示意图，数字为演示数据。*

</div>

**码伴 · CodeCompanion**（原 Codex Quota Watch Plus）是一套连接 Mac、iPhone、Apple Watch 与 iPad 局域网看板的 AI 开发助手。**Mac 显示端可独立使用；配合 iPhone 查看任务、五模型额度及处理审批，Apple Watch 与 iPad 工作台为可选扩展。** 四端支持双向同步六套深浅主题（任一端可独立关闭同步），并通过同一套状态灯与“需要你”收件箱判断何时需要回来处理：Mac 灵动岛横条、小组件与移动端统一采用「外环短周期 + 内环长周期」同构双环，全面覆盖 **Codex、Claude、DeepSeek、Antigravity、Kimi 五款 AI 额度**（灵动岛首屏默认聚合展示**已绑定模型的 2×2 Bento 总览**并自动隐藏未绑定服务，支持**图钉驻留（Pin）**、**三档防误触触发**、`42pt` 无焦点滑出事件微胶囊与水平双指轻扫切页；设置页按「已连接 / 未连接」分区管理，支持全部接入方式自选与多账号额度档案快切），内置**零切窗原地安全审批台**（Mac 岛内直连 `0600` SQLite 审批库一键允许/拒绝 Codex 与 Claude Code 请求，与手机/手表互锁核销）与**纯本机 AI 上下文投喂暂存架**（拖拽文件/截图触岛或喂给桌宠即存，一键复制 CLI 安全转义路径或 Markdown 上下文包），配备 **8 款 3D 粘土人桌宠（5 款社区公认 AI 拟人角色 + 3 款萌宠/经典）** 支持多动作剧场、点击弹出当前账号额度卡、工作/空闲双对话框随机发言及**顶岛 ⇄ 桌宠 ⇄ iPad 番茄专注同频**；同时提供纯第一方 **额度重置预告 2.0**（支持 `Codex / Antigravity / Claude` 三模型公开预告切换、近 90 天重置节律 4 宫格统计、直达 X 原帖与本机真实到账双核实）、重置前余量冲刺规划器、项目级多 AI 算力账单归因、每日预算护栏与定时早晚报、夜间免打扰分级静默推送、短窗突发掉电告警、活跃 AI 任务智能防休眠护航、六套主题零隐私「7 日 AI 开发战报」分享卡与免命令行图形化 Bark / ntfy 推送中心；移动端支持 **Codex 与 Claude Code 远程实时审批**、白名单安全工作区远程新建 Codex 任务、长任务卡死看门狗安全中断、Cursor / Windsurf 本地零凭据任务观测、单手续聊快捷短语、锁屏 Live Activity 深链、Siri / 操作按钮与 iOS 18+ 控制中心三件套。

Mac 服务仍需在线提供数据；外出使用需配置 HTTPS。独立品牌保留原有开源许可证、版权与上游致谢。

它适合已经使用 Mac 运行 Codex，希望在离开桌面时仍能掌握任务进展的人。项目由 **keeencra** 持续维护，包含原生 Mac 灵动岛面板、Mac／iPhone 小组件、手机与手表 SwiftUI App、Python 后端及部署脚本。

**从小红书旧帖来的朋友：你找对项目了。** 本项目原名 **Codex Quota Watch Plus**，现更名为 **码伴 · CodeCompanion**；仓库地址仍为 `keeencra/codex-quota-watch-plus`，旧链接继续有效，v1.0.0 等历史源码仍可下载。

## 三端查看 Mac 状态

下图依次为 Mac 原生卡片离屏渲染（真实读数、通用设备名）、iPhone 和 Apple Watch 真机截图。

<img src="docs/assets/v3.11.0-mac-earbuds.png" width="490" alt="Mac 耳机圆环和分项电量">

<img src="docs/assets/v3.11.0-iphone-status.png" width="300" alt="iPhone 系统性能和设备电量"> <img src="docs/assets/v3.11.0-watch-batteries.png" width="200" alt="手表电量环与鼠标、键盘图标">

## 当前版本能做什么

| 使用场景 | 当前能力 |
| --- | --- |
| Mac 更新 | 在「设置 → 关于」分别管理自动检查和自动安装。自动安装默认关闭，只安装通过签名和公证检查的正式版 |
| AI 任务防休眠护航 | 有活跃或待确认 AI 任务时自动阻止 Mac 空闲休眠断联（空闲满 3 分钟或笔记本离电 `<=20%` 自动释放），支持定时护航及手机、手表远程开关 |
| 智能选模与 7 日战报 | Mac、iPad、iPhone 与 Apple Watch 智能提示 12 小时内临期高余量窗口或低余量分流备选模型；支持按 6 套主题离线导出零隐私「7 日 AI 开发战报」PNG |
| 全局快捷键与 3D AI 桌宠 2.0 | 免辅助功能权限全屏呼出工作台（`⌃⌥M`）与直达待确认客户端（`⌃⌥↩`）；内置 8 款 3D 粘土人桌宠（5 款公认 AI 拟人 + 猫/狗/经典），支持多动作剧场、点击弹出当前账号额度卡、工作/空闲双对话框随机发言、番茄专注钟、自适应追踪与 `0/1/4/12/60fps` 省电引擎 |
| Siri 与控制中心三件套 | iPhone 支持 Siri 语音、快捷指令与操作按钮速查微双环额度卡片、查询待审批任务或切换 Mac 防休眠；提供 iOS 18+ 控制中心三件套（刷新额度 / 切换 Mac 防休眠 / 待审批直达）与锁屏 Live Activity 深链直达 |
| iPad 常驻看板 | 在 Mac「设置 → 通用」直接扫描固定 `:8790` `.local` 双栈二维码（支持主屏幕图标令牌固化永久免重配与整段链接粘贴），支持单窗口 Codex Bento 紧凑排布与四模型详情页双栏等高齐平、四端皮肤同步、远程防休眠控制、六主题 Canvas 7 日战报卡与 Claude Code 按需趋势展示 |
| 切换外观与单端独立配置 | Mac、iPad、iPhone、Apple Watch 四端双向同步六套深浅主题（LWW），并支持任一端单独关闭同步以保留本端独立外观 |
| 五模型额度与已连接分区 | 统一管理 Codex、Claude、DeepSeek、Antigravity、Kimi 五款 AI 额度（含 Claude 本机 OAuth 与主站网页、Kimi 原子锁 OAuth 自动续期与 API Key），按「已连接 / 未连接」分区展示并支持最多 5 份多账号档案快切 |
| 冲刺规划、项目账单与预算护栏 | 提供重置前余量冲刺规划器与四端一键冲刺模式、跨 5 款 AI 的零路径项目级 7 日算力账单排行与匿名 PNG 导出、每日 Token/费用预算护栏（80%/100% 分流）与定时零隐私早晚报 |
| 远程指挥、看门狗与 IDE 观测 | 手机与手表支持 Codex 与 Claude Code 远程实时工具审批、iPhone 白名单安全工作区远程新建 Codex 任务、长任务卡死看门狗二次确认优雅中断、单手续聊快捷短语及 Cursor / Windsurf 本地任务零凭据观测 |
| 夜间免打扰与异常掉电告警 | 支持北京时间夜间静默降级推送与紧急审批/耗尽穿透；实时监测 5h/7d 短窗突发高消耗掉电告警与速率徽章，并支持跨波次与日期级官方重置预告 |
| 只在 Mac 使用 | 顶部灵动岛支持单屏或所有屏幕、图钉驻留（Pin）与三档防误触触发（标准悬停 / 贴顶深推 `2.5pt` / 仅点击或 `⌃⌥M`），首屏默认聚合已绑定 AI 的 Bento 双环总览（未绑定自动隐藏，支持水平双指轻扫切页）并配备 `42pt` 无焦点滑出事件微胶囊；支持岛内直连 SQLite 零切窗原地允许/拒绝 Codex 与 Claude Code 审批，以及纯本机拖拽 AI 上下文投喂暂存架 |
| 离开电脑看设备 | 手机和手表查看 Mac 性能、内存 `GB` 用量、磁盘与网络状态、电池、蓝牙外设分项电量及远程防休眠护航状态，读数带采样时间 |
| 锁屏看任务 | 实时活动与灵动岛展开态显示优先状态、待处理胶囊、数量和最近同步时间；系统标记过期后显示「等待同步」 |
| 手机看额度 | 统一圆角卡片栈查看四款 AI 双环余额、重置倒计时、Codex 今日输入/输出/缓存分项与 24 小时分布、近 7 天每日 token 及 7 天或 Kimi 30 天月度预计用尽时间 |
| 手机续聊 | 从任务详情打开「回复与续聊」，查看本轮结果、追加指令并核对原聊天新回复 |
| 手机看进展 | 按 Mac 侧栏分区查看项目与独立任务，保留任务标题、运行阶段、支持的待审批请求及 Codex / DeepSeek Harness 脱敏只读摘要 |
| 判断何时回来 | Mac 悬停面板、iPhone 与 Apple Watch 使用同一套红／橙／蓝／绿状态灯；“需要你”收件箱优先列出待审批、待回复和异常任务 |
| 桌面随时查看 | Mac 与 iPhone 均从一个「码伴」入口添加小／中／大号组件，支持 Codex / Kimi / Antigravity 同构双环、距重置倒计时及单色与着色渲染半透明轨道 |
| 智能叠放看任务 | 手表任务卡显示优先类别、数量和同步时间，数据过期后显示「等待同步」 |
| 手表抬腕查看 | 支持圆形同心双环与中央矩形全彩/单色表盘组件；首页直看智能选模建议、并排「运行中 / 待审批」、三模型 `5h` 与双窗重置摘要、Mac 内存/磁盘/网络及防休眠开关 |
| 多端窗口吸附桌宠 | Mac 透明悬浮桌宠支持全生态窗口吸附或桌面常驻兜底，支持直接拖拽文件/截图「喂给桌宠」直存顶岛暂存架并自动复制 CLI 引用，番茄专注倒计时与防休眠护航同频同步至 Mac 顶岛横条与 iPad 工作台 |
| 五模型额度与重置预告 2.0 | Mac 横条同构双环与 Bento 工作台统一查看已连接的 Codex、Claude、Antigravity、Kimi（含 OAuth 自动续期与后台看门狗）、DeepSeek 额度、续航与桌面小组件；内置纯第一方 `Codex / Antigravity / Claude` 三模型公开重置预告、近 90 天重置节律 4 宫格统计、X 原帖直达与本机真实到账核实，全端固定北京时间（UTC+8） |
| 图形化推送与零换证续签 | 免命令行配置 Bark / ntfy、夜间免打扰与测试推送；支持离线服务一键拉起、7 天个人签名同周期零换证复用防掉信任及 Wi-Fi CoreDevice 无线续签预检 |

![锁屏任务状态与过期提示，虚构数据示意图](docs/assets/v3.8.0-live-status.svg)

![手表任务卡从显示运行数量切换为等待同步，虚构数据示意图](docs/assets/v3.9.0-watch-tasks.svg)

![iPhone 7 天额度的预计用尽时间与缺失窗口说明，虚构数据示意图](docs/assets/v3.10.0-iphone-quota.svg)

**最近更新（码伴 4.9 · 小更新）**　Mac 灵动岛新增已绑定全模型 Bento 总览首屏（自动隐藏未绑定 AI 并实时同步四宫格，支持触控板水平双指轻扫切页与 `0.24s` 平滑插值）、一键图钉驻留（Pin）与三档防误触触发（含贴顶深推 `2.5pt`）、`42pt` 无焦点滑出事件微胶囊、原生 `SQLite3` 零切窗原地安全审批台（覆盖 Codex 与 Claude Code）、纯本机拖拽 AI 上下文投喂暂存架与快捷 Prompt 胶囊、顶岛 ⇄ 桌宠 ⇄ iPad 番茄专注同频，以及纯第一方「额度重置预告 2.0」（独立开放 `Codex / Antigravity / Claude` 三模型公开预告切换、近 90 天 4 宫格节律统计与 X 原帖直达 + 本机真实到账双核实）。[完整更新日志](CHANGELOG.md)

![手机续聊流程示意，虚构数据](docs/assets/v3.7.0-conversation.svg)

## 三端状态灯：先看是否需要你

Mac 灵动岛显示待审批数量，展开后可选择事项。手机和手表可从「需要你」查看待处理任务。连接失败时会提示检查连接。[优先级、数据路径与隐私边界](docs/needs-you-inbox.md)

## 只用 Codex 也可以：三端自动适配

无需注册或配置 DeepSeek。未配置时，Mac 灵动岛、余额卡、用量趋势和明细列、手机与手表首页入口及组件余额区域自动隐藏；配置后查询失败仍展示异常，不误判为未配置。离线时保留上次快照，移除配置后在下一次成功采样同步布局。

[纯 Codex 布局与错误态对照](docs/codex-only.md)

## 手表表盘：额度与余额四行直达

支持中央矩形复杂功能槽位：第一行显示 Codex 下次重置日期，第二行显示剩余额度与百分比，第三行进度条独占整行，配置 DeepSeek 时第四行显示完整名称与分币种余额；未配置时收起这一行并增加行间距，查询失败保留异常。缺失数据不伪装为满额，数据过旧或刷新失败时显示缓存。

![v3.5.0-beta.1 四行手表组件布局示意，虚构数据，非实机截图](docs/assets/v3.5.0-beta.1-watch-complication.svg)

本项目已实现功能的布局示意，数值虚构，SVG 为可编辑源文件。用户已确认四行表盘和纯 Codex 布局正常；v3.5.1 进一步验证手机刷新后，手表 App 与手机更新到同一额度快照。后台调度仍由 watchOS 决定，常显效果未单独验收。安装新版后，长按表盘 → 编辑 → 中央矩形位置 →「码伴 · 额度与余额」。[部署、同步与恢复说明](docs/watch-complication.md)

## 手机与手表：分区、项目和任务保持一致

「全部任务」按 Mac 侧栏分区顺序显示，每个分区保留项目及直接放入的独立任务；空项目仍可见。重命名或移动分区后，前台刷新即可同步。「进行中与待处理」沿用同一层级筛选。

<img src="docs/assets/v3.3.2-sidebar-sections.png" width="330" alt="v3.3.2 手机分区、项目与任务层级，iOS 模拟器虚构数据">

本项目 SwiftUI 原生界面的 iOS 模拟器截图，全部数据虚构。手机支持 iOS 26 和 iOS 27，手表保留对应 watchOS 26／27 兼容；安装到 27 系统设备时使用 Xcode 27。最低部署版本未提高，具体测试范围见[系统兼容说明](docs/compatibility.md)。

## Mac 灵动岛与三端监测

Mac 显示端兼容 ChatGPT 新旧内置 Codex CLI 路径，每分钟尝试刷新额度；失败时保留旧值并标注“缓存”，不自动推测重置后的百分比。

悬停顶部横条，在 AI 额度页分别查看总览、每日明细、账户详情与任务。切到系统性能可看逐核负载、频率、温度与进程排行。切到无线设备可选最多两台固定到横条。齿轮打开设置，可选择显示屏、毛玻璃和大小。

**码伴 4.1 正式版**　新增多 AI 客户端窗口吸附桌宠（支持 Codex、Antigravity、Kimi、DeepSeek Harness 四端切换或自动跟随、独立记忆锚点、边缘磁吸与 5 套 3D 踢屁股互动表情）；Mac 与 iPhone／Apple Watch 重置预告升级为带提示音／时效性提醒并统一按北京时间（UTC+8）展示、本机核实到账后自动收口；客户端系统更新通知与「设置 → 关于」卡片直接展示本次「新增内容」与「Bug 修复」摘要。以下为 v4.1.0 原生视图离屏渲染，使用演示数据。

<img src="docs/assets/v4.1.0-pet-expressions.png" width="680" alt="码伴 4.1 多 AI 客户端窗口吸附桌宠与 5 套 3D 互动表情，原生资源离屏渲染">

| 「设置 → 桌宠」多端吸附配置 | 「设置 → 关于」更新明细卡片 |
| --- | --- |
| <img src="docs/assets/v4.1.0-mac-pet-settings.png" width="380" alt="v4.1.0 原生桌宠设置页离屏渲染，展示四端切换、开关与快捷停靠"> | <img src="docs/assets/v4.1.0-mac-about-update.png" width="380" alt="v4.1.0 原生关于页更新明细卡片离屏渲染，展示新增内容与 Bug 修复摘要"> |

**码伴 4.0 正式版**　AI 额度扩展为 Codex、Antigravity、Kimi 与 DeepSeek 四模型，顺序跟随常驻模块排序动态重排；支持 Codex 与 Antigravity 多账号公开重置预报（统一四栏格式与真实作者原帖直达）、套餐档位与订阅到期日自动提醒、四端 AI 只读任务状态与灵动岛吉祥物主题光环联动、Mac 左右停靠竖向侧栏，以及 Mac 四款三尺寸桌面小组件。性能进度条跟随采样平滑变化。下图为早期双模型阶段 Mac 原生视图离屏渲染，使用虚构数据。

<img src="docs/assets/v3.12.0-dev-mac-codex.png" width="368" alt="Codex 页显示两张可用的重置卡及各自到期时间">

手机和手表从首页打开「Mac 状态」。请先升级 Mac 显示端和 HTTPS 网关，保持两者运行。页面关闭后暂停请求。移动端通过配对连接读取性能摘要、设备类别和电量。开发版还同步 Mac 型号和外设显示名（含自定义名称）。旧版 Mac 未提供名称时按类别显示。硬件读数取决于系统上报。

每日 token 按本地最近 7 个公历日统计。Codex 来自本机会话增量，含缓存输入但不重复相加；DeepSeek 来自本机工具调用记录，不包含其他软件或设备。Antigravity 与 Kimi 读取本地用量日志。四张图使用独立刻度，0 表示无已记录用量，— 表示记录不可用；这些数值不是账户全量账单。最近任务累计用量与按日用量分别标注。

只使用 Mac 或 iPad 看板时，直接[安装通用 DMG](#开始部署)即可。

v4.0.0 本地版支持在「设置 → 通用 → 手机与手表 → 远程配对」验证自己的 HTTPS 网关。手机扫描一次性配对码，手表自动同步。网关和客户端都需支持此版本。[远程配对步骤](docs/enhancements.md)

## 小组件：一个入口，三种尺寸

Mac 和 iPhone 均通过一个 **码伴** 入口添加小号／中号／大号组件。小号快速看额度，中号兼顾余额与用量，大号展示额度、重置卡与余额详情。未配置 DeepSeek 时保留相应的 Codex 布局；套餐窗口以实际返回数据为准。

| 小号 · 额度速览 | 中号 · 额度与余额 | 大号 · 账户总览 |
| --- | --- | --- |
| <img src="docs/assets/v3.2.0-widget-small-plus.png" width="200" alt="小号组件，v3.2.0 原生离屏渲染、虚构数据"> | <img src="docs/assets/v3.2.0-widget-medium.png" width="320" alt="中号组件，v3.2.0 原生离屏渲染、虚构数据"> | <img src="docs/assets/v3.2.0-widget-large-pro.png" width="300" alt="大号组件额度、重置卡倒计时和余额，v3.2.0 原生离屏渲染、虚构数据"> |

以上为本项目 SwiftUI 视图离屏渲染及虚构数据；v3.3.2 沿用这套组件布局，实际系统着色效果可能不同。Mac 组件显示近期任务用量，手机组件显示今日用量，采样口径不同；灵动岛每日统计另行展示。[添加方法、刷新与其他场景](docs/widgets.md)

## 码伴 4.9 更新详情

### 新增内容

- **Mac 灵动岛「AI 额度 Bento 全模型总览首屏」、图钉驻留（Pin）、三档防误触与无焦点事件微胶囊**。展开灵动岛默认进入 **`总览`** 首屏，同屏以 Bento 双环卡片聚合全部已连接 AI 服务余量、今日堆叠总消耗、一键余量冲刺、7 日战报与临期智能选模（点击任意卡片直达单模型详情，支持触控板水平双指轻扫切页与展开态 `0.24s` 缓出插值，收起态维持 `0 Hz` 零功耗）；顶栏新增 **`📌` 图钉驻留按钮**（保持 `.nonactivatingPanel` 零抢焦点常驻，手动收起或切屏自动解钉）与三档防误触触发策略（`标准悬停` / `贴顶深推 2.5pt` / `仅点击或 ⌃⌥M`，保护全屏浏览器顶部切标签不误触）；新增 `42pt` **无焦点滑出事件微胶囊**承载待审批、异常告警、掉电激增、重置动态与任务完成 5 类边沿事件（支持优先级抢占、同类原地合并、悬停暂停倒计时、夜间勿扰门控与空闲 `0 Hz` 停表）。
- **额度重置预告 2.0（纯第一方三模型监测 + 近 90 天节律 4 宫格 + 本机到账双核实）**。依托码伴自建第一方官方 X 采集链路（零第三方受限数据源依赖），新增 **Claude** 官方源重置与双倍扩容识别（`/public/v1/claude-notices`），在 Mac 工作台与 iPad `:8790` 看板支持 **`Codex | Antigravity | Claude` 三模型公开预告独立切换**（无需绑定个人账号即可查阅官方预告与统计）；突破 7 天动态窗口限制，新增 18 小时波次去重的 **近 90 天重置节律 4 宫格**（`近 90 天额度重置`、`近 90 天发重置卡/扩容`、`典型间隔`、`上次额度重置`），重构为「左栏官方公开动态 + 直点 `在 X 查看原帖 ↗` ⇄ 右栏码伴独有本机真实额度恢复核实」双栏 Bento 卡片。
- **Mac 灵动岛「零切窗原地安全审批台」、纯本机「AI 上下文投喂暂存架」与顶岛 ⇄ 桌宠双生协同**。新增 `LocalApprovalBridge` 通过系统原生 `SQLite3` C API 直连本机 `approvals.sqlite3`（强制 `lstat` 当前用户所有权、严格 `0600` 权限拒绝 `0644` 越权文件、`8s` 守护心跳、`<=16KB` 体积及 `BEGIN IMMEDIATE` 事务内常量时间校验 `nonce` + SHA-256 参数指纹），在灵动岛内嵌审批卡与顶栏审批浮层提供完整命令预览及 **`✓ 允许本次` / `✕ 拒绝`** 原地决策（同时支持 Codex 与 Claude Code，与手机/手表实时互锁核销）；新增 100% 纯本机零上传 **AI 上下文投喂暂存架**（拖拽文件/截图/报错文本触碰灵动岛自动展开驻留、支持批量拖出、一键复制 POSIX 单引号安全转义路径 / `@路径` / Markdown 上下文包、`0700` 临时截图清空即物理销毁及 `0600` 自定义快捷 Prompt 胶囊）；打通**顶岛 ⇄ 桌宠双生协同**（拖拽文件直接喂给桌宠即触发欢呼跳跃、存入暂存架并自动复制 CLI 引用；桌宠番茄专注倒计时与防休眠护航实时同频至 Mac 顶岛动态胶囊与 iPad `:8790` 顶栏）。

v4.9.0 · 原生视图离屏渲染，使用虚构演示数据。

![码伴 4.9 Mac 灵动岛 Bento 全模型总览首屏、已绑定自动过滤、图钉驻留、无焦点事件微胶囊与额度重置预告 2.0](docs/assets/v4.9.0-island-bento-overview-and-reset-forecast.png)

### Bug 修复与交互改进

- **修复未绑定的 AI 服务仍显示在灵动岛个人额度栏，以及异步额度刷新未实时同步至 Bento 总览四宫格的问题，并将个人账号过滤与公开重置预告解耦**。灵动岛紧凑横条、顶部模型 Tab、Bento 额度网格、今日总消耗与智能选模现严格仅展示已连接服务（未绑定 `Claude` 等自动隐藏零占位，并在每次异步刷新后实时同步 `connectedProviders`），而「额度重置预告 2.0」卡片保持开放 `Codex | Antigravity | Claude` 全部三家公开预告切换（未绑定模型右栏友好注明未连接个人账号、不读取本机额度）。

![之前（v4.8.1）→ 之后（v4.9.0）零切窗原地安全审批台、纯本机 AI 上下文投喂暂存架与顶岛⇄桌宠双生协同对比](docs/assets/v4.9.0-inline-approval-and-context-shelf.png)

## 码伴 4.8.1 紧急修复与看板改进

- **Mac 端额度刷新管道死锁根治**：`CodexUsageReader` 移除 `/usr/bin/sqlite3` 子进程与管道，改用系统原生只读 `SQLite3` C API（`1500ms` busy timeout + `substr(1, 240)` 截断），消除超长会话标题写满 `16KB` 缓冲导致的永久阻塞；同步加固 `AccountUsageReader` 非阻塞排空与 `AppDelegate.refresh()` `45s` 看门狗自愈。
- **iPad 工作台排版修复与 Bento 重构**：补齐根级 `--accent` 并替换全部未定义 `var(--panel)` / `var(--border)`，修复战报弹窗透明叠字、项目进度条隐形与底栏胶囊撑高，为 `#cards` 增加横竖屏最小行高与四主标签页纵向滚动保护；单窗口 Codex 升级为左右 Bento 三块紧凑排布（大圆环 + 进度条 + 今日 Token + 近 7 日迷你微柱），四模型详情页实现双栏等高齐平。

v4.8.1 · WebKit 真实 iPad 看板前端资源离屏渲染，全部数字与项目名为虚构演示数据。

![v4.8.1 iPad 工作台总览页 Codex Bento 单窗口与 AI 额度双栏 528px 等高齐平实测渲染](docs/assets/v4.8.1-ipad-bento-overview-and-detail.png)

## 码伴 4.8 更新详情

### 新增内容

- **五模型 AI 额度全链路扩展（新增 Claude）与「已连接 / 未连接」统一账号工作台**。新增 Claude 全链路支持（本机 Claude Code OAuth 免弹窗只读识别与 `claude.ai` 网页登录，打通 Mac 灵动岛暖橙双环、悬停工作台 `5h / 7d / Sonnet / Opus` 窗口、7 日 Token 与选模预警；iPad 按需透传 Claude 动态与趋势）。Mac「设置 → AI 额度」重构为 **「已连接服务」**（统一简洁标题 `Codex / Claude / DeepSeek / Antigravity / Kimi` + 状态点 + 全方式分段选择器 + 统一底部标准操作栏）与紧凑 **「未连接 · 可添加服务」**；`+ 添加账号` 弹窗支持 5 家全部方式现场校验（含 Kimi 兼容官方 `proper-lockfile` 原子锁自动续期的本机 OAuth、独立钥匙串 API Key 与主站网页），并支持保存最多 5 份 Codex / DeepSeek 多账号档案快切。
- **码伴桌宠 2.0：8 款 3D 粘土人 AI 拟人角色多动作剧场、点击弹出额度卡与双态随机发言**。内置 8 款 3D 潮玩/粘土人级透明精灵（置顶 5 款公认 AI 拟人：`鲸鱼女仆娘 · DeepSeek`、`橙发圣女 · Claude`、`白龙娘前辈 · ChatGPT`、`异色瞳猫娘 · Gemini`、`月光长卷姬 · Kimi`，以及 `赛博橘猫`、`柴犬督军`、`经典阿码`，支持随活跃 AI 自动幻化；仅经典阿码保留自适应左右镜像飞脚踢击）。5 款 AI 桌宠具备 5 种点击趣味动作、4 幕运行剧场与 5 幕清醒挂机小剧场、蹦跳巡逻、梦泡打盹、惊醒伸懒腰与拖拽落地物理；**左键点击桌宠即弹出当前账号实时额度卡**（脚下全息双环跟随切换），区分深色终端工作对话框与柔和云朵空闲对话框并支持防连复随机发言，内置 25m/45m/5m 番茄专注钟、零食投喂与 `Lv.1`～`Lv.10` 成长羁绊，吸附扩展至 `Claude Code`、`Cursor`、`Windsurf` 与桌面常驻兜底。
- **余量冲刺规划器、项目级算力账单、预算护栏、夜间免打扰与多端远程指挥扩展**。新增重置前余量冲刺规划器与四端一键冲刺模式、跨 5 款 AI 的零路径项目级 7 日算力账单排行与 2x Retina 匿名 PNG 导出、每日 Token/费用预算护栏与定时零隐私早晚报、夜间免打扰分级穿透推送、短窗突发掉电速率徽章与主动告警，以及四端独立外观开关；移动端新增 **Claude Code 远程实时工具审批**、iPhone 白名单安全工作区远程新建 Codex 任务、长任务卡死看门狗二次确认优雅中断、Cursor/Windsurf 本地零凭据观测、iPad 远程防休眠与六主题 Canvas 战报卡、iPhone 锁屏 Live Activity 深链、iOS 18 控制中心三件套及单手续聊快捷短语。

v4.8.0 · 原生视图离屏渲染，使用虚构演示数据。

![码伴桌宠 2.0：8 款 3D 粘土人 AI 拟人角色多动作剧场、点击弹出当前账号额度卡与工作/空闲双对话框](docs/assets/v4.8.0-ai-pets-choreography-and-quota-card.png)

### Bug 修复与性能减负

- **修复 Codex 浮动 100% 满额窗口误造周期恢复记录吞掉次日预告，并打通日期级官方重置预告（`plannedDay`）**；修复 Mac 设置页 `Kimi · Kimi Code` / `Claude · Claude Code` 标题冗余、已连接操作按钮不统一与非网页模式冗余登录按钮；修复移动端常规更新频繁轮换 7 天描述文件触发 iOS 重置信任及 iPad 独立外观污染远端时间戳的问题。
- **全链路性能与占用减负**：桌宠窗口追踪由 20Hz 固定全量窗口轮询改为 `0.08s / 0.50s / 1.0s / 0Hz（休眠停表）` 自适应调度与 `MainActor.assumeIsolated`，新增 `4fps` 打盹省电档；移除重复 `.classic` 精灵字典、收紧 `NSCache` 并在关设置 15s 后与休眠自动回收，进程图标下采样至 `32×32`；补齐多端会话与 Claude 7 日 Token `(mtime, size)` 增量缓存并跳过未连接服务后台轮询，Mac 客户端桌面空闲 CPU 占用降低约 **75%～87%**（实测降至 `1.9%～3.5%`）。

![五模型 AI 额度（新增 Claude）、已连接/未连接统一设置工作台与 v4.7.0→v4.8.0 优化修复对比](docs/assets/v4.8.0-five-ai-quotas-and-connected-accounts.png)

![重置前余量冲刺规划器、项目级多 AI 算力账单、Claude Code 远程审批、白名单新建任务与看门狗安全中断](docs/assets/v4.8.0-sprint-ledger-and-remote-command.png)

## 码伴 4.7 更新详情

### 新增内容

- **iPad 工作台六套统一皮肤可视化选择与四端（Mac / iPad / iPhone / Apple Watch）双向同步**。iPad 设置弹窗新增 2×3 六款官方皮肤色卡网格（`码伴经典`、`黑曜石`、`摩卡丝绒`、`北欧极光`、`复古暖炭`、`纸墨晨光`）与「与其他端同步皮肤」开关，顶栏 `☾/☀` 按钮升级为一键轮换六套皮肤；双看板服务新增 `X-Board-Token` 严格鉴权的 `POST /api/theme` 接口，切换后即时唤醒 Mac 灵动岛横条与桌面小组件重绘，并与 iPhone、Apple Watch 按时间戳（LWW）双向同步。
- **双轮连续官方重置跨波次识别与全端同屏并列预告**。当官方连续发布今日与次日两轮额度重置时，iPad、Mac、iPhone、Apple Watch 与桌面/表盘小组件按波次独立核销，同屏高亮提示 **「今日重置已到账 · 明日 HH:mm 前还有一次重置」**（小组件与表盘为「今日已到账 · 明日 HH:mm 前再重置」），保留今日到账核实的同时醒目预告明日具体重置时间。
- **固定 `:8790` `.local` 双栈配对二维码、过重置点自动强刷与单模型缓存溯源**。Mac「设置 → 通用 → iPad 工作台」在检测到 `:8790` 独立看板在线时直接展示固定 `:8790` `.local` 配对二维码与复制入口；`:8790` 服务默认升级 `IPv6 + IPv4` 双栈监听（路由器换 IP 或切换有线/Wi-Fi 不断联）；iPad 在线时标注单模型 `缓存 MM-DD HH:mm` 徽章并在窗口过点后自动节流触发后台静默强刷。

v4.7.0 · 原生视图离屏渲染，使用虚构演示数据。

![iPad 工作台 2×3 六套统一皮肤色卡选择器与 Mac / iPad / iPhone / Apple Watch 四端双向 LWW 同步](docs/assets/v4.7.0-ipad-themes-and-four-end-sync.png)

### Bug 修复

- **修复 iPad 主屏幕图标（WebClip）每次打开需重新配对、单时间戳核销吞掉次轮重置预告、iPad 顶栏误锁极暗外观及 Mac Kimi 后台轮询停更**。移除 `manifest.json` 写死的 `start_url` 并在已配对态保留只读 `#token=` 片段，结合 `localStorage + SameSite=Strict Cookie + IndexedDB` 三重本地持久化与整段配对链接粘贴提取，根治桌面图标反复弹出配对；按波次区分已到账首轮重置与 `>12h` 未核销次轮预告，恢复次轮 Bark / ntfy 推送与 iPad 预告胶囊完整换行；为 Mac Kimi 补充 Timer 早退重挂、45s 离屏 WebKit 超时看门狗与后台静默强刷联动。

![双轮连续官方重置跨波次识别前后对比，以及 iPad、Mac 与 iPhone / Apple Watch / 小组件同屏并列展示](docs/assets/v4.7.0-dual-wave-reset-forecast.png)

![Mac 设置固定 8790 .local 双栈配对码、iPad 主屏幕图标令牌固化三重持久化与 Kimi 后台轮询自愈](docs/assets/v4.7.0-ipad-local-pairing-and-kimi-healing.png)

## 码伴 4.6 更新详情

### 新增内容

- **Kimi 月度重置与 30 天续航适配，全端统一「外环短周期 + 内环长周期」同构双环**。自动提取 Kimi 主站按订单日刷新的月度重置时间，联动智能选模建议、低余量预警、月度 `距重置` 倒计时与 30 天周期线性续航估算。当 Kimi 官方未返回 7 天窗口时，Mac 灵动岛横条、iPhone 与 Apple Watch 应用卡片、「所有额度」组件、圆形锁屏/表盘（`.accessoryCircular`）及中/大号桌面小组件统一绘制 **「外环 Code 5 小时 + 内环 主站月度总额」双环**；双窗口 Codex 与 Mac Antigravity 中/大号小组件同步升级为 `5 小时 + 7 天` 双环（单窗口套餐自动保持单环）。
- **Apple Watch 首页高密度升级与「Mac 状态」扩展**。手表首页新增紧凑可跳转「智能选模建议」卡片，Codex、Kimi、Antigravity 三张概览卡首屏同时展示 `5 小时` 剩余百分比、套餐标与双窗重置时间，「运行中 / 待审批」改为并排双列微卡片；手表「Mac 状态」补齐内存 `GB` 用量并新增「磁盘 / 网络」状态卡，7 日每日 Token 图新增 `今日 / 峰值` 副标题。
- **iPhone Codex 详情卡片栈统一、今日 Token 三列分项与 iPad 横向胶囊格看板**。iPhone 首页标题栏新增同步时间与离线缓存胶囊，Codex 详情页重构为统一圆角描边卡片栈并新增今日 `输入 / 输出 / 缓存` 三列分项与 24 小时节奏条，灵动岛展开态与 Siri 微双环额度卡片同步美化；iPad 工作台看板补齐 Kimi 月度高亮格与跳秒倒计时，四张总览卡与详情页统一为「左 `1:1` 固定圆环 + 右侧文字」横向胶囊格并增加常驻「重置卡」「重置预告」胶囊位。

v4.6.0 · 原生视图离屏渲染，使用虚构演示数据。

![Mac 灵动岛横条三枚同构双环、Kimi 与 Antigravity 中号双环小组件及手表/锁屏同心双环组件](docs/assets/v4.6.0-dual-rings-ribbon-and-widgets.png)

### Bug 修复

- **修复 iPhone 浅色主题首页 Codex 卡片白字发虚、Kimi 残留失效 7 天空槽位、Mac 跨标签页顶栏任务状态隐藏及 iPadOS 15.8 Safari 圆环重叠**。移除 `PhoneQuotaCard` 硬编码暗色环境，恢复「纸墨晨光（Flexoki）」与浅色经典主题高对比可读性；按实际下发窗口动态隐藏失效的 `7 天 · 官网未提供` 占位行并补齐 iPhone Kimi 锁屏矩形双行与小号重置时间；保持 Mac 工作台四个 AI 标签页顶栏全局任务状态常驻可见、折叠审批弹窗按模型动态跳转、精简 7 日柱状图拥挤极小整数，并锁定 iPad 看板圆环 `1:1` 尺寸消除旧版 Safari 横向挤压重叠。

![iPhone 浅色主题修复前后对比、Codex 详情卡片栈与今日 Token 分项、Apple Watch 首页高密度与 Mac 状态扩展](docs/assets/v4.6.0-mobile-light-theme-and-watch-density.png)

![Mac Kimi 紧凑双窗与 30 天续航、跨标签顶栏任务状态及 iPad 四模型横向胶囊格看板](docs/assets/v4.6.0-kimi-workspace-and-ipad-board.png)

## 码伴 4.5 更新详情

### 新增内容

- **AI 任务智能防休眠护航（Smart Awake · Mac 与手机/手表联动）**。活跃或待确认 AI 任务期间自动通过 `IOPMAssertion` 防止 Mac 空闲休眠断联（可选保持显示器常亮），任务结束满 3 分钟或笔记本离电电量 `<= 20%` 时自动释放，支持定时护航及 iPhone、Apple Watch 远程查看与切换。
- **临期余量智能选模建议条与六套主题零隐私「7 日 AI 开发战报」分享卡**。Mac 工作台、iPad 看板与 iPhone 首页智能提示 12 小时内临期高余量窗口（`>= 40%`）或低余量（`<= 15%`）备选模型；Mac 与 iPhone 支持按 6 套主题离线生成并复制/导出不含任何项目路径与会话标题的高清零隐私 7 日开发战报 PNG。
- **Mac 全局快捷键、悬浮桌宠「AI 监工省电态」与图形化远程推送中心**。免辅助功能权限支持全屏呼出工作台（`⌃⌥M`）与一键前置待确认 AI 窗口（`⌃⌥↩`）；桌宠新增活跃任务 `⏱ MM:SS` 计时胶囊、完成气泡、右键 45 分钟专注护航与 `0/1/12/60fps` 按需省电引擎；「设置 → AI 额度」支持图形化配置 Bark / ntfy、一键测试推送，健康面板支持一键拉起离线服务与 `<48h` 自动后台续签。
- **Siri / 快捷指令 / 操作按钮 / iOS 18+ 控制中心控件与多 AI 扩展**。iPhone 支持语音或操作按钮速查额度卡片、查询待审批任务、切换 Mac 防休眠及控制中心一键刷新；新增 Claude Code 本地 7 日用量与任务状态自动适配（未装自动隐藏）、Kimi CLI `wire.jsonl` 状态与 DeepSeek Harness 待确认脱敏只读摘要，并为 Kimi 中/大号小组件补齐 `距重置` 倒计时。

v4.5.0 · 原生视图离屏渲染，使用虚构演示数据。

![临期余量智能选模建议条与六套主题零隐私 7 日 AI 开发战报分享卡](docs/assets/v4.5.0-advisor-and-weekly-digest.png)

![AI 任务智能防休眠护航（Mac 与手机/手表联动）、图形化远程推送中心与离线服务自愈](docs/assets/v4.5.0-smart-awake-and-push-center.png)

### Bug 修复

- **iPhone 5 款小组件与 Apple Watch 表盘组件在单色/着色渲染模式下进度条恢复清晰可辨，修复安装版续签脚本路径与桌宠顶部胶囊点击盲区**。移动端与手表非全彩渲染模式下自动切换 `22%` 半透明轨道与系统强调着色、消除 `0%` 亮斑残影；修复 `~/Applications` 安装版点击「立即检查并续签」找不到续签脚本及桌宠顶部胶囊点击不响应的问题。

![全局快捷键、桌宠监工省电引擎、Siri 快捷生态、移动端单色组件修复前后对比与 Kimi 距重置倒计时](docs/assets/v4.5.0-pet-supervisor-shortcuts-and-widgets.png)

## 码伴 4.4 更新详情

### 新增内容

- **四模型低余量主动预警、多 AI 状态边沿提醒与一键唤起客户端**。Mac「设置 → AI 额度」新增低余量分级提醒（`20% / 15% / 10%` 预警加 `5%` 紧急）与 DeepSeek 余额提醒线，按周期去重并支持同步 Bark / ntfy；Antigravity、DeepSeek Harness、Kimi 支持防刷屏状态边沿提醒与分来源开关；点击灵动岛「需要你」或桌宠头顶「待处理 ›」一键前置对应 AI 客户端。
- **手机与手表四款 AI 近 7 天每日 token 与多模型续航估算，Antigravity 小组件新增距重置倒计时**。iPhone 与 Apple Watch 同步显示四款 AI 近 7 天每日 token 柱状图与合计，7 天窗口续航估算扩展至 Antigravity 与 Kimi Code；Mac 与 iPhone Antigravity 中号、大号小组件新增 `距重置 X天Y小时 / X小时内`。
- **配套服务与 7 天个人签名健康自检面板及只读待确认摘要**。Mac「设置 → 通用 → 手机与手表」汇总局域网同步、双 iPad 看板、`8787`、`8788`、推送通道与手机/手表 7 天个人签名剩余天数（`<24h` 发送 Bark 时效性提醒）；手机与手表任务详情新增 Codex 文件变更与选择题脱敏只读摘要。

v4.4.0 · 原生视图离屏渲染，使用虚构演示数据。

![设置 → AI 额度预警、分来源提醒、配套服务与签名健康自检及一键唤起客户端](docs/assets/v4.4.0-settings-alerts-and-health.png)

![手机与手表四款 AI 近 7 天每日 token、Antigravity 与 Kimi 续航估算及脱敏只读待确认摘要](docs/assets/v4.4.0-mobile-runway-and-prompt.png)

### Bug 修复

- **桌面小组件在单色/褪色/透明玻璃或着色模式下进度条恢复清晰可辨**。非全彩渲染模式下自动切换 `22%` 半透明轨道与已填充进度系统强调着色，消除此前不透明轨道与前景叠成纯白的问题；全彩模式保持不变。

![Antigravity 距重置倒计时与桌面小组件单色渲染模式修复前后对比](docs/assets/v4.4.0-widgets-countdown-monochrome.png)

## 码伴 4.3 更新详情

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

## 码伴 4.2.1 更新详情

### 新增内容

- **Mac 内置 iPad 工作台和离线连接教程**。在「设置 → 通用 → iPad 工作台」开启看板，同一可信 Wi-Fi 下用 iPad 相机扫码，在 Safari 打开即可导入令牌。也可查看局域网地址、复制配对链接、本机预览或重置令牌。离线教程分为准备、连接、主屏幕与常亮、安全与排查四页。

  Mac 随包提供基于 NWListener 的局域网只读服务和完整网页资源，无需另装 Python 或运行脚本。端口占用时自动换端口，独立令牌文件权限为 `0600`。看板仅展示任务状态与计数，隐藏标题、项目名、路径和私人设备名。

- **六套主题在 Mac、iPhone 和 Apple Watch 双向同步**。参考 Obsidian 社区的经典配色，可选码伴经典、黑曜石（Obsidian）、摩卡丝绒（Catppuccin Mocha）、北欧极光（Nord）、复古暖炭（Gruvbox）和纸墨晨光（Flexoki Paper）。

  主题覆盖 Mac 灵动岛横条与材质、展开工作台、设置和 4 款桌面小组件，iPhone 主 App、5 款桌面或锁屏小组件与锁屏实时活动，以及 Apple Watch 主 App、表盘复杂功能和智能叠放。iPad 看板跟随显示。离线修改先在本机生效，重连自动补传，冲突时以时间戳较新的选择为准（LWW）。

- **四款 AI 统一展示近 7 天每日 token 和合计**。Mac 展开工作台和 iPad 看板均可查看 Codex、Antigravity、Kimi、DeepSeek 的「近 7 天 · 每日 token」柱状图。Antigravity 从本地 `transcript.jsonl`、Kimi 从本地 `wire.jsonl` 的 `usage.record` 汇总每日增量。各图独立刻度，DeepSeek 仅统计本机工具记录。

### Bug 修复

- **Codex 单窗口套餐在 Mac 灵动岛横条恢复额度圆环**。此前只有存在 5 小时窗口才绘制外圈，导致仅有 7 天窗口的套餐（如 `prolite`）看不到圆环。现在缺少 5 小时窗口时按主窗口剩余比例绘制，与 Antigravity、Kimi 的显示方式一致。

## 界面展示

### 码伴 4.2.1 · 从 Mac 设置到 iPad 工作台

v4.2.1 Mac 原生视图离屏渲染，使用虚构演示数据。

![设置 → 通用中的 iPad 工作台与离线教程](docs/assets/v4.2.1-ipad-settings-guide.png)

![六套主题原生色卡](docs/assets/v4.2.1-themes-showcase.png)

![黑曜石主题下四款 AI 的每日用量与七日合计](docs/assets/v4.2.1-daily-tokens-4models.png)

### 码伴 4.2 · iPad 历史界面

以下为 v4.2.0 看板的 WebKit 离屏渲染，使用虚构演示数据，保留作布局参考。
v4.2.0 看板页面由 WebKit 离屏渲染，1024 × 768，全部为虚构演示数据。

![码伴 4.2 iPad 总览与悬浮胶囊，演示数据](docs/assets/v4.2.0-ipad-overview.png)

![码伴 4.2 iPad Codex 双窗口、四栏重置预报与分时用量，演示数据](docs/assets/v4.2.0-ipad-workspace.png)

[查看 4.1 桌宠与设置](#mac-灵动岛与三端监测) · [查看 v3.11.0 三端界面](#三端查看-mac-状态) · 以下为历史版本图库。

**v3.0.1 修复演示：**「全部任务」现在保留无本地 Codex 任务的项目，空分组显示提示；Mac 更改顺序后，两端下一次前台刷新同步。下图为虚构数据行为示意，非实机截图。

![v3.0.1 空项目显示与排序同步示意图](docs/assets/v3.0.1-project-order.svg)

以下均为 **v3.0.0 本项目原生 SwiftUI 视图**在隔离模拟器中渲染，任务、审批、额度和余额均为虚构数据。截图不会执行命令，不包含个人账户或配对信息。设置区域直接挂载原页面对应区域，小组件按实际尺寸在宿主中展示，均非真机／桌面截图。

Plus／Pro 截图展示不同数据窗口，**不表示所有该套餐账号固定拥有同样限制**；实际界面以 Codex 返回窗口为准。有／无 DeepSeek 在小组件使用两套布局。v3.5.1 继续在 Mac、手机、手表及表盘组件隐藏未配置的 DeepSeek 区域，查询失败则保留异常提示；见[适配说明与验证](docs/codex-only.md)。下方旧版图库中的未配置提示不代表当前版本布局。可点击任意图片查看大图。[完整图库与采集说明](docs/gallery.md)

### 手机：任务、审批与账户状态

以下任务列表图为 v3.0.0 历史布局；当前分区界面见上方 v3.3.2 截图。

| Pro 总览 | Plus 总览 | 项目分组与任务标题 |
| --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/iphone-home-pro-ok.jpg" width="230" alt="v3.0.0 Pro 总览，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-home-plus-ok.jpg" width="230" alt="v3.0.0 Plus 总览，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-tasks-pro-ok.jpg" width="230" alt="v3.0.0 项目分组与任务标题，模拟器虚构数据展示"> |

| 任务详情 | 待审批列表 | 逐项确认操作 |
| --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/iphone-task-pro-ok.jpg" width="230" alt="v3.0.0 任务详情，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-approvals-pro-ok.jpg" width="230" alt="v3.0.0 待审批列表，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-approval-pro-ok.jpg" width="230" alt="v3.0.0 逐项确认操作，模拟器虚构数据展示"> |

| Pro 额度 | Plus 额度 | DeepSeek 双币种详情 |
| --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/iphone-quota-pro-ok.jpg" width="230" alt="v3.0.0 Pro 额度，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-quota-plus-ok.jpg" width="230" alt="v3.0.0 Plus 额度，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-balance-pro-ok.jpg" width="230" alt="v3.0.0 DeepSeek 双币种详情，模拟器虚构数据展示"> |

小组件请查看上方当前三种尺寸展示；v3.0.0 的早期组件图片保留在[历史图库](docs/gallery.md)，不作为当前组件入口与布局说明。

### Apple Watch：可选扩展，首页三页与独立功能页

正式版首页可滑动查看总览、额度和今日用量。开发版首页向左滑进入「AI 额度」，在 Codex 页下方查看今日用量和小时分布。两端首页的模型卡片也可直接打开相应详情。

| Pro 总览 | Plus 总览 | 今日用量 |
| --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/watch-home-pro-ok.jpg" width="220" alt="v3.0.0 Pro 总览，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-home-plus-ok.jpg" width="220" alt="v3.0.0 Plus 总览，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-today-pro-ok.jpg" width="220" alt="v3.0.0 今日用量，模拟器虚构数据展示"> |

| Pro 额度 | Plus 额度 | DeepSeek 详情 |
| --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/watch-quota-pro-ok.jpg" width="220" alt="v3.0.0 Pro 额度，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-quota-plus-ok.jpg" width="220" alt="v3.0.0 Plus 额度，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-balance-pro-ok.jpg" width="220" alt="v3.0.0 DeepSeek 详情，模拟器虚构数据展示"> |

以下手表任务列表为 v3.0.0 历史布局，当前版本已按侧栏分区展示。

| 项目与任务 | 任务详情 | 待审批 | 操作确认 |
| --- | --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/watch-tasks-pro-ok.jpg" width="190" alt="v3.0.0 项目与任务，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-task-pro-ok.jpg" width="190" alt="v3.0.0 任务详情，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-approvals-pro-ok.jpg" width="190" alt="v3.0.0 待审批，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-approval-pro-ok.jpg" width="190" alt="v3.0.0 操作确认，模拟器虚构数据展示"> |

### 配置与项目介绍

| Mac 连接与同步 | Bark 提醒设置 | 连接诊断 | 关于码伴 |
| --- | --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/iphone-settings-pro-ok.jpg" width="220" alt="v3.0.0 Mac 连接与同步，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-notifications-pro-ok.jpg" width="220" alt="v3.0.0 Bark 提醒设置，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-diagnostics-pro-ok.jpg" width="220" alt="v3.0.0 连接诊断，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-about-pro-ok.jpg" width="220" alt="v3.0.0 关于码伴，模拟器虚构数据展示"> |

<details>
<summary>展开：v3.0.0 历史状态图库（未配置提示已被新版隐藏）</summary>

| Pro · 未配置 DeepSeek | Plus · 未配置 DeepSeek | 未配置余额提示 | 余额查询失败 |
| --- | --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/iphone-home-pro-not_configured.jpg" width="220" alt="v3.0.0 Pro · 未配置 DeepSeek，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-home-plus-not_configured.jpg" width="220" alt="v3.0.0 Plus · 未配置 DeepSeek，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-balance-pro-not_configured.jpg" width="220" alt="v3.0.0 未配置余额提示，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-balance-pro-error.jpg" width="220" alt="v3.0.0 余额查询失败，模拟器虚构数据展示"> |

| 手机空任务 | 手机无待审批 |
| --- | --- |
| <img src="docs/assets/gallery/v3.0.0/iphone-tasks-empty-pro-ok.jpg" width="230" alt="v3.0.0 手机空任务，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/iphone-approvals-empty-pro-ok.jpg" width="230" alt="v3.0.0 手机无待审批，模拟器虚构数据展示"> |

| 手表空任务 | 手表无待审批 | 手表未配置余额 | 手表余额查询失败 |
| --- | --- | --- | --- |
| <img src="docs/assets/gallery/v3.0.0/watch-tasks-empty-pro-ok.jpg" width="190" alt="v3.0.0 手表空任务，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-approvals-empty-pro-ok.jpg" width="190" alt="v3.0.0 手表无待审批，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-balance-pro-not_configured.jpg" width="190" alt="v3.0.0 手表未配置余额，模拟器虚构数据展示"> | <img src="docs/assets/gallery/v3.0.0/watch-balance-pro-error.jpg" width="190" alt="v3.0.0 手表余额查询失败，模拟器虚构数据展示"> |

</details>

## 一天中可以怎样使用

1. **在 Mac 开始任务**：照常使用 Codex。已配置的 Hooks 与观察器采集活动，不需要在手表重新创建任务。
2. **离开桌面时看进展**：手机或手表打开「运行中」，查看任务标题、当前阶段及最近事件；「正在执行工具」表示实际活动阶段，不是估算百分比。
3. **遇到需要确认的操作**：收到提醒后，打开橙色「待审批」，核对完整操作，再批准本次或拒绝。只有已接入且仍在等待的请求可以处理。
4. **结束后收到静音提醒**：Bark 可镜像到 Apple Watch；已结束的任务仍能在「全部任务」里查看。可开启「项目名 · 任务标题 · 本轮已结束」，多任务并行时能区分来源；不读取或发送消息正文。
5. **随时检查剩余额度**：绿色入口、小组件和手表额度页显示实际窗口及更新时间。外出访问需要提前配置 HTTPS，并让 Mac 保持运行。

## DeepSeek 账户余额

DeepSeek 为可选项，不配置也能使用 Codex 功能。未配置时三端隐藏余额与入口；配置后查询失败保留异常，正常零余额仍展示。Mac、手机与手表均可显示 DeepSeek 余额；手机与手表总览提供 DeepSeek 入口，可查看人民币／美元总余额、充值余额、赠送余额和采集时间；Mac／iPhone 小组件按尺寸显示余额信息。API Key 仅保留在 Mac，沿用原 HTTPS 配对同步。[配置与使用](docs/deepseek-balance.md)。

## 功能一览

| 能力 | iPhone | Apple Watch | Mac 端负责什么 |
| --- | --- | --- | --- |
| 任务总览 | 运行中、需关注与待审批数量 | 同样的三项总览 | 汇总已跟踪会话的最新状态 |
| 任务进展 | 侧栏分区、项目与独立任务、筛选、阶段与事件 | 同步分区层级及任务详情 | Hooks + 增量日志观察，处理旧状态 |
| 逐项审批 | 查看完整操作、批准或拒绝（Codex & Claude Code） | 查看完整操作、批准或拒绝 | 灵动岛原生 `SQLite3`（`0600` + `nonce`/SHA-256 指纹）零切窗原地审批，并与手机/手表实时互锁核销 |
| 额度监控 | 五款 AI 双环窗口、双轮与日期级重置预告、7 天或 Kimi 30 天月度续航估算、Codex 今日输入/输出/缓存分项 | 四款 AI 双环首屏 `5h` 摘要、双轮重置预告、智能选模建议、续航估算与今日用量页 | 灵动岛 Bento 首屏聚合已绑定五款 AI 额度（未绑定自动隐藏），并提供 Codex / Antigravity / Claude 三模型第一方公开重置预告与近 90 天节律统计 |
| 桌面与控制中心组件 | 小／中／大号与锁屏同心双环（含距重置与单色渲染）及 iOS 18+ 控制中心刷新控件 | 提供圆形同心双环与中央矩形全彩/单色表盘组件，支持纯 Codex 布局 | 本机提供四款三尺寸小组件，支持 Kimi/Antigravity 双环、距重置与单色半透明轨道 |
| 每日 token 与 7 日战报 | 四款 AI（及已装 Claude Code）近 7 天柱状图 + 6 主题零隐私战报 PNG 分享 | 独立展示近 7 天柱状图与合计（保留今日用量页） | 灵动岛、iPad 看板显示近 7 天趋势，支持 1440×880 零隐私战报导出 |
| 任务与额度提醒 | Bark 静音/时效性通知，兼容 ntfy，支持低余量与签名临期预警 | 镜像 iPhone 通知 | 图形化 Bark / ntfy 推送中心、一键测试推送、多 AI 边沿与低余量去重 |
| 防休眠护航与快捷指令 | Siri / 快捷指令 / 操作按钮速查额度、待审批及远程切换 Mac 防休眠 |「Mac 状态」页抬腕查看与切换 Mac 防休眠护航 | `IOPMAssertion` 智能跟随活跃 AI 任务防休眠（空闲冷却与低电自动释放） |
| 外出访问 | 通过固定 HTTPS 地址连接 | 通过配置的互联网连接访问 | 运行认证网关与隧道，Mac 必须在线 |
| 自动续签与服务自愈 | 满足条件时重新安装签名包，剩余 `<24h` 推送提醒 | 随配套流程续签安装 | 自检面板一键拉起离线服务、`<48h` 后台自动静默续签及一键手动续签 |

## 打开手表，先看三件事

| 首页卡片 | 你能看到什么 | 点进去可以做什么 |
| --- | --- | --- |
| 🔵 **运行中** | 已跟踪的运行任务数量，另列需要关注的任务 | 查看任务标题、当前阶段、状态和最近事件 |
| 🟠 **待审批** | 仍在等待你决定的实时审批数量 | 查看完整操作，批准本次或拒绝本次 |
| 🟢 **剩余额度** | Codex 实际返回的剩余额度 | 查看各额度窗口、重置时间和套餐信息 |

任务阶段来自实际活动，例如“正在分析”“正在执行工具”“正在整理回复”，不会猜测完成百分比。过旧状态会标记待确认；连接失败时显示未知数量，避免把旧数据当成实时状态。

手机首页使用相同的三项总览。配对、通知与诊断设置可展开查看；手表首页顶部直接提供智能选模建议与并排「运行中 / 待审批」双列卡片，四模型卡片首屏展示双环、`5 小时` 剩余与重置时间，左右滑动仍可进入完整额度和今日用量页面。

## 从查看状态，到处理关键节点

**任务进展与提醒。** 结束提醒可显示「产品开发 · 修复小组件 · 本轮已结束」，名称随 Codex 侧栏同步。Hooks 与增量日志观察器共同记录运行、等待回复、结束和中断等状态，并去重。仅未归档且日志已读到末尾的活动任务，约 10 分钟无新事件时可发送一次“可能停滞”提醒；归档历史、积压日志和已被新轮次替代的旧记录不触发误报。Bark 默认为静音通知，保留 ntfy 兼容；Apple Watch 可镜像手机通知。

**手表远程审批。** 支持已接入的桌面原生命令审批和 `PermissionRequest` Hook。每次展示具体操作，再由你确认；请求过期、失去等待进程或任务结束后失效。不会自动批准，也不会把批准扩展为永久授权。原生文件变更审批和结构化选择题在手机与手表任务详情仅提供脱敏只读摘要，仍需回到 Mac 处理，详见 [审批支持范围](docs/remote-approval.md)。

**额度与小组件。** 显示 Plus / Pro 等套餐标签、可用额度窗口、重置时间，以及今日输入、输出和缓存 token。只展示数据源实际返回的窗口。iPhone 小号、中号小组件可独立刷新额度；系统决定后台刷新时机，网络失败时保留缓存并提示未更新。

**外出访问。** 使用认证 HTTPS 网关与 ngrok 固定地址，手机／手表通过互联网访问 Mac，无需一直处于同一局域网。Mac 仍需开机、联网并运行服务；隧道不能代替 Mac 执行任务。

**自动续签。** 提供签名检查、重新构建及安装工具。在满足设备连接、账号和签名条件时，可配合定时任务在临近过期前尝试续签，并核对有效期与安装结果。免费签名不是永久签名，续签失败仍需处理，详见 [自动续签配置](docs/auto-renew-signing.md)。

## 数据如何到达手腕

```mermaid
flowchart LR
    Codex[Mac 上的 Codex] --> Agent[本机任务与额度服务]
    Agent --> Gateway[认证 HTTPS 网关]
    Gateway --> Phone[iPhone 总览与小组件]
    Gateway --> Watch[Apple Watch 总览]
    Phone -->|额度同步| Watch
    Agent --> Bark[Bark 静音提醒]
    Bark --> Phone
    Watch -->|你确认的本次决定| Gateway
    Gateway -->|返回仍在等待的请求| Codex
```

任务与审批在 App 前台每 10 秒读取。额度刷新和系统小组件有各自的周期，详细说明见 [任务总览](docs/task-dashboard.md) 与 [远程访问设置](docs/enhancements.md)。

## 开始部署

### 码伴 4.9 Mac 通用安装包（推荐直接安装）

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.9.0/CodeCompanion-v4.9.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) · [Release 详情](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.9.0)

`CodeCompanion-v4.9.0-universal.dmg`（16,655,633 字节，SHA-256 `62104032a08c8ef34d5b2fdb008c17c478c1559baeca553f23b2ca2eee69a8a2`）

支持 Apple 芯片和 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。先核对文件大小和 SHA-256，退出旧版，打开 DMG，将「码伴」拖入「应用程序」，升级时替换旧版。本包使用个人开发签名，未经 Apple 公证。应用内安装要求通过公证检查，请手动安装本包。若首次启动被拦截，请确认下载来源与校验值后，在「系统设置 → 隐私与安全性」中选择「仍要打开」。

本包只提供 Mac 通用二进制客户端，不含移动端源码或安装包。跨端同步需配合支持主题同步的 iPhone 和 Apple Watch 版本。使用 iPad 时保持 Mac 唤醒并运行码伴，配对链接请勿外传。

### 历史开源版本（v3.11.0 及更早版本）部署

下载历史归档源码或查看各版说明，请进入 [所有版本下载](docs/downloads.md)（码伴 4.0 及后续版本仅分发编译后的 Mac 通用 DMG 安装包，不再公开上传 4.0+ 源码；以下源码部署步骤适用于 `v3.11.0` 及更早历史版本标签）。

只使用 Mac 面板与桌面组件可按上方 Mac 安装入口配置。以下手机／手表部署需要一台运行 Codex 的 Mac、Xcode 和 iPhone；Apple Watch 可选，没有手表也可完成手机配置。原生 App 需要自行构建和签名，本仓库不提供 App Store 安装包。

### 1. 下载并启动基础额度服务

```bash
git clone https://github.com/keeencra/codex-quota-watch-plus.git
cd codex-quota-watch-plus
scripts/install-launch-agent.sh --lan
```

### 2. 安装手机、手表和小组件

```bash
scripts/configure-ios-identifiers.sh --bundle-id com.yourname.CodexQuota
open ios-watch/CodingQuota.xcodeproj
```

为 `CodingQuota`、`CodingQuota Watch App`、`CodingQuotaWidgetExtension`、`QuotaWatchWidget` 四个 target 选择自己的 Apple Team，并按 [完整安装文档](docs/setup.md) 完成设备信任、开发者模式与真机安装。

```bash
scripts/show-pairing-qr.sh --open-html
```

iPhone App → **连接与同步 → Mac 连接设置 → 扫描配对二维码**，配对后点 **同步额度到手表**。二维码包含访问凭据，请保留在自己的设备上。

### 3. 开启完整功能

| 功能 | 配置入口 |
| --- | --- |
| HTTPS 外网访问、Bark 静音提醒、任务事件采集 | [远程访问与任务提醒](docs/enhancements.md) |
| 手表任务标题、阶段与总览 | [任务总览及数据说明](docs/task-dashboard.md) |
| 逐项远程批准／拒绝 | [远程审批配置](docs/remote-approval.md) |
| 临近过期时尝试重新签名 | [自动续签工具](docs/auto-renew-signing.md) |

基础配对只完成额度同步。任务总览与远程审批还需部署 HTTPS 网关、任务事件服务，并显式启用审批功能。更新后端源码后，请重新安装 Python 包并重启对应服务。

<details>
<summary>让本机 Codex 协助部署</summary>

```text
请按 keeencra/codex-quota-watch-plus 的 README 部署码伴到我的 Mac 和 iPhone；仅在我有 Apple Watch 时额外安装手表端。
先完成基础额度同步，再配置任务总览、HTTPS 远程访问和 Bark 静音提醒。
远程审批按 docs/remote-approval.md 的支持范围逐项配置，不启用自动批准。
保留现有 Codex Hooks，不输出配对 Token、Bark 密钥或签名凭据。
如果必须由我完成 Apple 账号登录、设备信任或开发者模式，请告诉我具体操作。
```

更详细的步骤见 [本机部署提示词](docs/codex-deploy-prompt.md)。

</details>

## 隐私与实际边界

- 默认通知只发送状态；开启任务标识后，结束提醒将项目名和侧栏任务标题发送到已配置的 Bark／ntfy。名称来自本地任务目录，不读取消息正文、命令参数或助手回复；标题本身的内容也会出现在通知中。
- 任务标题经认证接口送到自己的 App，不进入额度缓存或小组件；推送中显示标题需按 [任务提醒配置](docs/enhancements.md#按项目与任务区分结束提醒) 单独开启。
- 审批详情具有操作敏感性。不要共享配对二维码或 `WATCH_TOKEN`；更换凭据见 [安全说明](SECURITY.md)。
- 任务统计限于服务已跟踪的事件，首次安装不会补发历史通知；状态与阶段不是整个项目完成的证明。
- 桌面审批适配器依赖 Codex 本机接口，Codex 升级后需要复验；不支持的请求仍在 Mac 处理。
- 本项目是社区工具，非 OpenAI 或 Apple 官方产品。

## 功能文档

[更新日志](CHANGELOG.md) · [完整安装](docs/setup.md) · [任务总览](docs/task-dashboard.md) · [需要你收件箱](docs/needs-you-inbox.md) · [远程审批](docs/remote-approval.md) · [外网与提醒](docs/enhancements.md) · [自动续签](docs/auto-renew-signing.md) · [常见问题](docs/troubleshooting.md)

开发检查：

```bash
(cd agent && python3 -m pytest)
swift test --package-path ios-watch
scripts/check-public-ready.sh --worktree
```

## 开源与致谢

以 **AGPL-3.0** 发布，详见 [LICENSE](LICENSE)。本项目在 [cyq1017/codex-quota-watch](https://github.com/cyq1017/codex-quota-watch) 基础上持续开发，任务提醒参考 [H1234L1/codex-watch-notifier](https://github.com/H1234L1/codex-watch-notifier)。上游著作权、许可证及其他设计参考见 [来源说明](THIRD_PARTY_NOTICES.md)。
