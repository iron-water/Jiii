# S12-RELEASE-COMPILE 交接卡

- taskId: S12-RELEASE-COMPILE
- status: **blocked（release 编译因离线缺 flutter_embedding_release jar 依赖失败，非源码问题；debug 类进入 release 的边界已由源码引用核对，无 release class 产物可列）**
- 执行会话: 本线程（受管执行者，显式 devin/swe-2/high 范围）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 工作树: `C:\Projects\Jiii`（主树）
- 起点 HEAD: `01889245bf18baf0e2707f6bac421ebaee3ec063`（已前进于任务书所载 31d82eb，主控期间又有提交；tracked 源码干净）
- finalHEAD: 本卡提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡读回核对后只读，随后主动回传，之后 idle）
- 证据: `artifacts\S12-RELEASE-COMPILE\compileReleaseKotlin.log`（完整日志 + EXIT=1）

## 任务范围

仅执行一次 `:app:compileReleaseKotlin --offline --max-workers=1 -Pflutter.installedNdkVersions=27.0.12077973`（JDK21），补验证 release AIDL/BuildConfig/Kotlin 兼容 + debug 类不进入 release 边界。不 assemble/R8/签名/产 APK，不设备/ADB/授权/网络 AI/凭据/前端/源码改动，不 clean/rerun/升级依赖/自修。

## 实际执行与失败（真实日志）

```
JAVA_HOME=C:/Program Files/Android/openjdk/jdk-21.0.8
gradlew :app:compileReleaseKotlin --offline --max-workers=1 -Pflutter.installedNdkVersions=27.0.12077973
→ EXIT=1  BUILD FAILED in 2m 33s (100 tasks: 68 executed, 32 up-to-date)
```

失败根因（原日志）：

```
Execution failed for task ':app_links:compileReleaseJavaWithJavac'.
> Could not resolve all files for configuration ':app_links:releaseCompileClasspath'.
   > Failed to transform flutter_embedding_release-1.0.0-deb287481e3ce9468f3434937ced4240a70539ca.jar
      > Could not download ... No cached version available for offline mode
```

- `io.flutter:flutter_embedding_release:1.0.0-deb287…` 的 release 变体 jar **不在 Gradle 离线缓存**（`~/.gradle/.../flutter_embedding_release/1.0.0-deb287…/` 只有目录占位、无 jar 文件）；缓存仅含 `flutter_embedding_debug`。
- 失败点在 `:app_links` 依赖解析阶段，**`:app:compileReleaseKotlin` 自身未执行到 Kotlin 编译**（前置依赖 classpath 解析先败）。
- 这是**离线环境缺依赖**，非源码错误；按任务边界未升级依赖、未联网补缓存、未自修、未再跑。

## release/debug 边界核对（源码级，非 class 产物）

| 核对 | 方法 | 结果 |
|---|---|---|
| release（src/main）引用 debug 类 | `rg "DebugShizukuStatus\|DebugControlProvider\|import …Debug"` in `src/main` | **空**——release 源码不含任何 debug 类引用 |
| debug 类位置 | `src/debug/java` | `DebugShizukuStatus.kt`/`DebugControlProvider.kt` 等仅在 debug sourceSet |
| release class 产物 | 列 `build/.../release` 含 Shizuku 类/不含 Debug 类 | **不可列**——编译在 `:app_links` 依赖解析即失败，未产出 release kotlin classes，不能凭旧产物冒称 |

## 未验证边界

- release AIDL/BuildConfig/Kotlin 兼容性**未验证**（编译未到达该阶段）。
- release class 目录是否含 `ShizukuBridge/ShizukuService/AIDL`、不含 `DebugShizukuStatus/DebugControlProvider`——**无产物可核**，仅源码引用核对（release 无 debug 引用，间接支持边界但不等于 class 产物确认）。
- 缺依赖补齐（联网或换 gradle 缓存源）后主树需重跑一次才能确认 release 编译。

## 保护与副作用

- `docs/MOMENTUM-INTEGRATION-ANALYSIS.md` 他人未跟踪——未 stage、未触。
- tracked 源码零改动；无 build.gradle/依赖/前端/产品改动。
- 未运行：assemble/R8/签名/APK/设备/ADB/授权/网络 AI/凭据/debug 重复测试/clean/--rerun-tasks/依赖升级。
- 无副作用进程/状态残留（Gradle 正常退出，失败在依赖解析）。

## 待主控决策（本任务不执行）

- 缺 `flutter_embedding_release` jar：需联网一次补 Gradle 缓存（`gradlew :app:compileReleaseKotlin` 不带 --offline），或提供该 jar 入缓存；之后重跑本命令即可验证 release 边界。

## 授权原文（回传必备）

"我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。"
