# R4-NATIVE 无联网 fake→真实原生确认交接

- task: R4-NATIVE
- status: completed（集成测试通过；非真实 AI/TLS 验收）
- 起点 HEAD: `4cd17e2aca9b0d06d88795e108319c9007337366`
- 实现提交: `881b9388b6120c1afaa4ad40a7fc493db0e8f09c`（app/integration_test/ai_policy_native_test.dart + pubspec.lock）
- 最终 HEAD: `881b9388b6120c1afaa4ad40a7fc493db0e8f09c`（本卡为文档提交，提交后再报）
- worktree: `C:/Users/mio/.codex/worktrees/r4-native-bridge/Jiii`
- 本会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- 设备: emulator-5584（JiiiM1）
- stoppedWriting=true

## 测试设计（controller 层注入，标注层级）

- `AiPolicyController` 直接挂到测试（非整屏 widget 树断言）；注入 `_FakeTransport`（返回固定 schema JSON，不联网、无真密钥、端点 `https://example.invalid`）+ `_MemoryConfigStore`。
- `commitDraft` 走真实 `MethodChannel('jiii.supervision.v1')` → MainActivity 注册的 `SupervisionBridge` → Kotlin `SupervisionStore.commitDraft` → SharedPrefs。
- 每 test 开头 `app.main()` 让 MainActivity/channel 注册，遵守 `WidgetsFlutterBinding` 生命周期。

## 实际结果（emulator-5584 实测）

| 验收点 | 结果 |
|---|---|
| preview 不写 | 通过：generate 后 `snapshot.rules.length` 与 before 相等，无写入 |
| cancel 不写 | 通过：cancelDraft 后仍无新增、无 fixture ID |
| 确认新增停用且保留旧状态 | 通过：committed.rules 长度+2，旧 8 条 `toMap()` 逐字段/顺序一致；2 条 fixture `enabled=false`；`ruleStates+2`、`feedback` 不变；`enabled` 全局仍 false |
| 幂等（同 ID 同参） | 通过：重试返回长度仍 +2，draftIds 仅出现一次 |
| 幂等（同 ID 异参） | 通过：抛 `PlatformException(operation_conflict)` |
| 旧 baseline CAS | 通过：加幻影规则的 staleBase 抛 `PlatformException(stale_draft)` |
| SharedPrefs 落盘核对 | 通过：`draftOperations` 含完整 baseRules(8)+rules(2) JSON；`rules` 追加 2 条 fixture enabled=false；`state` 中 8 条旧规则指纹/版本不变，2 条 fixture 各获新 UUID ruleVersion |

- 测试运行：`flutter test integration_test/ai_policy_native_test.dart -d emulator-5584`，exit 0，**2/2 tests passed**（`artifacts/R4-NATIVE/integration-test.log`）。
- 构建：`assembleDebug` 261.8s；uninstall 报 `DELETE_FAILED_INTERNAL_ERROR`（预期：调试 harness 与产品同包名、不卸载）。
- 恢复：`install -r` 固定产品 `Jiii-M3a-debug.apk` 成功（SHA256 `16A3362635162764C7B339A52B95F52B987CE38748FBD071F783B64F033AC813`），package `com.mindful.android.jiii.debug` 保持，进程在，SupervisionService 未运行（dumpsys 无 ServiceRecord），`enabled=false`。
- fixture ID：`c737ac77-2d55-439a-9faa-91882955ff2d`（task）/`3ac48751-2251-4854-a1e1-7fa74a5d31a0`（avoidApp com.android.settings），均停用保留。

## 边界

- 测试是 controller→native channel 级，不是整屏 widget 驱动；fake transport 不等于真实外部 AI/TLS；SharedPrefs 内存 fake 不等于物理磁盘崩溃一致性。
- 未改产品源码、Gradle、Manifest、入口、共享协议、权限/时钟/全局 ADB；未删旧规则/数据。
