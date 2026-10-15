# R15-DIRECT-REBOOT 交接卡

## 范围与边界
- 独立补 R14 未验的 **OS reboot 持久化**。纯 ADB + `jiii-control.ps1`，无 GUI/UIA、无安装、无清数据、无权限/规则/config 变更。仅 `JiiiIntegrationOnly`/`5586` 原包，不碰他设备。
- 仅允许 `C:\Projects\Jiii\artifacts\R15-DIRECT-REBOOT\` + 本卡（**主树绝对路径**）。
- 本轮不测 `enabled=true` boot 恢复。

## 环境
- 工作树根 `C:\Projects\Jiii`（主树）。开工/收尾（交接时）HEAD `fdef7a4ddab0f349bed83271044f263fc36f346d`；**本更正时实际 HEAD `625f70a0ffdd0d665a336a5a613cee80f2372b0c`**（他线程推进，本卡仅文字更正未改源码）。
- 设备 `emulator-5586` / `JiiiIntegrationOnly`，`-no-snapshot-load -gpu swiftshader_indirect`，emu avd name 核对一致。**结束 `emu kill`，AVD 定义保留**。
- 模型 devin/swe-2（免费）。

## 重启证明（区分 force-stop）
- `adb -s emulator-5586 reboot`（EXIT=0），等 `boot_completed` 上限 120s，实际 ~30s 完成。
- **boot_id 变化**：pre `d4728359-3019-4961-8f3d-7527a2ef6ed7` → post `b341bf5e-7c66-487e-857b-e6470533e7c9`（`boot-pre.txt`/`boot-post.txt`）。
- **uptime 重置**：pre `62.23s` → post `44.61s`。证明真实 guest OS 重启，非进程重启。

## 基线（reboot 前）
- snapshot：`enabled=false`、`serviceRunning=false`、2 停用 fixture 全字段（`r13-fixture-001` `R13"引号" 空 格`、`42597e00-…` `R13 AI 建议停用`）、ruleVersion `4ec2ee17…`/`d01041c8…`、3 observations（R14 `serviceStarted`/`foreground_unknown`/`service_disabled`）、`usageAccess=true`、`notificationsAllowed=true`（`snapshot-pre.txt`）。
- AI 配置 `aiConfig.get`：`model=fixture-model`（`aiconfig-pre.txt`）。
- run-as 备份：`backup-ai_policy_config.json`/`backup-supervision.xml`/`backup-UniquePrefs.xml`。

## 结果（passed / notRun）

| # | 步骤 | 结果 | 证据 |
|---|---|---|---|
| 1 | snapshot 基线 + config | **passed** enabled=false/svc=false/全字段 | `snapshot-pre.txt` `aiconfig-pre.txt` |
| 2 | adb reboot + boot_completed | **passed** ~30s 内完成 | `devices-midboot.txt` |
| 3 | boot_id/uptime 变化 | **passed** 真实 OS 重启证据 | `boot-pre/post.txt` |
| 4 | snapshot 重启后 | **passed** 规则全字段+ruleVersion+observations 序列+feedback 原样保留，enabled=false/serviceRunning=false | `snapshot-post.txt` |
| 5 | AI 配置 reboot 后持久化 | **notVerified** | 仅有 pre 备份 `backup-ai_policy_config.json` 与 pre `aiconfig-pre.txt`；**无 reboot 后 config 原始输出** |
| 6 | enabled=true boot 恢复 | **notRun** | 按边界不测 |

## 关键发现
- reboot 后 snapshot 与 pre **逐字段一致**：ruleVersion UUID 未重新分配、observations 原始序列保留、无系统 boot 自动追加观察（本次 `enabled=false`，符合预期）。
- provider 在 boot 完成后即可被 content call 唤起（进程级拉起，非服务常驻）。
- **更正**：原卡误以 `backup-ai_policy_config.json`（reboot 前备份）断言“AI 配置重启后保留”。现存命令记录中无 reboot 后 config 读取输出（目录无 post `aiConfig.get`/run-as config），该项降级 **notVerified**，不重启设备补证。

## 副作用 / 恢复
- 设备：`enabled=false`、`serviceRunning=false`，2 停用 fixture + observations 保留；`ai_policy_config.json` 仍 `fixture-model`。
- `emulator-5586` 已 `emu kill`，AVD `JiiiIntegrationOnly` 保留；`emulator-5554` 全程未触。

## 未完成 / notVerified
- `enabled=true` 时 boot 自动恢复监督服务路径（明确未测）。
- **AI 配置 reboot 后持久化 notVerified**（缺 post config 原始证据，仅 pre 备份）。
- 真机、OS 重启后长时间运行。

stoppedWriting=true
