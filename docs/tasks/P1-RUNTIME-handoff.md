# P1-RUNTIME 模拟器验收交接

- task: P1-RUNTIME
- 执行 worktree: `C:\Projects\Jiii`
- 输入 / 结束 HEAD: `5777a3b2eca5a22ca4150c64dda3726079371335`（未提交）
- APK: `artifacts/releases/Jiii-P1-debug.apk`，SHA256 `FCFFF3F45DD65CD50DD82AAC0BC043B885E1D4753EA50B2306499DE8D19C646B`，175094257 字节
- 设备：AVD `JiiiM1`，`emulator-5584`，API 36，x86_64；未操作其他设备，未清除应用数据
- 应用：`com.mindful.android.jiii.debug`，1.2.0，target 36
- 运行日期：2026-10-14；最终采样设备时间 `Wed Oct 14 11:59:51 GMT 2026`
- 修改：仅新增本交接卡和 `artifacts/P1-RUNTIME/**` 运行证据；未修改产品源码、未提交。

## 验收结果

| 步骤 | 结果 | 实际证据 |
|---|---|---|
| 缺权限时监督页状态及启用门禁 | PASS | `supervision-missing.png/xml` 显示使用情况、通知均未授权，服务停止；点击启用出现“请先授权使用情况访问。”，开关保持关闭，ADB 服务查询无 `SupervisionService`（`enable-missing.png/xml`）。 |
| 从监督页进入使用情况设置并返回 | PASS | 经监督页“打开设置”进入系统 App usage data，UI 授权后 `GET_USAGE_STATS: allow`；返回仍处于监督页，显示已授权，服务仍停止（`usage-settings.png/xml`、`usage-detail.png/xml`、`usage-return2.png/xml`）。 |
| 从监督页请求通知权限并返回 | PASS | 点击监督页请求按钮，系统通知权限提示通过 UI 允许；返回监督页。最终 `POST_NOTIFICATIONS` 为 granted=true（`notification-request.png/xml`、`notification-return.png/xml`）。 |
| 授权后监督页仍在前台 | PASS | 使用情况系统设置返回以及通知权限系统提示返回均回到监督页；对应截图如上。 |
| 原引导页权限状态刷新 | FAIL | 授权后返回原 onboarding 页，仍显示 Notifications 和 Usage Access 为 Not allowed 且 Finish Setup 禁用（`onboarding-return.png/xml`）。这是已观察到的陈旧状态展示；未推断根因。监督页本身授权展示正确。 |
| 保留旧规则及通过 UI 新建 avoidApp 规则 | PASS | 保留原 R1 规则 `1791975238447996`（`R1SmokeTaski`）；监督页创建 P1 规则 `1791977724243943`，标题 `P1AvoidSettings`，目标包 `com.android.settings`，冷却 1 分钟，时间窗 2026-10-14 11:33–12:28。配置与保存证据：`add-rule.png/xml`、`app-rule.png/xml`、`rule-ready.png/xml`、`rule-saved.png/xml`。 |
| 匹配前台应用触发真实提醒及历史 | PASS | Settings 前台时出现实际 Jiii 提醒，监督记录当前观察包 `com.android.settings`。只读偏好记录到三条该规则真实事件：`920ac6a0-4fd5-485d-8cf3-ff9572525b96`（11:37）、`82ac32dc-d6c9-4422-9502-fdfd8beb34a4`（11:38）、`e2a9a12f-4c04-4786-9561-29b14e98e29b`（11:39）。历史 UI 显示三条；间隔约 60,178 ms 与 60,203 ms，通知栏同 ID/tag 更新。证据：`match-initial.png`、`after-match.png/xml`、`history-scroll.png/xml`、`supervision-prefs-readonly.xml`。 |
| 冷却内不重复 | PASS | 三条实际历史事件间隔分别约 60 秒，与配置冷却一致；同一通知被更新而非新增多条通知。 |
| 切换到其他应用不误命中 | PASS | 离开 Settings 后停留在 Pixel Launcher 超过 1 分钟；记录仍只有上述三条事件，系统提醒的 `when` 未变化（`nonmatch.png`、只读偏好）。 |
| 锁屏不误命中 | NOT RUN | 本次未执行锁屏观察。 |
| 通知被拒绝时启用门禁 | PASS | 通过 Android 应用通知设置 UI 关闭 Jiii 通知；系统状态确认 `POST_NOTIFICATIONS` granted=false。监督页仅通知缺失时显示准确，启用出现“请先允许监督提醒通知。”，开关关闭且服务未运行（`notification-only-missing2.png/xml`、`enable-notification-denied.png`）。 |
| 通过监督页重新请求并恢复通知 | PASS | 经监督页按钮重新打开系统提示并 UI 允许；回到监督页显示通知和使用情况均已授权（`notification-rerequest.png/xml`、`restored.png/xml`）。 |
| 服务启动/停止状态 | PASS（最终）/ FAIL（短暂陈旧展示） | 启用时 ADB 查询能见前台服务，手动刷新后 UI 显示运行。停用后开关先已关闭但副标题短暂显示仍运行；ADB 查询已无服务，手动刷新后显示停止（`stopped.png/xml`、`stopped-refresh.png/xml`）。最终 `final-state.png/xml` 显示关闭。 |

## 最终状态与证据索引

- 最终：`emulator-5584` 在线；监督开关关闭；`SupervisionService` 不在 `dumpsys activity services` 中；`GET_USAGE_STATS: allow`；`POST_NOTIFICATIONS: granted=true`；`SYSTEM_ALERT_WINDOW: allow`；`SCHEDULE_EXACT_ALARM: allow`。
- 最终设备、APK hash、HEAD、权限和无服务查询摘要：`artifacts/P1-RUNTIME/runtime-final-evidence.txt`。
- 最终规则及事件只读快照：`artifacts/P1-RUNTIME/supervision-final-prefs-readonly.xml`。
- `notification-manager-jiii.txt` 文件仅 2 字节，不作为证据；通知与事件结论依据 UI 截图和偏好快照。
- 未运行产品测试；本任务为指定模拟器运行验收。无需产品源码返工即可确认的两项 UI 状态问题已如实记录，修复与否由主控决定。
- `stoppedWriting=true`
