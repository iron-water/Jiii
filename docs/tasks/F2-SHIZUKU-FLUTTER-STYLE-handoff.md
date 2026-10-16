# F2-SHIZUKU-FLUTTER-STYLE 交接卡

- taskId: F2-SHIZUKU-FLUTTER-STYLE
- status: **delivered-R1（模块就绪 module_ready；R1 修复 supported=false 遮盖真实 grant，未做共享树集成与产品验收）**
- 执行会话: 本线程（受管执行者，独立工作树）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 文档起点 HEAD: `74f588b`（受管工作树 `product-shizuku-style`，非主树）
- finalHEAD: 本卡提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡读回核对后只读，随后主动回传，之后 idle）
- 工作树: `C:\Users\mio\.codex\worktrees\product-shizuku-style\Jiii`
- 证据缓存: `artifacts/F2-SHIZUKU-FLUTTER-STYLE/evidence.txt`
- 底稿源: `C:\Users\mio\.codex\visualizations\2026\10\16\01a144bf-607d-77e3-afba-af93a265bf02\plan-B-app.html`（V1 皮肤底稿，本任务不改动 HTML）

## 任务范围

把 `app/lib/features/shizuku/shizuku_screen.dart` 从裸 `Scaffold + ListView + Card` 重写为 Mindful 派生组件体系（对齐 plan-B 底稿所展示的功能组织：状态概览 → 授权入口 → 可开启权限分组列表 → 系统设置入口），并加 widget 测试。仅改允许路径，不动 shizuku_api/native/routes/main/其他 feature，不碰设备/ADB/安装/AI/凭据。

## 改动文件（允许路径内）

| 文件 | 变更 |
|---|---|
| `app/lib/features/shizuku/shizuku_screen.dart` | 重写（210+/76-）。`StatefulWidget`→`ConsumerStatefulWidget`；`Scaffold`→`ScaffoldShell(NavbarItem, titleText=Shizuku 权限, actions=刷新 IconButton)`；`ListView`→`CustomScrollView`+`MultiSliver`；子项 `.animateListOnce(ref: ref, uniqueKey: shizuku.screen, delay:100ms, interval:100ms, effects: DefaultEffects.transitionIn)`；`Card`→`RoundedContainer(surfaceContainer)` 状态卡；列表项→`DefaultListTile`（`ItemPosition` 分组圆角）+ `ContentSectionHeader(可开启的权限)` + `StyledText` |
| `app/test/features/shizuku/shizuku_screen_test.dart` | 新增 7 用例（R1 由 5 扩到 7）。`FakeShizukuApi` 注入（无 channel/设备/权限写入），`ProviderScope+MaterialApp` 包裹 |
| `docs/tasks/F2-SHIZUKU-FLUTTER-STYLE-handoff.md` | 本卡 |

## 视效对齐（Mindful 派生，实测源码依据）

| Mindful 组件 | 文件 | 本页用法 |
|---|---|---|
| `ScaffoldShell`/`NavbarItem` | `ui/common/scaffold_shell.dart` | 单 item 折叠头，右上刷新 action |
| `DefaultListTile` | `ui/common/default_list_tile.dart` | 授权入口、系统设置、4 个权限项；`leadingIcon` FluentIcons |
| `ItemPosition` 分组 | `core/utils/widget_utils.dart` | `getItemPositionInList(i, len)` → 24/6 组合圆角 |
| `ContentSectionHeader` | `ui/common/content_section_header.dart` | 「可开启的权限」primary bold 12 |
| `RoundedContainer` | `ui/common/rounded_container.dart` | 状态卡，`surfaceContainer` 无边框 |
| `StyledText` | `ui/common/styled_text.dart` | 说明/副标题/状态行（title16/sub14/12） |
| `animateListOnce` | `core/extensions/ext_list.dart` | 入场错开 100ms，`DefaultEffects.transitionIn`（Fade easeOutSine + Move y+100 easeOutBack + Scale 0.8 easeOutBack） |

## 保留语义（未改行为）

- `_api` 可注入、`_busy` 防重入、`_generation` 过期回包丢弃、`WidgetsBindingObserver` 生命周期 resume 重读、错误时输入/上次快照保留。
- `supported` 语义注释为"本机 Shizuku 授予路径可发起"，不冒称 Android 功能存在性，也不遮盖真实 grant；`granted==null` 渲染为「状态未确认」，不冒称已开启。
- 状态读取、授权、逐项开启、系统设置入口全部由用户显式点击触发。

## 验证结果（实测）

| 验证 | 命令 | 结果 |
|---|---|---|
| 静态检查 | `flutter analyze lib/features/shizuku/shizuku_screen.dart test/features/shizuku/shizuku_screen_test.dart` | `No issues found! (ran in 8.2s)` |
| widget 测试 | `flutter test test/features/shizuku/shizuku_screen_test.dart` | `+7: All tests passed!` |

测试覆盖：ready 快照渲染+路径说明、supported=false 真实 grant(true/null) 显示+系统设置仍可达、api 替换后旧 request 迟到回包被代次丢弃、加载错误安全文案+刷新恢复、授权 busy 防重入（requestCalls==1）、授权回包晚于 dispose 被丢弃、系统设置入口可达且 busy-safe。

测试注意点：`flutter_animate` 的 `animateListOnce` 入场时间线为 `delay(100ms)+index*interval(100ms)+FadeEffect(1000ms)`，末项约 2.6s；`pumpAndSettle` 会挂在动画时间线上，测试改用 `_settle()`（80 帧 × 40ms = 3.2s 假时钟）走完所有 pending timer，入场完成后 `IgnorePointer` 解除、列表项才可命中。

## R1 审核返工（真实 grant 不被 supported=false 遮盖）

审核打回点：`supported=false` 时先显示「当前系统不支持此权限项」，会优先于
`granted=true` 遮盖实际已开启状态（API<33 通知即此语义）。

修复：
- `_capabilityTiles` 状态行改为独立渲染真实 `granted`（true→已开启 /
  false→未开启 / null→状态未确认），不再被 `supported` 分支短路；
  `supported==false` 另起一行显示「无需或无法通过 Shizuku 授予，请使用
  系统设置核对」，只说授予路径不可达，不声称系统功能不支持。
- `_grant` outcome `unsupported` 的通知文案由「当前系统不支持」改为
  「该授予路径不支持，请使用系统设置核对」。
- 新增反例用例：`supported=false 且 granted=true`（必须显示已开启且
  系统设置仍可点）、`supported=false 且 granted=null`（显示状态未确认）。
- 新增关键保护用例：api 替换后旧 `requestPermission` 迟到回包经
  `_generation` 代次校验被丢弃，不覆盖新快照。

red/green 证据（保留首失败反例）：
- red：`artifacts/F2-SHIZUKU-FLUTTER-STYLE/red-failure.txt` —— 修复前
  `已开启` 找到 0 个（被「当前系统不支持此权限项」遮盖），
  `+6 -1`。
- green：`artifacts/F2-SHIZUKU-FLUTTER-STYLE/green-pass.txt` —— 修复后
  `+7: All tests passed!`；`flutter analyze` `No issues found! (7.4s)`。

## 未验证 / 边界

- **未做真机验证**：Shizuku 授权弹窗、真实权限授予、backendUid/版本读取、重启后状态，全部未经设备确认；widget 测试证据 ≠ 设备接受。
- **未做共享树集成**：本工作树独立，`shizuku_screen` 未与 F1 `assistant_home` 路由/导航合并，未与主树集成；模块就绪待 M 接线。
- **未做 release 构建**；`S12` 已记录 release 编译被离线 `flutter_embedding_release` jar 阻塞。
- 入场动画真实帧率/视觉观感未经人工查看（动画对齐 Mindful 参数，未做截图验收）。


