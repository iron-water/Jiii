# V14-U7-CONTEXT 独立验证交接卡

- task: V14-U7-CONTEXT（U7 可选本地上下文摘要接入 AI 请求的免费独立验证 lead）
- status: completed — **context 16 + picker 7 + ai_policy 18 全过（41/41），定向 analyze 无问题；1 项测试自身视口错位一次有据修正**
- 工作树: `C:/Users/mio/.codex/worktrees/0514/Jiii`（detached；仅改该测试文件 + 新建本卡/artifacts；未改产品/models/依赖/配置/设备/主树）
- 起点 HEAD: `be6cb2caaa5dc371d54490922c6f8c81c08eed5d`（U7 实现 `fd40062` + 契约 `f2cd24c`）
- 验证后 HEAD: `f506465833e4265e60538dc3d084c1ccef2e249b`（本任务测试修正提交）→ 卡提交后另为最终 HEAD
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 / high）
- stoppedWriting=true

## 验证命令与结果（`artifacts/V14-U7/`）

```powershell
cd C:\Users\mio\.codex\worktrees\0514\Jiii\app
flutter test --no-pub test\features\ai_policy\ai_policy_context_test.dart test\features\ai_policy\ai_policy_app_picker_test.dart test\features\ai_policy\ai_policy_test.dart
# test.log: 40 过 1 失败（context 测试 page opt-in 断言）
# test-r1.log: 41/41 PASS, exit 0

flutter analyze lib\features\ai_policy test\features\ai_policy
# No issues found! (11.3s, analyze.log, exit 0)
```

## 修正记录（测试自身错误，一次有据修正，保留 red）

`ai_policy_context_test.dart` `page opt-in ...`：断言 `find.textContaining('不发送观察、提醒、反馈、聊天') findsOneWidget` 失败（0 命中）。根因：该默认文案 Text 在 toggle **下方**，`scrollUntilVisible(toggle)` 后它落在 ListView 可视范围外、未懒构建 inflate。**测试自身视口/懒构建错位，非产品 bug**——真实 UI 中该文案本就存在。修正：断言前先 `scrollUntilVisible` 把该文案滚入视口（test-r1 保留首轮红）。

## 验收点核实（源码 + 16 项测试覆盖，非镜像）

| 验收点 | 结论 | 证据 |
|---|---|---|
| 默认 off 不附字段 | PASS | `sendingPreview`/`userBody` 无 `retainedContextFacts`；setIncludeLocalContext(true) 不读取/不发送/不保存（reads/saves/calls 不变） |
| on 白名单无 raw/未允许包/ID/标题/时间 | PASS | `expect(facts, {精确全键})` + `encoded isNot(contains(forbidden/'PRIVATE_'/'87654321'/'org.unseen'))` |
| preview 与请求同投影 | PASS | `expect(userBody['retainedContextFacts'], preview)` 值相等，且 preview 走同一 `_contextFacts` 纯函数 |
| 开关及 context 变化失效 | PASS | `setIncludeLocalContext` → `_invalidate` + generation 检查；规则/投影变化 `_refreshRules` 拒发布草案 |
| off 时观察变化不失效 | PASS | `_contextFacts` 返回 null 时不参与比较；测试覆盖 |
| 同投影 ID/时间变化不失效 | PASS | `_sameContext` 比较投影 JSON，原始 ID/时间变化不改投影则不失效 |
| 响应后读失败/乱序 | PASS | `_refreshRules` 返回 false 或 `read != _readRequest` → 错误不发布草案；`_current(generation)` 守卫 |
| 确认不明重试 operationId 保持 | PASS | `_operationId ??= createFeedbackOperationId()` + `_commitAttempted`；重试同 UUID/参数 |

`ai_policy_app_picker_test.dart` 复选框计数限定到 `AiPolicyAppPicker` 弹层，未把新页面复选框误算应用项——核实通过。

## 边界与未验证

- 全部 widget/controller/纯函数级；无设备/真机/真实 AI/网络。
- 未 build、未跑原生/摘要全测、未触主树/STATUS/`adbkey`。
- U7 末尾 screen 恢复（误写截断标记）已核 `git show fd40062` diff：页面尾部确认卡/确认/取消/`_localTime` 完整。

## 改动清单（本任务产生）

- `f506465` `test: scroll default-scope sentence into view before assertion`（测试修正）
- `docs/tasks/V14-U7-CONTEXT-handoff.md`：本卡
- `artifacts/V14-U7/`：test.log、test-r1.log、analyze.log（ignored）
