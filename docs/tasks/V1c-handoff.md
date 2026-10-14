# V1c Android 构建与原生单元测试交接

## 执行范围与 HEAD

- 仓库：`C:\Projects\Jiii`，分支 `main`。
- 派单预期 HEAD：`f827d0aff1667f8a3b36cf73499360c6070bc688`；执行时 HEAD 与其一致。
- 验证结束 HEAD：`54c30960ffface36dc802339426ed44acd5e1161`。构建期间主控提交 `54c3096`，只修改 `docs/STATUS.md`；本执行会话未提交。
- 本任务没有修改 tracked 产品源码。执行期间出现 `app/android/.kotlin/` untracked 目录，保留现场并报告；本任务未修改或删除它。
- `app/android/gradle.properties` 的资源限制是本任务开始前已提交配置，本任务没有修改。

## Build 结果

- 命令：`pwsh -NoProfile -File .\scripts\verify.ps1 -Task Build`
- 代理：验证脚本将现有、无凭据的 `HTTP(S)_PROXY` 转为本次 Java Gradle 进程代理参数。
- 退出码：1。运行约 670.7 秒后 Gradle daemon PID 34468 崩溃；Flutter 报 `Gradle build daemon disappeared unexpectedly`。
- Gradle 日志确认生效参数：`-Xmx1536m`、`-XX:MaxMetaspaceSize=512m`、`-XX:ActiveProcessorCount=2`、`-XX:CICompilerCount=2`。Build-Tools 35、Android Platforms 31/34/36、NDK 27.0.12077973 安装成功；构建进入 Android 资源/Dex 阶段。
- 首个真实失败：JVM native memory allocation 失败，尝试分配 1,434,592 字节，`Chunk::new`，当前线程 `C2 CompilerThread0`，R8 `com.android.tools.r8.internal.U60`。hs_err 显示 RSS 约 2.28 GB、当时约 1.08 GB 物理内存空闲，heap 为 1.5 GiB。JVM 诊断指出 Unscaled Compressed Oops heap 位于前 4 GB 地址空间，建议设置 `-XX:HeapBaseMinAddress` 将 heap 放到 4 GB 以上；没有源码编译错误报告。
- 崩溃原件保留在 `app/android/hs_err_pid34468.log`；副本在 `artifacts/V1c/hs_err_pid34468.log`。
- 未生成 APK，因此没有 APK 路径或 SHA256。
- 完整 build 输出：`artifacts/V1c/verify-build.log`。

## 原生单元测试与其他范围

- 派单条件是 APK Build 成功后执行 `app/android/gradlew.bat :app:testDebugUnitTest`。Build 未成功，因此原生 11 项单元测试未运行，Gradle 结果未验证。
- 未运行完整 Flutter 测试、APK 安装或设备/真机验收。
- daemon PID 34468 崩溃并退出；没有残留本任务 Flutter/Gradle 调用。未停止或清理未知进程。

## 回传

- eventId：`V1c-v1`
- 源执行 threadId：`01a139a2-d6df-7a71-b933-4c74a4645014`
- 主控 threadId：`01a13916-2d49-7073-9078-6fd144498681`
- 最终 HEAD：`54c30960ffface36dc802339426ed44acd5e1161`
- 日志目录：`artifacts/V1c/`
- 本任务未提交 main。

stoppedWriting=true
