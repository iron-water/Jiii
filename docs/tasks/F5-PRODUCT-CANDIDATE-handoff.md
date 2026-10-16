# F5-PRODUCT-CANDIDATE 交接卡

- taskId: F5-PRODUCT-CANDIDATE
- status: **completed（单份 debug 候选已产出、aapt 核包、独立 SHA256；仅候选、非设备验收/安装）**
- 执行会话: 本线程（受管执行者，devin/swe-2；构建本身为本地 Gradle，未调用外部 AI/模型 API）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 工作目录: `C:\Projects\Jiii`（主树）
- source HEAD（构建基准）: `00016a7791aa8336e384f053097a177bb30a16cd`（= dc4b0c0 + 主控 F5 派单 docs commit）
- finalHEAD: 本卡提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡读回核对后只读，随后主动回传，之后 idle）
- 证据缓存: `artifacts/F5-PRODUCT-CANDIDATE/`（ignored）

## 范围核对

- 开工 HEAD=`00016a7`，tracked 工作树 clean（除 `docs/MOMENTUM-INTEGRATION-ANALYSIS.md` untracked，保护未动）。dc4b0c0 之上仅主控 1 条 docs commit，无未报告的 tracked 产品变动。
- 已读 AGENTS/STATUS/F1/F2/F4-R1 卡确认边界：构建已接四 tab 新首页 + F2 Shizuku Mindful 页 + 8ee00c4/F4-R1 修复后的冻结源码。
- 未改产品/前端/源码/依赖/Gradle/Manifest/任何配置；无设备/ADB/安装/授权/AI 端点/凭据/R8 release/推送/历史改写。
- 未覆盖/未删 `artifacts/releases/`、`artifacts/S5-SHIZUKU-APK/` 等既有候选；`artifacts/current-candidate/` 开工时不存在，无他人产物被覆盖。

## 实际命令（真实记录）

JDK21=`C:\Program Files\Android\openjdk\jdk-21.0.8`，SDK=`C:\Users\mio\AppData\Local\Android\Sdk`，
`JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1`，
`local.properties` 既有 NDK=`27.0.12077973`。

```
cd app/android
.\gradlew.bat :app:assembleDebug "-Ptarget=lib/main.dart" "-Ptarget-platform=android-arm,android-arm64,android-x64" "-Pflutter.androidSdkRoot=C:/Users/mio/AppData/Local/Android/Sdk" "-Pflutter.installedNdkVersions=27.0.12077973" --offline --max-workers=1
```

- **BUILD SUCCESSFUL in 1m**，`GRADLE_EXIT=0`，198 actionable / 12 executed / 186 up-to-date。
- 原始日志 `artifacts/F5-PRODUCT-CANDIDATE/assembleDebug.log`。
- **第一次调用失败于参数解析**（未进入编译）：PowerShell 下未加引号的 `-Ptarget=lib/main.dart` 被拆分，Gradle 报 `Task '.dart' not found`，`GRADLE_EXIT=1`，0 个编译任务执行。第二次调用给全部 `-P` 参数加引号后成功。按"首失败即时回传、不自修"的精神如实记录：此为调用语法修正、非源码/构建逻辑自修，无 clean/rerun/升级。
- `compileFlutterBuildDebug` + `copyFlutterAssetsDebug` + `packageDebug` 均**实际执行**（非 UP-TO-DATE）→ 本次新 Dart 入口（四 tab + F2）确已编入，非旧包沿用。
- `-Ptarget-platform` + `installedNdkVersions` 已传 → 未触发 CMake fallback。既有 warning（`integration_test` 需 NDK 28.2 vs 固定 27.0.12077973；Gradle/AGP/Kotlin 未来弃用提示）仅记录、未变更。

## APK 候选

- 源：`app/build/app/outputs/apk/debug/app-debug.apk`，mtime **2026-10-16 11:29:42**（上次构建 06:51:45=S5，本次确已重建）
- 候选：`artifacts/current-candidate/Jiii-current-debug.apk`
- SHA256 文件：`artifacts/current-candidate/SHA256.txt`
- 大小 **215,183,771 B**；SHA256 **`41F876CB91D7B5104D70CD6544433A1F229D62A256008E2267E923068277DA9C`**
- 与 S5 候选**同尺寸但 hash 不同**（S5=`E616434B…`）→ 是同 versionCode 下的真实新构建产物，非拷贝。

### aapt 元数据（build-tools 36.0.0；`artifacts/F5-PRODUCT-CANDIDATE/apk-meta.txt`、`apk-label.txt`）

- `package: name='com.mindful.android.jiii.debug' versionCode='120' versionName='1.2.0'`
- label **`Jiii 监督助手（开发版）`**；launchable-activity `com.mindful.android.MainActivity`
- `minSdk 24` / `targetSdk 36` / `compileSdk 36`

## NOT RUN / 未验证

- 无设备/ADB/AVD/安装/卸载/真实 Shizuku 授权/权限修改/任何副作用。
- 无 R8/release/minify；UI 截图/真机验收按主控指示不重复尝试。
- dex 类扫描未重做（本任务只要求 aapt 核包；F2/S5 已证 Shizuku 类入包路径不变）。
- APK 元数据与 Flutter 编译证据 ≠ 设备验收；不声明四 tab/F2 在真机上的实际运行行为已验。

## 临时状态与恢复

- 写入：本卡 + ignored `artifacts/F5-PRODUCT-CANDIDATE/`（assembleDebug.log、build-meta.txt、apk-meta.txt、apk-label.txt）+ `artifacts/current-candidate/`（Jiii-current-debug.apk、SHA256.txt）。
- `app/build/` 产物目录更新为 Gradle 正常副作用；无权限/服务/设备/网络/凭据改动；无 push/历史改写/删树。