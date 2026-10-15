# U6-LOCAL-CONTEXT-R1 返工交接卡

- status: completed（R1 修复全局门控 bug；仍不代表接线、集成或产品验收）
- stoppedWriting: true
- worktree: C:/Users/mio/.codex/worktrees/fb3a/Jiii（detached HEAD）
- 起点: 2338e4cc2da2b4ee16ea0210b4999649921602e1（前序交付 0d05a23 + 卡 4909dc6）
- 返工 commit: ac05d06f782fdbb8ab534105455f12cc5cf0dbe5
- 本卡提交后真实最终 HEAD: 见本卡提交（卡提交本身为最后一个 commit）
- 契约: C:/Projects/Jiii/docs/CONTEXT-CONTRACT.md（主控冻结；本树只读，未整合主控文件）

## 主控审核发现的确切 bug

`buildLocalContextSummary` 的 `activeRuleCount` 与 `LocalContextSummaryCard` 的
`_ruleStatus` 均未检查 `snapshot.enabled` / `snapshot.serviceRunning`：
全局停用或服务停止但规则/状态正常时，仍被计数并显示"当前生效"，
违反契约"另外明确规则enabled及snapshot.enabled……不将停用当执行中"。

## 修复（ac05d06，4 文件）

- `local_context_summary.dart`：`_isActive` 新增 `supervisionActive` 必填参数
  （`snapshot.enabled && snapshot.serviceRunning`），全局未运行时不计入 active；
  补 dartdoc 说明。
- `local_context_summary_card.dart`：`_ruleStatus` 在规则自身事实（停用/未开始/
  结束）之后、state 判定之前加全局门控：全局 disabled → "监督未启用"；
  enabled 但 service=false → "服务未运行"（保留时段内事实前提）；无 state 仍 pending。
- `local_context_summary_test.dart`：新增 `global disabled or stopped service never
  counts active rules` 反例（全 true→1、global off→0、service down→0）；
  修正 `disabled rules` / `active suppression` 两处 fixture 显式开全局
  （此前依赖未门控实现才能通过）。
- `local_context_summary_card_test.dart`：新增 `global disabled marks enabled rules
  as not supervised`，断言全局 off 显示"监督未启用"、service down 显示"服务未运行"、
  两处总数均为 0。

## 测试数量核准

summary 文件实际 13 个 `test(`，card 文件实际 3 个 `testWidgets(`，合计 16，
与 `+16` 一致。原 U6 卡"11+2=13"的描述有误（实际就是 14 且通过），本卡更正。

## 实际验证（本树执行）

工作目录 app/，工具 `C:/Projects/Jiii/.tools/flutter/bin/flutter.bat`：

1. R1-red：`flutter test --no-pub test/features/local_context`，exit=1，+14 -2；
   两项新反例如期失败，证实 bug。完整日志 `artifacts/U6/test-r1-red.log`。
2. `dart format`：`artifacts/U6/format-r1.log`（1 changed）。
3. R1-green 中间跑：exit=1，+14 -2（两处旧 fixture 未开全局门控），
   `artifacts/U6/test-r1-green.log` 保留。
4. R1-green 最终：exit=0，`+16 All tests passed!`，
   `artifacts/U6/test-r1-green2.log`。
5. `flutter analyze --no-pub lib/features/local_context test/features/local_context`：
   exit=0，`No issues found!`（36.4s），`artifacts/U6/analyze-r1.log`。

## 未完成 / 边界

- 卡片仍未接线；主控在监督页复用现有 snapshot 传
  `buildLocalContextSummary(snapshot, nowMs)`。
- 未做真实设备/视觉验收；仅 fake 渲染与纯函数。
- 未改 SupervisionScreen / supervision_api / 路由 / 原生 / AI / 依赖 / shared。

## 临时状态

- 无权限/服务/设备操作；本树保留 ignored `.dart_tool` 缓存与 `artifacts/U6/` 日志。
- 未推送、未改写历史、未删除工作树、未读凭证。
