# D3-SCREEN-USAGE 交接

status=completed

此状态仅指限定 parse/render 纯函数交付。provider/宿主 CLI 接线、真实 UsageStatsManager 事件查询、设备与产品验收均未验证。

## 身份与提交

- 主控 threadId：`01a13916-2d49-7073-9078-6fd144498681`。
- worktree：`C:/Users/mio/.codex/worktrees/debug-screen-usage/Jiii`。
- 起点：`74a054ee051960b2076b5910fb827527a28509e5`，开工时工作状态干净。
- implementationCommit：`5ef4857041ee60debb3d84be31a779d656696693`。
- 本卡随后单独提交；最终交付 HEAD 为该交接提交，由 `git rev-parse HEAD` 实取并主动回传主控。
- 实现/验证使用当前执行会话，无子代理、无模型 API 请求；Gradle/JUnit 为普通无模型构建。

## 实现

- `app/android/app/src/debug/java/com/mindful/android/supervision/DebugControlUsage.kt`
  - `internal object`，仅 `Query`、`parse(args, nowMs)`、`render(query, usages)`。无 Android API / provider / CLI / main 改动。
  - parse：`exactKeys` 拒绝未知/缺失字段；startMs/endMs 只接受 Byte/Short/Int/Long 整型（Double/字符串/布尔/null 拒绝）；`0 <= startMs < endMs <= nowMs`，跨度上限 86400000ms，先界限后相减不溢出；packageNames 1..20 唯一，沿 `SupervisionRules.isPackageName`，非字符串拒绝。
  - Query 为普通 class，构造时用 `Collections.unmodifiableList(ArrayList(...))` 防御拷贝，三个公开 val 与主控接线约定一致。
  - render：仅填请求包且有正数时长的条目，`sortedMapOf` 键排序；缺包不填零、未请求包不泄漏。返回外层 map、`packageNames` 列表、`durationsSeconds` 映射全部 `Collections.unmodifiable*` 防御拷贝。固定元数据：schemaVersion=1、source=android_usage_events、unit=seconds、startMs/endMs/packageNames、coverageLimited=true、isExact=false、absenceMeansUnused=false、rawQueryOutcomeAvailable=false。
- `app/android/app/src/testDebug/java/com/mindful/android/debugcontrol/DebugControlUsageTest.kt`
  - 7 个 JUnit 用例：合法端点/整型、未知缺失错型字段、负/未来/反转/超跨度/溢出、空多重复非法包（含 `a.b_b` 合法肯定例与 20 上限）、immutability 深拷贝（输入 mutation 不污染、query/render 各层 assertThrows UnsupportedOperationException）、排序与真实元数据。

## 验证（真实执行）

环境（新树 cwd `app/android`）：

```
JAVA_HOME = C:/Program Files/Android/openjdk/jdk-21.0.8
JAVA_TOOL_OPTIONS = -Xms256m -Xmx1024m -XX:ActiveProcessorCount=2
C:\Projects\Jiii\app\android\gradlew.bat -p <worktree>\app\android :app:testDebugUnitTest --tests com.mindful.android.supervision.DebugControlUsageTest --no-daemon
```

- 环境准备：新树缺 `local.properties` 与 `.dart_tool`，已按授权创建 ignored `local.properties`（指向主树 Flutter `C:/Projects/Jiii/.tools/flutter`、SDK `C:/Users/mio/AppData/Local/Android/Sdk`），并执行 `flutter pub get --offline --enforce-lockfile`。未改主树/全局配置。
- 反例红：按主控指示临时移除 unmodifiable 包装（其余实现不变），同命令执行后 immutability 用例真实断言失败（7 tests / 1 failure，AssertionError，非编译失败），证明测试能捕捉可变版本。XML 存 `artifacts/D3-SCREEN-USAGE/counterexample/`。
- 绿：恢复 unmodifiable 后同命令 `BUILD SUCCESSFUL`（2m3s），XML tests=7 failures=0 errors=0 skipped=0。XML 存 `artifacts/D3-SCREEN-USAGE/green/`。
- 中途一次失败仅为环境缺失（新树 local.properties 不存在，settings.gradle 求值失败），修复后通过；非断言结果。`git diff --cached --check` 通过。构建含既有 deprecated 警告，无本任务错误。

## 未验证与接线

- provider 端 `screenUsage` 命令接线、DUMP 权限路径、真实 UsageStatsManager 查询与 ScreenUsageHelper 集成均未验证；主控按契约接线 parse→权限→UsageStatsManager→fetchUsageForInterval→render。
- ScreenUsageHelper 内部 runCatching 空结果的上游语义不变；`rawQueryOutcomeAvailable=false` 如实反映底层结果不可得。
- 未做全量 testDebugUnitTest、APK、Manifest、设备验证。未操作设备/AVD/权限/服务/凭证，无临时状态需恢复。
- 接线需求：主控在 provider `execute` 增 `screenUsage` 分支即可，接口三 val 与派单约定一致。

stoppedWriting=true

## 主控收取复核

已核final4398a301、工作树clean、卡/主动回传/idle齐；真实counterexample XML7 tests/1 failure、green7/0/0，已审严格范围、包过滤、三层不可变及具体异常断言，集成59a721b/1de56ae，主控58c27f5接线。过程除新树配置缺失，还曾出现测试星号集合add的Kotlin编译失败，后修具体类型；上文不能理解成整个过程仅一次失败。该编译错误不当反例红，7/1断言反例与最终7/0才是收取证据。未改变设备/真实AI边界。
