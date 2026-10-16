---
task: N11-FEEDBACK-DURABILITY
status: completed
执行: devin/swe-2/high（免费）
tree: `C:/Users/mio/.codex/worktrees/feedback-durability/Jiii`
implementationCommit: `c7e29b0b51adf4a069df436af9a5cde9b1c70531`（真实 finalHEAD 以主动回传为准，卡不自指）
stoppedWriting: true
---

# N11-FEEDBACK-DURABILITY 交接卡

## 范围

修 `SupervisionStore.applyFeedback`：`commit(false)` 在 Android 上可能已更新内存。旧码命中成功账本同 ID 同参数直接 `return`，把不确定持久化误当成功。参照 `pendingDraftWrites`/`pendingObservationWrites` 模式新增 `pendingFeedbackWrites`，仅改反馈 pending 与重提交路径。与 N9 文件零交叉。

## 改动（Store.kt，+13/-0）

- `companion` 新增 `private val pendingFeedbackWrites = WeakHashMap<SharedPreferences, Boolean>()`。
- `applyFeedback` 命中同 ID 同参数且 `pendingFeedbackWrites[prefs]==true` 时：**直接 putString `prefs.getString` 当前 raw `state`/`feedback`/`feedbackOperations` 重提交**（不调用 `stateObject()`/`feedbackArrayString()`——后者遇损坏 JSON 会归一化成 `{}`/`[]` 静默清空当前内容，违背只重提交 CURRENT、不吞损坏）。成功才 `remove`。
- 正常提交路径 commit 前 `pendingFeedbackWrites[prefs]=true`、成功后 `remove`。
- 未改 Bridge/Service/Manifest/Flutter/协议/现有 fixture；M2a 协议语义（同 ID 不同参数 `operation_conflict`、100 条幂等、版本/过期/反馈状态）不变。

## 红绿证据（真实命令，非冒充）

夹具修订历程（如实）：
- **首轮（被覆盖）**：夹具含两处错误（snooze 期望 61000 误用 minutes=60 实为 3601000；`Editor by editor` 链式 setter 返回原 editor 绕过 `commitCalls`），跑出 2 tests/2 failed。该轮日志**已被覆盖未保留**——不冒称首轮。
- `red-initial-fixture.log`（17997B）：夹具修正后**旧源码**下有效红——3 tests/1 failed（`failedCommitWithMemoryPublicationMustRecommitOnSameOperation` line 37：第二次同 ID 重试未抛 `StorageException`，旧码内存命中直接 return）。另 2 测试在旧码下通过属正常。
- `red-r1.log`：stash 修复后再次以旧源码复跑，同样 3 tests/1 failed line 37，独立确认红可复现。

### 修复后绿（`green-r1.log`，BUILD SUCCESSFUL 1m47s，exit 0）

定向 `:app:testDebugUnitTest`（gradle 8.14.2 `-p` 本树，offline + `-Pflutter.installedNdkVersions=27.0.12077973` 避免合成 CMake fallback）：

- 7 套件 **58 通过 / 0 失败 / 0 错误**：`FeedbackDurabilityTest` 3 + `SupervisionDraftTest` 17 + `SupervisionFeedbackRequestTest` 4 + `SupervisionFeedbackTest` 4 + `SupervisionObservationTest` 11 + `SupervisionRulesTest` 11 + `SupervisionStorePersistenceTest` 8。

### FeedbackDurabilityTest 3 项覆盖

1. `failedCommitWithMemoryPublicationMustRecommitOnSameOperation`：`applyBeforeFailure=true` 首次失败内存已发布；同 ID 重试持续失败再次 commit 并抛错（计数 +1）；恢复后同 ID 成功仅一条反馈；再次同 ID 为持久 no-op 无额外 commit；同 ID 不同 action 仍 `operation_conflict`。
2. `failedCommitPreservesInterveningStateAndDoesNotMoveDeadline`：失败后干涉写入（observation + 另一规则 r2 独立 feedback）在重提交中存活；snooze deadline `min(1000+1*60000, end)=61000` 不随重试时间移动；r2 `completed` 与新版本保留。
3. `failedCommitThenRuleVersionChangeKeepsIdempotentRetryWithoutStaleWrite`：失败后规则改名（新 ruleVersion），同 ID 旧已记录 op 重试仍幂等且不复活旧版本状态。

## 环境/工具

- worktree 未签出 `gradlew`（gitignore）；使用本机已缓存 Gradle 8.14.2 发行版 `gradle.bat -p <tree>/app/android`，不传主树工程。
- `flutter pub get --enforce-lockfile --offline` 生成 `app/android/local.properties`（ignored）与插件配置；未改 tracked Gradle/锁文件/全局 SDK/代理。
- JDK21 `C:/Program Files/Android/openjdk/jdk-21.0.8`，SDK `C:/Users/mio/AppData/Local/Android/Sdk`，NDK 27.0.12077973。

## 未完成 / 边界

- 仅定向 JUnit（offline）；无设备/真实 SharedPreferences 磁盘断电验收、无 APK 构建、无 harness/Flutter/真实 AI。
- 内存发布模型来自 `MemoryPreferences.applyBeforeFailure`（模拟 Android commit(false) 先更新内存）；真实 Android 物理行为未验证。
- 副作用：`local.properties` 生成（ignored）；无 tracked l10n/其他改动。stash/pop 仅本任务 Store 文件，已恢复无残留。
- 接线：无；修复对 Bridge/Service 透明（共用同一 Store 持久化路径）。
