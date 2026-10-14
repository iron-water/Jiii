# P2-RUNTIME 真实权限刷新与熄屏观察交接

- task: P2-RUNTIME
- 执行 worktree: `C:\Projects\Jiii`
- 输入 / 结束 HEAD: `5bce9491602f4fd28d0d3880ad1ace54bd497c8a`（未提交）。P2 构建卡记录的 `ee6b0f7...` 与当前执行树 HEAD 不同，本次记录实际检查值。
- APK: `artifacts/releases/Jiii-P2-debug.apk`，SHA256 `DD44440823CC9A872D0F2ECF6F986802014FF3C9A0867C39F2E296C3481A6DF0`，175094257 字节；`adb install -r` 成功，保留数据。
- 设备: `JiiiM1` / `emulator-5584`，API 36，x86_64；只操作指定设备。
- 运行期间：2026-10-14；最终采样设备时间 `Wed Oct 14 12:54:01 GMT 2026`。
- 改动：仅 `artifacts/P2-RUNTIME/**` 与本交接卡；无产品源码修改、无提交、无清数据。

## 结果

| 步骤 | 状态 | 实际证据 |
|---|---|---|
| 实际 UI 撤销 Usage Access | PASS | 通过 Android App usage data 页面切换 UI；`GET_USAGE_STATS: ignore`，见 `usage-detail-before.png`、`usage-revoked.png`。同一阶段保留了系统上游权限缺口 `SYSTEM_ALERT_WINDOW: deny`。 |
| 重新授权后监督页刷新 | PASS | 系统 UI 将 Usage Access 恢复为允许，查询值 `GET_USAGE_STATS: allow`；返回监督页截图 `supervision-after-grant.png` 显示“使用情况访问 已授权”，原规则仍在，服务状态准确为停止。 |
| 监督页返回引导页刷新 | PASS | 返回后 `onboarding-refreshed.png/xml` 显示 Usage Access 为 Allowed，Display Overlay 仍为 Not allowed，Finish Setup 仍禁用。故另一必要权限缺失被保留，权限字段刷新可直接观察。 |
| 恢复临时撤销的悬浮窗并观察正常完成 | PASS | 从引导页的 Display Overlay 流程进入 Android 系统页并 UI 允许；`SYSTEM_ALERT_WINDOW: allow`。返回应用后正常进入 Dashboard（`final-home.png`），未通过测试数据伪造引导完成。 |
| UI 新建 1 分钟 avoidApp 规则 | PASS | 监督页新增 `P2LockNoMatch`，目标 `com.android.settings`，1 分钟冷却，实际时段 12:34:16.924–13:29:16.924 UTC。规则 id `1791981172366596`。配置证据：`rule-saved.png/xml`；最终规则与事件：`supervision-final-prefs-readonly.xml`。 |
| 匹配应用实际提醒 | PASS | Settings 前台时产生首条事件 `4a4a172c-0755-4bd9-883d-51104698c3c8`，时间 12:34:34.346 UTC，通知内容与规则一致，见 `notification-before-lock.txt` 和 `matched-settings.png`。 |
| 实际锁屏界面超过冷却期 | NOT RUN | 唤醒后 `isKeyguardShowing=false`；系统 Security & privacy 页显示 `Device unlock: None`（`security-page.png`）。没有设置或更改设备解锁方式。 |
| 熄屏超过冷却期无误提醒 | FAIL | 电源键熄屏后截图黑屏；12:37:02、12:39:42 采样为 `mWakefulness=Asleep`。12:39:42 偏好中仍只有一条 P2 事件。随后第二条事件 `c2f932b5-6bc1-4912-a767-29e852eb7ab2` 的时间为 12:40:45.337 UTC；直到 12:40:51 才发出唤醒电源键输入，之前无触屏或唤醒操作。故熄屏时长已超过 1 分钟，但熄屏期间出现提醒，判 FAIL。详见 `lock-timeline.md`、`locked-midpoint.xml`、`locked-final.xml`、`keyguard.png`。 |
| 唤醒后 Settings 前台行为 | 观察记录 | 第三条事件 `a2874b88-b501-4aeb-a8ca-6575caf33cff` 于 12:42:35.816 UTC 产生，当时系统 Settings 已再次处于前台；不计为熄屏区间事件。 |

## 最终状态

- `emulator-5584` 在线，应用处于 Dashboard。
- `GET_USAGE_STATS: allow`；`POST_NOTIFICATIONS: granted=true`；`SYSTEM_ALERT_WINDOW: allow`；`SCHEDULE_EXACT_ALARM: allow`。
- `dumpsys activity services` 无 `SupervisionService`；持久化 `enabled=false`。监督页停止证据见 `service-stopped.png/xml`，最终状态摘要见 `artifacts/P2-RUNTIME/final-state.md`。
- 保留原有 R1/P1 规则与事件，保留新增 P2 规则及事件。未清应用数据。
- 未运行产品自动化测试；本次为指定模拟器 UI 与只读运行态验证。
- `stoppedWriting=true`
