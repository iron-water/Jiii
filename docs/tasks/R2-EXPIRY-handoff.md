# R2-EXPIRY 交接卡

- taskId: R2-EXPIRY（补 R2 未执行两项：暂停跨重启持久化 + 暂停自然到期）
- worktree: C:\Projects\Jiii
- HEAD(验收结束时实际): 97580f9d28cc7d698fd382fe87181204aec563ab
- HEAD(前一R2-FEEDBACK执行时点): 1351c7e1373583ae614172d049f79bf8527e58b7（本卡首版误沿用此值，已更正）
- 固定APK构建输入: bae00d0（V2集成验收基线，APK SHA256=E79A09C6…22AF3）
- 本任务执行起点 HEAD: 未采集（派工后未先记录起点 HEAD，不沿用旧值）；1351c7e→97580f9 之间仅文档变化（97580f9 "docs: accept feedback runtime evidence and require expiry restart coverage"），不影响 APK/设备侧验收证据
- 无源码修改/提交/构建
- 设备: emulator-5584 / sdk_gphone64_x86_64 / Android 16 (API 36)
- 包: com.mindful.android.jiii.debug, versionCode 120, versionName 1.2.0
- APK: artifacts\releases\Jiii-M2a-debug.apk（沿用 R2 固定包，未重装未重建）
- 验收时段(设备 GMT): 2026-10-14 16:19 – 16:38
- 证据目录: C:\Projects\Jiii\artifacts\R2-EXPIRY\

## 测试规则

| 规则 | id | kind | 冷却 | 窗口(startsAt–endsAt) |
|---|---|---|---|---|
| R2ExpiryTaski | 1791994854887178 | task | 10 分钟 | 1791995109109–1791998409110 (16:25:09–17:20:09) |

注：标题尾部"i"为 IME 自动追加，规则功能不受影响。旧规则与历史全部保留。

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| UI 创建新 task 规则（当前开始、结束>20min） | passed | prefs-newrule.txt: startsAt 1791995109109, endsAt 1791998409110（55 分钟窗口） |
| 基线提醒 | passed | baseline-wait.txt: event d1418a27, lastAlert=1791995113413 (16:25:13) |
| UI 延期 10 分钟 | passed | snooze-raw.txt: feedback op 88c22658-9182-42a1-9fe6-5cba3f3bcddd, action=snooze, minutes=10, untilMs=1791995828369 (16:37:08) |
| 未过期时停止服务+force-stop+重启 | passed | prestop-pid.txt: 旧 PID 16211；enabled=false 且 SupervisionService 计数=0 后 am force-stop；重启后 PID 16810 (16:27:58) |
| 暂停态跨重启持久化（同版本/截止/操作ID） | passed | postrestart-prefs.txt: ruleVersion=fd54265b-… 不变，suppressedUntilMs=1791995828369 保留，feedback/feedbackOperations 中 op 88c22658 保留 |
| 重新启用后不 resume / 不再 snooze | passed | 仅切启用开关；prefs 中无新 feedback 操作，操作数保持 6 |
| 到期前静默 | passed | expiry-wait.txt: 16:29:45–16:37:06 十次分段采样服务在运行；at-expiry 前 lastAlert 保持 1791995113413，无新 R2ExpiryTaski 事件 |
| 到期后真实系统通知+事件 | passed | at-expiry.txt: 新事件 b731e358-6070-4b02-9ec9-ea63e3a0a983, atMs=1791995829297（untilMs+0.93s），taskSent=true，suppressedUntilMs 已清除；notif.txt: dumpsys notification 含 key jiii_supervision_1791994854887178，channel=jiii_supervision_reminder，bigText="请完成：R2ExpiryTaski" |
| 规则到期后仍未结束 | passed | endsAt 1791998409110(17:20) > 到期时刻，state.completed=false |
| 最终收尾 | passed | final-state.txt: enabled=false, SupervisionService 计数=0, GET_USAGE_STATS=allow, SYSTEM_ALERT_WINDOW=allow, POST_NOTIFICATIONS granted=true；数据保留 |

## 关键数据

- 原 untilMs: 1791995828369（≈16:37:08 GMT）
- 重启前 PID: 16211 → force-stop → 重启后 PID: 16810
- ruleVersion: fd54265b-2f9c-4f9e-bb03-8dcc40c4cc4c（重启前后一致）
- snooze operationId: 88c22658-9182-42a1-9fe6-5cba3f3bcddd（feedback 与 feedbackOperations 双写一致）
- 到期提醒事件: b731e358-6070-4b02-9ec9-ea63e3a0a983, atMs=1791995829297, lastAlert 同步更新
- 等待方式: 分段 sleep ≤60s，每 ~55 秒记录 date + /proc/uptime + 服务计数，未改系统时钟或偏好

## 遗留 / 未覆盖

- 物理设备重启（adb reboot / OS 级）未验证，仅 force-stop + 进程重启。
- 到期后提醒达两轮轮询内即触发（实际在首个轮询周期 ~1s 内）。
- 锁屏/息屏、OEM 存活仍属既有未验证项。

## 更正说明

- 本卡首版 HEAD 字段误写为前一 R2-FEEDBACK 执行时点的 1351c7e。主控对账指出实际 HEAD 为 97580f9（派工前已提交的文档提交）。
- 更正：验收结束时 `git rev-parse HEAD` 实测 = 97580f9d28cc7d698fd382fe87181204aec563ab；1351c7e→97580f9 仅含 docs 变化，APK/设备证据不受影响。
- 本任务执行起点 HEAD 未在开工时采集，如实标注"未采集"，不回填推测值。
- 仅修正身份字段与本说明，原始证据文件全部保持不变。

stoppedWriting=true
