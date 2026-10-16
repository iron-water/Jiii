# V25-NOTIFICATION-CANDIDATE 交接

- status=completed
- deliveryBoundary=candidate_artifact（整合原生回归全绿 + 实际新 debug APK 已出包并核身份/内容；无设备/系统级通知行为验收）
- tree=`C:/Projects/Jiii`（主树）
- source HEAD=`ea8aec73e78c9628efac084de3199b6eb211ea4b`（开工时真实 HEAD：产品源码 `cc6e8d6`+N11 cherry-pick `2175e97`，其余为主控文档）；执行期间产品代码未变，主控期间新增 `9a18c46` 文档提交及 `docs/ACCEPTANCE.md` 未暂存工作区改动均属主控写入，非本执行者改动。
- 本卡提交后实取真实 finalHEAD 并在主动回传给出。
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true（本卡提交读回后停写，只做主动回传）

## 执行命令与结果

JDK21=`C:/Program Files/Android/openjdk/jdk-21.0.8`，`JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1`，offline；普通构建/测试命令不调用模型 API。

1. `gradlew.bat :app:testDebugUnitTest -Pflutter.androidSdkRoot=... -Pflutter.installedNdkVersions=27.0.12077973 --offline`
   - **BUILD SUCCESSFUL in 1m 43s**，exit=0，158 actionable tasks（9 executed / 149 up-to-date）。compileDebugKotlin 实际重编译（N11 Store 改动），testDebugUnitTest 实际执行。
   - 日志：`artifacts/V25-NOTIFICATION-CANDIDATE/testDebugUnitTest.log`；XML 副本：`artifacts/V25-NOTIFICATION-CANDIDATE/test-results/`（13 份）。
2. `gradlew.bat :app:assembleDebug -Ptarget=lib/main.dart -Ptarget-platform=android-arm,android-arm64,android-x64 -Pflutter.androidSdkRoot=... -Pflutter.installedNdkVersions=27.0.12077973 --offline`
   - **BUILD SUCCESSFUL in 38s**，exit=0，196 actionable tasks。`packageDebug`/`assembleDebug` 实际执行。
   - 日志：`artifacts/V25-NOTIFICATION-CANDIDATE/assembleDebug.log`。

## 原生回归实际计数（以 XML 为准）

| 套件 | tests |
|---|---|
| ScreenUsageIntervalTest | 6 |
| ShortsPlatformRegistryTest | 17 |
| DebugControlProtocolTest | 6 |
| DebugControlUsageTest | 7 |
| FeedbackDurabilityTest（N11 新增） | 3 |
| NotificationActionsPolicyTest | 6 |
| ReminderActionStoreTest | 15 |
| SupervisionDraftTest | 17 |
| SupervisionFeedbackRequestTest | 4 |
| SupervisionFeedbackTest | 4 |
| SupervisionObservationTest | 11 |
| SupervisionRulesTest | 11 |
| SupervisionStorePersistenceTest | 8 |

合计 **115 项，failures=0、errors=0、skipped=0**。N11 原始红/绿证据仍归其独立树交接，本结果为整合后主树全绿。

## APK 候选核实

- 源：`app/build/app/outputs/apk/debug/app-debug.apk`（LastWriteTime 2026-10-16 01:48，即本次构建产物）
- 候选：`artifacts/releases/Jiii-notification-actions-debug.apk`
- 大小 **215,183,771 B**；SHA256 **`3C07167D4F8CC22DB1B7A49621D005DC3E40EDBB43A837DF0E89389CDEBC912D`**；构建时 source HEAD `ea8aec7`。
- aapt dump xmltree（build-tools 36.0.0）核实：package=`com.mindful.android.jiii.debug`（Jiii 品牌 applicationId）；`com.mindful.android.supervision.ReminderActionReceiver` 在 line=273 注册，`android:exported=0x0`、无 intent-filter、无 android:process（默认进程）。
- dex 内容核实：`classes13.dex` 含 `ReminderActionReceiver`、`NotificationActions`、`N9NotificationPolicy` 字符串；`classes19.dex`/`classes13.dex` 含 `Jiii` 品牌串。

## 未执行 / 未验证

- 无设备/AVD/安装/卸载/clear-data/集成 harness/GUI/真实 AI/密钥；锁屏认证、真实 PendingIntent 手势、系统通知行为、进程重建、渠道/OEM 交互均无设备证据。
- R21 SystemUI ANR 视觉仍未验，本轮未重启补证。
- 未重跑 Flutter120（无 Dart 语义变化）；未读暂存根 `adbkey`（既有未跟踪文件，非本轮产生）。
- 未修改任何产品/测试/Gradle/锁文件/全局网络/SDK。

## 临时状态与副作用

- 写入仅限 `artifacts/V25-NOTIFICATION-CANDIDATE/`、`artifacts/releases/Jiii-notification-actions-debug.apk`（均 ignored）与本卡；build 产物目录更新为 Gradle 正常副作用。
- 无权限/服务/设备/全局配置改动，无 push/历史改写/worktree 删除，无遗留需恢复状态。
