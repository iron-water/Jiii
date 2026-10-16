# S4-SHIZUKU-NATIVE-VERIFY 交接卡

- taskId: S4-SHIZUKU-NATIVE-VERIFY
- status: completed（原生编译验证全部通过；无设备/ADB/安装/权限/用户数据/AI端点）
- 执行会话: 本线程（显式 devin/swe-2 范围，普通构建未调用外部 AI/模型 API）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- source（冻结源码起点/测试基准 HEAD）: `50b6e26d2cc1036184ba3835675280c3650af242`
- 验证期间 HEAD 变化: 主控在跑测时推进 `23ff4b576b5f445f782338e85fa3d678ae84c9fe`（仅 `docs/STATUS.md` +2 行文档，无源码变更）；编译/测试基于 `50b6e26` 源码态。
- finalHEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡提交读回后只读核对与主动回传）

## 范围与约束核对

- 只执行原生验证；未改产品/依赖/前端/导航/原型/UI 测试。
- 未 stage 任何他人路径；仅新增 `docs/tasks/S4-SHIZUKU-NATIVE-VERIFY-handoff.md`（本卡）+ ignored `artifacts/S4-SHIZUKU-NATIVE-VERIFY/**`。
- 起点 HEAD=`50b6e26` 实采一致、工作树 clean，无他人源变更，无冻结冲突。
- 依赖 13.1.5：缓存已在位，`testDebugUnitTest` 复用缓存无新增下载异常（无依赖解析失败）。
- JDK21=`C:/Program Files/Android/openjdk/jdk-21.0.8`、SDK=`C:/Users/mio/AppData/Local/Android/Sdk`、`local.properties` 固定 NDK/Flutter；`gradle.properties` 单进程/2worker 既有配置未改。

## 实际执行

1. `:app:testDebugUnitTest`（`artifacts/S4-SHIZUKU-NATIVE-VERIFY/testDebugUnitTest.log`）
   - **BUILD SUCCESSFUL in 4m 8s**，`GRADLE_EXIT=0`，160 actionable / 22 executed。
   - `compileDebugAidl`、`generateDebugBuildConfig`、`compileDebugKotlin`、`compileDebugUnitTestKotlin` 全部真实执行通过 → **AIDL 与 BuildConfig 编译验证通过**。
   - 仅常规 deprecation/可见性 warning（含既有 Mindful 项 + `ShizukuPolicy` data class copy-visibility 提示，非错误）。
   - 结果 XML（`app/build/app/test-results/testDebugUnitTest`）实测：
     **20 套件 / tests=169 / failures=0 / errors=0 / skipped=0**。
     含新增 `ShizukuPolicyTest`/`ShizukuOperationGateTest`/`ShizukuServiceAdmissionTest`（S1 的 25 项）+ 既有 144 项，与"144+25"预期一致。

2. `:app:processReleaseManifest`（`artifacts/S4-SHIZUKU-NATIVE-VERIFY/processReleaseManifest.log`）
   - **BUILD SUCCESSFUL in 16s**，`GRADLE_EXIT=0`。仅为真实生成 release merged manifest 所需，**不产 APK、不 R8/签名**。
   - 注意：首读的 `release/processReleaseMainManifest` 是历史残留（01:38），不含 Shizuku；本任务触发重新生成（06:47）后方为当前源码真实产物。

## mergedManifest 核对（debug + release 均真实生成态）

| 项 | debug (`merged_manifests/debug/processDebugManifest`) | release (`merged_manifest/release/processReleaseMainManifest`) |
|---|---|---|
| 官方 provider | `rikka.shizuku.ShizukuProvider` 存在 | 存在 |
| authority | `com.mindful.android.jiii.debug.shizuku`（applicationId 占位正确展开） | `com.mindful.android.shizuku` |
| 权限保护 | `android.permission.INTERACT_ACROSS_USERS_FULL` | 同 |
| enabled/exported/multiprocess | true / true / **false**（无独立 android:process，即无另进程） | 同 |
| `<queries>` | `<package android:name="moe.shizuku.privileged.api" />`（manager 可见性，符合"只加包名、不全包查询"） | 同（另保留 GET_CONTENT intent query） |
| uses-permission | `moe.shizuku.manager.permission.API_V23` + `moe.shizuku.client.V3_SUPPORT` meta | 同 |

## 实际依赖解析

- `dev.rikka.shizuku:api:13.1.5`、`provider:13.1.5` 按 `app/android/app/build.gradle` L107-108 声明解析成功；build 过程无 dependency resolution failure。
- `aidl true` / `buildConfig true` 生效（`build.gradle` L97-98）。
- 未升版/未改仓库/未改全局网络。

## NOT RUN / 未验证

- release AIDL/Kotlin 编译未单独跑（release 仅 manifest；`compileReleaseKotlin`/`R8/minify` 未执行，R8 保留 `ShizukuPermissionService` 构造器的真实生效未验证）。
- ADB/设备/AVD/安装/真实 Shizuku 或 Sui 授权/实际权限修改/任何副作用。
- 用户数据、凭据、云 AI 端点、模型试跑均未触。
- Flutter 全量 test/analyze 未跑（任务限定原生 `:app:testDebugUnitTest`）。
- `integration_test` 提示需 NDK 28.2 与项目固定 `27.0.12077973` 不一致——为既有 warning、未变更，不影响本次编译（记录为观察项，非本任务修复范围）。

## 临时状态与恢复

- 验证仅新增本卡 + ignored 证据目录 `artifacts/S4-SHIZUKU-NATIVE-VERIFY/`（run-test.ps1 / run-relmanifest.ps1 / count-tests.ps1 / check-manifest.ps1 / testDebugUnitTest.log / processReleaseManifest.log）。
- 无设备/权限/服务/凭据改动，无 push/历史改写/删树。
- 工作树在验证期间保持 clean（HEAD 由主控文档提交推进，非本任务）。
