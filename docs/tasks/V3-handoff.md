# V3-INTEGRATION M2b 整合验证交接

- task: V3-INTEGRATION
- status: completed（主控树静态/单元/整包验证通过；非设备运行验收）
- 实际 HEAD（源码输入）: `8c8bfd49d9f276d6baedf176de628f1cdd40c5d3`（C:/Projects/Jiii main，N3+U3 已合并候选）
- 本会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- 输出范围: `artifacts/V3/**`、`artifacts/releases/Jiii-M2b-debug.apk`、本卡。未改产品源码、Gradle/持久配置、页面文件，未提交、未操作设备、未停止非归属进程。
- stoppedWriting=true

## 实际命令与结果（按执行顺序）

| 步骤 | 命令要点 | 结果 |
|---|---|---|
| 依赖 | `flutter pub get --offline`（JAVA_HOME=JDK21，Flutter 3.47.7） | exit 0，Got dependencies |
| 分析 | `flutter analyze --no-pub lib/features/supervision test/features/supervision` | exit 0，No issues found（68.8s） |
| Flutter 测试 | `flutter test --no-pub test/features/supervision test/onboarding` | exit 0，**20 项全过**（监督 18 + 引导 2，5s） |
| 原生测试 | `gradlew :app:testDebugUnitTest --max-workers=1 --no-daemon -I artifacts\V3\lowmem.init.gradle` | exit 0，BUILD SUCCESSFUL 2m37s，**38/38**（4+4+11+11+8，XML 在 artifacts/V3/TEST-*.xml） |
| 整包构建 | `flutter build apk --debug --no-pub` | 第一次 daemon 34468 原生 OOM 崩溃（exit 1）；资源恢复后**一次调整重试 exit 0**（assembleDebug 73.4s） |

低资源参数（命令级，无持久配置改动）：`GRADLE_OPTS=-Xmx512m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -XX:CICompilerCount=2 -XX:MaxMetaspaceSize=256m -XX:ActiveProcessorCount=2`；init 脚本 `lowmem.init.gradle` 限 Test 子 JVM `maxParallelForks=1, heap 128–256m, SerialGC+TieredStopAtLevel=1`。

## 失败与重试（保留证据）

- 首次 `flutter build apk`：Gradle daemon（PID 34468）在 666s 时 C2 CompilerThread0 native malloc 失败退出 1，即"daemon disappeared"。崩溃日志 `app/android/hs_err_pid34468.log`（609KB）保留原位，摘要：insufficient memory / out of physical RAM or swap。归类为**资源失败**，非编译/断言错误。
- 失败后系统余量实测回升至 FreePhys ≈ 8.2 GiB / FreeVirt ≈ 10.5 GiB，按"有依据一次调整重试"以相同低资源参数重跑即通过。无第二次重试，未删测试。
- 开始执行时余量偏低（约 1.2 GiB phys / 0.55 GiB virt）；Flutter 测试与分析完成后资源恢复。

## 产物

- APK: `artifacts/releases/Jiii-M2b-debug.apk`，202273857 字节，SHA256 `C48EB7E4549F6C2CE649B465C9E386DEC57BFDB799BF5B14DB7A70F005D0C909`。未覆盖 M1/M2a 包。
- 日志: `artifacts/V3/analyze.log`、`flutter-test.log`、`native-test.log`、`build.log`（首败）、`build-retry.log`（成功）、`TEST-*.xml`×5、`lowmem.init.gradle`。

## 未验证边界

- 未操作设备/模拟器；不证明 service 采样、UsageEvents、Power/keyguard 回调、持久化落盘、杀进程后无停止记录等真实行为。
- 整合为静态+单测级：协议字段对应已在 V3-PRE 审查通过，本任务不重复代码审查。
- 通过 ≠ M2b 产品运行验收；设备时间线验收需另行派发（主控已规划）。
