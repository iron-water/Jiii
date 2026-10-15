# R7-ISOLATED 隔离设备集成验收交接卡

- task: R7-ISOLATED（新建专用 `JiiiIntegrationOnly` AVD / emulator-5586，经 `verify-native-bridge.ps1` 跑真实 AI native fixture）
- status: completed — **安全门禁通过、真实 fixture 3/3 通过、卸载副作用仅落在隔离 AVD、产品设备未触碰**
- 工作树: `C:/Projects/Jiii`（root；仅写 `artifacts/R7-ISOLATED/`、本卡、新建 `~/.android/avd/JiiiIntegrationOnly.{ini,avd}`；未提交）
- 验证 HEAD: `cd4c07a26347c77176a17b80975c30cecdd56016`（docs: deliver verified permission-free AI configuration candidate）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- stoppedWriting=true

## AVD 准备（本机 SDK，无下载/付费/登录）

- 镜像：`system-images/android-36/google_apis/x86_64`（已在 SDK 内，`system.img` 存在）。
- 环境无 `cmdline-tools/avdmanager` → 手工复制 `wakeup_36` 的 `config.ini`（google_apis/android-36/x86_64/4GB RAM/6.4GB data/swiftshader）+ 写 `JiiiIntegrationOnly.ini` 注册；`emulator -list-avds` 确认新增。
- 既有 AVD：`wakeup_28`、`wakeup_36`（=JiiiM1，本次全程未启动、未触碰）；`emulator-5584` 不存在于 adb。
- 端口 5586 空闲；无同名 AVD；无用户数据可覆盖。

## 启动

`emulator -avd JiiiIntegrationOnly -port 5586 -no-window -no-snapshot -no-audio -gpu swiftshader_indirect`（headless、禁 auto-wipe/快照）。`sys.boot_completed=1` 后 `adb devices` = `emulator-5586 device`；`adb -s emulator-5586 emu avd name` 精确返回 `JiiiIntegrationOnly`（`artifacts/R7-ISOLATED/pre.txt`）。

## 安全门禁（runner 实测通过）

`pwsh -File scripts/verify-native-bridge.ps1 -Serial emulator-5586 -TestTarget integration_test/ai_policy_native_test.dart`（runner 内置 `ValidateSet` 只接受该 fixture）。日志：`gate passed (serial=emulator-5586, avd=JiiiIntegrationOnly, no Jiii packages)` —— serial 精确、AVD 名精确、`pm list packages` 无 `com.mindful.android`/`com.mindful.android.jiii.debug` 三项全部满足后才调 flutter。

## 真实运行结果（`artifacts/R7-ISOLATED/runner.log`，exit 0）

| 用例 | 结果 |
|---|---|
| preview and cancel never write rules | PASS |
| controller.confirmDraft writes disabled fixture via native | PASS |
| direct native retry is idempotent and stale CAS rejects | PASS |

`flutter test` 内 3/3 `All tests passed!`，`assembleDebug` 167.4s 在隔离 AVD 内构建安装。fake transport + 真实 controller/MethodChannel，**无真实 AI 端点请求**。

## 副作用核验（`artifacts/R7-ISOLATED/post.txt`）

- tearDownAll 自动 `adb uninstall` 了 harness 包——实测 `pm list packages` 无 mindful、`run-as com.mindful.android.jiii.debug` = `unknown package`，**卸载副作用只发生在 JiiiIntegrationOnly**，符合 runner 设计目标。
- emulator-5584（JiiiM1）全程未出现、未启动、未被命令触碰；无其他设备写入。

## 收尾恢复

- `adb -s emulator-5586 emu kill` → `OK: killing emulator`，`adb devices` 空；qemu 进程退出（残留 `emulator` 宿主进程 37716 为启动壳，非本任务 AVD 实例，未强杀）。
- AVD 定义文件 `~/.android/avd/JiiiIntegrationOnly.{ini,avd}` **保留未删**（后续轮可直接复用，符合"可停止自己 AVD 但不删除"）。
- 未改产品/脚本/共享文件、未提交 git、未读/改根 `adbkey`、未改权限/全局配置/时钟、未杀无关进程。

## 未验证边界

- 仅验证 fixture 级 native bridge；**模型替身 ≠ 真实 AI 提供商验收**，无 TLS/真实端点。
- 未重复 48 Flutter / 72 native 单测、未做产品 build、未安装到产品 AVD、未验证真实用户权限流。
- harness tearDown 卸载行为本身仍存在——本次通过隔离 AVD 把副作用圈在测试镜像内；在含数据设备上跑仍会被清（README/R4-SAFE-RUNNER 已明示）。
