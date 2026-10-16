# F1-PRODUCT-HOME 交接

- status=completed（implementation_only / module_ready；未集成、未执行 Flutter 验证或截图验收）
- worktree=`C:/Users/mio/.codex/worktrees/product-home-flutter/Jiii`，未写主树/旧 native 树/旧 D4 树。
- base=`01889245bf18baf0e2707f6bac421ebaee3ec063`。
- 实现 HEAD=`d426461f3e835a9408b548bff65a066d241f9709`。本卡单独提交；卡提交后完整最终 HEAD 由主动回传提供，亦可按本文件 git log 读取。
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`。
- stoppedWriting=true（本卡提交读回后只读核对、主动回传，不继续写）。

## 实际交付

仅新增 `app/lib/features/assistant_home/**` 四文件（实现提交 888 行）及本卡、ignored `artifacts/F1-PRODUCT-HOME/**`：

- `assistant_home_screen.dart`：const `AssistantHomeScreen({key, int? initialTabIndex, SupervisionApi? api})`；四 tab 壳、真实路由、可见性/生命周期/导航防重入、现有 usage provider 适配。
- `assistant_home_controller.dart`：四 tab 共用的只读 snapshot/usage 状态、读取去重/代次/超时、旧数据与来源日期、可见时局部轮询。
- `assistant_home_tabs.dart`（part）：今天/对话/提醒/能力的产品 Dart 内容与真实目的地。
- `assistant_home_widgets.dart`（part）：沿用主题与现有组件的状态提示/概况组合、真实记录展示与格式化。

未写共享 AppRoutes/HomeScreen/主题/组件/API/其他 feature/依赖/AGENTS。没有新 HTML、没有改参考原 HTML 或 Momentum 文档。

## 四 tab 与真实能力

| Tab | 本次行为 |
| --- | --- |
| 今天 | 真实 SupervisionSnapshot 的 enabled 与 serviceRunning 分开显示；权限、规则、生效状态和最近观察。复用 buildLocalContextSummary，完成/暂停/未知不混作生效。今日使用量复用 todaysAppsUsageProvider 与 UsageGlanceCard，只在有效读取且确认使用权限时显示；无示例数字、假趋势或连续使用时长。 |
| 对话 | 真实进入 AI 策略草案、近期复盘、通知回复。没有伪造的消息、输入框、发送按钮或“已执行”结果。说明完整会话/后台主动对话/沙箱尚未接入；进入 tab 不读取监督或调用 AI。 |
| 提醒 | 真实进入通知本地收件、规则与反馈管理、原通知收纳/计划。显示 snapshot.events 原顺序前 5 条，说明保留记录不是今日总量。没有假未读数或自动标记已查看。 |
| 能力 | 当前可确认的通知/使用权限与服务摘要；真实进入 Shizuku、监督/系统权限、后台设置、各类限制、统计/专注/旧总览、设置/数据/关于/更新日志。右上设置入口。未实现能力只说明，不造可用按钮。 |

仅用户进入既有页面并操作后，才由对应原功能负责写规则、AI 生成/确认或授权。本模块只调用 SupervisionApi.getSnapshot 与既有 usage provider，不调用规则/AI 配置/权限写 API。复用 provider 的现有初始化包含统计排除设置的加载与既有同步逻辑，本任务未改这段行为；本会话没有实际运行它。

## Mindful 复用与主题

实际复用 ScaffoldShell/NavbarItem、TabControllerProvider、CustomScrollView/SliverList、ContentSectionHeader、DefaultListTile、ItemPosition、RoundedContainer、UsageGlanceCard，以及 DefaultEffects.transitionIn + animateListOnce（每 tab 独立 key；尊重 MediaQuery.disableAnimations）。采用 ColorScheme 与 textTheme，没有写死自建色板或改共享主题；深浅/动态色/AMOLED 继续由现有主题控制。

没有中心加号/FAB。每 tab 保留 PageStorage 滚动位置；窄屏或较大字号时重排概况卡片。实际渲染、动效、文本缩放、明暗对比与返回栈均 **notRun**，不是视觉验收结论。

## 异步与数据边界

- 全屏仅一个共享 snapshot 控制器。只在实际选中、tab 过渡结束、app resumed、首页路由当前且未跳转时读取。相邻 TabBarView 子页不各自读取。
- 仅今天/提醒、且已读到监督 enabled 与 serviceRunning 时，安排 15 秒一次 snapshot 读取；能力只进入/恢复/手动刷新时读；对话不轮询。今日用量不跟随 15 秒轮询重复拉取。
- 后台、覆盖路由、切 tab/过渡、API 替换或 dispose 取消 timer，并使旧代次结果失效；不能取消的既有 MethodChannel 请求自然结束后丢弃结果。恢复时读取当前代次。
- snapshot 与 usage 各有单 in-flight Future；同代次重复刷新复用 Future，不重入。新代次遇旧请求仅排一次后续刷新；延后启动先发布 pending，兼容注入 API 同步抛错的情况。超时 10 秒，不自动生成假状态。
- 失败保留最后 snapshot/用量并明确标旧、标读取时间；权限摘要只显示当前确认值。撤销 usageAccess 后旧数不作当前统计。
- 用量 sample 保留来源日期与读取时间；当前概况必须同日、未标旧、snapshot 当前且权限允许。跨日触发失效并重读；昨日数字仅在带原日期的旧数据说明中保留，不能冒称今日。
- 旧 MethodChannelService.fetchAppsUsageForInterval 捕获错误并返回空 Map，现有 provider 也可能给空。因此本模块对空 Map 显示“暂无可确认的使用量，可能没有记录或读取失败”，不补 0，也不改原 API。非空结果内真实返回的零秒可显示为零；负时长拒绝。
- 所有导航共用防重入锁，覆盖时停读，返回后重查；失败显示固定提示，不回显 payload。未知原生状态/缺少数据不当未启用、未使用或假成功。

## 主控接线

1. 引入 `package:mindful/features/assistant_home/assistant_home_screen.dart`，无旧 tab 参数的 homePath 使用 `const AssistantHomeScreen()`。该构造的 initialTabIndex 新语义只为 0今天/1对话/2提醒/3能力。
2. 本模块引用主控新增的 `AppRoutes.legacyHomePath`，始终构造原 HomeScreen。**0188924 基线尚无此常量，本树不越界补共享文件；必须与主控共享接线一起集成后才安排分析/测试。**
3. 旧参数一律 Map：`{'tab':0/1/2/3}`；原总览/统计/通知/就寝语义分别 0/1/2/3。新统计/应用屏蔽 → legacyHomePath + tab1，通知收纳 → tab2，就寝 → tab3，经典总览 → tab0；不会把旧 tab1 误解释成新对话。
4. settingsPath 仍用 Map tab0一般/tab1数据库/tab2关于。AppRoutes 既有 AI/回复回调维持不动，继续传递草案预填与确认行为。
5. 已向主控报告旧 HomeScreen 无条件 SystemNavigator.pop 的返回风险；主控回告已在共享提交 `8ee00c4` 修成仅 !didPop 且无可返回路由时退出。本树未改旧 Home，返回栈反例须由免费集成验证执行。
6. 原 defaultHomeTab 仍属于旧首页的四项偏好；本次未将它迁移为新四 tab 偏好，也没有修改旧枚举/设置页面或用户配置。

## HTML 48 项真实映射

参考仅来自只读 `C:/Users/mio/.codex/visualizations/2026/10/16/01a144bf-607d-77e3-afba-af93a265bf02/plan-B-app.html` 的 MAP 列表。收尾静态读取 SHA256=`D6D6C477DC58AC85F39BAF60FCCB98A45F8FCE87F5B7C1CAF774DD631D1D7B86`；没有开工 hash 对照或渲染验收声明。本次四 tab **不等于 48 页面完成**，现有页/弹窗能力复用也不等于重新实现了原型的独立页面。

表中 L0/L1/L2/L3=legacyHomePath 携带 Map tab0/1/2/3；S0/S1/S2=settingsPath 携带 Map tab0/1/2。所有“复用”仅指源码存在并保留真实入口，未在本会话运行验收。

| # | HTML key / 页面 | 映射类别 | 产品真实落点与未完成项 |
| --- | --- | --- | --- |
| 1 | today / 今天 | 本次实现 | AssistantHomeScreen tab0；真实状态/用量/安排/观察；不复制原型假趋势、连续使用分钟或示例规则。 |
| 2 | chat / 对话 | 本次入口、部分完成 | tab1 → aiPolicyPath/aiReviewPath/notificationRepliesPath；多轮会话、消息历史与后台主动 AI 缺真实接口。 |
| 3 | alerts / 提醒 | 本次实现、复用 | tab2 显示真实 events，并进入监督/通知收件；不预造“待处理 1 条”。 |
| 4 | statistics / 统计 | 复用 | L1 → TabStatistics；保留原使用统计，不再单占新底栏。 |
| 5 | caps / 能力 | 本次实现 | tab3，权限摘要/真实功能入口/右上设置；Shizuku 状态在其真实页面查询。 |
| 6 | rules / 监督与提醒 | 复用 | supervisionPath → SupervisionScreen。 |
| 7 | rule-detail / 规则详情 | 部分复用 | SupervisionScreen 规则卡与原生状态；没有新增独立详情路由。 |
| 8 | rule-edit / 编辑规则 | 复用功能 | SupervisionScreen 既有编辑对话框，不新增独立编辑页面。 |
| 9 | rule-new / 新建规则 | 复用功能 | SupervisionScreen 既有创建入口/表单。 |
| 10 | app-picker / 选择应用 | 复用功能 | 监督规则选择应用与 AiPolicyAppPicker 实际 loader；没有全局通用 picker 路由。 |
| 11 | timeline / 通知历史 | 部分复用 | 本次 events 摘要 + SupervisionScreen 提醒记录、L2 通知收纳；没有统一全量历史页。 |
| 12 | reply-detail / 通知回复详情 | 复用功能 | notificationRepliesPath 内原文/已查看/用作草案卡片；未新增独立详情页。 |
| 13 | ai-policy / AI策略草案 | 复用 | aiPolicyPath → AiPolicyScreen；本次只导航。 |
| 14 | ai-preview / 草案预览 | 复用功能 | AiPolicyScreen 既有预览与确认流程；不是新独立路由。 |
| 15 | ai-review / AI近期复盘 | 复用 | aiReviewPath → AiReviewScreen；显式请求，未自动联网。 |
| 16 | timeline-obs / 观察时间线 | 部分复用 | 今天最近3条 + SupervisionScreen 既有完整保留列表；未新增独立时间线页。 |
| 17 | perms / 权限 | 部分复用 | 能力两项真实摘要 + supervisionPath；shizukuPath 内既有系统权限设置入口；未新建统一所有权限中心。 |
| 18 | dnd-help / 开启勿扰 | 部分复用 | 现有 DeviceDndTile/DndSwitchTile 与专注等功能使用其入口；未新增原型帮助专页。 |
| 19 | shizuku / Shizuku | 复用 | shizukuPath；另一个执行者负责该现有页，本任务不改。 |
| 20 | g-notif / 授予通知 | 复用功能 | ShizukuScreen notifications 显式操作与实际读回；不新增授予专页或自动授权。 |
| 21 | g-usage / 授予使用情况 | 复用功能 | ShizukuScreen usageAccess 显式操作。 |
| 22 | g-overlay / 授予悬浮窗 | 复用功能 | ShizukuScreen overlay 显式操作。 |
| 23 | g-alarm / 授予精确闹钟 | 复用功能 | ShizukuScreen exactAlarms 显式操作。 |
| 24 | sandbox / 执行沙箱 | 未完成 | 缺执行接口/授权与生命周期契约；无假 Linux/挂载/命令页，只有明确未接入说明。 |
| 25 | ai-cfg / AI端点 | 部分复用 | 对话入口 → AiPolicyScreen 既有端点/模型/页面密钥输入；没有新的独立配置页或密钥读取。 |
| 26 | apps-usage / 全部应用 | 复用 | L1 真实应用列表。 |
| 27 | app-detail / 应用详情 | 复用 | L1 选择实际包 → appDashboardPath；不传空包或示例包。 |
| 28 | app-limit / 时长上限 | 复用功能 | AppDashboardRestrictions 既有限制设置/对话框。 |
| 29 | apps-block / 应用屏蔽 | 复用 | 能力入口 → L1 → 实际应用限制。 |
| 30 | groups / 分组屏蔽 | 复用 | restrictionGroupsPath → RestrictionGroupsScreen。 |
| 31 | group-edit / 编辑分组 | 复用功能 | 分组页内 CreateUpdateGroupScreen 既有入口。 |
| 32 | shorts / 短视频限制 | 复用 | shortsBlockingPath；没有新增平台识别支持声明。 |
| 33 | websites / 网站屏蔽 | 复用 | websitesBlockingPath。 |
| 34 | parental / 家长控制 | 复用 | parentalControlsPath；既有访问保护/防篡改。 |
| 35 | invincible / 不可见模式 | 原型能力未实现 | 原型写隐藏图标/隐藏通知；现有 InvincibleModeSettings 是防绕过严格模式，不等同隐藏能力，未冒称映射完成。 |
| 36 | bedtime / 就寝 | 复用 | L3 → TabBedtime。 |
| 37 | bedtime-edit / 就寝时间 | 复用功能 | TabBedtime/BedtimeScheduleCard 既有时间选择，非新独立页。 |
| 38 | settings / 设置 | 复用 | settingsPath；能力页右上按钮。 |
| 39 | set-theme / 主题模式 | 复用功能 | S0 → TabGeneral 原深浅/跟随系统选择。 |
| 40 | set-color / 主题色 | 复用功能 | S0 原主题色、动态色与 AMOLED；本页继承主题。 |
| 41 | set-lang / 语言 | 复用功能 | S0 原语言选择，未改本地化生成文件。 |
| 42 | set-hometab / 默认首页 | 部分复用 | S0 原 defaultHomeTab 设置仍为旧四项；新四 tab 默认值设置/迁移未实现。 |
| 43 | set-history / 历史保留 | 复用功能 | S0 原 usageHistoryWeeks 选择，未照搬原型90天/永久等不存在值。 |
| 44 | whitelist / 免限制白名单 | 原型能力未实现 | 原型承诺跨限制与监督的全局豁免，当前无统一接口；厂商自启动白名单/统计排除不冒充它。 |
| 45 | set-db / 备份恢复 | 复用 | S1 → ImportExportDb；本模块不触发导入/导出/清空。 |
| 46 | set-crash / 崩溃日志 | 复用 | S1 → ExportClearCrashLogs 与既有日志查看。 |
| 47 | about / 关于 | 复用 | S2 → TabAbout；保留 Mindful GPL 来源与许可。 |
| 48 | changelog / 更新日志 | 复用 | changeLogsPath，不复制原型版本与示例记录。 |

## 实际检查、未验证与后续建议

实际只读取真实源码/任务/契约/参考 HTML，逐项人工静态检查 API 字段、路由和生命周期；`git diff --cached --check` 在实现提交前 exit=0，路径核对仅4个新 Dart 文件。该结果不证明 Dart 编译或运行通过。

**notRun**：dart format/analyze、Flutter analyze/test/build/run、widget测试、设备/ADB/安装、真实 AI 或任意模型验证、截图/动态色/AMOLED/字体缩放/转场视觉与设备验收。未写测试，不把主控之后的免费验证记为本会话通过。

建议免费集成验证覆盖：四tab实际导航和legacy返回栈；初始tab0..3/API替换；snapshot同步异常/超时/晚回；来回切tab与pause/resume只共享一次读取；退出/覆盖后无重复读；失败保留旧值、空Map、非空零值、跨日、撤权；无自动AI/规则写入；大字号/窄屏与主题；旧偏好不误映射新tab。使用 provider 的测试需按项目既有约定初始化或 override 统计/数据库依赖，不访问真实设备。

本会话副作用仅允许路径文件/ignored证据与本地提交；无设备、权限、AI配置、用户数据或临时服务变更，无恢复需求。无推送、历史改写、删树或额外执行者派发。
