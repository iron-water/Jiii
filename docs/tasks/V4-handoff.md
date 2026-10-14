# V4-INTEGRATION 整合验证交接（阻断：N4 测试编译缺陷）

- task: V4-INTEGRATION
- status: blocked（真实代码缺陷，非资源问题；未整包构建）
- 实际 HEAD: `c9b212d60f1d5481b881b9d30055408a78fbc10c`（main，N4 1a7b844+5f4d351 已集成候选）
- 本会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- 输出: `artifacts/V4/` 与本卡。未改源码、未提交、未操作设备、未调用真实 AI。
- stoppedWriting=true

## 独立复核结论（SupervisionDraft/Store.commitDraft，无阻断实现问题）

- `parseRequest`：顶层仅 operationId/baseRules/rules 三键；每条规则强制完整 8 字段无未知字段；operationId 与新增 id 必须 UUID；新增 1..10 条且全部 enabled=false。
- CAS：`currentRules`（严格 reader，损坏即 storage_error，不用容错 reader）与 `request.baseRules` 按 data class 全字段+顺序精确比较，不等即 stale_draft；无 ID 冲突、总数 ≤50。
- 同事务：rules+state（含旧版本迁移 withVersion/newRuleState）+draftOperations 成功日志一次 commit 写入；保留原规则指纹/版本/反馈。
- 幂等：先查 draftOperations——同 ID 异参 `operation_conflict`；同参且 `pendingDraftWrites[prefs]==true` 时以当前内存值重 commit（处理 commit(false) 已发布内存的边界），否则直接返回不重复追加；日志保留 100 条。
- 并发：所有操作在 PROCESS_LOCK 内，单赢家语义正确。
- Bridge：`commitDraft` 返回完整 snapshot；DraftException 映射 error code，MissingPlugin 场景由 Flutter 侧处理。

## 实际验证

| 步骤 | 结果 |
|---|---|
| 复核源码 | 通过（见上） |
| `flutter analyze --no-pub`（7 项 scoped） | exit 0，No issues（26.0s），`artifacts/V4/analyze.log` |
| `flutter test --no-pub`（ai_policy+supervision+onboarding） | exit 0，**44/44**，`artifacts/V4/flutter-test.log` |
| `gradlew :app:testDebugUnitTest --max-workers=1 --no-daemon -I artifacts\V3\lowmem.init.gradle`（显式 JDK21，GRADLE_OPTS 512m SerialGC TieredStopAtLevel=1，Test 子 JVM 128–256m） | **exit 1，编译失败**（2m31s），`artifacts/V4/native-test.log` |
| `flutter build apk` | notRun（前置失败，不构建） |

## 阻断缺陷（确切复现，未修改）

`app/android/app/src/test/java/com/mindful/android/supervision/SupervisionDraftTest.kt:195`：行 `assertTrue(serializedExpected.similar(log.getJSONObject(0)))` 编译报 `Unresolved reference 'similar'`。

原因分析（有依据）：`org.json:json:20180813` 的 `JSONObject` 确有 `similar(Object)`（javap 已核实）；但单元测试 compile classpath 中 `android.jar` 的 stub `org.json.JSONObject` 不含 `similar`（该 stub 只有较早 API 面），AGP 单元测试编译按 android.jar stub 解析，冲突时以 stub 为准。即测试用了真 JSON jar 中才有、而 android.jar stub 中没有的方法。修复建议（供 N4 返工，本任务不改源码）：改用 `assertEquals(serializedExpected.toString(), log.getJSONObject(0).toString())` 或逐字段断言。

## 资源与失败分类

- 时段 FreePhys ≈ 1.98–3.45 GiB、FreeVirt ≈ 1.0–3.4 GiB；本失败是**编译错误**（e: Unresolved reference），非资源；不适用资源重试。
- 此前 V3 的 `lowmem.init.gradle` 已复用；无 hs_err/页面文件/进程操作。

## 未验证

- native 55 项（38 旧 + N4 新增 DraftTest）未执行；APK 未构建；设备/CAS 物理磁盘/真实提供商均未验证。
- 需要 N4 修复测试后重跑 `testDebugUnitTest`，再整包构建。
