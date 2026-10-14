# V1d 构建与原生单元测试交接

- task: V1d-v1
- 执行 worktree: `C:\Projects\Jiii`（受管执行会话）
- 构建输入提交: `ca8bc071330933e1ee1e42ec899becc45d30abc1`
- 完成时 HEAD: `ab5564dd153e08ff25448d2c3c91f911e1cc04ec`
- 实现源码未修改。完成时唯一 tracked 变更是主控提交 `build: run native tests with explicit JDK proxy and Android working directory`，提供 `NativeTest` 入口。

## 结果

- `pwsh -NoProfile -File .\scripts\verify.ps1 -Task Build`: 成功，Flutter `assembleDebug` 用时 205.3 秒。
- Build 使用 Android Studio JBR Java 21。Gradle daemon 参数包含 `-Xms256m -Xmx1536m -XX:HeapBaseMinAddress=8g -XX:MaxMetaspaceSize=512m -XX:ActiveProcessorCount=2 -XX:CICompilerCount=2`。
- APK: `artifacts/releases/Jiii-M1-debug.apk`，从 Build 输出复制，未重建。
- SHA256: `B9E9EAC8FCBA6AC27A55A3FA0452C17E4ACF80A0DB644359E8B8952E889E3167`。校验值在 `artifacts/releases/SHA256.txt`。
- `pwsh -NoProfile -File .\scripts\verify.ps1 -Task NativeTest`: 成功，Gradle `:app:testDebugUnitTest`，BUILD SUCCESSFUL，143 actionable tasks（15 executed，128 up-to-date），用时 1m 54s。
- 曾有两次无效直接调用：第一次从 repo root 启动 wrapper，Gradle 找不到构建；第二次从 `app/android` 手工调用时继承 Java 8，Gradle 提示 `:gradle` 至少需要 Java 11。这两次均非测试断言结果；随后通过主控新增且显式设置 JDK 21、工作目录及代理的 `NativeTest` 成功完成。日志分别保留。

## 证据与边界

- 日志：`artifacts/V1d/verify-build.log`、`artifacts/V1d/unit-tests.log`、`artifacts/V1d/unit-tests-corrected.log`、`artifacts/V1d/unit-tests-native-task.log`。
- Gradle daemon 线程快照：`artifacts/V1d/daemon-36508-thread-dump.txt`（只读采集）。
- 未运行模拟器/设备测试；不代表 UI、安装升级、账户或真实设备验收。
- Build 输出包含 Flutter 对 Gradle 8.14.2、AGP 8.11.1、Kotlin 2.2.20 的后续升级提示；NativeTest 有 Kotlin DSL 版本兼容警告及 Gradle 9 弃用提示。
- 未提交执行会话新增内容；主控既有提交 `ab5564d` 保持原状。
- stoppedWriting=true
