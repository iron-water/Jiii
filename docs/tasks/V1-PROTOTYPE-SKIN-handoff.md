# V1-PROTOTYPE-SKIN 交接卡

- taskId: V1-PROTOTYPE-SKIN
- status: **delivered（第一阶段 CSS 皮肤 + 动效基础；完整动态风格未完成）**
- 执行会话: 本线程（受管执行者）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 文档起点 HEAD: `f0d73a5`（独立受管工作树，非主树；`bee314d` 为上一版，本卡为修订）
- finalHEAD: 本卡提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡读回核对后只读，随后主动回传，之后 idle）
- 工作树: `C:\Users\mio\.codex\worktrees\prototype-skin\Jiii`
- 证据缓存: `artifacts/V1-PROTOTYPE-SKIN/`（明暗 today/detail/chat 截图 + 验证脚本；`home-dark.png` 为 v1 空白失败首图，保留作反例）
- 底稿源: `C:\Users\mio\.codex\visualizations\2026\10\16\01a144bf-607d-77e3-afba-af93a265bf02\plan-B-app.html`，SHA256 `D6D6C477DC58AC85F39BAF60FCCB98A45F8FCE87F5B7C1CAF774DD631D1D7B86`

## 任务范围（含 V1 纠正后口径）

第一阶段 CSS 皮肤 + 动效基础：
- Material3 派生（`ColorScheme.fromSeed(indigo)`）表面/强调/状态色，深浅两套变量经 `prefers-color-scheme` 切换；
- 无边框 surface、18 圆角、`primary` bold 章节标题、列表 title16/sub14；
- 去除 uppercase+dim 仪表盘章节风（真实 `ContentSectionHeader` 非大写、primary 色）；
- CSS 层错开 Fade/Move/Scale 入场 + Mindful grouped-tile 形态，尊重 `prefers-reduced-motion`；
- DOM/类名/`<script>`/中文文案/四格底栏/交互 零改动。

## 源码依据（全部实测）

| 项 | 文件 | 实测事实 |
|---|---|---|
| 主题 | `app/lib/config/app_themes.dart` | `ColorScheme.fromSeed(indigo)`；`isAmoled` 时 `surface=Colors.black` |
| 章节标题 | `app/lib/ui/common/content_section_header.dart` | fontSize 12、`FontWeight.bold`、`primary` |
| 列表 tile | `app/lib/ui/common/default_list_tile.dart` | 每 tile 独立 `RoundedContainer`，`margin: top:4`，title16/sub14 |
| 分组圆角 | `app/lib/core/utils/widget_utils.dart` | `ItemPosition` → 24/6 组合 |
| 入场 | `app/lib/ui/transitions/default_effects.dart` | Fade easeOutSine + Move easeOutBack y+100 + Scale easeOutBack 0.8 |
| 错开 | `app/lib/ui/screens/home/dashboard/tab_dashboard.dart` | `animateListOnce(delay:100ms, interval:100ms)` |
| 页面转场 | `default_page_transition_builder.dart` | 右进 + 旧页退左 1/3 → 未实现 |
| Hero | `default_hero.dart` | `_DefaultRectTween` easeOutBack → 未实现 |
| 动态取色 | `app/lib/mindful_app.dart` | `DynamicColorBuilder` + `useDynamicColors`/`useAmoledDark` → 未实现 |

## v2 修订（浅色可读性返工）

v1 浅色问题（主控实测指出，已修复）：
- `.hero` 写死深渐变 + 主数字继承 `--fg`（浅色=深字）→ 不可读。改为 `--heroG` 变量，浅色切浅紫面。
- `.nav` 写死 `rgba(11,13,18,.93)` 深底 → `--navBg` 变量，浅色切半透明白。
- accent 上文字写死 `#0a0c11` → `--onAcc`（浅=白/深=近黑），修 `.btn.p`/`.m.u`/`.go`/`.fbtn`/`.seg .on`。
- `.comp` 顶渐隐深色 → `--bgT`；`.toast` 底/字 → `--toastBg`/`--toastF`；`.step`/`code` → `--sf3`/`--codeBg`。
- `.c`/`.c.t .li` 卡片描边去除改纯无边框 surface；输入框/虚线/按钮轮廓/分隔保留。

## 本皮肤做了什么（CSS 层，零 DOM/JS 改动）

1. `:root` 变量换成 Material3 派生深色值；`@media (prefers-color-scheme: light)` 浅色块（变量名不变只改值）。
2. 新增语义变量：`--heroG`/`--navBg`/`--accGlow`/`--gradB`/`--onAcc`/`--toastF`/`--toastBg`/`--bgT`/`--codeBg`，及动效 `--mb`/`--ms`/`--stag`。
3. `.sec span` → accent 色 bold 12px（对齐 `ContentSectionHeader`），去 uppercase+dim。
4. `.c.t` 降为透明组容器；`.li` 每行独立 surface + `margin-top:4px` + 分组圆角 18/6，无边框。
5. `@keyframes mEnter`：opacity + translateY(100→0) + scale(.8→1) 单 keyframe 组合，`easeOutBack` 过冲；`.sc>*` 按 `--stag` 错开。
6. `prefers-reduced-motion`：no-preference 包裹入场；reduce 瞬时。

## 验证结果（实测）

| 验证 | 方法 | 结果 |
|---|---|---|
| DOM/JS/文案零改动 | 去 `<style>` 后与底稿逐字节比对 | `IDENTICAL=True`（body 相同） |
| 原底稿未被改 | 底稿 SHA256 | `D6D6C477…1D7B86` 未变 |
| 浅色 today | `colorScheme:light` 截图 | hero 浅面+深字可读、底栏浅色、无描边、accent 章节 |
| 浅色 chat | light 截图 | AI/用户气泡/执行卡/输入框可读，`--onAcc` 白字 |
| 深色 today/detail | dark 截图 | 无回归：深面+浅字、grouped tile、底栏深色 |
| 点击交互 | `.li[data-go]`→L2→`data-back`→tab | today→rule-detail→back→tab 正常 |
| reduced-motion | `reducedMotion:reduce` | 渲染正常无入场延迟 |
| 卡片描边 | 级联检查 | `.c`/`.li` 无边框；输入/按钮/虚线保留 |

截图：`artifacts/V1-PROTOTYPE-SKIN/v2-{today,detail,chat}-{dark,light}.png`；`home-dark.png` 保留为 v1 空白失败首图反例。

## 明确未实现（如实声明）

- `animateListOnce` 一次性入场：每次进页重播，需 `animatedFlagsProvider` 式 JS 状态 → 未实现。
- 旧页退左 1/3 视差（页面栈 `secondaryAnimation`）→ 未实现。
- Hero 共享元素转场 → 未实现。
- 滚动隐底栏/头部插值 → 未实现。
- 加载 shimmer/空态 → 未实现。
- `BreathingWidget` 波纹 → 未实现。
- 三 Effect 精确分时长曲线：CSS 单 keyframe 组合只能近似，**未精确复刻**。
- AMOLED 纯黑/动态取色/主题三档选择器 → 未实现（仅 notes 映射）。
- JS 内联 about 页 logo 渐变 `#98a5ff,#7484f5`：在 `<script>` 内不能改（字节级 DOM/JS 锁定），浅色下仍为亮紫渐变+近黑字，属可接受装饰。

## 交付边界

第一阶段 CSS 皮肤与动效基础。完整 Mindful 动态风格（一次性入场、Hero、视差退页、滚动联动、AMOLED、动态取色）未完成，列入 notes 待主控冻结接线范围。孤立 HTML 原型验证 ≠ Flutter 产品集成验收。

## 授权原文（回传必备）

"我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。"

## 待主控决策

- 是否冻结"需页面栈/JS 状态"的下一阶段动效接线范围。
- 是否将 CSS 变量值回灌到 Flutter `AppTheme` seed/表面层。
