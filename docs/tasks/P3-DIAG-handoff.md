# P3-DIAG 熄屏提醒证据诊断交接

- task: P3-DIAG
- worktree: `C:\Projects\Jiii`
- 本次只读检查结束 HEAD: `96145b82679ecd57a823531085822d174225d14f` (`main`)
- P2 运行任务结束时 HEAD: `5bce9491602f4fd28d0d3880ad1ace54bd497c8a`。其后 `96145b8` 只提交了 `docs/STATUS.md` 和 P2 交接卡；本次检查的监督实现未见该提交改动。
- 改动：仅新增本交接卡。未操作设备、未运行测试、未改代码或原运行证据、未提交。

## 已核实事实

1. P2 新规则为 `P2LockNoMatch`，id `1791981172366596`，匹配 `com.android.settings`，冷却 1 分钟。
2. 第一条该规则事件为 `4a4a172c-0755-4bd9-883d-51104698c3c8`，`atMs=1791981274346`，即 12:34:34.346 UTC。
3. 12:37:02 与 12:39:42 的设备采样输出 `mWakefulness=Asleep`。12:39:42 的 `locked-final.xml` 只含第一条 P2 事件。对应文件时间为 12:37:03 与 12:39:43 UTC。
4. 第二条事件 `c2f932b5-6bc1-4912-a767-29e852eb7ab2` 的 `atMs=1791981645337`，即 12:40:45.337 UTC。第三条 `a2874b88-b501-4aeb-a8ca-6575caf33cff` 的时间为 12:42:35.816 UTC。事件记录只有规则、时间、标题、消息和包名；没有事件时的屏幕交互或 keyguard 状态。最终快照见 `artifacts/P2-RUNTIME/supervision-final-prefs-readonly.xml`。
5. P2 执行历史中，唤醒命令的顺序是先发 `input keyevent 26`，再等待 2 秒，然后查询电源/窗口状态并截图，最后打印设备时间 12:40:51。`keyguard.png` 文件时间为 12:40:48。因此 12:40:51 是命令序列后段的采样时间，不能当成首次唤醒输入的时间。
6. 所以 12:39:42 的 Asleep 采样到命令末尾 12:40:51 的时间跨度，不能证明中间每一刻都熄屏。12:40:45.337 的事件紧邻唤醒命令序列；现存证据不能判定事件发生在唤醒前、唤醒过程中还是唤醒后。P2 时间线中“直到 12:40:51 才发出唤醒输入”的表述不成立。

## 代码核对

- `SupervisionService.kt:32-35`：收到 `ACTION_SCREEN_OFF` 后清本地观察。
- `SupervisionService.kt:77-84`：注册熄屏广播，并启动 5 秒轮询。
- `SupervisionService.kt:106-112`：每轮先读取 `PowerManager.isInteractive` 与 `KeyguardManager.isKeyguardLocked`；若屏幕不交互或 keyguard 锁定，则清观察并返回。
- `SupervisionService.kt:114-135`：交互时读取 UsageEvents，映射 RESUMED/PAUSED/STOPPED、屏幕非交互和 keyguard 事件，再更新 reducer。
- `SupervisionService.kt:138-145`：之后 `evaluate()` 使用 reducer 当前包名匹配规则并尝试提醒。提醒记录没有保存本轮的 `isInteractive`、keyguard 值或单调时钟。
- `SupervisionRules.kt:101-114`：reducer 对屏幕非交互和 keyguard 事件清空包名；现有 `SupervisionRulesTest.kt:48-89` 覆盖纯 reducer 的状态转换，不覆盖 Android 电源状态采样与轮询时序。

## 诊断结论

- **实际锁屏界面仍为 NOT RUN**：P2 证据显示设备 `Device unlock: None`，唤醒后 `isKeyguardShowing=false`。
- **熄屏误提醒目前只能记为疑似，不能确认为 FAIL**：两次 Asleep 样本之间出现第二条事件，但事件时间与实际唤醒输入缺少同一时间基准的日志。中间可能仍熄屏，也可能在事件前后已被人工命令或系统因素唤醒；现有材料无法区分。
- 代码有每轮电源/keyguard 门禁和熄屏清状态路径；本次没有发现已确认的代码根因。候选情况仅供验证：电源状态在 5 秒轮询之间变化；唤醒输入与事件落在同一窄时间窗；或系统/通知造成了未采样到的交互状态变化。没有证据证明其中任一情况发生。
- 不提出补丁，不把 provider 并发风险或其他理论风险当作此次故障根因。

## 最小可验证复现方案

1. 先准备真实 keyguard（若设备政策允许），创建 UI 规则并记录规则 ID、设备 wall clock 与 `elapsedRealtime`。让 Settings 前台产生一条基线事件。
2. 在仅用于诊断的 debug 构建中，于每轮 poll 的电源/keyguard 分支和 `postReminder` 前记录同一条结构化日志：wall clock、`elapsedRealtime`、`isInteractive`、`isKeyguardLocked`、当前 reducer 包名、`observedAt`、规则 ID、事件 ID；熄屏/亮屏/keyguard receiver 也记录同两种时钟。该日志改动尚未实施。
3. 开始带时间戳的 logcat 连续采集，再通过电源 UI 锁屏；至少等待两个冷却周期，不向设备发送输入。随后再手动唤醒并只读导出事件历史。用单调时钟对齐日志和事件，确认第二条事件前最后一次电源状态及是否存在亮屏/keyguard 转换。
4. 若事件日志显示提醒时 `isInteractive=false` 或 keyguard 锁定，才确认代码路径违反预期并基于该现场定位；若事件前有亮屏/解锁转换，则归类为唤醒后的匹配提醒。复现前不调整代码。

- 验证状态：只读源码与既有证据；本任务未操作设备，未运行构建或测试。
- `stoppedWriting=true`
