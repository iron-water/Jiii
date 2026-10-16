---
task: V19-USAGE-CONTROL
status: completed
验证执行: devin/swe-2/high（免费）
核对 HEAD: `58c27f5`（provider 接线提交 `58c27f5`；D3 解析 `59a721b`、CLI `ac99828`）
工作树: 主树 `C:/Projects/Jiii`（非旧 worktree 687b）
stoppedWriting: true
---

# V19-USAGE-CONTROL 交接卡

## 任务范围

D3 严格 screenUsage 解析/渲染（`59a721b`）+ CLI 命令（`ac99828`）+ 主控 provider 接线（`58c27f5`）已集成。本任务跑完整 `testDebugUnitTest`，构建 debug APK，并核对产物内容；不写源码，不设备/GUI/harness，不触 adbkey。

## 验证证据（本次新跑）

### NativeTest：`gradlew :app:testDebugUnitTest`

- `app/android` 下 `./gradlew.bat :app:testDebugUnitTest`，JDK21 + `JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1`（日志显式 `Picked up JAVA_TOOL_OPTIONS: <完整串>`）。
- 结果：**BUILD SUCCESSFUL in 3m 42s**，exit 0。
- 测试计数（本次 XML `app/build/app/test-results/testDebugUnitTest/`，mtime 2026-10-15 23:40）：
  - 10 个套件共 **91 通过 / 0 失败 / 0 错误 / 0 跳过**，与预期 84+7=91 一致。
  - 新增 `DebugControlUsageTest` 7 项；既有 ScreenUsageInterval6 + ShortsPlatformRegistry17 + DebugControlProtocol6 + Draft17 + FeedbackRequest4 + Feedback4 + Observation11 + Rules11 + StorePersistence8。
- 日志：`artifacts/V19-USAGE-CONTROL/testDebugUnitTest.log`

### Debug Build：`flutter build apk --debug --no-pub`

- **单次 assembleDebug 167.6s 成功**，exit 0，`√ Built build\app\outputs\flutter-apk\app-debug.apk`。build.log 共 31 行**无 retry/失败段**（仅 1 次 Running + 1 次 Built）。
- 日志：`artifacts/V19-USAGE-CONTROL/build.log`

### 产物内容核对（zip 只读扫描，防旧包误取）

- `python zipfile` 扫描所有 `classes*.dex`（21 个 dex 文件），descriptor `Lcom/mindful/android/supervision/DebugControlUsage` **命中 `classes13.dex`**（true），确认新代码在包内。

| 项 | 值 |
| --- | --- |
| 文件 | `artifacts/releases/Jiii-screen-usage-debug.apk` |
| SHA256 | `B7A37699241AC9BA38C35A1E310D17E2E7292E719533926A88F460C80B96DA4B` |
| 大小 | 215,186,094 字节（与历史包同大小，不以大小推内容，已用 dex descriptor 证实） |
| 构建输入源码 HEAD | `58c27f5` |

### debug/release 源边界（只读检查，未重 build）

- `src/debug/AndroidManifest.xml`：`DebugControlProvider` `authorities=${applicationId}.debugcontrol`，`readPermission`+`writePermission`=`android.permission.DUMP`（debug 入口 DUMP 边界在）。
- `src/main` 源集 grep `debugcontrol|DebugControl` **0 命中**；`src/main/AndroidManifest.xml` 无 provider。release 不会含 debug provider。

## 改动

无源码/共享记录改动。仅新增 `artifacts/V19-USAGE-CONTROL/*.log`、`artifacts/releases/Jiii-screen-usage-debug.apk` 与本卡。

## 未完成 / 边界

主控核对：已收到主动回传且会话idle，主树实际63a4eaf（58c27f5后仅主控文档），不是执行者采样58c27f5的“真实收尾”。源码无变更，91项XML/完整build日志/成品hash和classes13.dex descriptor均已独立核实。release结论限debug/main源集边界，未构建或运行新release包，不将source检查称产物验收。

- 纯函数/单测验证 + 构建成功 + dex descriptor 命中 ≠ 真实系统 UsageStats 数据验收；`screenUsage` 真实设备 UsageEvents 查询由主控后续 R20 验证。
- APK 未安装未运行；无设备/AVD/GUI/真实 AI/外网；CLI23 已单独通过未重跑。
- `adbkey` 未跟踪属他任务未动；主树不提交，卡由主控收取。
