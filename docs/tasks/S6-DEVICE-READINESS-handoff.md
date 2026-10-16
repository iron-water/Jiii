# S6-DEVICE-READINESS 交接卡

- taskId: S6-DEVICE-READINESS
- status: completed（只读设备就绪审计完成；无构建/测试/任何写入操作）
- 执行会话: 本线程（显式 devin/swe-2 范围；**本线程是辅助审计，非设备执行者**）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 审计基准 HEAD: `064663d`（开工时点）；**期间主控推进到 `323ed87`**（docs，与设备/源码无关）
- finalHEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡提交读回后只读核对与主动回传）
- 证据缓存: `artifacts/S6-DEVICE-READINESS/audit.txt`（原始只读命令回显）+ 运行脚本

## 设备事实（只读，无改动）

| 项 | 实测 | 来源命令 |
|---|---|---|
| 设备 | `10AF681LPP001F7` `device` authorized（product:PD2463 model:V2463A） | `adb devices -l` |
| 型号/厂商/Android/SDK | V2463A / vivo / **Android 16** / **SDK 36** / PD2463D_A_16.1.21.6.W10 | `getprop` |
| `com.mindful.android.jiii.debug` | **已安装**；versionCode=**120** versionName=**1.2.0**；appId=**10455**；firstInstall=lastUpdate=`2026-10-16 20:22:31`；DEBUGGABLE | `pm path`、`dumpsys package` |
| `moe.shizuku.privileged.api` | **已安装**；versionCode=**1086** versionName=**13.6.0.r1086.2650830c**；appId=**10428**；install=`2026-08-02` | 同上 |
| Shizuku 后端 | **正在运行**：`shizuku_server`（uid shell/PID 30078，UID **2000**=ADB shell 非 root）；manager 进程 `moe.shizuku.privileged.api`(u0_a428) 存活；另有第三方 `li.songe.gkd:shizuku-user-service` | `ps -A` |
| 前台 Activity | `moe.shizuku.privileged.api/moe.shizuku.manager.MainActivity`（Shizuku manager 在前台） | `dumpsys window mFocusedApp` |

## 关键边界 / 不可推断项

- **二进制不可区分**：设备已装 `versionCode=120 / 1.2.0` 与 S5 候选 `app-debug.apk` 的 package/versionName/versionCode **完全一致**。仅 `pm path`/`dumpsys` 证明"装的是一个 120/1.2.0 debug 包"，**不能证明装的就是本 S5 产物**——S5 候选 215,183,771B/SHA256 `E616434B…` 未 pull 对比（任务禁 pull APK）。已装包 install 时间 `2026-10-16 20:22:31` 为唯一区分线索，需主控判断是否即本次部署。
- **授权运行态未验**：`shizuku_server` 存活 ≠ Jiii debug 已获 Shizuku 授权；`dumpsys package` 无 per-app Shizuku 授权记录可读（授权存在 Shizuku 服务端，非 package 元数据）。**不猜 grant 状态**。
- **AppOps**：`GET_USAGE_STATS` 对 `jiii.debug` = **allow**（+55m 前），对 `moe.shizuku.privileged.api` = "No operations / default"。
- **运行时权限现状（jiii.debug）**：`POST_NOTIFICATIONS` runtime granted=true（USER_SET）；`SCHEDULE_EXACT_ALARM` install granted=true（但 userId=12/666/999 为 false）；`QUERY_ALL_PACKAGES`/`INTERNET`/`FOREGROUND_SERVICE` 等 granted。
- **多 user 存在**：userId 0/12/666/999 均出现——受限执行若按 `--user <trusted>` 需用真实安装 UID 的 userId，不得默认 user 0（S1 契约已要求）。
- 前台是 Shizuku manager，**未启动/未切到 Jiii**（未做启动切换）。

## 下一步最小有界验收建议（供主控决定，本任务不执行）

1. 若需确认"设备装的就是 S5"：取本 S5 APK 的 `cert`/`dumpsys package` installer/`pm dump` signing cert 与设备已装包比对，或对 S5 APK 做 `aapt dump badging` 与设备记录一致性核对（仅只读）。
2. 最小 Shizuku 验收：用户显式在前台 Jiii（启动）→ `ShizukuBridge.getSnapshot` 读 `binderAlive/permissionGranted/state/backendUid/backendVersion`（预期 binderAlive=true、uid=2000、version=13x）→ `requestPermission` 单次 → `grantPermission {capability}` 逐项 `notifications→usageAccess→overlay→exactAlarms`，每步后 Android 读回。全程单 device `10AF681LPP001F7`、限定 debug 包、不任意 shell、不读业务数据。
3. 失败/拒绝/不再询问各保留真实 outcome（alreadyGranted/granted/unconfirmed/unsupported/unavailable/failed），不把 exit0 当成功。

## 副作用清单

- **零副作用**：全程只读 `adb devices/getprop/pm path/dumpsys/ps/appops/dumpsys window`；未安装/卸载/clear/force-stop/启动/切应用/截图/UI dump/读业务数据/配置/密钥/规则/授予或撤销权限/改设置/网络调用/pull/任意 Shizuku shell/adbkey 读取/harness。
- 写入：本卡 + ignored `artifacts/S6-DEVICE-READINESS/`（audit.txt + run-*.ps1）。

## NOT RUN

- 构建/测试（已按任务不重复）；设备安装状态仅读未改；未登录/配对/重启 adb；未读 adbkey。
