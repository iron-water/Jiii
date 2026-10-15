# R13-DIRECT-DEVICE 交接卡

## 范围与边界
- 纯 ADB + `scripts/jiii-control.ps1` 直控验证。无鼠标/坐标/UIA/monkey、无 Flutter UI、无真实密钥/AI 生成/联网断言。
- 只允许 `artifacts/R13-DIRECT-DEVICE/**` + 本卡。未跑 harness / flutter test -d；未 uninstall/clear-data/wipe；未改参数/权限/时钟/源码/STATUS；未碰 5554/5584。
- `setEnabled true` **未运行**（避免通知服务/权限副作用）。
- DUMP 未授权第三方拒绝：**notRun**（无非 shell uid 的非特权测试手段）。

## 环境
- worktree：`C:\Users\mio\.codex\worktrees\c0b7\Jiii`，HEAD `8155d6f69ffccc85bccbea609181565fdd9aaab1`（"Record N1-R2 compile fix handoff"）。
- 主树 `C:\Projects\Jiii` HEAD `15d7a72c55dfe32fadd85d387b631c344d25f6a5`（独立，未改动）。
- 脚本实际路径 `C:\Projects\Jiii\scripts\jiii-control.ps1`（本 worktree 无 `scripts/`）；adb `platform-tools\adb.exe`；apksigner `build-tools\36.0.0`。
- 设备 `emulator-5586`（AVD `JiiiIntegrationOnly`），`-no-snapshot-load -gpu swiftshader_indirect`，boot_completed=1，emu avd name=`JiiiIntegrationOnly`。**结束后已 `emu kill`，AVD 定义保留**。
- 候选包 `C:\Projects\Jiii\artifacts\releases\Jiii-direct-control-debug.apk`：SHA256 `E2D529BFC2F3E62B032BD4246CD3D2579D25E5670CBA45F7F92C067F340F1EEE`（匹配），215,186,094 B，`com.mindful.android.jiii.debug` v1.2.0(120)，debug 签名 `0ec86f11…76`（与 R10/R11/R12 一致）。

## 证据根
`C:\Users\mio\.codex\worktrees\c0b7\Jiii\artifacts\R13-DIRECT-DEVICE\`（**注意：在 c0b7 worktree，不在主树**，因当前 cwd 为 c0b7）。31 个原始 stdout/exit/args/备份文件。

## 结果（passed / failed / notRun）

| # | 命令 | 结果 | 证据文件 |
|---|---|---|---|
| 1 | install -r | **passed** EXIT=0 Success | `install.txt` |
| 2 | snapshot | **passed** enabled=false,serviceRunning=false,rules=[] | `snapshot-1.txt` |
| 3 | apps | **passed** 18 launchable 包 | `apps.txt` |
| 4 | aiConfig.get→set→get | **passed** model test-model→fixture-model，逐字段往返一致 | `aiconfig-get-1/set/get-2.txt` |
| 5 | saveRules 合法批 | **passed** 新增停用 task `R13"引号" 空 格`（中文+引号+空格）入库，ruleVersion 生成 | `saveRules-1.txt` |
| 6 | snapshot 复核 | **passed** 规则持久化一致 | `snapshot-2.txt` |
| 7 | saveRules 非法 kind | **passed** 非 0 `invalid_argument`，旧规则+fixture 不变 | `saveRules-bad.txt`+`snapshot-3.txt` |
| 8 | commitDraft 合法 | **passed** base CAS 过+新增 UUID 停用规则 `42597e00…` | `commitDraft-1.txt` |
| 9 | commitDraft 幂等（同 opId+同参重发） | **passed** ok，rules 仍 2 条只应用一次 | `commitDraft-2-same.txt` |
| 10 | commitDraft 异参冲突（同 opId 异参） | **passed** 非 0 `operation_conflict` | `commitDraft-conflict.txt` |
| 11 | commitDraft stale 基线 | **passed** 非 0 `stale_draft` | `commitDraft-stale.txt` |
| 12 | feedback 服务 disabled | **passed** 非 0 `rule_disabled`，不绕过状态机 | `feedback.txt` |
| 13 | setEnabled false | **passed** ok，服务保持 off | `setEnabled-false.txt` |
| 14 | secret 字段（apiKey）拒绝 | **passed** 脚本发送前拦截，非 0 | `secret-reject.txt` |
| 15 | 收尾 snapshot | **passed** 2 停用 fixture 规则+服务 off | `snapshot-final.txt` |
| 16 | DUMP 未授权第三方拒绝 | **notRun** | — |

## 关键发现
- `commitDraft` 的 `rules` 语义 = **仅新增**草案条目（`rules.size in 1..10`，全部 UUID+disabled），**不**含 baseRules。首轮误把 base+new 一起放 rules 触发 `invalid_argument`（首次 `CD1_EXIT=1` 重试后通过）。
- `feedback` 需真实 `ruleVersion`（UUID），否则 `stale_rule`；`r13-fixture-001` 停用态反馈返 `rule_disabled`。

## 副作用 / 设备恢复
- 设备规则：新增 2 条停用 fixture（`r13-fixture-001`、`42597e00-…`），supervision `enabled=false`、`serviceRunning=false`。
- `ai_policy_config.json`：`model=fixture-model`（测试值，无密钥）。
- 安装前 run-as 备份：`backup-UniquePrefs.xml` / `backup-ai_policy_config.json` / `backup-jiii_supervision_v1.xml`（备份时 model 为前轮 `test-model`）。
- `emulator-5586` 已 `emu kill`；AVD `JiiiIntegrationOnly` 定义保留；他设备 `emulator-5554` 全程未触。

## 未完成 / notVerified
- DUMP 权限非 shell uid 拒绝路径（无手段）。
- `setEnabled true` 服务启动链路（按边界不跑）。
- 此为协议直控层证据，非整机产品验收。

stoppedWriting=true
