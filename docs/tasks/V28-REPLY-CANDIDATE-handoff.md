# V28-REPLY-CANDIDATE 交接

- status=completed
- deliveryBoundary=candidate_artifact（主树已接线整合：原生全量 JUnit 全绿 + 实际新 debug APK 已出包并核身份/dex；无设备/系统级 RemoteInput/通知行为验收）
- tree=`C:/Projects/Jiii`（主树）
- source HEAD=`08c9ff77fa06d2d0a5bea2d2890f5e5bad7884cb`（开工时真实 HEAD；产品冻结 `4a1c749`，其上仅 docs）。执行期间源码未变，主控另有 `docs/ACCEPTANCE.md` 未暂存改动属主控写入。
- 本卡提交后实取真实 finalHEAD 并在主动回传给出。
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true（本卡提交读回后停写，只做主动回传）

## 接线核实（静态）

- `AndroidManifest.xml` 新增 `.supervision.NotificationReplyReceiver`，exported=false、无 intent-filter、无 android:process。
- `MainActivity.kt` 在 `configureFlutterEngine` 注册 `jiii.notificationReplies.v1` channel 并挂 `NotificationReplyBridge`；`onDestroy` 清理 handler。

## 执行命令与结果

JDK21=`C:/Program Files/Android/openjdk/jdk-21.0.8`，`JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1`，`--offline --max-workers=1`；普通 CLI 无模型调用。

1. `:app:testDebugUnitTest -Pflutter.androidSdkRoot=... -Pflutter.installedNdkVersions=27.0.12077973 --offline --max-workers=1`
   - **BUILD SUCCESSFUL in 2m 22s**，exit=0，158 actionable tasks（16 executed）。日志 `artifacts/V28-REPLY-CANDIDATE/testDebugUnitTest.log`。
   - 真实 XML：17 套件共 **144 项，failures=0/errors=0/skipped=0**（含 NotificationReply* 29 项，接线后主树整合首次全量）。XML 副本 `artifacts/V28-REPLY-CANDIDATE/test-results/`（17 份）。
2. `:app:assembleDebug -Ptarget=lib/main.dart -Ptarget-platform=android-arm,android-arm64,android-x64 -Pflutter.androidSdkRoot=... -Pflutter.installedNdkVersions=27.0.12077973 --offline --max-workers=1`
   - **BUILD SUCCESSFUL in 1m 31s**，exit=0，196 actionable tasks，`packageDebug`/`assembleDebug` 实际执行。日志 `artifacts/V28-REPLY-CANDIDATE/assembleDebug.log`。

## APK 候选核实

- 源：`app/build/app/outputs/apk/debug/app-debug.apk`（mtime 2026-10-16 02:38，即本次构建产物）
- 候选：`artifacts/releases/Jiii-notification-replies-debug.apk`（新名复制，未覆盖 V25 旧包）
- 大小 **215,183,771 B**；SHA256 **`A85A26A3AFFF2DFFE5E520743BFFF97629F1B3266D5BCB5206B68DDDB0FB079B`**；构建 source HEAD `08c9ff7`。
- aapt dump xmltree（`artifacts/V28-REPLY-CANDIDATE/apk-manifest-dump.txt`）：package=`com.mindful.android.jiii.debug`；`ReminderActionReceiver`(line=273) 与 `NotificationReplyReceiver`(line=276) 均 exported=0x0、无 intent-filter、无 android:process。
- dex 核实：`classes13.dex` 含 `NotificationReplyReceiver`/`NotificationReplyActions`/`NotificationReplyStore`/`NotificationReplyBridge`；`classes11.dex`/`classes13.dex` 含 `notificationReplies` channel 串。

## 未执行 / 未验证

- 无设备/AVD/安装/卸载/clear-data/harness/GUI/网络 AI/密钥；真实 RemoteInput、锁屏认证、mutable PendingIntent、系统通知回执、进程死亡/磁盘持久化、OEM/低 API24、深链 UI 均无设备证据。
- 未重跑 Flutter120/analyze（V27 已验）；候选包 ≠ 产品验收。
- `.dart_tool_test_marker`（本轮开工时位于仓库根、非 app 下）为本执行者 V26 轮误建的空标记，已精确删除；主树 `?? adbkey` 为既有未跟踪文件，本轮未读未动。

## 临时状态与副作用

- 写入仅限 `artifacts/V28-REPLY-CANDIDATE/`、`artifacts/releases/Jiii-notification-replies-debug.apk`（均 ignored）与本卡；build 产物目录更新为 Gradle 正常副作用。
- 无权限/服务/设备/全局网络/凭据改动，无 push/历史改写/worktree 删除，无遗留需恢复状态；未杀无关进程。
