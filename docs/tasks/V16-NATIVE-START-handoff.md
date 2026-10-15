---
task: V16-NATIVE-START
status: completed
验证执行: devin/swe-2/high（免费）
核对 HEAD: `af7589d`（源码起点 `8a64b11`；`3f049a1`/`f606f36`/`af7589d` 仅 docs 更新，未改源码）
工作树: 主树 `C:/Projects/Jiii`（非旧 worktree 687b）
stoppedWriting: true
---

# V16-NATIVE-START 交接卡

## 任务范围

主控已修 GUI bridge 与 boot receiver 忽略 `startService`/`startForegroundService` 可空返回值的问题（复用现有异常回滚路径，不改协议）。本任务只验证编译与现有 `testDebugUnitTest`，构建 debug APK；不写源码，不启设备，不注入系统失败。

## 验证证据（本次新跑，非历史报告）

### NativeTest：`gradlew :app:testDebugUnitTest`

- 命令：`app/android` 下 `./gradlew.bat :app:testDebugUnitTest`，JDK21 + `JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1`（日志显式 `Picked up JAVA_TOOL_OPTIONS: <完整串>`）。
- 结果：**BUILD SUCCESSFUL in 2m 43s**，exit 0。
- 测试计数（本次 XML 报告 `app/build/app/test-results/testDebugUnitTest/`，mtime 2026-10-15 08:23）：
  - 8 个套件共 **78 通过 / 0 失败 / 0 错误 / 0 跳过**。
  - 含 `DebugControlProtocolTest`（testDebug 源集六协议测试，6 项）及 ShortsPlatformRegistry17、Draft17、FeedbackRequest4、Feedback4、Observation11、Rules11、StorePersistence8。
- 日志：`artifacts/V16-NATIVE-START/testDebugUnitTest.log`

### Debug Build：`flutter build apk --debug --no-pub`

- 结果：**assembleDebug 82.3s 成功**，exit 0，`√ Built build\app\outputs\flutter-apk\app-debug.apk`。JAVA_TOOL_OPTIONS 完整生效。
- 日志：`artifacts/V16-NATIVE-START/build.log`

### 产物

| 项 | 值 |
| --- | --- |
| 文件 | `artifacts/releases/Jiii-service-start-debug.apk` |
| SHA256 | `4924C8D9AA746975898CF93AB2CD46499C6948356BCE5AE2DF24B45E6FEFA19C` |
| 大小 | 215,186,094 字节 |
| 构建输入源码 HEAD | `8a64b11`（其后 3 笔均 docs-only） |

## 改动

无源码改动。仅新增 `artifacts/V16-NATIVE-START/*.log`、`artifacts/releases/Jiii-service-start-debug.apk` 与本卡。

## 未完成 / 边界

- 编译成功 + 现有单测通过；`startService`/`startForegroundService` 返回 null 的真实系统路径未在设备触发，运行期回滚行为未验证。
- APK 仅构建成功，未安装、未运行；无设备/真机/AVD/GUI/真实 AI/外网验证。
- `adbkey`（未跟踪，他任务）未触碰；他任务 `R16-ENABLED-BOOT-handoff.md` 未跟踪文件未动。
- 主树不自行提交；本卡由主控收取提交。
