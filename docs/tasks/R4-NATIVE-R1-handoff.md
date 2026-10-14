# R4-NATIVE R1 返工交接

- task: R4-NATIVE-R1（返工收紧边界 + 补闭环）
- status: completed（controller→真实 native channel 集成测试 3/3 通过；SharedPrefs XML 落盘导出未完成，如实记为未验证）
- worktree: `C:/Users/mio/.codex/worktrees/r4-native-bridge/Jiii`
- 起点 HEAD: `4cd17e2aca9b0d06d88795e108319c9007337366`
- 实现提交: `6f9ffdb5f0f7178d427cc47698e012adb336be8a`（仅 app/integration_test/ai_policy_native_test.dart）
- 最终 HEAD: 本卡提交后实采再报
- 本会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- 设备: emulator-5584（JiiiM1）
- stoppedWriting=true

## 返工改动（对照主控 5 项要求）

1. **controller.confirmDraft 真实测试**：新增独立 testWidgets `controller.confirmDraft writes disabled fixture via native`——generate→controller.confirmDraft→返回 snapshot 断言：rules+2、旧 8 条 `toMap()` 逐字段/顺序一致、fixture `enabled=false`、`ruleStates+2`、`feedback` 不变、全局 `enabled=false`。直接 `commitApi.commitDraft` 的幂等/CAS 测试保留在第三项。
2. **app.main 只初始化一次**：移除每个 test 的 `app.main()` 重入；注释说明 harness 已持有注册 channel 的 engine，`app.main()` 启动 widget 树会留下 providers 在 teardown 抛 "used after dispose"。三个 test 均不再调用 `app.main()`，改为 `await _waitIdle()` 等 engine 就绪。Drift 重复数据库 warning 已消失（rerun 日志无 drift stacktrace）。
3. **SharedPrefs XML 落盘证据**：尝试 run-as 导出实际 prefs。事实：每次 `flutter test -d` 的 tearDownAll 会自动 `uninstall` harness 包（第二次起成功，不同于首轮 `DELETE_FAILED_INTERNAL_ERROR`），卸载后 `run-as` 不可用、重新 `install -r` 会重建空数据目录。**物理 XML 未能保存到 artifacts**，如实记为未验证，不回填。语义级证据已由 snapshot 断言覆盖（rules/ruleStates/enabled/feedback）。
4. **uninstall 记录**：首轮 `Failure [DELETE_FAILED_INTERNAL_ERROR]` 与后续成功卸载均为 `flutter test` harness tearDown 对 `com.mindful.android.jiii.debug`（debug applicationId）的行为，不是对外部包的"理所当然"；不允许重试卸载/删数据。
5. **SharedPrefs 措辞**：已纠正——设备路径是真 SharedPrefs（run-as 可读写），仍不证明物理磁盘崩溃一致性；不是内存 fake。

## 实际结果（emulator-5584 实测，三次运行一致 3/3）

| 验收点 | 结果 |
|---|---|
| preview 不写 | 通过：generate 后 `snapshot.rules.length` 不变，无 fixture |
| cancel 不写 | 通过：cancelDraft 后仍无新增、无 fixture ID |
| controller.confirmDraft 写入 | 通过：rules+2、旧 8 条逐字段/顺序一致、2 条 fixture enabled=false、ruleStates+2、feedback 不变、enabled=false |
| 幂等（同 ID 同参） | 通过：重试返回仍 +1（该轮为单 fixture），无重复 |
| 幂等（同 ID 异参） | 通过：`PlatformException(operation_conflict)` |
| 旧 baseline CAS | 通过：`PlatformException(stale_draft)` |
| Drift warning | 已消除（单 engine，不再每 test 重入 main） |

- 运行：`flutter test integration_test/ai_policy_native_test.dart -d emulator-5584`，exit 0，**3/3 tests passed**（`artifacts/R4-NATIVE-R1/integration-test-rerun2.log`；首轮含旧 `app.main` 重入的版本也 3/3，但有 teardown 异常）。
- 恢复：每轮后 `install -r` 固定产品 `Jiii-M3a-debug.apk`（SHA256 `16A3362635162764C7B339A52B95F52B987CE38748FBD071F783B64F033AC813`）成功，`pm list packages` 确认 `com.mindful.android.jiii.debug` 在位。
- fixture ID 每轮 UUID 新生成，均未残留停用以外的启用状态。

## 未验证边界

- SharedPrefs 物理 XML 未导出（tearDown 卸载导致 run-as 不可用；重装有数据重建）。不落盘证据不替代 snapshot 断言。
- controller 级非整屏 widget；fake transport≠真实外部 AI/TLS；SharedPrefs（非内存 fake）仍不证明物理磁盘崩溃一致性。
- 未改产品源码/Gradle/Manifest/入口/共享协议；未改权限/时钟/全局 ADB；未删旧规则/数据。
