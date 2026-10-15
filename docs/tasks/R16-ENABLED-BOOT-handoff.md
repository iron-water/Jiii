# R16-ENABLED-BOOT 交接卡

## 范围与边界
- `enabled=true` 态 guest OS reboot 的真实服务恢复验证。纯 ADB + `jiii-control.ps1`，无 GUI/UIA、不改权限/白名单/规则/config、不触他设备、不触真实 AI/密钥/云。
- 仅允许 `C:\Projects\Jiii\artifacts\R16-ENABLED-BOOT\` + 本卡（**主树绝对路径**）。
- 仅一次 OS reboot，不无限试；不重复 94 测试或 picker。

## 环境
- 工作树根 `C:\Projects\Jiii`（主树）。开工 HEAD `e9e550cff5a74cbfa29e9d909bccc191864593ca`，收尾 HEAD `1db07b9faaaf3549db9d6477da67d879039ae9af`（他线程推进，本任务未改源码/STATUS）。
- 设备 `emulator-5586` / `JiiiIntegrationOnly`，`-no-snapshot-load -gpu swiftshader_indirect`，emu avd name 核对一致。**结束 `emu kill`，AVD 保留**。
- 模型 devin/swe-2（免费）。

## 新包核实（install -r）
- `Jiii-ai-context-debug.apk` SHA256 `A96604F94B38DFE7E4477C6E37A036E3C6F1F467BEDF1C03EDC6AACD9D26E613`（匹配），215186094B，source 70697ed。
- 签名 debug key `0ec86f11…76` 与 R13/R14 一致（`apksigner.txt`）。install -r EXIT=0 Success（`install.txt`）。
- install 前 run-as 完整备份：`backup-all-pre-install.txt`（UniquePrefs + supervision_v1 含 draftOperations/observations/rules/state.fingerprint+ruleVersion + ai_policy_config.json `fixture-model`）。

## 基线（setEnabled 前）
- snapshot：`enabled=false`/`serviceRunning=false`，2 停用 fixture（`r13-fixture-001`、`42597e00-…`，均 `enabled=false` 且 `endsAtMs` 过期→无提醒风险）、ruleVersion 不变、3 R14 旧 obs、`usageAccess/notificationsAllowed=true`（`snapshot-pre.txt`）。
- boot_id pre `ca0f37d8…`（`boot-pre.txt`）。

## 结果（passed / notRun）

| # | 步骤 | 结果 | 证据 |
|---|---|---|---|
| 1 | install -r 新包 | **passed** EXIT=0，签名一致 | `install.txt` `apksigner.txt` |
| 2 | snapshot 基线 | **passed** enabled=false/无提醒风险 fixture | `snapshot-pre.txt` |
| 3 | setEnabled true + dumpsys | **passed** `enabled=true`，`SupervisionService` `isForeground=true` `foregroundId=78140` `startForegroundCount=1` PID 3176 | `setEnabled-true.txt` `dumpsys-on.txt` `snapshot-enabled.txt` |
| 4 | adb reboot + boot_id 变化 | **passed** `ca0f37d8`→`e54fd359`，uptime 重置，~90s boot_completed | `boot-pre.txt` `boot-post.txt` |
| 5 | boot receiver 服务恢复 | **passed** 重启后新 PID 2576 `isForeground=true` `foregroundId=78140` `SYSTEM_ALLOW_LISTED`；snapshot `serviceRunning=true` | `dumpsys-post.txt` `ps-post.txt` `snapshot-post2.txt` |
| 6 | 新 session + 旧数据保留 | **passed** reboot 恢复产生新 session `b433cf09`，旧数据全保留 | `snapshot-post.txt` `snapshot-post2.txt` `snapshot-final.txt` |
| 7 | setEnabled false + dumpsys off | **passed** `enabled=false`/`serviceRunning=false`，dumpsys 无 SupervisionService | `setEnabled-false.txt` `dumpsys-off.txt` `snapshot-final.txt` |
| 8 | AI 配置 reboot 后 post 证据 | **passed** `aiConfig.get` post=`fixture-model`（补 R15 缺口） | `aiconfig-post.txt` |
| 9 | OS 拒绝/FGS 失败路径 | **notRun** | 本机权限已允许，服务成功恢复，未走到拒绝路径 |

## 关键发现
- `enabled=true` 经 reboot 后 boot receiver **真实拉起** SupervisionService（新 PID 2576、FGS 通知在），非仅 enabled 标志；区分于 boot receiver 未触发（此处已触发）。
- **三个 session**（更正原卡把 d9bf0ac2 误标为 reboot 后）：
  - `38979f48-…` = 旧 R14 启停 session（3 obs：serviceStarted/foreground_unknown/serviceStopped），全程保留。
  - `d9bf0ac2-d0f2-4b3a-8037-09b4cb1d5d14` = **本轮 reboot 前** `setEnabled true` 启用 session（2 obs：serviceStarted/foreground_unknown）。
  - `b433cf09-2e55-4f0f-aaa2-b01bee2c8b41` = **reboot 后 boot receiver 恢复 session**（6 obs：serviceStarted + foreground_unknown×2 + **foreground/usage_event×2** + 收尾 serviceStopped）。
- **observations 计数**：pre=3 → enabled=5 → reboot 后 post=5（恢复 obs 尚未写入）→ post2=**10**（b433 恢复 session 5 条加入）→ final=**11**（收尾 serviceStopped）。原卡“仅新增 2 条”与最终 11 条不符，已更正。
- `foreground/usage_event` obs（`b433cf09` session 内 2 条）= 开机后系统/启动器应用前台切换的真实 usage 事件，**非本应用丢数据**，如实计入。
- `serviceRunning` 在 boot 后瞬态采样为 false（snapshot-post），再采为 true（snapshot-post2）——服务异步拉起，非丢状态。
- boot 证据文件实际为 `boot-pre.txt`（pre boot_id）与 `boot-post.txt`（post boot_id）；原卡误写 `boot-enabled-pre/post.txt`（该文件名不存在，实际另有 `boot-enabled-pre.txt` 仅含 pre boot_id 副本）。

## 副作用 / 恢复
- 设备：`enabled=false`、`serviceRunning=false`；observations 由 3 → **11**（本轮启用 session 2 条 + reboot 恢复 session `b433cf09` 6 条，含开机系统应用 usage_event）；2 停用 fixture 保留。
- `ai_policy_config.json` 仍 `fixture-model`。
- `emulator-5586` 已 `emu kill`，AVD `JiiiIntegrationOnly` 保留；`emulator-5554` 全程未触。

## 未完成 / notVerified
- OS 拒绝 FGS / boot receiver 未触发路径（本机未走到）。
- 真机、OEM 厂商启动管理差异（本项不替代真机验收）。

stoppedWriting=true

## 主控后续证据边界更正

重启后snapshot能核rules/ruleStates/feedback/observations及aiConfig.get配置；draftOperations仅见pre-install备份，无重启后原始存储证据，不把其保留宣称通过，改为notVerified。其余已核字段和真实服务恢复结论不受影响。
