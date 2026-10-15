# N8-USAGE-CLIP 交接

status=completed

此状态仅指限定区间裁剪修复交付。UsageStatsManager 真实系统事件流、全量单测、Gradle 全包构建、设备与产品验收均未验证。

## 身份与提交

- 主控 threadId：`01a13916-2d49-7073-9078-6fd144498681`。
- worktree：`C:/Users/mio/.codex/worktrees/usage-interval-fix/Jiii`。
- 起点：`5fc695c522aff9e6d224664b97af6dc884fef838`，开工时工作状态干净。
- implementationCommit：`2dcd61c94efd61219eaac0036673a74d2d4a0daf`（helper 修改 + 新增测试）。
- 本卡随后单独提交；最终交付 HEAD 为该交接提交，由 `git rev-parse HEAD` 实取并主动回传主控。
- 实现/验证均按授权使用当前执行会话，无子代理、无模型 API 请求；Gradle/JUnit 为普通无模型构建。

## 实现

- `app/android/app/src/main/java/com/mindful/android/helpers/usages/ScreenUsageHelper.kt`
  - `fetchUsageForInterval` 增加 `start >= end` 早返回空结果（不发生 queryEvents）。
  - 新增共享纯函数 `clipToInterval(rawStart, rawEnd, start, end)`，用 `clippedStart = maxOf(rawStart, start)`、`clippedEnd = minOf(rawEnd, end)`，不相交返回 0L。这是 [start,end) 单段交集，不扩展 Long 极值一般运算。
  - 两个分支共用该函数：已结束段 `clipToInterval(resume, pause|stop, start, end)`；仍运行段 `clipToInterval(resume, end, start, end)`。删除了已结束分支里 `currentTimeStamp > start` 的前置判断，交集本身即处理边界。
  - 未改 3 小时事件回溯、活动配对、多窗归并、权限、网络、AI、监督或共享入口；其余文件无改动。
- `app/android/app/src/test/java/com/mindful/android/helpers/usages/ScreenUsageIntervalTest.kt`
  - 6 个边界用例：resume 早于 start 且无 pause（仍运行过计反例）、resume 早于 start 且 pause 在内、完全区间内、恰好 start/end 边界、完全区间外、反向/零区间与 3h 回溯边缘。
  - JVM 单测无法伪造 `UsageEvents`（android.jar 全 stub，未引入 mock 框架）；测试以生产分支传入的相同实参直接调用共享纯函数，只覆盖裁剪语义，不代表 UsageStatsManager 集成已验。

## 红绿验证（真实执行）

环境与命令（新树 cwd：`app/android`）：

```
JAVA_HOME = C:/Program Files/Android/openjdk/jdk-21.0.8
JAVA_TOOL_OPTIONS = -Xms256m -Xmx1024m -XX:ActiveProcessorCount=2
C:\Projects\Jiii\app\android\gradlew.bat -p <worktree>\app\android :app:testDebugUnitTest --tests com.mindful.android.helpers.usages.ScreenUsageIntervalTest --no-daemon
```

- 环境准备：新树缺 `local.properties`，已按授权创建 ignored 文件，指向主树 Flutter `C:/Projects/Jiii/.tools/flutter` 与 SDK `C:/Users/mio/AppData/Local/Android/Sdk`；新树缺 `.dart_tool`，已按授权在新树执行 `flutter pub get --offline --enforce-lockfile` 生成 ignored 缓存。未改主树/全局配置。
- 红：两个分支先临时共享旧语义 `minOf(rawEnd,end) - rawStart`（等价原 still-running 分支 `end - event.timeStamp`），编译成功后执行同一 Gradle 命令，6 tests / 5 failed（断言失败、非编译失败），核心 still-running 过计断言 `expected:<100000> but was:<3700000>`。边界说明：红阶段其余失败是临时统一旧语义导致的，不能说原 closed 分支本来就全错。XML 已保存 `artifacts/N8-USAGE-CLIP/red/TEST-com.mindful.android.helpers.usages.ScreenUsageIntervalTest.xml`。
- 绿：替换为 clippedStart/clippedEnd 正确实现后重跑同一命令，`BUILD SUCCESSFUL`，XML 报告 tests=6 failures=0 errors=0 skipped=0。XML 已保存 `artifacts/N8-USAGE-CLIP/green/TEST-com.mindful.android.helpers.usages.ScreenUsageIntervalTest.xml`。
- `git diff --cached --check` 通过。绿构建含既有 Gradle/AGP/Kotlin 及若干 `w:` deprecated 警告（Utils/Widget 等非本任务文件），无本任务错误。
- 未做全量 testDebugUnitTest、APK 构建、Manifest/设备验证。

## 未验证与接线

- UsageStatsManager 真实事件序列（事件乱序、跨 session、同一 eventKey 配对）未验证；裁剪函数已由两个实际生产分支接线，主控可复核。
- `runCatching` 对 queryEvents 异常返回空结果的上游行为未改，仍可能给调用方“无使用”假象，按任务书明确不处理。
- 未操作任何设备/AVD/权限/服务；无临时状态需恢复。
- 主控接线需求：直接集成 implementationCommit + 本卡提交即可，无其他共享接线。

stoppedWriting=true
