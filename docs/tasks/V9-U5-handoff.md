# V9-U5 独立验证交接卡

- task: V9-U5（对 U5-APP-PICKER 实现做免费 devin/swe-2 独立验证）
- status: completed — **新增 7 项 picker widget 测试全过、原 ai_policy_test.dart 18 项全过、定向 analyze 无问题；8 项验收点源码+测试核实通过**
- 工作树: `C:/Users/mio/.codex/worktrees/cbce/Jiii`（U5 实现树；仅改测试文件与新建本卡/artifacts，未改产品）
- 起点 HEAD: `7600bd0547d580755a5a53b95307008bd881ae16`（实现 `ce004f3`；本卡提交后另为最终 HEAD，见下方"验证后 HEAD"）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 / high）
- stoppedWriting=true

## 验证范围与命令（`artifacts/V9-U5/`）

```powershell
cd C:\Users\mio\.codex\worktrees\cbce\Jiii\app
flutter test --no-pub test\features\ai_policy\ai_policy_app_picker_test.dart test\features\ai_policy\ai_policy_test.dart
# 首轮: 25 项，2 失败（test.log）
# 修正后: 25/25 PASS, exit 0（test-r1.log）

flutter analyze test\features\ai_policy lib\features\ai_policy
# No issues found! (19.0s, analyze.log, exit 0)
```

首轮 2 个失败均为测试自身问题，已按任务书做**一次合理修正**（非产品修改），修正后全绿：

| 失败 | 根因 | 修正 |
|---|---|---|
| `ai_policy_app_picker_test.dart` `unchecking is explicit; cancel preserves draft` | 测试用 `controller.updateInput('学习', ...)` 直设 goal='学习'，但屏幕 `_goal` TextField 为空；confirm 后 `_chooseApps` 调 `_inputChanged` 以 `_goal.text=''` 写回 → goal 变化 → `_invalidate` → draft=null。**是测试与屏幕状态错位，不是产品 bug**（真实 UI 中 goal 来自 TextField） | 测试内先 `enterText` 目标字段再调 `updateInput`，保持屏幕/controller 一致 |
| `ai_policy_test.dart` `screen exposes sending scope` | U5 新增 `SelectableText`+picker 按钮增加行高，`向上述端点生成草案` 按钮被推出 800×600 视口；ListView 懒构建，`find.text` 取不到未 inflate 元素 → `ensureVisible` 报 `No element`。**是既有测试环境随 UI 变化，不是产品 bug** | `ensureVisible` 改为 `scrollUntilVisible(..., scrollable: find.byType(Scrollable).first)` |

## 8 项验收点独立核实（源码 + 测试）

| 验收点 | 结论 | 证据 |
|---|---|---|
| 选择取消不写 | PASS | picker `取消` → `Navigator.pop(null)`；screen `selected==null` return 不写回。测试 1/3 实测 `sendingPreview`/文本不变 |
| 未知手填保留 | PASS | `_selected` 从 `initialPackages` 复制；手填包名不在 `_apps` 也以 `InputChip` 存在，仅显式删除/取消勾选才移除。测试 2 实测 `org.manual` 保留 |
| 搜索 | PASS | name/packageName `toLowerCase().contains`，中文名称、大写包名、无匹配提示均实测 |
| 失败/空 | PASS | loader 抛异常→`_failed` 固定文案+重新读取、不泄 secret；空列表→诚实提示"可能没有可用应用或读取失败"；两条路径均保留输入。测试 5 实测 |
| 重试 | PASS | `重新读取` 按钮重新 `_load()`。测试 5 实测第一次失败、第二次返回空列表均不崩 |
| 销毁/异步 | PASS | `_load` await 后 `mounted` 检查（picker）；`_chooseApps` await 后 `mounted` 检查（screen）；离页/销毁后 late 返回不 setState、不抛异常。测试 4/6/7 实测 |
| 仅选中包进入发送 | PASS | picker 仅传出 `Set<String>` 包名，不传 AppInfo/name/icon；`sendingPreview.allowedPackageNames` 与 transport.sent 实测只含选中+手填，不含未选包名、label、`appIcon` |
| 旧草案失效 | PASS | confirm 写回 → `updateInput` Set 变化 → `_invalidate` → `draft=null`；同集合/取消不清草案。测试 2/3 实测 |

## 边界与未验证

- 既有共享 `fetchDeviceAppsInfo` 捕获异常返回空列表，**无法区分真实空与读取失败**——默认 loader 空结果显示"可能没有可用应用或读取失败"（诚实文案，非谎称成功）。此为本任务接受的产品边界，非本次新发现问题。
- 全部 widget/controller 级测试；无设备/真机、无 APK 构建、无真实本机应用列表/UI 视觉、无原生通道实测。
- Http transport 未改未重跑（任务书范围外）。
- `_pickingApps` 与 `busy/initializing` 三重门禁防重复进入已核实；`ready` 使 picker 按钮在初始化/生成中禁用已核实。

## 改动清单（相对 7600bd0，本任务产生）

- `app/test/features/ai_policy/ai_policy_app_picker_test.dart`：goal 走 TextField（修正测试自身）
- `app/test/features/ai_policy/ai_policy_test.dart`：`ensureVisible` → `scrollUntilVisible`（修正测试自身）
- `docs/tasks/V9-U5-handoff.md`：本卡
- `artifacts/V9-U5/`：`test.log`、`test-r1.log`、`analyze.log`（ignored）

未改产品、依赖、shared、设备、主树；未跑全套/构建。测试修正与卡分开提交。
