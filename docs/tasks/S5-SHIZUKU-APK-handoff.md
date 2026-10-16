# S5-SHIZUKU-APK 交接卡

- taskId: S5-SHIZUKU-APK
- status: completed（单份 debug 候选已产出并入包核实；**仅候选、非设备验收**）
- 执行会话: 本线程（显式 devin/swe-2 范围，普通 CLI 构建未调用外部 AI/模型 API）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- source HEAD（构建基准）: `71eafd9f4501eb284ea69ddd2efa3bc091d0b1a7`（与 50b6e26 源码相同、仅文档差异）
- finalHEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡提交读回后只读核对与主动回传）

## 范围核对

- 开工 HEAD=`71eafd9`、工作树 clean，无他人源变更/冻结冲突。
- 仅构建冻结源码单份 debug 候选；未改产品/前端/依赖/Gradle/Manifest/任何配置。
- 无设备/ADB/安装/授权/用户数据/UI 测试/AI 端点/凭据/停止无关进程/推送/Release/历史改写。
- 允许写入：ignored `artifacts/S5-SHIZUKU-APK/**` + 本卡。未覆盖/未删 `artifacts/releases/` 既有已核候选。

## 实际命令（真实记录）

`JDK21=C:/Program Files/Android/openjdk/jdk-21.0.8`，`SDK=C:/Users/mio/AppData/Local/Android/Sdk`，
`JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1`，
既有 `local.properties` 固定 NDK=`27.0.12077973`。**显式 `--max-workers=1`**（S4 未传、项目默认 2worker，不冒称沿用单 worker）。

```
cd app/android
.\gradlew.bat :app:assembleDebug -Ptarget=lib/main.dart -Ptarget-platform=android-arm,android-arm64,android-x64 -Pflutter.androidSdkRoot=<SDK> -Pflutter.installedNdkVersions=27.0.12077973 --offline --max-workers=1
```

- **BUILD SUCCESSFUL in 1m 41s**，`GRADLE_EXIT=0`，198 actionable / 15 executed。
- 原始日志 `artifacts/S5-SHIZUKU-APK/assembleDebug.log`；`Picked up JAVA_TOOL_OPTIONS` 完整生效。
- `-Ptarget-platform` + `installedNdkVersions` 已传 → **未触发 CMake fallback**（无 `configureCMakeDebug` 任务），与 V23-R1/V28 已证方案一致。
- 既有 warning：`integration_test` 需 NDK 28.2 vs 项目固定 27.0.12077973，仅记录、未变更、不影响构建。

## APK 候选

- 源：`app/build/app/outputs/apk/debug/app-debug.apk`（mtime 6:51，本次构建）
- 候选：`artifacts/S5-SHIZUKU-APK/Jiii-shizuku-debug.apk`
- 大小 **215,183,771 B**；SHA256 **`E616434B16AC336F2DE1711F85F5E45A2727A898BF2D055437A900D482FC0C3E`**

### aapt 元数据（`artifacts/S5-SHIZUKU-APK/apk-meta.txt`，build-tools 36.0.0）

- `package: name='com.mindful.android.jiii.debug' versionCode='120' versionName='1.2.0'`；label `Jiii 监督助手（开发版）`；minSdk 24 / targetSdk 36。
- provider 入包：`rikka.shizuku.ShizukuProvider`，authority `com.mindful.android.jiii.debug.shizuku`，`enabled/exported=true`，`multiprocess=0x0`（无独立 `android:process`），`android.permission.INTERACT_ACROSS_USERS_FULL`。
- `<queries><package moe.shizuku.privileged.api>`；`uses-permission moe.shizuku.manager.permission.API_V23`；meta `moe.shizuku.client.V3_SUPPORT`。

### dex 类存在证据（`artifacts/S5-SHIZUKU-APK/dex-scan.txt`）

- `classes14.dex`：`ShizukuPermissionService` / `ShizukuBridge` / **`IShizukuPermissionService`**（AIDL 生成）/ **`IShizukuGrantCallback`** / `ShizukuOperationGate` / `jiii.shizuku.v1`
- `classes11.dex`：`ShizukuBridge` / `jiii.shizuku.v1`
- `classes21.dex`：`ShizukuProvider`（官方）

## NOT RUN / 未验证

- 无设备/ADB/AVD/安装/卸载/真实 Shizuku 或 Sui 授权/实际权限修改/任何副作用。
- 无 R8/release/minify；`ShizukuPermissionService` 构造器在 release 的真实保留未验证。
- 无 Flutter 全量 test/analyze（非本任务范围）。
- APK 入包证据 ≠ 设备验收；不声明通知/授权/进程行为已验。

## 临时状态与恢复

- 写入：本卡 + ignored `artifacts/S5-SHIZUKU-APK/`（run-build.ps1、assembleDebug.log、apk-meta.ps1/.txt、dex-scan.ps1/.txt、Jiii-shizuku-debug.apk）。build 产物目录更新为 Gradle 正常副作用。
- 无权限/服务/设备/网络/凭据改动；无 push/历史改写/删树。
