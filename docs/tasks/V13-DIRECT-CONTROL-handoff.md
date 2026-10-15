# V13-DIRECT-CONTROL 独立验证交接卡（R1）

- task: V13-DIRECT-CONTROL（非 GUI 直接控制：D1 debug provider + D2 adb 脚本 独立验证；R1 受限资源构建重试）
- status: completed — **D1 六 JUnit 6/6、脚本 22/22、merged manifest 边界核实均通过；APK 构建 R1 受限低内存重试成功**
- 工作树: `C:/Projects/Jiii`（root 主树 main；仅写 ignored `app/build/v13-compile/`、`artifacts/V13-DIRECT/`、本卡；未改产品/协议/依赖/配置/shared/STATUS）
- 核对 HEAD: `27839d7`（D1 修订 `cb76a2e` + D2-R1 `53dfa74`）；期间主控文档前进 `9ce85bf`/`7fd7e45`，app 源码不变
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 / high）
- stoppedWriting=true

## 验证命令与结果（`artifacts/V13-DIRECT/`）

### 1. D1 六 JUnit 真实执行

主树 `app/build/v13-compile/` 重编 main+debug+test（adapted `d1-compile/compile.ps1`），exit 0 仅 deprecation 警告（`compile.log`）。

```powershell
java -cp "<classes;stdlib;junit;hamcrest;org.json(在android.jar前);android.jar;androidx-core.jar>" `
     org.junit.runner.JUnitCore com.mindful.android.supervision.DebugControlProtocolTest
# junit.log: OK (6 tests)  exit 0
```

`org.json:20180813` 运行时置于 `android.jar` **之前**覆盖 stub。6 项覆盖 UTF-8/null/整数精度、宽松 JSON/重复键、UTF-8 深度/字节上限、原生规则严格解析、feedback null minutes/draft enabled、端点校验拒 secret/未知字段。

### 2. jiii-control 脚本离线回归

```powershell
pwsh -NoProfile -NonInteractive -File scripts\tests\jiii-control.tests.ps1
# script-tests.log: 22 passed, 0 failed  exit 0
```

覆盖设备在线/run-as 门禁、base64 UTF-8/中文 payload、数组形状保真、ArgumentsPath 顶层数组拒绝、ok/requestId 类型严格、512KiB 上限、不泄 payload、adb 失败/挂起超时无残留、Serial 换行拒绝。

### 3. merged manifest 边界

`gradlew :app:processDebugMainManifest :app:processReleaseMainManifest` exit 0（`manifest.log`）：
- **debug**：含 `DebugControlProvider`，authorities=`com.mindful.android.jiii.debug.debugcontrol`，`exported=true`、`grantUriPermissions=false`、`permission/readPermission/writePermission=android.permission.DUMP`。
- **release**：**无** `debugcontrol`/`DebugControlProvider`，仅 `androidx.startup.InitializationProvider`。release 暴露面未污染。

### 4. debug APK 构建（资源受限路径，如实记录）

- `build.log` / `build-r1.log`（前两轮，`verify.ps1 -Task Build`）：Gradle daemon 启动失败，`Native memory allocation failed` + `页面文件太小`（errno 1455），环境 commit charge 耗尽（FreeVirt 曾 117MB，pagefile 近峰值；他任务 qemu-headless PID 29052 未动）。资源阻塞非产品失败。
- `build-r2.log`（`GRADLE_OPTS=-Dorg.gradle.jvmargs=...`）：daemon 命令行实际**只有 `-Xms64m`**，`-Xmx384m`/MaxMetaspace/SerialGC/ActiveProcessorCount 整串未生效（Gradle 对 `-D` 值空格截断），daemon disappeared；属参数未完整生效，非"384m 生效仍崩"。
- `build-r3.log`（`JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1`）：**日志显式 `Picked up JAVA_TOOL_OPTIONS: <完整串>`**，daemon 与构建 JVM 均应用完整低内存参数；assembleDebug 95.6s √ Built，exit 0。此时 FreeVirt 已回升至 ~2037MB。**真实低内存参数完整生效**；但不区分"低内存本身够用"与"资源同时释放"的贡献。

## 产物

| 项 | 值 |
|---|---|
| 文件 | `artifacts/releases/Jiii-direct-control-debug.apk` |
| SHA256 | `E2D529BFC2F3E62B032BD4246CD3D2579D25E5670CBA45F7F92C067F340F1EEE` |
| 大小 | 215,186,094 字节 |
| 构建输入 | app 源码 @ `27839d7`（构建时 HEAD `7fd7e45` 仅文档差异） |
| 构建命令 | `flutter build apk --debug --no-pub` + `JAVA_TOOL_OPTIONS`（进程级，未改 gradle.properties/全局） |
| 旧包 | 各既有 release 保留未覆盖 |

## 进程/资源状态（已知范围）

- 两次失败时 `qemu-system-x86_64-headless`（PID 29052，885MB）运行中、非本任务、未杀；`build-r3` 时该进程已不在（他任务自行停止），FreeVirt 回升。
- 未改 pagefile/系统配置/全局 gradle.properties；未请求付费。

## 未验证边界

- 设备 content call、DUMP 拒绝、debuggable 检查、各命令真机路径、FGS 启动拒绝/回滚、进程重启、AtomicFile 崩溃一致性均未实测。
- JUnit/JVM 与 fake-adb 不证明 Android 进程内实际调用或真实设备行为。
- APK 仅构建成功+hash，未安装未运行。
- R11 `org.manual→org.manuagle` IME 变形已由 `a0f3ecf` 源码修复，实机 IME 复测未做。

## 改动清单（本任务产生）

- `app/build/v13-compile/`：compile.ps1、ResourceSymbols.kt、compile.log、classes/（ignored）
- `artifacts/V13-DIRECT/`：compile.log、junit.log、script-tests.log、manifest.log、build.log、build-r1.log、build-r2.log、build-r3.log（ignored）
- `docs/tasks/V13-DIRECT-CONTROL-handoff.md`：本卡
- 测试无修改；产品/协议/依赖/配置/shared/STATUS/设备均未动。
