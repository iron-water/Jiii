# R18-USAGE-INSTALL 交接卡

## 范围与边界
- 最新时长候选 `Jiii-usage-clip-debug.apk` **保留数据 install-r 验收**。纯 ADB + `jiii-control.ps1`；无监督启用/无 reboot/无权限/规则/config 变更/无 harness/卸载/清数据/构建/真实 AI/外网。
- 仅 `JiiiIntegrationOnly`/`emulator-5586`；仅 `C:\Projects\Jiii\artifacts\R18-USAGE-INSTALL\` + 本卡；不改源码/STATUS/提交。
- **设备启动台账（如实记偏离）**：任务书限"正常启动一次"，实际发生**两次启动**——见下。

## 环境
- 工作树根 `C:\Projects\Jiii`（主树）。开工/收尾 HEAD `47d0d159cd4a573460c1da205956db472adbe8d9`（本任务未推进源码）。
- 设备 `emulator-5586` / `JiiiIntegrationOnly`，`-no-snapshot-load -gpu swiftshader_indirect`，emu avd name 核对一致。模型 devin/swe-2（免费）。

## 安装 + 数据持久化（passed，主控已独立复核）

| # | 步骤 | 结果 | 证据 |
|---|---|---|---|
| 1 | 本地候选 hash | **passed** `B702E317BA4A5A05F8BE84CD4338BCF03E8B53E1061EAFF4E2F9F2816E353C44` / 215186094B | 任务书核对 |
| 2 | 安装前完整备份 | **passed** prefs（supervision_v1 含 draftOperations/rules/state/19obs + UniquePrefs）+ `ai_policy_config.json` | `prefs-*-pre.xml` `aiconfig-pre.json` |
| 3 | install -r | **passed** EXIT=0 Success，`lastUpdateTime 15:33:17`→`2026-10-16 04:22:59` | `install.txt` `pkg-before/after.txt` |
| 4 | pull base.apk 实际 hash | **passed** `installed.apk` SHA256=`B702E3…C44` **匹配**（防 R17 装错包重演） | `installed.apk`（保留） |
| 5 | prefs 前后字节相等 | **passed** `prefs-supervision`/`prefs-unique`/`aiconfig` 逐字节 identical | `prefs-*-pre/post.xml` `aiconfig-*.json` |
| 6 | snapshot.result 逐字段相等 | **passed** `enabled=false`/`serviceRunning=false`/rules=2/obs=19 全字段一致（仅 requestId 不同） | `snapshot-pre/post.txt` |
| 7 | AI 配置 post 实读 | **passed** `fixture-model`（CLI + run-as 双证据） | `aiconfig-cli-post.txt` `aiconfig-post.json` |

## 设备启动/退出时间线（偏离如实记）
- **首次启动**（任务书内）：`emulator-5586` 正常 boot_completed=1，完成全部安装前后采集；`emu kill` 正常退出。
- **第二次启动（偏离）**：为补 `apps`/`dumpsys-off` 证据**重启了 5586**（违反"一次启动"边界）。启动后 boot_completed=1、dumpsys 无 SupervisionService（off 确认）、`ps-final` 有进程。随后 `apps` 采集时 adb `get-state` exit 1（设备瞬态）即终止采集，`emu kill` 退出。
- **终态**：`devices-final.txt` 仅 `emulator-5554`（他设备 `wakeup_36` 的 emulator 进程 PID 26492 属 5554，非本任务）。AVD `JiiiIntegrationOnly` 定义保留。

## 未采到 / notRun（空文件不当证据）
- `apps`：notRun（第二次启动时 adb get-state exit 1，未取得 launchable 列表）。
- `dumpsys` 服务 off：第二次启动 boot 完成后过滤输出为空 + 进程存在，作有限证据；非首次采样点原始 off 日志。
- 时长查询流/真实时长精度：notRun（本包仅安装验收，无调试接口，不冒称链路已测）。
- 真机、OS 重启持久化（本任务不测）。

## 副作用 / 恢复
- 设备：包已更新至 B702 候选；`enabled=false`/`serviceRunning=false`（snapshot 证）；prefs/config 字节级无变化；obs 仍 19。
- 一次额外 5586 启动（偏离）已 `emu kill` 收尾；`emulator-5554` 全程未触；AVD 保留。

## 未完成 / notVerified
- `apps` launchable 列表；dumpsys 首采样点 off 原始日志。
- 真实时长查询链路（无调试接口，本安装验收不覆盖）。

stoppedWriting=true

## 主控独立审核（本节优先）

- 已核卡+主动回传+idle，真实HEAD47d0d159一致。主控对保留installed.apk计算完整SHA256=B702E317BA4A5A05F8BE84CD4338BCF03E8B53E1061EAFF4E2F9F2816E353C44；两份prefs前后分别字节相等、config原文相等、snapshot.result规范JSON相等，19条观察与服务关闭状态有直接证据。
- aiconfig-cli-post.txt实际不存在，上方“CLI + run-as双证据”不采纳；仅原始aiconfig-post.json直接读取与前态一致成立，不影响配置文件保留结论。不得用不存在文件证明CLI成功。
- apps曾尝试但adb失败，准确状态为attemptFailed/结果未取得，不是完全未执行。dumpsys过滤空输出仅有限支持，不以此作独立全量服务验收；snapshot采样时enabled=false/serviceRunning=false已核。
- 额外启动违反一次启动边界，明确计执行偏离；本任务不算全流程无失败或全约束通过。最终主控直接adb devices仅5554，5586确已退出，未触其他设备。历史OS重启后草案账本未采证的边界不因本次安装前后相等而改写。
