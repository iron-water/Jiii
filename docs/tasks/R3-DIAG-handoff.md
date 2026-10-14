# R3-DIAG permission_revoked 缺失记录只读诊断交接

- task: R3-DIAG
- status: completed
- 工作树: C:\Projects\Jiii（只读原证据与源码，仅写本卡，未改产品/提交/推送/设备）
- 诊断基线 HEAD: `2726117cc46c9ef80b62fcc93e6f9c8fc64159e3`（含 R3-PERMISSION 卡收取）
- 模型: devin/swe-2（免费）；全部为只读文件解析与逻辑推演，无模型 API 调用、无 adb/设备命令
- 涉及源码版本: `4c900741fbeef1f886d150760f5eaab630a98c71`（supervision 观察持久化基线）
- 原证据目录: C:\Projects\Jiii\artifacts\R3-PERMISSION\（只读引用，未改写）
- 撤销方式: `appops set ... deny`（adb shell），**不是系统 UI 权限操作**——与本卡及 STATUS/ACCEPTANCE 里的"ADB 权限测试"口径一致，不能外推为系统授权 UI 验收

## 要核的因果

R3-PERMISSION 卡断言"appops deny 后 ~10s 服务消失、enabled=false、无 permission_revoked/serviceStopped 新增"并据此推测"OS 直接杀服务、未触发 onDestroy"。本诊断用原 obs / logcat 文件与源码复核该因果链。

## 已确认事实（对原证据的真实重新解析）

### 时间轴（观察 atMs 为设备 epoch ms，已换算 UTC；文件头"抓取时刻"与 atMs 同基）

| 事件 | atMs / 文件头时刻 | 证据 |
|---|---|---|
| session `5d8bfa29` `serviceStarted` | 17:52:38.897 | obs 序列 |
| `5d8bfa29` 多条 foreground/screenOff | 17:52:38 – 17:57:15 | obs 序列 |
| `5d8bfa29` `serviceStopped` `service_disabled` | 17:58:18.237 | obs 序列（R3 停用/force-stop 路径的正常 onDestroy 记录）|
| session `71aa65d0` `serviceStarted` | 17:58:55.852 | obs 序列 |
| `71aa65d0` `unknown` `foreground_unknown` | 17:58:55.890 | obs 序列 |
| **`71aa65d0` `serviceStopped` `service_disabled`** | **17:59:18.167** | obs 序列（**新增记录存在**）|
| `obs-after-restart-svc.txt` 抓取 | 文件头 18:07:50 | 已含上述 12 条（含 `71aa65d0` 的 stopped）|
| `obs-revoked.txt` 抓取 | 文件头 18:08:12 | 含同 12 条、`GET_USAGE_STATS: deny; time=+16s506ms`、`pidof=2379` 存活、服务计数=0 |
| `BOOT_COMPLETED` 投递给 app 进程 | logcat 18:07:48.298 | `WM-RescheduleReceiver` + 同进程 ActivityThread 行 |
| `restored.txt` | 文件头 18:09:19 | `GET_USAGE_STATS: allow`、`enabled=false`、服务计数=0 |

### 关键事实

- **`71aa65d0` 的 `serviceStopped` 记录确实存在**，原卡"无新增 serviceStopped/permission_revoked"是**识别错误**：该记录 sessionId 是 `71aa65d0`（新 boot 拉起会话），不是 `5d8bfa29`（旧会话），对照时若只盯旧 session 会漏掉。
- **`71aa65d0` 不是人为新启动**：`serviceStarted` atMs=17:58:55 对应 emulator 软重启后 `BOOT_COMPLETED`（logcat 18:07:48 投递，进程内 Application/WorkManager 完成 Reschedule 后才轮到我们 receiver）。它走了 `SupervisionBootReceiver` 路径，不是 `SupervisionBridge.setEnabled(true)`。
- **deny 生效时刻存在计时歧义**：`obs-revoked.txt` 抓取于 18:08:12，`appops` 输出 `time=+16s506ms ago` → 反推 deny ≈18:07:56。但 `71aa65d0` 的 `serviceStopped` atMs=17:59:18 比该反推**早 ~37 秒**。两种候选解释，均不能仅凭只读证据定：
  - (A) emulator 期间系统时钟被前拨（无直接证据，也无法排除）：则 atMs 实际对应的真实时间晚于 UTC 面值；
  - (B) `time=+16s506ms` 是相对 `dumpsys appops` 采样时刻的滑动值、而非绝对事件时：则 deny 实际可能更早生效。
  - 无论 A 或 B，`71aa65d0` 都以 `service_disabled` 正常走 onDestroy 收尾——**不是"OS 直接停掉没 onDestroy"**。

### 源码可达性（对 `4c90074` 版本逐路径核对）

- `SupervisionService.poll`：`!hasUsageAccess()` 命中时 `stopReason="permission_revoked"` → `failStartup` → `setEnabled(false)` + `stopSelf()` → `onDestroy` 会写 `serviceStopped` reason=`permission_revoked`。此路径需要**撤销时 `enabled` 仍为 true 且服务正在轮询**。
- `SupervisionService.onDestroy`：reason = `stopReason ?: (enabled() ? service_destroyed : service_disabled)`。`failStartup` 先 `setEnabled(false)`，所以 `onDestroy` 时 `enabled=false`；若 `stopReason` 已被 poll 置为 `permission_revoked` 则写 `permission_revoked`，否则写 `service_disabled`。
- `SupervisionStore.appendObservation`：`!enabled() && kind != "serviceStopped"` 拒绝；**`serviceStopped` 被放行**，所以即使 `enabled` 已被 `failStartup` 置 false，stop 标记仍能写。
- `SupervisionBootReceiver`：仅 `store.enabled()` 为真才启动服务；`enabled=false` 时 return，不拉起。

## 因果结论

1. **"撤权限→无 serviceStopped 记录"这一因果不成立**：真实结果是**有一条 `serviceStopped` 记录，reason=`service_disabled`，session=`71aa65d0`**。R3-PERMISSION 卡把它漏掉了（按旧 sessionId 比对所致）。
2. **`71aa65d0` 的停止 reason 是 `service_disabled` 而非 `permission_revoked`，符合代码语义且不构成缺陷**：deny 生效时 `store.enabled()` 已被 R3 早期停用置 false（`obs-after-restart-svc`/`obs-revoked`/`restored` 三处均 `enabled=false`）。poll 路径第一行 `!store.enabled()` → `stopReason="service_disabled"` → `stopSelf()`，**在到达 `!hasUsageAccess()` 判定之前已退出**。`service_disabled` 是对"运行中发现 enabled 已关"的真实描述，不是漏报权限撤销。
3. **`permission_revoked` 路径在本实验条件下不可达**：`permission_revoked` 只在 `enabled=true` 且服务运行时被系统撤销 usage access 才能触发（poll 第二行才检查权限）。本实验 `enabled` 早已是 false，所以缺 `permission_revoked` 记录是**预期行为**而非漏录。要触发该路径需"先启用监督再撤权限"的序列——这正是原 R3 卡想做但中途中断、R3-PERMISSION 续接时 AVD 是冷启动而非热启用态的差别。
4. **"OS 直接杀服务没 onDestroy"的断言被驳回**：`71aa65d0` 的 `serviceStopped` 就是 onDestroy 写出来的；旧 `5d8bfa29` 的 `serviceStopped/service_disabled` 也是 onDestroy 写的。两份证据都证明本设备/AOSP 路径下 deny 走了正常 onDestroy，不是进程被杀。合同里"系统杀进程可能无停止记录"的中断边界在此场景**不适用**，不能拿它兜底。

## 候选解释与未决项

- 未决：`deny` 的绝对时刻 vs `71aa65d0` `serviceStopped` atMs 的先后。**两种解释都不影响**"已写 serviceStopped/service_disabled、无 permission_revoked、服务正常 onDestroy"这一已确认结论；只影响"deny 是否是导致该次 stop 的触发器"。
  - 若 deny 先于 stop：触发链路是 deny→（poll 下拍）`!enabled()` 命中→`service_disabled`——仍然不是 `permission_revoked`。
  - 若 stop 先于 deny：stop 由启用状态变化触发，`71aa65d0` 是 boot receiver 拉起的"新生"短会话，自身走 onDestroy。
- 不可从此证据推出：通知权限撤销路径、真实锁屏下 onDestroy、OEM 厂商杀进程的 `permission_revoked`/`service_destroyed` 表现；这些都还是合同/ACCEPTANCE 中列明的未验证边界。

## 对原卡的更正建议（不改写原卡）

- R3-PERMISSION 卡 `permission_revoked 停止记录 | notRun` 行中"package/进程保留但服务被系统直接停掉未触发 onDestroy"应更正为：**"有 serviceStopped 记录（session 71aa65d0），reason=service_disabled；本实验 enabled 在撤权限前已为 false，permission_revoked 路径不可达，为预期不写；服务走了正常 onDestroy，非 OS 无回调直接停止"**。
- ACCEPTANCE.md 第 42 行"待 R3-DIAG"项可按本卡定性：缺 `permission_revoked` 不是漏录/缺记录根因不明，而是**实验时序下该路径未进入**；真实"启用态被撤权限→permission_revoked"仍需一次"先启用再撤"的对照实验才算闭合（属新增验证项，非本次只读范围）。

## 最小复现方案（不在本任务执行）

设备在线且固定 M2b 包前提下：
1. 启动服务并确认 `enabled=true`、`pidof` 非空；
2. `adb shell appops set com.mindful.android.jiii.debug GET_USAGE_STATS deny`；
3. 5–10 s 内分段抓：`dumpsys activity services <pkg>`、`pidof`、prefs `observations`（重点看**最新 sessionId** 的 `serviceStopped` reason）、`logcat -d | grep -i Supervision`；
4. 预期：出现新 session 的 `serviceStopped` reason=`permission_revoked`；若仍为 `service_disabled` 则说明 `enabled` 在 deny 前已被关闭（属时序竞争，需重排步骤）。

stoppedWriting=true
