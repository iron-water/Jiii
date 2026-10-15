---
task: V17-USAGE-INTEGRATED
status: completed
验证执行: devin/swe-2/high（免费）
核对 HEAD: `b6f40e5`（源码提交 `4495e1e`+`ea44051`，`b6f40e5` 为 docs-only 派发记录）
工作树: 主树 `C:/Projects/Jiii`（非旧 worktree 687b）
stoppedWriting: true
---

# V17-USAGE-INTEGRATED 交接卡

## 任务范围

N8 usage 区间裁剪（`[start,end)` 两分支共享 helper）已集成主树。本任务只跑既有 `testDebugUnitTest` 回归并构建 debug APK；不写源码、不重复 Flutter 94/设备/重启试验。

## 验证证据（本次新跑）

### NativeTest：`gradlew :app:testDebugUnitTest`

- `app/android` 下 `./gradlew.bat :app:testDebugUnitTest`，JDK21 + `JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1`（日志显式 `Picked up JAVA_TOOL_OPTIONS: <完整串>`）。
- 结果：**BUILD SUCCESSFUL in 2m 31s**，exit 0。
- 测试计数（本次 XML `app/build/app/test-results/testDebugUnitTest/`，mtime 2026-10-15 09:18）：
  - 9 个套件共 **84 通过 / 0 失败 / 0 错误 / 0 跳过**，与预期 84 一致。
  - 新增 `ScreenUsageIntervalTest` 6 项；既有 72 项 + DebugControlProtocolTest 6 项。
- 日志：`artifacts/V17-USAGE-INTEGRATED/testDebugUnitTest.log`

### Debug Build：`flutter build apk --debug --no-pub`

- 单次 `flutter build apk --debug --no-pub` 进程，exit 0，`√ Built build\app\outputs\flutter-apk\app-debug.apk`。JAVA_TOOL_OPTIONS 完整生效。
- build.log 含 **两次 assembleDebug 尝试**（同一进程内 Flutter tool 自动重试，非人工跑两遍）：
  - 第 1 次 attempt（line 1-52）：`integration_test:compileDebugJavaWithJavac` 因 `Failed to list versions for androidx.test:runner` 网络下载失败 → `BUILD FAILED in 36s`；Flutter tool 打印 "Gradle threw an error while downloading artifacts from the network" 后自动重试。该行末 `37.2s` 为第 1 次 attempt 进程内计时（含失败）。
  - 第 2 次 attempt（line 55-85）：依赖已可用，`Running Gradle task 'assembleDebug'... 25.8s` → `√ Built`。
  - **release 产物对应第 2 次成功 attempt（25.8s）**，APK 文件为最终成功输出。
- 日志：`artifacts/V17-USAGE-INTEGRATED/build.log`

### 产物

| 项 | 值 |
| --- | --- |
| 文件 | `artifacts/releases/Jiii-usage-clip-debug.apk` |
| SHA256 | `B702E317BA4A5A05F8BE84CD4338BCF03E8B53E1061EAFF4E2F9F2816E353C44` |
| 大小 | 215,186,094 字节 |
| 构建输入源码 HEAD | `b6f40e5`（含 `4495e1e` 裁剪修复） |

## 改动

无源码改动。仅新增 `artifacts/V17-USAGE-INTEGRATED/*.log`、`artifacts/releases/Jiii-usage-clip-debug.apk` 与本卡。

## 未完成 / 边界

- 纯函数/单测裁剪逻辑验证 ≠ 系统 UsageStats 时长精确性验收；真实设备 UsageStats 事件与安装运行未验证。
- APK 仅构建成功，未安装未运行；无设备/AVD/GUI/真实 AI/外网。
- `adbkey` 与他任务未跟踪文件未动；主树不提交，卡由主控收取。
