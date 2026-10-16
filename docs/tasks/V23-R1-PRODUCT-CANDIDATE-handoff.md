---
task: V23-R1-PRODUCT-CANDIDATE
status: completed
验证执行: devin/swe-2/high（免费）
sourceHead: `a65d9c1`（含 `ceeefce` 依赖钉版本 + `e8b9c57` l10n 格式保留 + `a65d9c1` V23 partial 卡）
工作树: 主树 `C:/Projects/Jiii`
stoppedWriting: true
---

# V23-R1-PRODUCT-CANDIDATE 交接卡

## 任务范围

V23 续跑：主控 `ceeefce` 已项目内钉死 `integration_test` 动态 androidx 依赖（runner 1.3.0 / rules 1.2.0 / espresso 3.3.0 至已缓存完整 aar/pom）。本任务授权一次正确字符串数组 offline `assembleDebug` 并做品牌 APK 核查；不重跑无语义变化的 Flutter 120。

## pinned offline 构建（2 次尝试，如实记录因果）

| # | 命令 | 结果 | 因果 |
| --- | --- | --- | --- |
| 1 | `gradlew @(':app:assembleDebug','--offline','-Ptarget=lib/main.dart','-Ptarget-platform=android-arm,android-arm64,android-x64')` | BUILD FAILED 1m53s | 依赖钉版本生效（integration_test runner/rules/espresso 全部解析通过，不再 403/`No cached version listing`）。新失败点 `:app:configureCMakeDebug[arm64-v8a]` → `[CXX1300] CMake '3.22.1' was not found in SDK`。**根因（主控定位）**：direct Gradle 调用遗漏正常 Flutter CLI 注入的 NDK provisioning 属性（`FlutterPluginUtils.getToolNdkProvisioningProperties` / `gradle.dart _getAndroidNdkProvisioningProperties`），触发合成 CMake fallback——不是真缺需安装的组件。日志 `build-pinned-offline.log` |
| 2 | 同上 + `'-Pflutter.androidSdkRoot=C:/Users/mio/AppData/Local/Android/Sdk'`、`'-Pflutter.installedNdkVersions=27.0.12077973'`（读 `Sdk/ndk/27.0.12077973/source.properties` 实存版本，等价正常 CLI 注入） | **BUILD SUCCESSFUL 53s** | 已装 NDK 被识别，跳过合成 CMake fallback，无需安装 CMake。日志 `build-pinned-ndk-offline.log` |

JDK21 + `JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1` 各次显式生效；全程 `--offline`，无网络/源码/依赖/全局改动。

### 产物

| 项 | 值 |
| --- | --- |
| 文件 | `artifacts/releases/Jiii-product-debug.apk` |
| SHA256 | `A93033BB7C1A98D822DE1DE5FDA0B6C757BA1F188E2C94FB408F42663377F8E9` |
| 大小 | 215,183,771 字节 |
| source HEAD | `a65d9c1` |

### APK 品牌资源核查（zip 只读）

- `AndroidManifest.xml`（二进制）：`application android:icon=@mipmap/ic_launcher`、`roundIcon=@mipmap/ic_launcher_round`、`label=@string/app_name`；`resources.arsc` 含 `Jiii` 字符串（label 编译值），无 `Mindful`/`mindful` 产品品牌字符串（`mindful` 命中仅 `com.mindful.android` 技术包名/源码版权归属，非残留品牌）。
- 启动器图标：`res/mipmap-anydpi-v26/ic_launcher.xml` + `ic_launcher_round.xml`（adaptive-icon，`adaptive`/`monochrome` 字段在），`ic_launcher_foreground.xml` 为 vector（`vector`/`path` 命中）——Jiii 原始矢量标，正确。
- 无旧 onboarding PNG / 旧 launcher PNG 残留：`assets` 与 `res` 中无 `onboard`/`mindful`/`brand` 命名 PNG；flutter_assets 仅 instagram/snapchat/youtube/facebook/reddit 五个矢量 svg。
- 技术包名 `com.mindful.android`、LICENSE/源码版权归属保留——按任务书不当残留产品品牌。

## 承接 V23（未重跑）

- `flutter test --no-pub test`：120/120 全过（V23 test.log）。
- 定向 analyze：2 个 info 级 `deprecated_member_use`（default_dropdown_tile.dart Radio→RadioGroup，既有告警非本批引入），无 error。

## 改动

无源码/依赖/全局改动。新增 `artifacts/V23-PRODUCT-CANDIDATE/build-pinned-*.log`、`artifacts/releases/Jiii-product-debug.apk` 与本卡。主控未提交 README/STATUS/ACCEPTANCE/R21 任务书与 adbkey 全部保留未动。

## 未完成 / 边界

- 构建经 direct `gradlew assembleDebug --offline` + 显式 NDK provisioning 属性产出（等价 Flutter CLI）；未走 `flutter build` 联网路径。APK 未安装未运行。
- 无设备/AVD/GUI/真实 AI/外网验证；产品验收归主控。
- 遗留：正常 `flutter build`（联网）仍会触发 AGP 自动 provision CMake——这是 Flutter/AGP 默认行为，非缺陷；direct-Gradle 场景需手动传 `flutter.installedNdkVersions`。
