# 方案 B 皮肤 · 变量映射与接入边界

> 配套文件：`plan-B-skin.html`（纯 CSS 换肤 + 动效副本，DOM/类名/`<script>`/文案未动）
> 源码依据全部来自 `app/lib` 真实实现，未凭印象取色或取参数。
> **v2 修订**：补齐浅色 hero/底栏/toast/on-accent 前景，去除卡片描边改纯 surface。

## 一、CSS 变量 → Mindful 主题映射

皮肤用 `prefers-color-scheme` 在深浅两套值之间切换同一组变量名，
变量名不变、只改值，因此 JS 生成的内联 `style="…var(--x)…"` 全部继续命中。

| CSS 变量 | 皮肤角色 | Mindful `ColorScheme`（`ColorScheme.fromSeed(seedColor: indigo)`）来源 |
|---|---|---|
| `--bg` | 手机/页面底色 | `scaffoldBackgroundColor` ≈ `surface`；AMOLED 时为 `Colors.black` |
| `--sf` | 一级卡片面 | `surfaceContainer`（M3 默认 surface 层） |
| `--sf2` | 按压/hover 面 | `surfaceContainerHigh` |
| `--sf3` | 轨道/进度底/弱化面/代码块 | `surfaceContainerHighest` / `hintColor` 浅层 |
| `--ln` | 普通描边（仅输入/按钮/分隔保留） | `outlineVariant` |
| `--ln2` | 强调描边 | `outline` |
| `--fg` | 主文字 | `onSurface` |
| `--fg2` | 次文字/图标 | `onSurfaceVariant` |
| `--dim` | 弱化文字 | `onSurfaceVariant` 降不透明度 / `disabledColor` |
| `--dim2` | 最弱文字/刻度 | `outline` / `disabledColor` |
| `--acc` | 主强调 | `primary`（indigo seed 派生） |
| `--accD` | 主强调低透明面 | `primaryContainer` / `secondaryContainer`（isPrimary tile） |
| `--onAcc` | accent 上文字/图标 | `onPrimary`（深色主题浅紫底→近黑字；浅色主题深紫底→白字） |
| `--ok`/`--okD` | 成功/进行中 | `tertiary` 系或 `primary` 语义化 |
| `--warn`/`--warnD` | 警告 | `tertiary` / `error` 浅层 |
| `--dan`/`--danD` | 危险/删除 | `error` / `errorContainer` |
| `--r` | 圆角基准 18 | `RoundedContainer.circularRadius` 默认 18；list tile 取 24/6 组合 |
| `--heroG` | 首页统计 hero 渐变面 | surface 层次渐变（浅色=浅面保 `--fg` 可读） |
| `--navBg` | 底部导航底 | `surface` + 半透明 blur |
| `--accGlow` | hero 径向光晕 | `primary` 低透明 |
| `--gradB` | 渐变尾色 | `primary` 邻近色调 |
| `--toastF`/`--toastBg` | toast 前景/底 | `inverseSurface`/`inverseOnSurface`（浅色反转） |
| `--bgT` | 对话输入区顶渐隐 | `surface` 半透明 |
| `--codeBg` | 行内 code 底 | `surfaceContainerHighest` |

### 浅色修复（v2）

- `.hero` 由写死深渐变 → `--heroG`，浅色切浅紫面，`--fg` 深字恢复可读。
- `.nav` 由写死 `rgba(11,13,18,.93)` → `--navBg`，浅色切半透明白。
- accent 上文字 `#0a0c11` → `--onAcc`（浅=白/深=近黑），修复 `.btn.p`/`.m.u`/`.go`/`.fbtn`/`.seg .on` 在浅色深紫底上的不可读。
- `.comp` 顶渐隐 `rgba(11,13,18,.5)` → `--bgT`；`.toast` 底/字 → `--toastBg`/`--toastF`；`.step`/`code` → `--sf3`/`--codeBg`。
- `.c`/`.c.t .li` 卡片描边去除，改纯无边框 surface；输入框/虚线/按钮轮廓/分隔保留。

### 真实接入边界（HTML 原型未实现，仅映射说明）

- **seedColor 固定 `Colors.indigo`**；`AppTheme.materialColors` 提供 19 个 `MaterialColor` 选择。
- **`useDynamicColors`**：`DynamicColorBuilder` 包裹，动态取色时 seedColor 取自壁纸。HTML `--acc` 静态，不等于动态取色。
- **`useAmoledDark`**：true 时 `surface`/`scaffoldBackgroundColor` = `Colors.black`。HTML 未做纯黑 AMOLED 变体。
- 深浅两套由 `prefers-color-scheme` 驱动 ≈ `themeMode` 跟随系统；Mindful 另有 light/dark/system 三档手动切换，原型未做选择器。

## 二、动效 → Mindful 源码映射（CSS 近似组合）

动效为 **CSS 近似组合**，用单一 `mEnter` keyframe 同时驱动 opacity+transform，
并非对 Mindful 三条独立 Effect（不同 duration/curve）的精确逐条复刻。

| Mindful 源码 | 参数 | 本皮肤 CSS 近似 |
|---|---|---|
| `DefaultEffects.transitionIn` Fade | `1000ms` `easeOutSine` | `mEnter` opacity 前 40% 完成，`--ms` 拟 easeOutSine |
| `DefaultEffects.transitionIn` Move | `750ms` `easeOutBack` `y+100→0` | `mEnter` translateY(100→0)，`--mb` 拟 easeOutBack 过冲 |
| `DefaultEffects.transitionIn` Scale | `500ms` `easeOutBack` `0.8→1` | `mEnter` scale(.8→1) 与 Move 同曲线 |
| `tab_dashboard` `animateListOnce` | `delay:100ms` `interval:100ms` | `.sc>*:nth-child(n)` `animation-delay = --stag × n` |
| `getBorderRadiusFromPosition` | `ItemPosition` 24/6 分组圆角 | `.c.t .li` first/last/mid 18/6 |
| `DefaultListTile` 独立 tile | `margin: top:4` 每 tile 独立 `RoundedContainer` | `.c.t` 降为透明组容器，`.li` 每行独立 surface + `margin-top:4px` |
| `ContentSectionHeader` | fontSize 12 `FontWeight.bold` `primary` | `.sec span` accent 色 bold 12px，去 uppercase+dim |

### 尊重 `prefers-reduced-motion`

- 入场整体包在 `@media (prefers-reduced-motion: no-preference)`。
- `reduce` 时全局 `animation/transition-duration` 压到约 0，瞬时呈现。
- 入场只作用 `transform`/`opacity`，`pointer-events` 始终 auto，不阻塞按钮。

## 三、明确未实现（需要页面栈/JS 状态，不能用 CSS 假实现）

| 真实 Mindful 能力 | 为什么不能纯 CSS | 状态 |
|---|---|---|
| `animateListOnce` 一次性入场 | 需 `animatedFlagsProvider` 记 `uniqueKey` 已播过；`.sc` 每次重建重播 | 未实现（每次进页重播） |
| 旧页退左 1/3 视差 | `secondaryAnimation` 页面栈驱动 | 未实现 |
| Hero 共享元素转场 | `_DefaultRectTween` Rect 插值跨页匹配 | 未实现 |
| 滚动隐底栏/头部插值 | 需 scroll 监听 | 未实现 |
| 加载 shimmer / 空态 | `SkeletonizerConfigData` + `empty_list_indicator` | 未实现 |
| `BreathingWidget` 波纹 | 循环 repeat 多层 scale+fade | 未实现（无对应 DOM） |
| 三 Effect 精确分时长曲线 | CSS 单 keyframe 组合只能近似 | 未精确复刻 |

## 四、交付边界

- 本阶段 = 第一阶段 CSS 皮肤 + 动效基础（近似组合）。
- DOM / 类名 / `<script>` / 中文文案 / 四格底栏 / 交互逻辑零改动（去 `<style>` 后与底稿逐字节一致）。
- 完整 Mindful 动态风格未完成，列于上方未实现表，待主控冻结接线范围。
- 不引入 Mindful 图标库 / 品牌字样 / `animateListOnce` 伪实现。
