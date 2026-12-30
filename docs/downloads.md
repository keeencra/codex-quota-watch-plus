# 所有版本下载

当前正式版本 **码伴 4.9（v4.9.0）· 小更新正式版 · 第 43 次迭代**。全面升级 Mac 灵动岛深度交互与 AI 工作流闭环：新增已绑定全模型 Bento 总览首屏（未绑定 AI 自动隐藏、水平双指轻扫切页与 `0.24s` 平滑插值）、图钉驻留（Pin）与三档防误触触发策略（含贴顶深推 `2.5pt`）、`42pt` 无焦点滑出事件微胶囊、原生 `SQLite3` 零切窗原地安全审批台（覆盖 Codex 与 Claude Code）、纯本机拖拽 AI 上下文投喂暂存架与快捷 Prompt 胶囊、顶岛 ⇄ 桌宠番茄专注同频，以及纯第一方「额度重置预告 2.0」（独立开放 `Codex / Antigravity / Claude` 三模型公开预告切换、近 90 天重置节律 4 宫格统计、直达 X 原帖与本机真实到账双核实）。

[GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.9.0/CodeCompanion-v4.9.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) · `CodeCompanion-v4.9.0-universal.dmg`（16,655,633 字节，SHA-256 `62104032a08c8ef34d5b2fdb008c17c478c1559baeca553f23b2ca2eee69a8a2`）

支持 Apple 芯片和 Intel Mac，主程序要求 macOS 13 或以上，桌面小组件要求 macOS 14 或以上。先核对文件大小和 SHA-256，退出旧版，打开 DMG，将「码伴」拖入「应用程序」，升级时替换旧版。本包使用个人开发签名，未经 Apple 公证。应用内安装要求通过公证检查，请手动安装本包。若首次启动被拦截，请确认下载来源与校验值后，在「系统设置 → 隐私与安全性」中选择「仍要打开」。

本包只提供 Mac 通用二进制客户端，不含移动端源码或安装包。跨端同步需配合支持主题同步的 iPhone 和 Apple Watch 版本；iPad 工作台现已支持六套主题双向同步与 `.local` 主屏幕免重复配对。使用 iPad 时保持 Mac 唤醒并运行码伴，配对链接请勿外传。

历史开源版本最新归档为 **v3.11.0 · 小更新稳定版 · 第 31 次迭代**，v0.1.0～v3.11.0 各历史版本继续保留原有固定源码下载入口。

重大升级才升第一位；常规功能与局部改进升第二位，Bug 修复升第三位；日志、介绍与配图等文档修改不升版本。历史有效版本不改号或下载内容。[查看版本规则](versioning.md)。

文档补图不改动 v2.0.0 原始标签和源码 ZIP；最新图文请查看[当前更新日志](../CHANGELOG.md)。此前误发的文档快照已清理；本次正式 v3.0.0 对应码伴和 DeepSeek 产品更新，曾下载误发包的用户请重新下载。

## 4.9.0 更新详情

新增 Mac 灵动岛已绑定全模型 Bento 总览首屏（支持触控板水平双指轻扫切页与展开态 `0.24s` 平滑插值，收起态 `0 Hz`）、右上角一键图钉驻留（Pin · 零抢焦点常驻）与三档防误触展开策略（标准悬停 / 贴顶深推 `2.5pt` / 仅点击或 `⌃⌥M`）、`42pt` 无焦点滑出事件微胶囊（5 类 AI 边沿事件优先级抢占、原地合并与空闲 `0 Hz` 停表）；新增原生 `SQLite3` 零切窗原地安全审批台（严格校验 `0600` 权限、`8s` 心跳、`nonce` 与 SHA-256 参数指纹，岛内一键允许/拒绝 Codex 与 Claude Code 请求并与手机/手表实时互锁核销）；新增 100% 纯本机零上传「AI 上下文投喂暂存架」（拖拽文件/截图/文本触岛或喂给桌宠即存，支持批量拖出、一键复制 POSIX 安全转义路径/`@路径`/Markdown 上下文包、`0700` 临时截图物理清理与 `0600` 快捷 Prompt 胶囊）及顶岛 ⇄ 桌宠 ⇄ iPad 番茄专注同频；升级纯第一方「额度重置预告 2.0」（新增 Claude 官方 X 源重置/双倍扩容监测与 `/public/v1/claude-notices`、18h 波次去重近 90 天重置节律 4 宫格统计、左栏 `在 X 查看原帖 ↗` ⇄ 右栏本机到账核实双栏 Bento 卡）；修复未绑定 AI 服务在灵动岛个人额度栏占位与首次异步刷新未实时同步至 Bento 四宫格的问题，并将个人账号过滤与三模型公开重置预告解耦。详见[图文更新日志](../CHANGELOG.md)。

## 4.8.1 更新详情

本次为针对 `v4.8.0` 的紧急 Bug 修复与 iPad 工作台额度版式改进（无新增功能）：① 彻底根治 Mac 客户端 `CodexUsageReader` 读取超长多行会话标题时写满 `/usr/bin/sqlite3` `16KB` 管道缓冲导致 `quotaRefreshing` 永久死锁停更的问题，改用系统原生只读 `SQLite3` C API（`1500ms` busy timeout + `substr(1, 240)`），同步加固 `AccountUsageReader` 非阻塞排空与 `AppDelegate.refresh()` `45s` 看门狗自愈；② 全量修复 iPad 工作台（`:8790` 与 Mac 内置看板）矮横屏/竖屏卡片压扁穿模、未定义 CSS 变量导致 7 日战报弹窗全透明叠字与项目进度条隐形、底栏防休眠胶囊撑高及标签页裁切问题；③ 将单窗口 Codex（如 `prolite` 仅 `7 天`）重构为左右 Bento 三块结构（大圆环 + 进度条 + 今日 Token + 近 7 日迷你微柱），补齐 Kimi/DeepSeek 底部对齐胶囊，并重构四模型「AI 额度」详情页双栏分配实现 `1024×768` 下 `528px` 左右等高齐平。详见[图文更新日志](../CHANGELOG.md)。

## 4.8.0 更新详情

AI 额度扩展至五模型（新增 Claude 本机 OAuth 与 `claude.ai` 网页登录全链路支持，Mac 灵动岛暖橙双环与悬停工作台）并将设置页重构为「已连接服务」与「未连接 · 可添加服务」统一工作台（支持 5 家全部接入方式自选、Kimi 原子锁 OAuth 自动续期与钥匙串 API Key、最多 5 份多账号档案快切）；推出码伴桌宠 2.0（8 款 3D 粘土人/潮玩精灵，置顶 5 款公认 AI 拟人角色，含点击 5 招/运行 4 幕/挂机 5 幕多动作剧场、点击弹出当前账号实时额度卡、工作/空闲双对话框随机发言、番茄专注钟、零食投喂与 Lv.1～Lv.10 成长）；新增重置前余量冲刺规划器、项目级多 AI 算力账单与匿名 PNG 导出、每日预算护栏与早晚报、夜间免打扰、突发掉电告警、Claude Code 手机/手表远程实时审批、iPhone 白名单远程新建 Codex 任务、卡死看门狗优雅中断、Cursor/Windsurf 零凭据观测、iPad 远程防休眠与六主题战报卡、iOS 18 控制中心三件套及四端独立外观开关；修复 Codex 浮动 100% 误核销明日预告（打通日期级 `plannedDay`）、Kimi/Claude 标题冗余及 7 天个人签名频繁轮换掉信任，并完成全链路性能减负（自适应窗口追踪、4fps 打盹档、缓存自动回收与文件解析缓存，Mac 空闲 CPU 降幅约 75%～87%）。详见[图文更新日志](../CHANGELOG.md)。

## 4.7.0 更新详情

新增 iPad 工作台 2×3 六套统一皮肤色卡选择器（码伴经典、黑曜石、摩卡丝绒、北欧极光、复古暖炭、纸墨晨光）、同步开关与顶栏一键轮换，通过 `X-Board-Token` 严格鉴权的 `POST /api/theme` 实现 Mac、iPad、iPhone、Apple Watch 四端双向 LWW 同步并即时唤醒 Mac 灵动岛与小组件重绘；升级全端（iPad / Mac / iPhone / Apple Watch / 桌面与表盘小组件 / Bark & ntfy 推送）双轮连续官方重置跨波次核销识别，在今日已到账且存在次轮预告时同屏高亮提示「今日重置已到账 · 明日 HH:mm 前还有一次重置」；Mac「设置 → 通用 → iPad 工作台」支持直接展示固定 `:8790` `.local` 配对二维码，`:8790` 服务默认升级 `IPv6 + IPv4` 双栈监听，iPad 新增单模型 `缓存 MM-DD HH:mm` 徽章与跨重置点自动静默强刷；修复 iPad 主屏幕图标（WebClip）剥离 `#token=` 导致每次打开都要重新配对（支持整段链接粘贴与三重本地持久化）、单时间戳核销吞掉次轮重置预告、iPad 顶栏按钮误锁极暗模式及 Mac Kimi 后台轮询 Timer 早退断链停更问题。详见[图文更新日志](../CHANGELOG.md)。

## 4.6.0 更新详情

适配 Kimi 官方月度总额与 5 小时双周期（自动采集订单日月度重置时间、月度距重置倒计时与 30 天续航估算，联动选模建议与低余量预警），将 Mac 灵动岛横条、iPhone / Apple Watch 应用与圆形/桌面小组件统一升级为「外环短周期 + 内环长周期」同构双环；补齐 Apple Watch 首页智能选模建议、并排「运行中 / 待审批」双列卡片、三模型首屏 `5h` 读数及「Mac 状态」内存 `GB` 与磁盘/网络卡片；统一 iPhone Codex 详情页圆角卡片栈并新增今日 `输入 / 输出 / 缓存` 三列分项与 24 小时节奏条；统一 iPad 工作台看板四模型「左 `1:1` 圆环 + 右文」横向胶囊格与常驻重置卡/重置预告位；修复 iPhone 浅色主题（纸墨晨光/经典浅色）首页 Codex 卡片白字发虚、Kimi 残留失效 7 天空槽位、Mac 工作台跨标签页顶栏任务状态隐藏、折叠审批弹窗固定跳转 Codex 及 iPadOS 15.8 Safari 圆环重叠问题。详见[图文更新日志](../CHANGELOG.md)。

## 4.5.0 更新详情

新增 AI 任务智能防休眠护航（活跃 AI 任务期间阻止 Mac 空闲休眠，空闲满 3 分钟或笔记本离电 `<=20%` 自动释放，支持手机与手表远程切换）、临期余量智能选模建议与六套主题零隐私「7 日 AI 开发战报」高清分享卡、零权限全局快捷键（`⌃⌥M` / `⌃⌥↩`）与悬浮桌宠监工省电态（`⏱ MM:SS` 计时胶囊、完成气泡与 `0/1/12/60fps` 引擎）、免命令行图形化 Bark / ntfy 推送中心与离线服务一键拉起、`<48h` 自动后台静默续签、Siri / 快捷指令 / iOS 18+ 控制中心控件及 Claude Code 本地自动适配（未装自动隐藏），并为 Kimi 小组件补齐距重置倒计时、修复 iPhone 小组件与 Apple Watch 表盘单色/着色模式进度条及安装版续签脚本路径问题。详见[图文更新日志](../CHANGELOG.md)。

## 4.4.0 更新详情

新增四模型低余量分级预警与 DeepSeek 余额提醒线、多 AI 分来源状态边沿远程通知及灵动岛/桌宠一键唤起客户端；iPhone 与 Apple Watch 补齐四款 AI 近 7 天每日 token 趋势与 Antigravity / Kimi 续航估算；Mac 设置新增配套服务与 7 天个人签名健康自检面板（`<24h` Bark 时效性提醒）及双 iPad 看板共存提示；手机与手表任务详情提供 Codex 文件变更和选择题脱敏只读摘要；Antigravity 小组件新增距重置倒计时，并修复桌面小组件单色/着色模式进度条全白显示。详见[图文更新日志](../CHANGELOG.md)。

## 4.3.0 更新详情

自动检查默认开启，自动安装默认关闭。可在 Mac「设置 → 关于」调整，唤醒时也会按间隔检查。修复 Antigravity 双环标志偏移和设备电量进度缺失。详见[图文更新日志](../CHANGELOG.md)。

## 4.2.1 更新详情

### 新增内容

- **Mac 内置 iPad 工作台和离线连接教程**。在「设置 → 通用 → iPad 工作台」开启看板，同一可信 Wi-Fi 下用 iPad 相机扫码，在 Safari 打开即可导入令牌。也可查看局域网地址、复制配对链接、本机预览或重置令牌。离线教程分为准备、连接、主屏幕与常亮、安全与排查四页。

  Mac 随包提供基于 NWListener 的局域网只读服务和完整网页资源，无需另装 Python 或运行脚本。端口占用时自动换端口，独立令牌文件权限为 `0600`。看板仅展示任务状态与计数，隐藏标题、项目名、路径和私人设备名。

- **六套主题在 Mac、iPhone 和 Apple Watch 双向同步**。参考 Obsidian 社区的经典配色，可选码伴经典、黑曜石（Obsidian）、摩卡丝绒（Catppuccin Mocha）、北欧极光（Nord）、复古暖炭（Gruvbox）和纸墨晨光（Flexoki Paper）。

  主题覆盖 Mac 灵动岛横条与材质、展开工作台、设置和 4 款桌面小组件，iPhone 主 App、5 款桌面或锁屏小组件与锁屏实时活动，以及 Apple Watch 主 App、表盘复杂功能和智能叠放。iPad 看板跟随显示。离线修改先在本机生效，重连自动补传，冲突时以时间戳较新的选择为准（LWW）。

- **四款 AI 统一展示近 7 天每日 token 和合计**。Mac 展开工作台和 iPad 看板均可查看 Codex、Antigravity、Kimi、DeepSeek 的「近 7 天 · 每日 token」柱状图。Antigravity 从本地 `transcript.jsonl`、Kimi 从本地 `wire.jsonl` 的 `usage.record` 汇总每日增量。各图独立刻度，DeepSeek 仅统计本机工具记录。

### Bug 修复

- **Codex 单窗口套餐在 Mac 灵动岛横条恢复额度圆环**。此前只有存在 5 小时窗口才绘制外圈，导致仅有 7 天窗口的套餐（如 `prolite`）看不到圆环。现在缺少 5 小时窗口时按主窗口剩余比例绘制，与 Antigravity、Kimi 的显示方式一致。

## 下载入口

| 版本 | 更新类型 | 主要变化 | 安装包／源码 | 对应页面 |
| --- | --- | --- | --- | --- |
| **码伴 4.9（v4.9.0）** | 小更新正式版 | Mac 灵动岛已绑定全模型 Bento 总览首屏（隐藏未绑定 AI）、图钉驻留与三档防误触、`42pt` 无焦点事件微胶囊、原生 `SQLite3` 零切窗原地安全审批台、纯本机拖拽 AI 上下文投喂暂存架、顶岛⇄桌宠专注同频，以及纯第一方三模型（`Codex / Antigravity / Claude`）重置预告 2.0 与近 90 天节律 4 宫格统计。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.9.0/CodeCompanion-v4.9.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.9.0) |
| **码伴 4.8.1（v4.8.1）** | Bug 修复正式版 | 紧急修复 Mac 端 `sqlite3` 管道死锁导致额度停更（改原生只读 `SQLite3` + `45s` 看门狗）、修复 iPad 端 CSS 变量缺失/卡片压扁穿模与战报弹窗全透明，重构单窗口 Codex Bento 紧凑版式与详情页双栏等高齐平。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.8.1/CodeCompanion-v4.8.1-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.8.1) |
| **码伴 4.8（v4.8.0）** | 小更新正式版 | 五模型 AI 额度（新增 Claude）与已连接/未连接统一设置工作台、码伴桌宠 2.0（8 款 3D AI 拟人多动作剧场与点击查额度卡）、余量冲刺与项目算力账单、Claude Code 远程审批/白名单建任务/看门狗中断、四端独立外观与全链路性能减负（空闲 CPU 降 75%～87%）。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.8.0/CodeCompanion-v4.8.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.8.0) |
| **码伴 4.7（v4.7.0）** | 小更新正式版 | iPad 六套皮肤可视化选择器与四端双向同步、双轮连续重置跨波次同屏预告、固定 `:8790` `.local` 双栈配对与主屏幕图标永久免重配对、Mac Kimi 后台轮询自愈与单模型缓存徽章。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.7.0/CodeCompanion-v4.7.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.7.0) |
| **码伴 4.6（v4.6.0）** | 小更新正式版 | Kimi 月度与 30 天续航适配、全端同构双环、手表首页智能选模建议与高密度升级、iPhone 浅色主题修复与 Codex 今日 Token 分项卡片栈、iPad 四模型横向胶囊格重构。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.6.0/CodeCompanion-v4.6.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.6.0) |
| **码伴 4.5（v4.5.0）** | 小更新正式版 | AI 任务智能防休眠护航、临期选模建议与六主题零隐私 7 日开发战报卡、全局快捷键与桌宠省电监工态、图形化推送中心与离线服务拉起、Siri/控制中心与 Claude Code 自动适配，修复移动端单色组件与安装版续签路径。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.5.0/CodeCompanion-v4.5.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.5.0) |
| **码伴 4.4（v4.4.0）** | 小更新正式版 | 四模型低余量与多 AI 边沿提醒、手机与手表四模型 7 日每日 token 与续航估算、配套服务与 7 天签名健康自检面板、只读提示摘要、Antigravity 距重置倒计时及单色小组件修复。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.4.0/CodeCompanion-v4.4.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.4.0) |
| **码伴 4.3（v4.3.0）** | 小更新正式版 | Mac 可选择自动安装正式版更新。灵动岛用开口仪表显示系统负载，用完整圆环显示设备电量。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.3.0/CodeCompanion-v4.3.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.3.0) |
| **码伴 4.2.1（v4.2.1）** | 小更新正式版 | Mac 内置 iPad 工作台和离线教程，新增六套跨端主题与四款 AI 每日 token 图表，修复 Codex 单窗口套餐的额度圆环缺失。 | [GitHub 下载](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.2.1/CodeCompanion-v4.2.1-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.2.1) |
| **码伴 4.2（v4.2.0）** | 小更新正式版 | iPad 工作台、计划时间与周额度恢复核实 | [下载 DMG](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.2.0/CodeCompanion-v4.2.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.2.0) |
| **码伴 4.1（v4.1.0）** | 小更新正式版 | 四端 AI 窗口吸附桌宠、三端重置强提醒与北京时间统一、更新推送明细，修复续费误报到期/小组件失配/过期预告滞留 | [下载 DMG](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.1.0/CodeCompanion-v4.1.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.1.0) |
| **码伴 4.0（v4.0.0）** | 大更新正式版 | Mac 通用 DMG 安装包、四模型额度与重置预报、四款桌面组件、多 AI 状态联动吉祥物与竖向侧栏 | [下载 DMG](https://github.com/keeencra/codex-quota-watch-plus/releases/download/v4.0.0/CodeCompanion-v4.0.0-universal.dmg) · [夸克网盘](https://pan.quark.cn/s/0ecb55591729) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v4.0.0) |
| **v3.11.0** | 小更新稳定版 | Mac 灵动岛与三端设备监测 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.11.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.11.0) |
| **v3.10.0** | 小更新稳定版 | iPhone 额度续航估算与完整窗口列表 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.10.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.10.0) |
| **v3.9.0** | 小更新稳定版 | Apple Watch 智能叠放任务卡 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.9.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.9.0) |
| **v3.8.0** | 小更新稳定版 | iPhone 锁屏实时活动与灵动岛 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.8.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.8.0) |
| **v3.7.0** | 小更新稳定版 | iPhone 原聊天续聊与结果审核 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.7.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.7.0) |
| **v3.6.1** | Bug 修复稳定版 | 历史任务误报与菜单栏状态点辨识度 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.6.1.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.6.1) |
| **v3.6.0** | 小更新稳定版 | “需要你”收件箱与 Mac／iPhone／Apple Watch 统一状态灯 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.6.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.6.0) |
| **v3.5.1** | Bug 修复稳定版 | 手表重装、续签与重连后的同步恢复；旧快照防回写 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.5.1.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.5.1) |
| **v3.5.0-beta.2** | Bug 修复预发布 | 纯 Codex 跨端适配，已配置失败保留异常 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.5.0-beta.2.zip) | [Pre-release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.5.0-beta.2) |
| **v3.5.0-beta.1** | 小更新预发布 | 手表四行表盘组件；保留实验性 Antigravity | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.5.0-beta.1.zip) | [Pre-release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.5.0-beta.1) |
| **v3.4.0-beta.2** | Bug 修复预发布 | Mac 额度刷新路径兼容与缓存提示；保留实验性 Antigravity | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.4.0-beta.2.zip) | [Pre-release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.4.0-beta.2) |
| v3.4.0-beta.1 | 实验性预发布 | Antigravity 只读状态与离线演示，真实接入未验证 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.4.0-beta.1.zip) | [Pre-release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.4.0-beta.1) |
| **v3.3.3** | Bug 修复 | 过期结束提醒过滤，不含 Antigravity | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.3.3.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.3.3) |
| v3.3.2 | Bug 修复 | 侧栏分区与混合任务排序，兼容 iOS 26／27 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.3.2.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.3.2) |
| v3.3.1 | Bug 修复 | 旧聊天与乱序日志不再触发停滞误报 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.3.1.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.3.1) |
| v3.3.0 | 小更新 | Mac 每日 token 趋势与统一滚动面板 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.3.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.3.0) |
| v3.2.1 | Bug 修复 | Mac 面板重置／刷新日期固定公历 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.2.1.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.2.1) |
| v3.2.0 | 小更新 | 大号组件居中、倒计时及菜单栏双币种修复 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.2.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.2.0) |
| v3.1.0 | 小更新 | Mac 显示端、统一三种组件尺寸、重置卡展示及套餐／统计修复 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.1.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.1.0) |
| v3.0.1 | Bug 修复 | 空项目显示、完整项目清单与 Mac 排序同步 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.0.1.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.0.1) |
| v3.0.0 | 大更新 | 码伴品牌、DeepSeek 余额、手机优先与两套组件布局 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v3.0.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v3.0.0) |
| v2.0.0 | 大更新 | 手表导航修复与长期维护计划 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v2.0.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v2.0.0) |
| v1.0.0 | 大更新 | 大／小更新分类与版本规则 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v1.0.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v1.0.0) |
| v0.8.0 | 大更新 | 项目与任务名称结束提醒 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v0.8.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v0.8.0) |
| v0.7.0 | 大更新 | 版本下载页面与 Release 入口 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/tags/v0.7.0.zip) | [Release](https://github.com/keeencra/codex-quota-watch-plus/releases/tag/v0.7.0) |
| v0.6.0 | 大更新 | 版本编号与迭代索引 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/b868fb5ce06917ea4214558357b4113343ac796d.zip) | [固定提交 `b868fb5`](https://github.com/keeencra/codex-quota-watch-plus/tree/b868fb5ce06917ea4214558357b4113343ac796d) |
| v0.5.0 | 大更新 | 项目分组与任务标题同步 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/330c9b088ba9d945d535856ec7e4c8bb98aa55d1.zip) | [固定提交 `330c9b0`](https://github.com/keeencra/codex-quota-watch-plus/tree/330c9b088ba9d945d535856ec7e4c8bb98aa55d1) |
| v0.4.0 | 大更新 | 界面图库与功能导览 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/3d35e0e9c828ae3b2306a414e9ac769f34258fdc.zip) | [固定提交 `3d35e0e`](https://github.com/keeencra/codex-quota-watch-plus/tree/3d35e0e9c828ae3b2306a414e9ac769f34258fdc) |
| v0.3.0 | 小更新 | iPhone 总览跳转修复 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/8b20906ff1a0fc262eaea970882daa631f4951e9.zip) | [固定提交 `8b20906`](https://github.com/keeencra/codex-quota-watch-plus/tree/8b20906ff1a0fc262eaea970882daa631f4951e9) |
| v0.2.0 | 大更新 | 任务总览与远程审批 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/bf05152a7338bb2f410b4e416c7067a640bf7d18.zip) | [固定提交 `bf05152`](https://github.com/keeencra/codex-quota-watch-plus/tree/bf05152a7338bb2f410b4e416c7067a640bf7d18) |
| v0.1.0 | 大更新 | 首次公开功能汇总 | [下载 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/f6bdab02cf9cd1bb8988b977ce8c3f256534fe22.zip) | [固定提交 `f6bdab0`](https://github.com/keeencra/codex-quota-watch-plus/tree/f6bdab02cf9cd1bb8988b977ce8c3f256534fe22) |

历史 v0.1.0～v0.6.0 按已确认的发布阶段映射到固定提交；下载内容不会随 main 更新。旧源码中的 README 或 VERSION 可能尚未包含后来补记的版本号，以此表映射为准。v0.7.0 起使用同名 Git 标签与 GitHub Release 提供版本入口。

[查看全部 Releases](https://github.com/keeencra/codex-quota-watch-plus/releases) · [查看各版更新日志](../CHANGELOG.md#版本索引) · [最新 main 源码 ZIP](https://github.com/keeencra/codex-quota-watch-plus/archive/refs/heads/main.zip)

`main` 会继续变化；需要复现历史版本时，请使用上表固定版本下载。

## 历史源码包如何安装（v3.11.0 及更早版本）

1. 在 Mac 下载并解压所需版本，先阅读该版本自带的 README 和部署文档。
2. 按该版本说明配置 Mac 服务、连接地址和通知。
3. 用 Xcode 打开项目，选择自己的 Apple Team，为 iPhone（以及可选的 Apple Watch）构建、签名并安装。

这些是源码包，不是可直接点击安装的 IPA，也不包含个人账号、配对 Token 或签名。当前不提供 App Store 或 TestFlight 分发。历史版本使用其对应的后端和 App，避免混用接口；回退前保留自己的配置。
