# S10-SHIZUKU-DIRECT-STATUS 交接卡

- taskId: S10-SHIZUKU-DIRECT-STATUS
- status: **partial（helper 实现 + 行为测试交付且聚焦测试通过；共享入口接线由主控单写，整合后待一次主树验证）**
- 执行会话: 本线程（受管执行者，显式 devin/swe-2/high 范围）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 工作树: `C:\Users\mio\.codex\worktrees\shizuku-direct-status\Jiii`（独立受管树，起点 `1c4bae9`）
- finalHEAD: 本卡提交后用 `git rev-parse HEAD` 采集并在主动回传中给出（实现提交 = `a140f92`）
- stoppedWriting=true（本卡读回核对后只读，随后主动回传，之后 idle）
- 证据: `artifacts\S10-SHIZUKU-DIRECT-STATUS\`（测试 XML 路径记录于下）

## 交付文件（仅允许路径）

| 文件 | 作用 |
|---|---|
| `app/android/app/src/debug/java/com/mindful/android/shizuku/DebugShizukuStatus.kt` | debug 源码集只读 facade + 纯 Kotlin 有界 runner |
| `app/android/app/src/testDebug/java/com/mindful/android/shizuku/DebugShizukuStatusTest.kt` | 10 个行为测试（不触 Binder/Activity/权限/服务/存储） |

ignored 工具链复制（未 tracked）：`local.properties`、`gradlew[.bat]`、`gradle-wrapper.jar`、`.dart_tool`、`app/build`。未改任何 tracked 依赖/build.gradle/Manifest/前端/主控入口。

## 冻结签名实现（主控 e5af16a 冻结）

```kotlin
internal object DebugShizukuStatus {
    fun read(context: Context): Map<String, Any?>
    class Failure(val code: String) : RuntimeException(code)
}
```

- `read(context)` → `runner.run(isMainThread=真实Looper, timeoutMs=SNAPSHOT_TIMEOUT_MS=10_000, query={ShizukuSnapshotReader(applicationContext).read().toMap()})`。
- 返回 `ShizukuSnapshot.toMap()`（schemaVersion 1 冻结字段），主控 provider `catch Failure` 直接取 `code`。
- 命令 `shizukuSnapshot` 精确空 arguments（provider 侧 `noArguments`，我不写入口）。

## 行为语义（实测覆盖）

- **主线程拒绝**：`Looper.myLooper()==getMainLooper()` → `shizuku_wrong_thread`；`isMainThread` 探针抛异常 → fail closed 到 `wrong_thread`（不偷偷阻塞、不为测试放行）。
- **有界无积压**：单 daemon worker + `SynchronousQueue`，一次仅 1 in-flight；第 2 个提交 `RejectedExecution` → `shizuku_busy`（卡住 IPC 占槽时后续立即 busy，不排队堆积）。
- **超时**：`future.get(SNAPSHOT_TIMEOUT_MS)` 超时 → `cancel(true)`+`worker.purge()` → `shizuku_timeout`；迟到结果不发布。
- **中断**：`InterruptedException` → `cancel(true)`+`purge()`+`Thread.currentThread().interrupt()` 恢复中断位 → `shizuku_timeout`。
- **失败收敛**：底层任何 `Exception` → 白名单四码（`Failure.code∈{busy,timeout,unavailable,wrong_thread}` 才透传，否则 `shizuku_unavailable`）；`Error` 不吞。
- **无泄漏**：singleton runner，daemon 线程不重建、不持有 Activity、`applicationContext`、不弹授权、不 bind UserService、不改权限/规则/存储。
- **不能强制杀 IPC**：Binder 卡死可忽略 interrupt；线程数固定+占槽 busy 防堆积，如实记录于源码注释与本卡。

## 验证（实际执行，非声明）

| 命令 | 结果 |
|---|---|
| `flutter pub get --offline --enforce-lockfile` | 成功（Got dependencies） |
| `gradlew :app:compileDebugKotlin` (JDK21, --max-workers=1, -Pflutter.installedNdkVersions=27.0.12077973) | BUILD SUCCESSFUL；产出 `build/app/tmp/kotlin-classes/debug/com/mindful/android/shizuku/DebugShizukuStatus{,Failure,Runner,Runner$Companion}.class` |
| `gradlew :app:testDebugUnitTest --tests "…DebugShizukuStatusTest"` | BUILD SUCCESSFUL，EXIT=0 |
| 测试 XML `app/build/app/test-results/testDebugUnitTest/TEST-…DebugShizukuStatusTest.xml` | **tests=10 skipped=0 failures=0 errors=0** |

覆盖用例：off-main 返回快照、主线程拒绝不派发、坏探针 fail closed、worker 饱和 busy 非排队、超时迟到结果不发布、调用方中断 cancel+恢复中断位、reader 失败→unavailable、任意错误→unavailable、未知 Failure code 不透传、四码白名单精确。

## 接线建议（主控单写，我不改入口）

在 `DebugControlProvider.execute` 的 `when` 增加（示例，非强制）：

```kotlin
"shizukuSnapshot" -> {
    DebugControlProtocol.exactKeys(args, emptySet())
    DebugShizukuStatus.read(app)   // throws Failure(code) -> provider catch -> safeCode
}
```

- `app` 已是 application context；provider 现有 `catch (e: …Failure)` 链需加 `DebugShizukuStatus.Failure`，把 `e.code` 加入 `SAFE_CODES` 或直接透传（四码已安全）。
- 命令 `shizukuSnapshot` 精确空 arguments（同 `snapshot`/`apps` 的 `exactKeys(args, emptySet())`）。
- `call` 已在 Binder 线程（非 UI），无需额外线程切换；runner 内部再派 worker。

## 未验证 / 边界

- **整合未验证**：`DebugControlProvider`/`shizukuSnapshot` 命令接线尚未接（主控单写），provider→facade 端到端未跑。
- **真机未验证**：无 Shizuku binder/设备实测，状态码分支真机行为未验（模块级测试 ≠ Shizuku 授权/权限授予通过）。
- **CLI 回归未跑**：`e5af16a` 的 provider/CLI/contract 在主树，本树未整合。
- 未做：ADB/安装/授权/前端/凭据/用户数据/依赖改动——按边界禁用。

## 授权原文（回传必备）

"我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。"
