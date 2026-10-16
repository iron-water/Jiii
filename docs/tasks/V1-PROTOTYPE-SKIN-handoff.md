# V1-PROTOTYPE-SKIN 交接卡

- taskId: V1-PROTOTYPE-SKIN
- status: **delivered（第一阶段 CSS 皮肤 + 动效基础；完整动态风格未完成）**
- 执行会话: 本线程（受管执行者）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 文档起点 HEAD: `f0d73a5`（本工作树独立受管副本，非主树）
- finalHEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- 工作树: `C:\Users\mio\.codex\worktrees\prototype-skin\Jiii`
- 证据缓存: `artifacts/V1-PROTOTYPE-SKIN/`（明暗截图 + 验证脚本）
- 底稿源: `C:\Users\mio\.codex\visualizations\2026\10\16\01a144bf-607d-77e3-afba-af93a265bf02\plan-B-app.html`，SHA256 `D6D6C477DC58AC85F39BAF60FCCB98A45F8FCE87F5B7C1CAF774DD631D1D7B86`

## 任务范围（含 V1 纠正后口径）

为方案 B 原型底稿做 第一阶段 CSS 皮肤 + 动效基础：
- Material3 派生（`ColorScheme.fromSeed(indigo)`）表面/强调/状态色，深浅两套变量经 `prefers-color-scheme` 切换；
- 无边框 surface、18 圆角、`primary` bold 章节标题、列表 title16/sub14；
- 去除原 uppercase+dim 仪表盘章节风（真实 `ContentSectionHeader` 非大写、primary 色）；
- CSS 层错开 Fade/Move/Scale 入场 + Mindful grouped-tile 形态，尊重 `prefers-reduced-motion`；
- DOM/类名/`<script>`/中文文案/四格底栏/交互 零改动。

## 源码依据（全部实测，未凭印象）

| 项 | 文件 | 实测事实 |
|---|---|---|
| 主题 | `app/lib/config/app_themes.dart` | `ColorScheme.fromSeed(seedColor: Colors.indigo)`；`isAmoled` 时 `surface=Colors.black` |
| 章节标题 | `app/lib/ui/common/content_section_header.dart` | `StyledText` 默认 fontSize 12、`FontWeight.bold`、`colorScheme.primary` |
| 列表 tile | `app/lib/ui/common/default_list_tile.dart` | 每 tile 独立 `RoundedContainer`，`margin: top:4`，title 16 / sub 14 |
| 分组圆角 | `app/lib/core/utils/widget_utils.dart` | `ItemPosition` → 24(none)/24+6(top, mid, bottom) |
| 入场动效 | `app/lib/ui/transitions/default_effects.dart` | Fade 1000ms easeOutSine + Move 750ms easeOutBack y+100 + Scale 500ms easeOutBack 0.8 |
| 错开 | `app/lib/ui/screens/home/dashboard/tab_dashboard.dart` | `animateListOnce(delay:100ms, interval:100ms)` |
| 页面转场 | `default_page_transition_builder.dart` | 右进 + 旧页退左 1/3（secondaryAnimation 驱动）→ 记未实现 |
| Hero | `default_hero.dart` | `_DefaultRectTween` easeOutBack Rect 插值 → 记未实现 |
| 动态取色 | `app/lib/mindful_app.dart` | `DynamicColorBuilder` + `useDynamicColors`/`useAmoledDark`/`themeMode` 三档 → 记未实现 |

## 本皮肤做了什么（CSS 层，零 DOM/JS 改动）

1. `:root` 19 变量全部换成 Material3 派生深色值；追加 `@media (prefers-color-scheme: light)` 浅色块（变量名不变、只改值）。
2. 新增动效 token：`--mb`（easeOutBack 过冲）、`--ms`（easeOutSine）、`--stag=100ms`（interval）。
3. `.sec span`：去 `uppercase`+`dim` → accent(primary) 色 bold 12px，对齐 `ContentSectionHeader`。
4. `.c.t` 降为透明组容器；`.li` 每行独立 surface 卡 + `margin-top:4px` + 分组圆角（first/last 18、mid 6），对齐 `DefaultListTile`+`ItemPosition`。
5. `@keyframes mEnter`：opacity 0→1（前40%）+ translateY(100→0) + scale(.8→1)，`easeOutBack` 过冲；`.sc>*:nth-child(n)` 按 `--stag` 错开 delay。
6. `prefers-reduced-motion: no-preference` 包裹入场；`reduce` 时全局压到瞬时。

## 验证结果（实测）

| 验证 | 方法 | 结果 |
|---|---|---|
| DOM/JS/文案零改动 | 去 `<style>` 后与原底稿逐字节比对 | `IDENTICAL=True`（body 53009B 完全相同） |
| 原底稿未被改 | 底稿 SHA256 | `D6D6C477…1D7B86` 未变 |
| 深色渲染 | Playwright chromium `colorScheme:dark` 截图 | 正常：grouped tile / accent 章节 / Material3 深色 |
| 浅色渲染 | `colorScheme:light` 截图 | 正常 |
| 点击交互 | `.li[data-go]` → L2 → `data-back` → tab 切换 | today→rule-detail→back→tab 工作正常 |
| reduced-motion | `reducedMotion: reduce` 截图 | 渲染正常，无入场延迟 |

截图：`artifacts/V1-PROTOTYPE-SKIN/{home-dark,home-light,dark6s,L2-dark,statistics-dark,home-dark-reduced}.png`

## 明确未实现（如实声明，不虚称对齐）

- `animateListOnce` 一次性入场：本皮肤每次进页会重播（`.sc` 重建即重放），需 `animatedFlagsProvider` 式 JS 状态 → 未实现。
- 旧页退左 1/3 视差（secondaryAnimation 页面栈）→ 未实现。
- Hero 共享元素转场（跨页 Rect 匹配）→ 未实现。
- 滚动隐底栏/头部插值 → 未实现。
- 加载 shimmer / 空态 → 未实现。
- `BreathingWidget` 波纹 → 未实现（原型无对应 DOM）。
- AMOLED 纯黑 / 动态取色 / 主题三档选择器 → 未实现（仅 notes 映射）。

## 交付边界

本阶段 = 第一阶段 CSS 皮肤与动效基础。完整 Mindful 动态风格（一次性入场、Hero、视差退页、滚动联动、AMOLED、动态取色）未完成，列入 notes 待主控冻结接线范围后进入下一阶段。孤立 HTML 原型验证 ≠ Flutter 产品集成验收。

## 授权原文（回传必备）

"我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。"

## 待主控决策

- 是否冻结"需页面栈/JS 状态"的下一阶段动效接线范围（一次性入场、Hero、视差、滚动联动）。
- 是否将本 CSS 皮肤变量值回灌到 Flutter `AppTheme` seed/表面层（需独立任务与验收）。
