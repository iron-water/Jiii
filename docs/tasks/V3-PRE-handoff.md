# V3-PRE N3 观察时间线预集成审查交接

- task: V3-PRE
- status: completed（只读审查 + 轻量独立编译与 JUnit 已执行；非 service/完整 Android 整合验证）
- 审查对象: worker 树 `C:/Users/mio/.codex/worktrees/m2b-observation-native/Jiii`，实现 `e8e255c`（最终 HEAD `ee9060387ad4285bc7a0dad7d484b3c98cab6356` 含 N3 partial 卡）
- 本会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2，免费档）
- 证据目录: worker 树 `artifacts/V3-PRE/`（ignored），含 junit-run.log、hs_err/replay 诊断日志、R stub、aar/classes/test-classes 产物
- stoppedWriting=true

## 协议符合性（对照 docs/CONTRACT.md M2b 冻结扩展）

- `SupervisionObservation` 字段完整：id/sessionId 为 UUID、atMs wall、elapsedMs、kind、可空 packageName、reason；`toMap` 字段名与冻结协议一致。
- Snapshot 新增 `observations` 为独立偏好键，缺省空列表；未改动 rules/events/feedback/state 既有键与语义。
- 追加最新在前、上限 200 条；连续相同 (sessionId,kind,packageName,reason) 去重；新 session 允许相同首条 —— `sameState` 含 sessionId，符合"新 service/session 重新允许同状态首条"。
- screenOff 与 keyguard/query_unavailable/foreground_unknown 均强制 packageName=null；kind/reason 取值均为冻结枚举。
- `setEnabled(false)` 后普通观察被拒绝，仅 `serviceStopped` 允许追加；系统杀进程不补造停止记录（`onDestroy` 尽力写，未获回调则无记录）。
- 熄屏广播与轮询共用 `observeForeground`，延迟广播重新读 Power/keyguard，不把广播本身当作当前状态证据 —— 符合"熄屏广播与轮询统一去重"。
- query null → `query_unavailable`，未当作确认无使用。
- `ForegroundQueryWindow`：wall 回拨、elapsed 回退或 |wallΔ−elapsedΔ|>10s 时重置窗口和 reducer；不回查倒退窗口、不保留跳变前的陈旧前台。
- 追加在 PROCESS_LOCK 内同步 commit，commit 失败抛 StorageException；`pendingObservationWrites`（WeakHashMap）处理"Android 内存已更新但磁盘 commit 失败"的边界，重试重新 commit，不把内存重复值当持久化成功。该机制是合理且必要的。
- `evaluate()` 在熄屏/锁屏分支后仍执行：reducer 已被 `clearLocalObservation` 重置，packageName 为 null，avoidApp 不会命中，task 提醒与前台无关 —— 保持 M1 既有语义，非本提交引入的回归。

## 发现的问题 / 注意点

- 无阻断性协议违规。以下为事实性观察：
  1. `appendObservation` 去重仅与最新一条比较。若底层出现非连续重复（间隔其他状态），会追加 —— 符合"连续相同"冻结语义，非问题。
  2. commit 抛异常时 `pendingObservationWrites[prefs]` 保持 true 直到某次 commit 成功才 remove；若 prefs 实例永久失败，条目滞留至 WeakHashMap 回收 —— 可接受。
  3. `ObservationSession.stop` 对非枚举 reason 抛 IllegalArgumentException，调用点均传合法值。
  4. `start` 失败（commit 抛）后 `started=false`，后续 sample 不写；重试可成功 —— 测试已覆盖。
  5. Bridge 以 `store.observations().map { it.toMap() }` 直接输出，顺序为最新在前，与 U3 解析端一致。

## 资源核查（本会话实测）

- 时段内 FreePhysicalMemory 约 0.97–1.20 GiB、FreeVirtualMemory 约 0.30–0.59 GiB；无残留 java/daemon 归属本任务（未停止任何进程）。
- N3 崩溃归因一致：`hs_err_pid21076.log`（本会话首次 -Xmx768m G1 默认 VM 预留 mmap 526MB 失败，页面文件太小 errno=1455）与 N3 的 hs_err_pid11128（C2 malloc 失败）同为系统虚拟内存不足，非源码问题。两份崩溃日志已移入 `artifacts/V3-PRE/` 与 `.tools/N3/`。

## 已执行的轻量验证（实际结果，非模拟）

- 绕过 Gradle，直接用缓存依赖 + K2JVMCompiler（kotlin-compiler-embeddable 2.2.20）在 JDK25、小堆 `-Xmx320m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -XX:MaxMetaspaceSize=192m` 下编译：
  - `supervision/**` 7 个 main 源文件 + AppConstants.kt + R stub：**编译通过 exit 0**（约 90s）。
  - 5 个测试类（含 `-Xfriend-paths` 访问 internal）：**编译通过 exit 0**。
- JUnitCore 单 JVM `-Xmx384m` 运行全部 5 个测试类：**38 项全部通过，0 失败，0.729s**（`artifacts/V3-PRE/junit-run.log`）。
- 关键修正：classpath 须把 `org.json:json:20180813` 排在 `android.jar` **之前**；否则 android.jar 的 stub `org.json` 会让全部 38 项抛 "Stub!"。首轮因顺序错误 18 项失败，重排后全过。
- 额外 stub：仅 `com.mindful.android.R.drawable.ic_mindful_notification`（javac 生成，ignored 临时文件）。

## 边界与未验证

- 该运行是纯 JVM 验证：真实 org.json + 内存 SharedPreferences fake + android.jar 仅作编译符号。**不是** Android service 集成验证，不证明真实 UsageEvents/Power/keyguard 回调顺序、物理磁盘 commit、进程被杀一致性或设备行为。
- 未运行 Gradle/AGP/完整 Android 编译，未运行设备，未改任何产品源码或提交。
- 建议 N3 正式集成后另派整合验证：序列化 Gradle `testDebugUnitTest`（显式 JDK21、`--max-workers=1`、`-Xmx`≈512m、SerialGC/TieredStopAtLevel=1）+ U3 兼容读取合并 + 真机切换验收。当前 38 项 JVM 结果可作为协议级预证据，但不能替代上述整合。
