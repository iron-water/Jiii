# M4-SCOUT 交接卡

status: completed
worktree: C:/Users/mio/.codex/worktrees/a6ef/Jiii
HEAD（开始时）: 4cd17e2aca9b0d06d88795e108319c9007337366（`test: prepare real native draft bridge acceptance without external AI`）
工作树状态：侦查开始时 clean；本卡是唯一允许的写入。
stoppedWriting: true

## 任务边界

只读源码侦查，未实现功能、未安装应用、未操作设备、未联网付费。除本交接卡外未修改产品代码。核对对象为本树 `app/`（Mindful v1.3.5+145 基线快照），另只读对照了主控 `C:/Projects/Jiii/.reference/Mindful` @ e99153a0。所有节点 ID / 包名均来自真实源码；目标应用版本兼容性未验证。

## 现有识别链路总览

- 事件入口：`app/android/app/src/main/java/com/mindful/android/services/accessibility/MindfulAccessibilityService.kt:137` `onAccessibilityEvent`；事件类型集在 :58-61（`TYPE_WINDOWS_CHANGED / TYPE_WINDOW_STATE_CHANGED / TYPE_VIEW_SCROLLED`，配置见 `res/xml/mindful_accessibility_config.xml:14`，含 `flagReportViewIds`）。
- 分派门控：`:153` `shouldBlockContent()`（:207-211：blockedFeatures/blockedWebsites/nsfw 任一非空才处理）；`processEventInBackground` :171-198 按包名集合分派到 deviceFeaturesManager / shortsPlatformManager / browserManager。
- 包名注册：`:256-289` 按 `wellbeing.blockedFeatures` 填充 `shortsPlatformPackages`；YouTube 官方包 + intent 查询得到的非官方客户端（包名含 `.android.youtube` 后缀，`ShortsPlatformManager.kt:45-47` 归一化为官方包再查表）。
- 平台识别：`ShortsPlatformManager.kt:39-71` `blockDistraction` → 各 `isXxxFeatureOpen`。
- 动作：命中后 `updateShortsScreenTime`(:112-138) 累计共用时长，超限或 `allowedShortsTimeMs < 0` 时 `blockedContentGoBack` → service `goBackWithToast`(:216-233) → `performGlobalAction(GLOBAL_ACTION_BACK)` + Toast，500ms `Throttler`(:71)。
- 权限前提：无障碍服务开启（`AndroidManifest.xml:194-204` 绑定 `BIND_ACCESSIBILITY_SERVICE`）；入口 `PermissionsHelper.getAndAskAccessibilityPermission`（`helpers/device/PermissionsHelper.kt:89`）。
- 配置入口：Flutter `ShortsBlockingScreen`（`app/lib/ui/screens/shorts_blocking/shorts_blocking_screen.dart`），路由 `/shortsBlocking`（`app/lib/config/navigation/app_routes.dart:44,82`），入口在 dashboard（`tab_dashboard.dart:158`、`sliver_tips_and_tricks.dart:125-127`）；开关写 `blockedFeatures`（`wellbeing_provider.dart:52`），经 `MethodChannelService.updateWellBeingSettings`(:219) → `FgMethodCallHandler.kt:191` 只写 SharedPreferences，服务侧 `onSharedPreferenceChanged`(:313) 热加载。
- 持久化：`blockedFeatures` 为 Drift `wellbeing_table` 文本列（`wellbeing_table.dart:31`）+ SharedPreferences `wellBeingSettings` JSON（`SharedPrefsHelper.kt:39,100`）；短内容共用累计毫秒在 SharedPreferences（`getSetShortsScreenTimeMs` :178），午夜 `ACTION_MIDNIGHT_ACCESSIBILITY_RESET` 清零。

## 逐项核对

| 目标 | 现有支持 | 识别依据（文件:行） | 动作/权限 | 正常功能保留 | 缺口 |
| --- | --- | --- | --- | --- | --- |
| YouTube Shorts | 已有 | 节点 ID `${pkg}:id/reel_player_underlay`（`ShortsPlatformManager.kt:208`）；包名 `com.google.android.youtube`+`.android.youtube` 后缀客户端；浏览器 URL `youtube.com/shorts/`、`m.youtube.com/shorts/`（:164） | 计时超限或 allowedShorts<0 时全局 BACK+Toast；需无障碍服务 | 只看节点 ID 是否存在于当前窗口：长视频播放页/搜索/订阅不含该 ID 则不命中；浏览器为路径前缀匹配，普通 watch 页不含 `/shorts/` | 节点 ID 来自 v1.3.5 上游适配，当前 YouTube 版本未验证；`maxAllowedDuration` YT=180s（:152） |
| Instagram Reels | 已有 | `com.instagram.android:id/clips_video_container`（:189）；URL `instagram.com/reels/`（:161）；max 90s | 同上 | 同上；Explore 是独立 feature（`action_bar_search_edit_text` :193），与 Reels 分开开关 | 同上版本假设；未验证 |
| B 站（推荐页/短视频） | 无 | 源码内检索 `danmaku/bili` 无命中（本树与 `.reference` 均无） | — | — | 需新增包名（tv.danmaku.bili 等候选属假设需真机核实）、节点 ID、推荐页与短视频区分策略 |
| 微信视频号 | 无 | `tencent.mm/weixin/wechat` 无命中 | — | — | 需新增包名与节点 ID；必须验证不误伤聊天/搜索页（当前机制是“节点 ID 存在即命中”，入口若与聊天共享容器需更细特征） |
| 小红书首页 | 无 | `xingin/xhs/xiaohongshu/rednote` 无命中 | — | — | 需区分首页推荐与其他功能页；首页常驻容器作为触发条件会拦截整个 app，需要页面级特征而非仅包名 |

## 关键实现事实（供 M4 增量直接引用）

- 平台枚举需三处同步：`PlatformFeatures` Kotlin enum + `fromName` 字符串映射（`enums/PlatformFeatures.kt:6,16`）、Dart enum（`app/lib/core/enums/platform_features.dart:13`）、JSON 字符串映射（`Wellbeing.fromJson` `models/Wellbeing.kt:47` 经 `fromName`；缺映射会被 `mapIndexedNotNull` 静默丢弃 → 新 feature 必须同步加字符串，否则配置写入即丢失）。
- `maxAllowedDuration` map（`ShortsPlatformManager.kt:152`）未含新平台时 `updateShortsScreenTime` 不会被调用 → 新平台必须补表项，否则命中也不计时/不拦截。
- Reddit 用 `node.viewIdResourceName`（:263）判断根节点；其余用 `findAccessibilityNodeInfosByViewId` 子树搜索；Facebook 用文本匹配（:244-252，仅英/印地语，有语言脆弱性 TODO）。
- `checkAndBlockShortsOnBrowser`（:75-100）是独立 URL 匹配路径；B 站/小红书若要浏览器内拦截需加 URL 条目。
- 现有“保留正常功能”机制 = 识别条件只在目标页节点存在时为真；没有白名单/允许页机制。对推荐页/视频号/首页这类“页面即首页”的目标，需要页面级特征区分，或新增“命中即返回 vs 命中计时”动作区分（当前都由 allowedShortsTimeMs 控制，无独立开关）。

## 最小 adapter 共享接口建议（示意，未实现）

```kotlin
// 归一化平台描述，取代 ShortsPlatformManager 内 5 个硬编码分支
data class PlatformAdapter(
    val feature: PlatformFeatures,          // 配置键
    val packages: Set<String>,              // 触发包名（含归一化）
    val urlMarkers: List<String>,           // 浏览器 URL 子串
    val maxSessionGapMs: Long,              // 计入间隔上限
    val isTargetOpen: (AccessibilityNodeInfo) -> Boolean, // 页面级特征
)
```

服务侧把 `wellbeing.blockedFeatures` → `Set<PlatformAdapter>` 收敛到一张注册表（现状散在四处：包名注册 when、识别 when、URL 表、maxAllowedDuration）。首个可独立实施范围：抽注册表并把现有 5 平台迁移为 adapter 实例（纯重构，行为不变，可独立验证）；此后每个新 app = 1 个 adapter + UI tile + l10n + 真机节点核实。

## 推荐实施次序

1. 抽 adapter 注册表（行为不变，先做，降低后续每项成本）。
2. YouTube Shorts / Instagram Reels 接入配置面并真机验证当前版本节点 ID（已有代码，成本最低）。
3. 微信视频号：包名确定，需真机 dump 节点；误伤聊天风险最高。
4. B 站短视频（竖屏播放页特征）→ B 站推荐页（首页特征区分）。
5. 小红书首页（同 4 的页面级区分问题）。

## 不确定性与证据缺口

- 所有节点 ID 均为上游 v1.3.5 适配时快照；目标 app 当前版本是否仍暴露相同 ID 全部未验证。
- 无障碍事件在非目标页的频率是否足以支撑计时精度，未实测。
- 微信/小红书/B 站任何节点 ID 均未获取；不允许凭空编。
- `allowedShortsTimeMs < 0` = 立刻拦截；正数 = 计时超限后拦截；默认 30 分钟（`default_models_utils.dart:48`）。
- 国产 ROM 上无障碍服务存活/自启限制未验证。

## 验证

- 全文阅读 `ShortsPlatformManager.kt`、`MindfulAccessibilityService.kt`、`BrowserManager.kt`、两端 `PlatformFeatures`、`Wellbeing.kt`、`SharedPrefsHelper.kt` 相关段、shorts_blocking UI、路由、无障碍配置与 Manifest 服务声明。
- `rg -ni "danmaku|bili|tencent|xingin|xhs|weixin|wechat|xiaohongshu|rednote"` 在 `app/` 与 `.reference` 均无命中（真实执行）。
- 未运行构建/测试（纯只读侦查，无代码变更）。

## 遗留 / 接线需求

- 需真机 dumpsys/uiautomator 获取 B 站、微信视频号、小红书目标页节点树，才能给出真实节点 ID。
- M4 实现前需主控冻结 adapter 接口归属（建议 native 侧注册表文件，明确所有权）。
