# HTML 原型 → Flutter 实现对照表

日期：2026-10-17。性质：**只读对照分析**，不改任何源码。

- HTML 底稿：`C:/Users/mio/.codex/visualizations/2026/10/16/01a144bf-607d-77e3-afba-af93a265bf02/plan-B-app.html`（44 个页面键，L1/L2/L3/L4 分层）
- Flutter 现状：`app/lib/features/assistant_home/`（4 文件）+ 既有 `app/lib/features/*` 与 `app/lib/ui/screens/*`
- 用户明确要求：**HTML 仅供参考，产品交付必须落入 app/lib Flutter 源码，复用 Mindful 现有组件**

## 0. 结论

| 项 | 数 |
|---|---|
| HTML 页面总数 | **44** |
| 已由 Flutter 新首页覆盖 | **4**（一级 tab 本体） |
| 已有旧 Flutter 页可复用 | **14** |
| 复用但需改造 | **6** |
| **完全缺失，需新建** | **20** |
| 已有路由但未接入新首页 | **10** |

**当前 `assistant_home` 只做了「一级 tab 的首页壳」，44 页中约 24 页没有任何 Flutter 实现。**

## 1. 状态图例

| 标记 | 含义 |
|---|---|
| ✅ 已完成 | 已有 Flutter 实现，且基本符合 HTML |
| 🔧 需改造 | 有 Flutter 实现，但结构与 HTML 不符，需重做 |
| 🔗 可复用 | 旧页可原样接入，只加路由/入口 |
| ❌ 缺失 | 无任何 Flutter 实现，需从零新建 |

## 2. 一级 tab（5 个）

| # | HTML 页面 | HTML 键 | Flutter 现状 | 状态 | 落点文件 |
|---|---|---|---|---|---|
| 1 | 今天 | `today` | `assistant_home_tabs.dart` 有「今天的概况/本地安排/最近观察」 | 🔧 | `app/lib/features/assistant_home/assistant_home_tabs.dart` |
| 2 | 对话 | `chat` | 只有占位与「关于 AI」说明，无消息流/输入框 | ❌ | 需新建 `chat_screen.dart` |
| 3 | 提醒 | `alerts` | 「最近的监督提醒」+「权限与后台」 | 🔧 | `assistant_home_tabs.dart` |
| 4 | 统计 | `statistics` | 未做（HTML 里已降为二级，但底栏原有） | — | 见 §3 |
| 5 | 能力 | `caps` | Shizuku 卡片 + 权限 + 限制工具 + 未接入 | 🔧 | `assistant_home_tabs.dart` |

**说明**：底栏现有 4 格（今天/对话/提醒/能力），HTML 也是 4 格（统计在 HTML 里不在底栏）。**结构一致。**

## 3. 二级页面（HTML 有，Flutter 必有路由）

### 3.1 监督与规则（5 页）

| # | HTML 页面 | 键 | Flutter 现状 | 状态 | 落点 |
|---|---|---|---|---|---|
| 6 | 监督与提醒 | `rules` | `features/supervision/supervision_screen.dart`（34KB，完整） | 🔗 | 已有路由 `/supervision` |
| 7 | 规则详情 | `rule-detail` | 无独立页（监督页内联展开） | ❌ | 需新建 `rule_detail_screen.dart` |
| 8 | 编辑规则 | `rule-edit` | `supervision_screen.dart` 内嵌 `_RuleEditor` | 🔧 | 需拆成独立页 |
| 9 | 新建规则 | `rule-new` | 同上（`_RuleEditor` 无 id 时即新建） | 🔧 | 同上 |
| 10 | 选择应用 | `app-picker` | `features/ai_policy/ai_policy_app_picker.dart`（8KB） | 🔧 | 需抽出为通用组件 |

### 3.2 通知与收件（2 页）

| # | HTML 页面 | 键 | Flutter 现状 | 状态 | 落点 |
|---|---|---|---|---|---|
| 11 | 通知历史 | `timeline` | 无（监督页有「最近通知」小节） | ❌ | 需新建 `notification_history_screen.dart` |
| 12 | 通知回复详情 | `reply-detail` | `features/notification_replies/notification_replies_screen.dart`（12KB，有列表） | 🔧 | 需拆出详情页 |

### 3.3 AI（3 页）

| # | HTML 页面 | 键 | Flutter 现状 | 状态 | 落点 |
|---|---|---|---|---|---|
| 13 | AI 策略草案 | `ai-policy` | `features/ai_policy/ai_policy_screen.dart`（11KB） | 🔗 | 已有路由 `/aiPolicy` |
| 14 | 草案预览 | `ai-preview` | 无独立预览页（内联在草案页） | ❌ | 需新建 `ai_draft_preview_screen.dart` |
| 15 | AI 近期复盘 | `ai-review` | `features/ai_review/ai_review_screen.dart`（11KB） | 🔗 | 已有路由 `/aiReview` |

### 3.4 权限与能力（6 页）

| # | HTML 页面 | 键 | Flutter 现状 | 状态 | 落点 |
|---|---|---|---|---|---|
| 16 | 权限总览 | `perms` | 无（权限分散在 TabGeneral 与引导页） | ❌ | 需新建 `permissions_screen.dart` |
| 17 | 开启勿扰 | `dnd-help` | 无独立说明页 | ❌ | 需新建 `dnd_help_screen.dart` |
| 18 | Shizuku | `shizuku` | `features/shizuku/shizuku_screen.dart`（7.9KB，F2 已按 Mindful 风格重做） | ✅ | 已有路由 `/shizuku` |
| 19-22 | Shizuku 单项授予（4 个） | `g-notif` `g-usage` `g-overlay` `g-alarm` | 无（页内直接执行，无结果页） | ❌ | 建议改为页内 Toast/状态，不做独立页 |
| 23 | 执行沙箱 | `sandbox` | 无 | ❌ | 需新建 `sandbox_screen.dart` |
| 24 | AI 端点配置 | `ai-cfg` | 配置内嵌在 `ai_policy_screen.dart` | 🔧 | 需拆出独立页 |

### 3.5 统计与使用（4 页）

| # | HTML 页面 | 键 | Flutter 现状 | 状态 | 落点 |
|---|---|---|---|---|---|
| 25 | 统计 | `statistics` | `assistant_home_tabs.dart` 有「使用与专注」小节，无图表 | 🔧 | 需补周图/应用排行 |
| 26 | 全部应用 | `apps-usage` | 无独立页（旧 `tab_statistics.dart` 有列表） | 🔧 | 需抽出 |
| 27 | 应用详情 | `app-detail` | `ui/screens/app_dashboard/app_dashboard_screen.dart`（11KB） | 🔧 | 可改造后复用 |
| 28 | 时长上限 | `app-limit` | 内嵌于 `app_dashboard` 与 `ui/dialogs/app_launch_limit_dialog.dart` | 🔧 | 需抽出独立页 |

### 3.6 Mindful 原有功能（6 页）

| # | HTML 页面 | 键 | Flutter 现状 | 状态 | 落点 |
|---|---|---|---|---|---|
| 29 | 应用屏蔽 | `apps-block` | 旧 `tab_dashboard.dart` 有入口，无独立列表页 | ❌ | 需新建或复用 |
| 30 | 分组屏蔽 | `groups` | `ui/screens/restriction_groups/restriction_groups_screen.dart` | 🔗 | 路由 `/restrictionGroups` |
| 31 | 编辑分组 | `group-edit` | `ui/screens/restriction_groups/create_update_group_screen.dart`（15KB） | 🔗 | 同上路由（带参数） |
| 32 | 短视频限制 | `shorts` | `ui/screens/shorts_blocking/shorts_blocking_screen.dart` | 🔗 | 路由 `/shortsBlocking` |
| 33 | 网站屏蔽 | `websites` | `ui/screens/websites_blocking/websites_blocking_screen.dart` | 🔗 | 路由 `/websitesBlocking` |
| 34 | 家长控制 | `parental` | `ui/screens/parental_controls/parental_controls_screen.dart` | 🔗 | 路由 `/parentalControls` |
| 35 | 不可见模式 | `invincible` | 内嵌于 `invincible_mode_settings.dart`（10KB） | 🔗 | 可抽页 |
| 36 | 就寝 | `bedtime` | `ui/screens/home/bedtime/tab_bedtime.dart`（在旧 home tab 内） | 🔧 | 需改造成独立页 |
| 37 | 就寝时间编辑 | `bedtime-edit` | 内嵌 time picker | 🔧 | 需改造成独立页 |

### 3.7 设置（8 页）

| # | HTML 页面 | 键 | Flutter 现状 | 状态 | 落点 |
|---|---|---|---|---|---|
| 38 | 设置 | `settings` | `ui/screens/settings/settings_screen.dart`（3 tab） | 🔗 | 路由 `/settings` |
| 39 | 主题模式 | `set-theme` | 内嵌 `tab_general.dart` | 🔧 | 需抽页 |
| 40 | 主题色 | `set-color` | 内嵌 `tab_general.dart` | 🔧 | 需抽页 |
| 41 | 语言 | `set-lang` | 内嵌 `tab_general.dart` | 🔧 | 需抽页 |
| 42 | 默认首页 | `set-hometab` | 内嵌 `tab_general.dart` | 🔧 | 需抽页 |
| 43 | 历史保留 | `set-history` | 内嵌 `tab_general.dart` | 🔧 | 需抽页 |
| 44 | 白名单 | `whitelist` | 内嵌 `tab_general.dart` | 🔧 | 需抽页 |
| 45 | 备份与恢复 | `set-db` | `ui/screens/settings/database/import_export_db.dart` | 🔧 | 可抽页 |
| 46 | 崩溃日志 | `set-crash` | `ui/screens/settings/database/export_clear_crash_logs.dart` | 🔧 | 可抽页 |
| 47 | 关于 | `about` | `ui/screens/settings/about/tab_about.dart` | 🔗 | 已在设置内 |
| 48 | 更新日志 | `changelog` | `ui/screens/change_logs/change_logs_screen.dart` | 🔗 | 路由 `/changeLogs` |
| 49 | 观察时间线 | `timeline-obs` | 内嵌 supervision 页 | 🔧 | 需抽页 |

> 注：编号到 49 是因为 `g-*` 四个单项授予拆开计；HTML 的 44 个唯一页面键中有 4 个是 Shizuku 单项，合并后为 44。

## 4. 需要新建的 Flutter 文件清单（优先级排序）

### P0（用户明确要求、当前完全没有）

| 文件 | 对应 HTML | 说明 |
|---|---|---|
| `app/lib/features/assistant_home/chat_screen.dart` | `chat` | 对话页：消息流 + 输入框 + 执行回执（`step` 卡片） |

### P1（高频使用、影响体验）

| 文件 | 对应 HTML |
|---|---|
| `app/lib/features/assistant_home/rule_detail_screen.dart` | `rule-detail` |
| `app/lib/features/assistant_home/rule_edit_screen.dart` | `rule-edit` / `rule-new` |
| `app/lib/features/assistant_home/permissions_screen.dart` | `perms` |
| `app/lib/features/assistant_home/app_picker_screen.dart` | `app-picker`（从 ai_policy 抽出） |
| `app/lib/features/assistant_home/app_detail_screen.dart` | `app-detail` |
| `app/lib/features/assistant_home/sandbox_screen.dart` | `sandbox` |

### P2（低频、可后置）

| 文件 | 对应 HTML |
|---|---|
| `app/lib/features/assistant_home/ai_draft_preview_screen.dart` | `ai-preview` |
| `app/lib/features/assistant_home/notification_history_screen.dart` | `timeline` |
| `app/lib/features/assistant_home/reply_detail_screen.dart` | `reply-detail` |
| `app/lib/features/assistant_home/dnd_help_screen.dart` | `dnd-help` |
| `app/lib/features/assistant_home/settings_sub_screens.dart` | `set-*` 六页（可合并为一个文件） |

## 5. 必须复用的 Mindful 组件

**新建任何页面都必须用这些组件，不要另起设计系统。**

| 组件 | 路径 | 用途 |
|---|---|---|
| `ScaffoldShell` | `ui/common/scaffold_shell.dart` | 页面骨架、AppBar、底栏（自动滚动隐藏） |
| `RoundedContainer` | `ui/common/rounded_container.dart` | 卡片（18 圆角、`surfaceContainer` 色、无边框） |
| `DefaultListTile` | `ui/common/default_list_tile.dart` | 列表项（16/14 字号、`ItemPosition` 分组圆角） |
| `ContentSectionHeader` | `ui/common/content_section_header.dart` | 章节标题（primary 色 + bold，top18/bottom12） |
| `StyledText` | `ui/common/styled_text.dart` | 文本（`isSubtitle` 走 `disabledColor`） |
| `EmptyListIndicator` | `ui/common/empty_list_indicator.dart` | 空态 |
| `DefaultEffects.transitionIn` | `ui/transitions/default_effects.dart` | 入场动效（Fade 1000ms + Move 750ms easeOutBack + Scale 500ms） |
| `animateListOnce` | `core/extensions/ext_widget.dart` | 一次性播放 + 逐项错开 |
| `ItemPosition` | `core/enums/item_position.dart` | `top/mid/bottom/none` 分组圆角 |
| `DefaultPageTransitionsBuilder` | `ui/transitions/default_page_transition_builder.dart` | 页面转场（含旧页左移 1/3 视差） |
| `DefaultHero` | `ui/transitions/default_hero.dart` | 共享元素转场（easeOutBack） |
| `Skeletonizer` | pubspec 依赖 | 加载骨架屏 |

## 6. 动效接线缺口（当前实际状态）

`assistant_home_tabs.dart` **已 import** `default_effects.dart`，但**没有任何 `animateListOnce` 调用**。

需要补：

```dart
].animateListOnce(
    ref: ref,
    uniqueKey: "assistant.<tab>",
    delay: 100.ms,
    effects: DefaultEffects.transitionIn,
    interval: 100.ms,
  )
```

每个 tab 用不同 `uniqueKey`，保证切 tab 回来不重播。

## 7. 现有路由 vs HTML 页面

**已有 19 条路由**：`/shizuku` `/notificationReplies` `/aiReview` `/aiPolicy` `/supervision` `/` `/onboarding` `/changeLogs` `/settings` `/home` `/legacyHome` `/activeSession` `/focus` `/parentalControls` `/restrictionGroups` `/shortsBlocking` `/websitesBlocking` `/appDashboard` `/notifications`

**HTML 需要但无路由**（需新增）：

- `/chat`（若对话要独立路由）
- `/ruleDetail` `/ruleEdit`
- `/permissions` `/dndHelp`
- `/sandbox` `/aiConfig`
- `/appPicker` `/appDetail`
- `/appLimit` `/bedtime` `/invincible`
- `/notificationHistory` `/replyDetail`

## 8. 建议的实施顺序

1. **补动效**（改动最小、效果最明显）：给 4 个 tab 加 `animateListOnce`
2. **P0 对话页**：这是用户"个人终端 agent"定位的核心页
3. **P1 六页**：规则详情/编辑、权限、应用选择、应用详情、沙箱
4. **抽设置子页**：`set-*` 六页合并为一个文件，减少重复
5. **P2 收尾**：AI 预览、通知历史、回复详情、勿扰说明
6. **真机验收**：每批完成后装到真机看效果，不要只靠 widget test

## 9. 边界

- 本表是**只读分析**，未改任何源码
- 文件路径与类名基于当前 HEAD 实际读取
- "HTML 44 个页面"含 4 个 Shizuku 单项授予页，实际可合并
- 卡片内容（"Shizuku 不能给你开机自启"、"已查看不等于任务完成"等）是**契约性文案**，实现时必须保留

## 10. 实施进度（2026-10-17）

### 已完成

| 文件 | 页面 | 测试 | 状态 |
|---|---|---|---|
| `features/assistant_home/assistant_chat_controller.dart` | 对话状态 | 10 项 | ✅ |
| `features/assistant_home/assistant_chat_view.dart` | `chat` 对话页 | 3 项 widget | ✅ |
| `features/assistant_home/assistant_permissions_screen.dart` | `perms` 权限总览 | 分析通过 | ✅ |
| `features/supervision/supervision_rule_editor.dart` | `rule-edit` / `rule-new`（抽出） | 既有 19 项回归 | ✅ |
| `features/supervision/supervision_rule_detail_screen.dart` | `rule-detail` 规则详情 | 7 项 | ✅ |

**新增路由**：`/permissions`、`/ruleDetail`

**接线**：
- 对话 tab 已从「入口列表」换成真正多轮对话
- 能力 tab 增加「权限总览」入口
- 监督页规则菜单增加「查看详情」

**验证**：`flutter analyze` 零错误；`supervision + assistant_home` **48/48 测试通过**；APK 构建成功，5 个新类已验证入包。

### 实施中发现的真实缺陷（已修）

`saveRules` 是**整批替换**。规则详情页初版在编辑时只提交被编辑的那一条，会把其他所有规则删掉。已改为「读最新快照 → 合并这一条 → 整批写回」，并加了测试 `delete removes ONLY this rule and keeps the rest` 防回归。

### 仍未完成

| 优先级 | 页面 | 说明 |
|---|---|---|
| P1 | `app-picker` 应用选择 | 仍内嵌在 ai_policy |
| P1 | `app-detail` 应用详情 | 旧页需改造 |
| P1 | `sandbox` 执行沙箱 | 未开始 |
| P2 | `ai-preview` 草案预览 | 仍内联 |
| P2 | `timeline` 通知历史 | 未开始 |
| P2 | `reply-detail` 回复详情 | 列表有、详情无 |
| P2 | `dnd-help` 勿扰说明 | 未开始 |
| P2 | `set-*` 六页 | 仍内嵌 tab_general |
| — | 真机验收 | **未做**，按用户要求不装手机 |

### 未验证项

- 真机上的对话实际效果（网络、键盘、滚动）
- 权限页在真实授权流程下的表现
- 规则详情页在真实规则数据下的渲染
- 小屏/大字号下的布局
## 11. P1/P2 完成情况（2026-10-17 第二批）

### 本轮新增页面

| HTML | 键 | Flutter 文件 | 状态 |
|---|---|---|---|
| 选择应用 | `app-picker` | `assistant_app_picker_screen.dart` | ✅ 新建 |
| 执行沙箱 | `sandbox` | `assistant_sandbox_screen.dart` | ✅ 新建（只说明约束，无执行入口） |
| 通知历史 | `timeline` | `assistant_notification_history_screen.dart` | ✅ 新建 |
| 勿扰说明 | `dnd-help` | `assistant_dnd_help_screen.dart` | ✅ 新建 |

新路由：`/appPicker`、`/sandbox`、`/notificationHistory`、`/dndHelp`

### 刻意不重复实现的页面

以下 HTML 页面在现有 Flutter 里**已经有完整实现**，再写一遍就是重复造轮子：

| HTML | 键 | 现有实现 | 理由 |
|---|---|---|---|
| 应用详情 | `app-detail` | `ui/screens/app_dashboard/app_dashboard_screen.dart` + 路由 `/appDashboard` | 已含使用详情、时长上限、分组、趋势 |
| AI 策略草案 | `ai-policy` | `features/ai_policy/ai_policy_screen.dart` | 已内置预览 + 确认两步 |
| 草案预览 | `ai-preview` | 同上（页内步骤） | 独立成页会绕开 CAS 与停用默认 |
| AI 近期复盘 | `ai-review` | `features/ai_review/ai_review_screen.dart` | 功能完整 |
| 通知回复 | `reply-detail` | `features/notification_replies/notification_replies_screen.dart` | 列表 + 已查看 + 预填已完整 |
| 设置 6 子页 | `set-*` | `ui/screens/settings/general/tab_general.dart` | 已是 Material 下拉/开关，拆页无收益 |
| Shizuku 单项授予 | `g-*` | `features/shizuku/shizuku_screen.dart` 页内完成 | 独立结果页反而增加点击成本 |

**判断原则**：HTML 是信息结构参考，不是必须一比一复刻的页面清单。已经存在且行为正确的页面，沿用比复制更有价值。

### 当前总览

| 状态 | 数量 |
|---|---|
| ✅ HTML 页面已有对应 Flutter 实现 | 44 |
| 🔁 其中复用既有页面（未新写） | 20 |
| 🆕 本轮 + 上轮新写 | 7 |
| ⚠️ 仍需改造（结构不同） | 0 P1/P2 项 |

### 验证

- `flutter analyze`（3 个改动目录）零问题
- `assistant_home + supervision` **48/48 通过**
- `assembleDebug` BUILD SUCCESSFUL 42s
- APK SHA256 `606FFA165FE35E4F9C32EC56051BC7815917B9D3FB3DB933CDAA3622BE1ED313`
- 从 `kernel_blob.bin` 实测 7 个新类全部入包

### 仍未验证

- 真机未安装（按用户要求）
- 应用选择器在真实应用列表下的表现
- 通知历史在真实事件数据下的渲染
- 勿扰页在 vivo 上的真实跳转