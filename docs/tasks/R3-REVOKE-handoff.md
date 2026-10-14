# R3-REVOKE permission_revoked 最小对照验证交接

- task: R3-REVOKE
- status: completed
- 工作树: C:\Projects\Jiii（仅写 artifacts/R3-REVOKE/** 与本卡，未改源码/提交/推送/全局 ADB/清数据/改时钟）
- 开工 HEAD: `405d1cbf44dd14e48685929078f7bbebd81bc010`
- 结束 HEAD: `2fbbbe99938472f88d9aa192021546d70fd5a1e2`（执行期间主控收取 U4 模块，非本卡改动）
- 模型: devin/swe-2（免费）；全部为普通 adb/UIA 命令，无模型 API 调用
- 设备: JiiiM1 / emulator-5584（沿用既有 AVD，未重启）
- 包: com.mindful.android.jiii.debug, versionCode 120（固定 M2b 包，lastUpdateTime=2026-10-14 17:48:38）
- 验收时段(设备 GMT): 2026-10-14 18:24 – 18:31
- 撤销方式: `adb shell appops set ... deny`（ADB），**不是系统 UI 授权操作**
- 证据目录: C:\Projects\Jiii\artifacts\R3-REVOKE\

## 目的

对 R3-DIAG 结论做最小运行反例：**enabled=true 且服务真实运行时撤 usage access，poll 是否写 `permission_revoked`**。不重复整个 R3，只验证此一条因果链。

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 基线：权限 allow、enabled=false、无服务、12 条观察保留 | passed | baseline.txt: `GET_USAGE_STATS: allow`、`enabled=false`、pid=2379、SupervisionService 计数=0、obs 12 条 |
| UI 启用监督 → enabled=true、真实服务运行、**全新 sessionId** | passed | post-enable.txt: `enabled=true`、pid=2379、SupervisionService 计数=3；新 sessionId=`ddeb2f85-7b69-4283-9fc7-3a514373dbf0`（UUID 逐字核对，与 `71aa65d0`/`5d8bfa29` 不同），serviceStarted atMs=1792002505730 |
| **deny → 新 session 出现 `serviceStopped` reason=`permission_revoked`** | **passed** | deny-bracket.txt: epoch 1792002534.63–.70（≈18:28:54.6 UTC）；revoke-t6.txt (18:29:10)：session `ddeb2f85` 新增 `serviceStopped` reason=`permission_revoked` atMs=1792002535905（≈18:28:55.9，deny 后 ~1.3s）|
| 撤销后服务停止、enabled=false、进程保留 | passed | revoke-t6.txt: dumpsys 计数=0、`enabled=false`、pid=2379 存活；revoke-t20.txt (18:29:32) 复查仍 0/1/1（serviceStopped/permission_revoked 各 1 条）|
| 撤销期间同刻 logcat 无系统强杀记录 | passed | logcat-window.txt/logcat-narrow.txt: 18:28:50–18:29:00 窗口内与 jiii 相关仅一条 `NotificationListener notification removed`（前台服务通知被撤下的正常信号），无 kill/force-stop/onDestroy 异常 |
| 恢复 allow、UI 显示已授权、服务未自行重启 | passed | allow-bracket.txt + u-restored.xml: `GET_USAGE_STATS: allow`、Switch `checked=false` content-desc="监督服务已停止"、SupervisionService 计数=0 |
| 最终状态 `enabled=false`、数据保留 | passed | final.txt: `enabled=false`、obs 计数=1 serviceStopped（新 session）+1 serviceStarted（新 session），旧 12 条保留 |

## 因果结论

- **R3-DIAG 推论得到证实**：启用态下 `appops set ... deny` 触发 poll 的 `!hasUsageAccess()` 分支 → `stopReason="permission_revoked"` → `failStartup` → `onDestroy` 正常写出 `serviceStopped` reason=`permission_revoked`。进程 2379 存活（未被 kill），服务走正常 onDestroy。
- deny→停止标记延迟 ~1.3s（在 5s 轮询周期内），符合 poll 节拍。
- `serviceStarted`（新 session）→ `permission_revoked`（同 session）完整链为本次全新记录，不依赖旧 session。

## 未验证项

- 通知权限撤销路径（`notifications_revoked`）；
- 系统 UI 授权对话框撤销（本测试为 ADB `appops set`）；
- 真实锁屏/OEM 厂商杀进程下 `service_destroyed` 的表现；
- deny 生效时刻的亚秒级精度（appops `time=` 为滑动相对值，绝对时刻以 `date` 前后夹为准）。

## 更正与衔接

- R3-PERMISSION 卡中"无 permission_revoked 记录"应更精确表述为"**该实验时序下 `enabled` 已先为 false，`permission_revoked` 路径不可达，为预期不写**"——本 R3-REVOKE 反例证明只要 `enabled=true` 时撤权限，`permission_revoked` 会正常落库。
- ACCEPTANCE.md 第 42 行可据此闭合"permission_revoked 停止记录"因果；OEM/真实 UI/锁屏等扩展边界仍按 ACCEPTANCE.md 既有未验证项保留。

stoppedWriting=true
