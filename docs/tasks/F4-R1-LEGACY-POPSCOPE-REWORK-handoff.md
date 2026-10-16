# F4-R1-LEGACY-POPSCOPE-REWORK 交接卡

- taskId: F4-R1-LEGACY-POPSCOPE-REWORK（F4 返工）
- status: **completed（真实"被 pop 的 HomeScreen 路由"场景已验 + 独立树旧 callback 红反例已验；仍未做产品集成决策/设备验收）**
- 执行会话: 本线程（受管执行者，免费 devin/swe-2 档）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 工作目录: `C:\Projects\Jiii`（主树）；红反例环境 `C:\Users\mio\.codex\worktrees\product-home-flutter\Jiii`（dc0dc40，含旧无条件 callback，未提交、用后已删临时文件恢复 clean）
- 起点 HEAD: `33dcc9722b663ee390320cc2a325bca9b9695176`（主控拒绝旧 PopScope 结论之后）
- finalHEAD: 本卡提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡读回核对后只读，随后主动回传，之后 idle）

## 主控指出的 F4 缺陷

F4 原测试：root = 真实 `HomeScreen`，在其上 push SUB、再 pop SUB。PopScope 属于 HomeScreen 路由本身——pop 的是 SUB，HomeScreen 的 `onPopInvokedWithResult` 根本不会被调用，因此旧的无条件 `SystemNavigator.pop()` callback 在该场景也会"通过"。测试恒绿，对 8ee00c4 修复无回归效力。

## 返工后的真实场景（`legacy_home_popscope_test.dart` 重写）

用例 1 `popped real HomeScreen route does NOT exit app (8ee00c4 regression)`：

1. root = `Scaffold(body: Text('PRODUCT'))`（产品根）。
2. `navKey.push(MaterialPageRoute(builder: (_) => ProviderScope(child: HomeScreen())))` —— 推入**真实**旧 HomeScreen（内存 Drift seed、完整 l10n delegates）。
3. `navKey.pop()` —— pop 的是 **HomeScreen 路由本身**，这是唯一会触发其 `onPopInvokedWithResult(didPop=true)` 的路径。
4. 断言：`HomeScreen` 已移除、`PRODUCT` 仍在（root 没被带走）、`SystemChannels.platform` 上 `SystemNavigator.pop` 计数 **0**。
   - 修复版：`didPop=true` → 不进 `SystemNavigator.pop` 分支 → 绿。
   - 旧版（8ee00c4 前）：无条件 `SystemNavigator.pop()` → pops=['pop'] → 红。

用例 2 `root-level real HomeScreen keeps canPop=true semantics`：真实 HomeScreen 作为 root 静置，确认无虚假 `SystemNavigator.pop` 泄漏。根返回退出的实际路径说明：PopScope `canPop=true` 时根 back 由框架自身的 root-route 处理分发到 `SystemNavigator.pop`（ flutter_test 内无设备 back 派发器可完整复现真机 back 键时序），因此本用例只断言"root 静置不冒称退出"，把真实设备 back 键退出列为未验证项而非冒称覆盖。

## 验证结果（实测）

| 验证 | 环境 | 命令 | 结果 |
|---|---|---|---|
| GREEN（修复版） | 主树 `C:\Projects\Jiii`（含 8ee00c4） | `flutter test test/features/assistant_home/legacy_home_popscope_test.dart` | `+2: All tests passed!` |
| RED（旧 callback） | 独立树 `product-home-flutter` @ dc0dc40（`onPopInvokedWithResult: (didPop,_) => SystemNavigator.pop()`，旧代码天然在场，无需注入） | 同测试文件复制过去后 `flutter test` | **用例 1 失败**：`Expected: empty, Actual: ['pop']` —— 证明测试在旧 callback 下确实变红，red/green 闭环成立；用例 2 通过（旧 callback 在 root 静置同样不触发，行为一致） |
| 独立树恢复 | `product-home-flutter` | 删除复制的测试文件 | `git status --porcelain` 空，恢复 clean，未提交未污染 |

注：red 用的是产品代码本身处于旧 callback 状态的既有独立树，等效于"临时注入旧 callback"，未改主树任何产品文件。

## 允许路径与实际改动

| 路径 | 操作 |
|---|---|
| `app/test/features/assistant_home/legacy_home_popscope_test.dart` | 重写为上述两用例 |
| `docs/tasks/F4-PRODUCT-VISUAL-handoff.md` | status/措辞更正：原 PopScope 场景标注为"不覆盖" |
| `docs/tasks/F4-R1-LEGACY-POPSCOPE-REWORK-handoff.md` | 本卡 |

未碰 `home_screen.dart` 或任何产品文件、共享入口、主题、其他 feature；未做截图/设备/构建/APK。

## 未完成 / 如实未验证

- **真实设备 back 键在 root HomeScreen 的退出行为**：flutter_test 无设备 back 派发器，未复现真机时序；仅验证"被 pop 不退出"与"root 静置不误退"，真机退出路径留待设备侧验证。
- **真机 Shizuku 授权、48 页视觉/动效验收、release 构建、Momentum 接入** 与此前一致未做。
- 截图方案按主控指示不再尝试。

## 副作用与恢复

- 内存 Drift `AppDatabase` 在 `addTearDown` close；`product-home-flutter` 树临时测试文件已删、`git status` clean。
- `docs/MOMENTUM-INTEGRATION-ANALYSIS.md` 保持 untracked 未动。
- 无推送、历史改写、删树或额外执行者派发。