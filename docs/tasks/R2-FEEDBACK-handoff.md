# R2-FEEDBACK 交接卡

- taskId: R2-FEEDBACK
- worktree: C:\Projects\Jiii
- HEAD: 1351c7e1373583ae614172d049f79bf8527e58b7
- 设备: emulator-5584 / sdk_gphone64_x86_64 / Android 16 (API 36)
- 包: com.mindful.android.jiii.debug, versionCode 120, versionName 1.2.0
- APK: C:\Projects\Jiii\artifacts\releases\Jiii-M2a-debug.apk
  - SHA256: E79A09C65D2022F84E1664F5BA2BF26BEC07D9A7A01E3C6146CBF64346122AF3
  - adb install -r -d 成功, lastUpdateTime=2026-10-14 15:55:04
- 验收日期(设备时区 GMT): 2026-10-14 15:55 – 16:16
- 证据目录: C:\Projects\Jiii\artifacts\R2-FEEDBACK\

## 测试规则

| 规则 | id | kind | 目标 | 冷却 | 窗口 |
|---|---|---|---|---|---|
| R2TaskComplete | 1791993536826449 | task | - | 10 分钟 | 16:02–16:57 |
| R2AvoidSettings | 1791993664952810 | avoidApp | com.android.settings | 1 分钟 | 16:04–16:59 |

注: 旧规则(R1/P1/P2/P3)与原事件均保留, 未清理数据。

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 安装固定 APK (1.2.0/120) | passed | device-baseline.txt, SHA256 匹配, install -r -d 成功 |
| 通知/使用访问权限 | passed | perms-final.txt: GET_USAGE_STATS=allow, POST_NOTIFICATIONS granted=true, SYSTEM_ALERT_WINDOW=allow |
| 监督服务启用(前台) | passed | enabled-raw.txt: SupervisionService isForeground=true |
| Task 基线提醒 | passed | event da602d4e, lastAlert=1791993741213 (after-task-wait-raw.txt) |
| Task 完成(complete) UI 通道 | passed | completed-raw.txt: feedback op 9e8b354f, action=complete, completed=true, taskSent=true; UI 显示"任务已完成" |
| Task 恢复(resume) | passed | resume-task-raw.txt: feedback op 4314bebc, action=resume, 新事件 bd0fa9bb, lastAlert=1791993901782 |
| Task 暂停(snooze 10分钟) | passed | snoozed-raw.txt: feedback op 8d015a31, minutes=10, untilMs=1791994555928; UI "暂停至 Oct 14, 2026 4:15 PM" |
| avoidApp 基线提醒 | passed | avoid-alert-raw.txt: event 0e34c18b, lastAlert=1791994072612 (am start -a android.settings.SETTINGS 前台) |
| avoidApp 临时放行(allow 10分钟) | passed | allow-raw.txt: feedback op 4d63b539, action=allow, minutes=10, untilMs=1791994894267 |
| 放行期间不再提醒 | passed | allow-window-raw.txt: Settings 前台保持 ~65s, lastAlert 保持 1791994072612, 无新事件 |
| 恢复提醒(resume) | passed | allow-resume-raw.txt: feedback op 28d18969, action=resume, suppressedUntilMs 已清除 |
| 恢复后再次提醒 | passed | avoid-realert-raw.txt: 新事件 7d6424de / 0abfc4b4, lastAlert=1791994479580 |
| feedback/feedbackOperations 双写 | passed | 5 条操作在 feedback 与 feedbackOperations 中一一对应 (restart-prefs-raw.txt) |
| UI 停用服务 | passed | disabled-raw.txt: enabled=false; dumpsys 无 SupervisionService (grep 计数=0) |
| force-stop + 重启持久化 | passed | am force-stop 后 monkey 重启成功; restart-prefs-raw.txt: enabled=false, 规则/事件/反馈记录全部保留 |
| 重启后未过期暂停态持久化 | notRun | 停用时 snooze(16:15)与 allow 均已自然结束或被 resume 清除, 无存活暂停态可供重启前后对比; suppressedUntilMs 字段在重启前 prefs 中可见且整体状态保留 |
| 暂停自然到期自动恢复提醒 | notRun | 避免 10 分钟阻塞; 仅验证了手动 resume 与 suppress 期间静默 |

## 反馈操作链 (prefs 实据)

| op | ruleId | action | minutes | atMs | untilMs |
|---|---|---|---|---|---|
| 9e8b354f-…534 | R2TaskComplete | complete | - | 1791993852909 | - |
| 4314bebc-…423 | R2TaskComplete | resume | - | 1791993898643 | - |
| 8d015a31-…9fe | R2TaskComplete | snooze | 10 | 1791993955928 | 1791994555928 |
| 4d63b539-…d28 | R2AvoidSettings | allow | 10 | 1791994294267 | 1791994894267 |
| 28d18969-…a85 | R2AvoidSettings | resume | - | 1791994405297 | - |

## 最终状态

- enabled=false, SupervisionService 未运行
- 权限未被改动: GET_USAGE_STATS=allow, POST_NOTIFICATIONS granted, SYSTEM_ALERT_WINDOW=allow
- 两条 R2 规则、全部事件、5 条反馈操作保留于 jiii_supervision_v1.xml

## 注意 / 复现提示

- com.android.settings 前台须用 `am start -a android.settings.SETTINGS`; `monkey -p com.android.settings` 会落到 com.google.android.settings.intelligence。
- UI 菜单项: 临时放行 → 时长选择弹窗 (10 分钟为默认项); 恢复提醒清除 suppressedUntilMs。
- 反馈为一次一条追加, feedback 与 feedbackOperations 同步双写, operationId 一致。

stoppedWriting=true
