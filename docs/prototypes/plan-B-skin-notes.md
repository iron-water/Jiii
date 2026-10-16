# 方案 B 皮肤 · 变量映射与接入边界

> 配套文件：`plan-B-skin.html`（纯 CSS 换肤 + 动效副本，DOM/类名/JS/文案未动）
> 源码依据全部来自 `app/lib` 真实实现，未凭印象取色或取参数。

## 一、CSS 变量 → Mindful 主题映射

皮肤用 `prefers-color-scheme` 在深浅两套值之间切换同一组变量名，
变量名不变、只改值，因此 JS 生成的内联 `style="…var(--x)…"` 全部继续命中。

| CSS 变量 | 皮肤角色 | Mindful `ColorScheme`（`ColorScheme.fromSeed(seedColor: indigo)`）来源 |
|---|---|---|
| `--bg` | 手机/页面底色 | `scaffoldBackgroundColor` ≈ `surface`；AMOLED 时为 `Colors.black` |
| `--sf` | 一级卡片面 | `surfaceContainer`（M3 默认 surface 层） |
| `--sf2` | 按压/hover 面 | `surfaceContainerHigh` |
| `--sf3` | 轨道/进度底/弱化面 | `surfaceContainerHighest` / `hintColor` 浅层 |
| `--ln` | 普通描边 | `outlineVariant`（M3 无边框设计里几乎只用容器差，本皮肤弱化） |
| `--ln2` | 强调描边 | `outline` |
| `--fg` | 主文字 | `onSurface` |
| `--fg2` | 次文字/图标 | `onSurfaceVariant` |
| `--dim` | 弱化文字 | `onSurfaceVariant` 降不透明度 / `disabledColor` |
| `--dim2` | 最弱文字/刻度 | `outline` / `disabledColor` |
| `--acc` | 主强调 | `primary`（indigo seed 派生） |
| `--accD` | 主强调低透明面 | `primaryContainer` / `secondaryContainer`（isPrimary tile） |
| `--ok`/`--okD` | 成功/进行中 | `tertiary` 系或 `primary` 语义化（Mindful 用 primary/tertiary 表达状态） |
| `--warn`/`--warnD` | 警告 | `tertiary` / `error` 浅层（Mindful 用非 error 的暖色警示） |
| `--dan`/`--danD` | 危险/删除 | `error` / `errorContainer` |
| `--r` | 圆角基准 18 | `RoundedContainer.circularRadius` 默认 18；list tile 经 `getBorderRadiusFromPosition` 取 24/6 组合 |

### 真实接入边界（HTML 原型未实现，仅映射说明）

- **seedColor 固定 `Colors.indigo`**；用户换主题色时 `AppTheme.materialColors` 提供 19 个 `MaterialColor` 选择。
- **`useDynamicColors`**：`DynamicColorBuilder` 包裹整个 App，开启动态取色时 `seedColor` 取自壁纸（Material You）。HTML 原型的 `--acc` 是静态 indigo 值，不等于动态取色。
- **`useAmoledDark`**：为 true 时 `surface`/`scaffoldBackgroundColor` = `Colors.black`。HTML 原型用 `--bg` 近似，未做纯黑 AMOLED 变体。
- 深浅两套变量由系统 `prefers-color-scheme` 驱动，对应 `themeMode` 跟随系统；Mindful 另有 light/dark/system 三档手动切换，原型未做选择器（按任务要求）。

## 二、动效 → Mindful 源码映射

全部取自真实实现，非"看起来像"：

| Mindful 源码 | 参数 | 本皮肤 CSS 对应 |
|---|---|---|
| `DefaultEffects.transitionIn` Fade | `1000ms` `easeOutSine` | `mEnter` keyframes opacity 0→1（前 40% 完成），`--ms: cubic-bezier(.39,.58,.57,1)` |
| `DefaultEffects.transitionIn` Move | `750ms` `easeOutBack` `y+100→0` | `mEnter` translateY(100px→0)，`--mb: cubic-bezier(.34,1.4,.64,1)` 过冲回弹 |
| `DefaultEffects.transitionIn` Scale | `500ms` `easeOutBack` `0.8→1` | `mEnter` scale(.8→1) |
| `tab_dashboard` `animateListOnce` | `delay:100ms` `interval:100ms` | `.sc>*:nth-child(n)` `animation-delay = --stag(100ms) × n` |
| `getBorderRadiusFromPosition` | `ItemPosition` 24/6 分组圆角 | `.c.t .li` first/last/mid 圆角 18/6 |
| `DefaultListTile` 独立 tile | `margin: EdgeInsets.only(top:4)` 每 tile 独立 `RoundedContainer` | `.c.t` 降为透明组容器，`.li` 每行独立 surface + `margin-top:4px` |
| `ContentSectionHeader` | `StyledText fontSize 12 FontWeight.bold colorScheme.primary` | `.sec span` accent 色 bold 12px，去除原 uppercase+dim 仪表盘风 |

### 尊重 `prefers-reduced-motion`

- 入场动画整体包在 `@media (prefers-reduced-motion: no-preference)`。
- `reduce` 时全局 `animation/transition-duration` 压到约 0，瞬时呈现。
- 入场只作用 `transform`/`opacity`，`pointer-events` 始终 auto，不阻塞按钮点击。

## 三、明确未实现（需要页面栈/JS 状态，不能用 CSS 假实现）

| 真实 Mindful 能力 | 为什么不能纯 CSS | 状态 |
|---|---|---|
| `animateListOnce` 一次性入场 | 需 `animatedFlagsProvider` 记 `uniqueKey` 已播过；本皮肤 `.sc` 每次重建会重播，如实记为未实现 | 未实现（每次进页重播） |
| 旧页退左 1/3 视差 | `DefaultPageTransitionsBuilder._kMiddleLeftTween` 是页面栈二级动画，靠 route 的 `secondaryAnimation` 驱动 | 未实现（需路由栈 JS） |
| Hero 元素共享转场 | `DefaultHero._DefaultRectTween` `easeOutBack` Rect 插值 | 未实现（需跨页元素匹配 JS） |
| 滚动隐底栏/头部插值 | 需 scroll 监听驱动 nav 位移 | 未实现（需 JS scroll） |
| 加载/空态 shimmer/empty | `SkeletonizerConfigData` + `empty_list_indicator` | 未实现（需状态机 JS） |
| `BreathingWidget` 波纹层 | 循环 repeat 多层 scale+fade | 未实现（原型无对应 DOM） |

## 四、交付边界

- 本阶段 = 第一阶段 CSS 皮肤 + 动效基础。
- DOM / 类名 / `<script>` / 中文文案 / 四格底栏 / 交互逻辑零改动（去 `<style>` 后与底稿逐字节一致）。
- 完整 Mindful 动态风格（一次性入场、Hero、视差退页、滚动联动、AMOLED、动态取色）未完成，列于上方未实现表，需主控冻结接线范围后进入下一阶段。
- 不引入 Mindful 图标库 / 品牌字样 / `animateListOnce` 伪实现。
