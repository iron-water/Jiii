# R14-DIRECT-LIFECYCLE 交接卡

## 范围与边界
- 纯 ADB + `scripts/jiii-control.ps1` 直控 setEnabled 真实权限/服务生命周期。无 GUI/UIA/monkey、无真实 AI/密钥/联网、无规则修改、无通知/系统权限变更、无 harness/uninstall/clear-data。
- 仅允许 `C:\Projects\Jiii\artifacts\R14-DIRECT-LIFECYCLE\` + 本卡（**绝对主树路径，本次正确落在 C:/Projects/Jiii**）。
- 未授/改任何系统权限；未为通过添加白名单/启动 UI。

## 环境
- 工作树根：`C:\Projects\Jiii`（**主树**）。开工 HEAD `51b9372ad27d711e8dfe18f32b45c6ec13e9cb76`，收尾 HEAD `5e92d394f656da5ee2cd4f1b25f7436b07fca887`（HEAD 在本任务期间由其他线程推进；本任务未改源码/STATUS）。
- 设备 `emulator-5586` / AVD `JiiiIntegrationOnly`，`-no-snapshot-load -gpu swiftshader_indirect`，boot_completed=1，emu avd name 核对一致。**结束后 `emu kill`，AVD 定义保留**。
- 模型 devin/swe-2（免费）。

## 已装包核实（R13 复用，未重装）
- `pm path` → `/data/app/…/base.apk`，pull 后 SHA256 `E2D529BFC2F3E62B032BD4246CD3D2579D25E5670CBA45F7F92C067F340F1EEE` 与 R13 候选一致；versionCode=120 versionName=1.2.0，lastUpdateTime `2026-10-15 11:58:24`（=R13 install）。pull 副本已删，不重复安装。

## 基线备份（setEnabled true 前）
- run-as 备份：`backup-ai_policy_config.json`（model=fixture-model，R13 遗留测试值，无密钥）、`backup-supervision.xml`、`backup-UniquePrefs.xml`。
- appops：`GET_USAGE_STATS: allow`、`BIND_ACCESSIBILITY_SERVICE: allow`（`appops.txt`）。
- snapshot 基线：`enabled=false`、`serviceRunning=false`、2 停用 fixture（`r13-fixture-001` `R13"引号" 空 格`、`42597e00-…` `R13 AI 建议停用`），`usageAccess=true`、`notificationsAllowed=true`（`snapshot-pre.txt`）。

## 结果（passed / notRun）

| # | 步骤 | 结果 | 证据 |
|---|---|---|---|
| 1 | snapshot 基线 | **passed** enabled=false/serviceRunning=false | `snapshot-pre.txt` |
| 2 | setEnabled true | **passed** ok/`enabled=true`；`serviceRunning` 初值 false 后转 true | `setEnabled-true.txt` |
| 3 | 稳定复核（≤10s×5 轮询） | **passed** 5/5 `serviceRunning=true` | snapshot 轮询（inline） |
| 4 | dumpsys 服务真实态 | **passed** `SupervisionService` `isForeground=true` `foregroundId=78140` `startForegroundCount=1`，FGS 通知 channel `jiii_supervision_service`（ONGOING\|NO_CLEAR\|FOREGROUND_SERVICE），进程 PID 3139 | `dumpsys-services-on.txt` `ps-on.txt` |
| 5 | setEnabled false | **passed** ok/`enabled=false`，observations 记 `serviceStarted`+`service_disabled` | `setEnabled-false.txt` |
| 6 | dumpsys off | **passed** 无 SupervisionService / isForeground | `dumpsys-services-off.txt` |
| 7 | force-stop + 进程重启 snapshot | **passed** 2 规则全字段+ruleVersion+observations+feedback 保留，enabled=false/serviceRunning=false，AI 配置 `fixture-model` 不丢 | `snapshot-post-forcestop.txt` |
| 8 | OS 重启级持久化 | **notRun** | 仅进程重启，非 OS reboot |

## 关键发现
- `setEnabled true` 响应内 `serviceRunning` 初始为 `false`（同步置 enabled 后服务异步启动）；≤10s 轮询稳定转 `true`，dumpsys 证实真实前台服务（非仅标志位翻转）。
- OS 后台 FGS 拒绝路径未触发（本机 usage+notification 已允许）；该路径若被 OS 拒绝会按契约回滚 enabled——本设备未走到，标 notRun 范畴内。
- 进程重启（force-stop）为**进程级**持久化证据，未声明 OS 重启持久化。

## 副作用 / 恢复
- 设备：supervision `enabled=false`、`serviceRunning=false`，2 停用 fixture 保留；observations 增 3 条生命周期事件（serviceStarted/foreground_unknown/service_disabled）。
- `ai_policy_config.json` 仍 `fixture-model`（测试值）。
- `emulator-5586` 已 `emu kill`，AVD `JiiiIntegrationOnly` 保留；`emulator-5554` 全程未触。

## 未完成 / notVerified
- OS 重启持久化、OS FGS 拒绝回滚路径、真机。
- 协议直控层证据，非整机产品验收。

stoppedWriting=true
