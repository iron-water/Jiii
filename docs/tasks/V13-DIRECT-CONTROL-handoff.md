# V13-DIRECT-CONTROL 独立验证交接卡

- task: V13-DIRECT-CONTROL（非 GUI 直接控制：D1 debug provider + D2 adb 脚本 独立验证）
- status: partial — **D1 六 JUnit 真实执行 6/6 通过；脚本 22/22 离线回归通过；merged manifest debug/release 边界核实；debug APK 构建因环境内存不足两次失败（资源阻塞，非产品失败）**
- 工作树: `C:/Projects/Jiii`（root 主树 main；仅写 ignored `app/build/v13-compile/`、`artifacts/V13-DIRECT/`、本卡；未改产品/协议/依赖/配置/shared/STATUS）
- 核对 HEAD: `27839d7`（D1 修订 `cb76a2e` + D2-R1 `53dfa74` + 主控文档/集成；含我 V12 测试提交 `69c2f2e`）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 / high）
- stoppedWriting=true

## 验证命令与结果（`artifacts/V13-DIRECT/`）

### 1. D1 六 JUnit 真实执行（不是只编译）

先按 D1 卡在主树 `app/build/v13-compile/` 重编（adapted `d1-compile/compile.ps1`，编译 main+debug+test 源）：`compile.ps1` exit 0，仅 deprecation 警告（`compile.log`）。

```powershell
java -cp "<classes;stdlib;junit;hamcrest;org.json(在android.jar前);android.jar;androidx-core.jar>" `
     org.junit.runner.JUnitCore com.mindful.android.supervision.DebugControlProtocolTest
# junit.log: JUnit 4.13.2  OK (6 tests)  exit 0
```

`org.json:20180813` 运行时置于 `android.jar` **之前**，覆盖其 stub——否则 `JSONObject` 抛 RuntimeException。6 项覆盖 UTF-8/null/整数精度、宽松 JSON/重复键、UTF-8 深度/字节上限、原生规则严格解析、feedback null minutes/draft enabled、端点校验拒 secret/未知字段。

### 2. jiii-control 脚本离线回归

```powershell
pwsh -NoProfile -NonInteractive -File scripts\tests\jiii-control.tests.ps1
# script-tests.log: 22 passed, 0 failed  exit 0
```

22 项覆盖设备在线/run-as 门禁、base64 UTF-8/中文 payload、数组形状保真（空/单元素不塌缩）、ArgumentsPath 顶层数组严格拒绝、ok/requestId 类型严格、响应顶层对象/512KiB 上限、ok=false 不回显 message/畸形 JSON 不泄 payload、adb 失败/挂起超时无残留、Serial 换行拒绝。

### 3. merged manifest 边界

`gradlew :app:processDebugMainManifest :app:processReleaseMainManifest` exit 0（`manifest.log`）：
- **debug** `build/app/intermediates/merged_manifest/debug/processDebugMainManifest/AndroidManifest.xml`：含 `DebugControlProvider`，authorities=`com.mindful.android.jiii.debug.debugcontrol`，`exported=true`、`grantUriPermissions=false`、`permission/readPermission/writePermission=android.permission.DUMP`。
- **release** `build/app/intermediates/merged_manifest/release/processReleaseMainManifest/AndroidManifest.xml`：**无** `debugcontrol`/`DebugControlProvider`（仅 `androidx.startup.InitializationProvider`）。release 暴露面未被 debug 代码污染。

### 4. debug APK 构建 —— 阻塞

`verify.ps1 -Task Build`（`flutter build apk --debug --no-pub`）**两次均失败**，exit 1：

- `build.log`、`build-r1.log`：`Unable to start the daemon process` → `Native memory allocation (mmap) failed to map …` `G1 virtual space`；`hs_err_pid51108.log`/`hs_err_pid44988.log`：`页面文件太小，无法完成操作`（DOS errno 1455）、`insufficient memory`。
- 环境诊断：`FreeVirtualMemory` 一度 117MB、pagefile C:8192/D:16384 接近峰值；运行时 `qemu-system-x86_64-headless`（PID 29052，885MB，他任务/他设备）仍在。**不属本任务进程，未杀、未改配置。**
- 判定：**环境内存/commit charge 耗尽的资源阻塞，非产品或脚本失败**。按任务书"不无限资源重试、失败也卡"，停止重试，如实交付。

## 产物

- 新 APK **未产出**（build 阻塞）。旧 `Jiii-AI-entry-debug.apk`/`Jiii-app-picker-debug.apk`/`Jiii-local-context-debug.apk` 均保留未覆盖。
- `artifacts/V13-DIRECT/`：compile.log、junit.log、script-tests.log、manifest.log、build.log、build-r1.log。

## 未验证边界

- **debug APK 未构建**（内存阻塞）；设备 content call、DUMP 拒绝、debuggable 检查、snapshot/apps/saveRules/feedback/commitDraft/setEnabled/aiConfig 真机路径、FGS 启动拒绝/回滚、进程重启、AtomicFile 崩溃一致性均未实测。
- JUnit 6 项为 JVM 级协议/解析测试，不证明 provider 在 Android 进程内被实际调用。
- 脚本 22 项为 fake-adb 离线回归，不证明真实 adb/设备行为。
- R11 设备上 `org.manual→org.manuagle` IME 变形已由 `a0f3ecf` 源码修复（autocorrect/suggestions 关闭）并在 V12 补字符串保真断言，但**实机 IME 复测仍未做**。

## 改动清单（本任务产生）

- `app/build/v13-compile/`：compile.ps1、ResourceSymbols.kt、compile.log、classes/（ignored）
- `artifacts/V13-DIRECT/`：上述日志（ignored）
- `docs/tasks/V13-DIRECT-handoff.md`：本卡
- 测试无修改（无需 fixture 修正）；产品/协议/依赖/配置/shared/STATUS/设备均未动。
