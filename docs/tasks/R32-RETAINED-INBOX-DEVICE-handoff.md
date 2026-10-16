# R32-RETAINED-INBOX-DEVICE 交接

- status=completed（保留数据收件页三项实测通过；UI验收窗口未见ANR/弹窗/断连，启动阶段存在其他系统进程ANR，见下文）
- worktree=`C:/Projects/Jiii`（主树；仅设备验收+本卡，未改源码）
- 执行时基线 HEAD=`1514789597c1ae70a98f16c28ae1cfd4f82a47fd`（派单起点写 596a1ff，主树已推进；本卡提交后真实 finalHEAD 在主动回传给出）
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true

## 范围与遵守

仅在既有 AVD `JiiiNotificationAcceptance`/`emulator-5588` 操作，**一次保留数据冷启动**。未创建/删除 AVD、未 wipe/重装/clear-data/测试 harness、未读根 adbkey、未调云 AI、未授予新权限、未点 Wait/Close/monkey（ANR 绕过）。任务书固定启动参数，无 `-wipe-data`/`snap`/`data` 附加。

## 启动前核查（已存证）

`artifacts/R32-RETAINED-INBOX-DEVICE/pre-launch-evidence.txt`：adb devices 空、port 5588 无监听、无 emulator/qemu 进程；`JiiiNotificationAcceptance.ini` target=android-36、`config.ini`（x86_64/4核/4096MB/dataPartition 6GB/sysdir=android-36 google_apis/gpu=swiftshader_indirect）。启动参数（固定允许集）：`-avd JiiiNotificationAcceptance -port 5588 -no-snapshot-load -no-snapshot-save -no-boot-anim -gpu swiftshader_indirect`。

## 持续日志与时间线（可归属）

- ADB 上线后**立即**启动专属 `adb -s emulator-5588 logcat -b all -v threadtime`，宿主采集进程 PID=27428（`logcat-pid.txt`），原始文件 `logcat-full.txt`（68255 行）。设备时 UTC，host mtime UTC-7。
- 时间线（设备 UTC）：
  - 启动前记录10:26:20 UTC；qemu进程StartTime为03:26:27 America/Tijuana（10:26:27 UTC）。10:27:26为日志采集启动后读取的设备时间，不是模拟器启动时刻；emulator PID=41112，qemu=48168。
  - **10:28:04 `sys.boot_completed=1`**
  - **10:28:17–10:28:44 开机风暴期 ANR**（`am_anr`/`ANR in`）：com.google.android.inputmethod.latin、providers.media.module、googlequicksearchbox:interactor、messaging:rcs、gms.persistent——全部 `ProcessRecord failed to complete startup`/`Broadcast SIM_STATE_CHANGED`，**无 com.android.systemui、无 com.mindful**。
  - **10:29:22 `am_start …MainActivity`**（Jiii 首次拉起，`am_proc_start` uid 10216）。
  - 10:29:21–10:29:39 开机风暴延续：gms/inputmethod/messaging 仍有 startup ANR（`am_anr` 行 27614/28962/31494）。
  - SystemUI 本次启动 `am_proc_start …com.android.systemui … ImageWallpaper` PID=**977**（line 10873–10875），窗口 10:28–10:35 内**无 systemui 的 am_anr/ANR 条目**——SystemUI 保持稳定，未触发 ANR 弹窗。
  - UI 操作全程 10:30–10:33 **无新 ANR**；10:34:46 收尾前设备时间记录。

## 数据保留确认（启动后只读核对）

- APK：pm path `/data/app/~~pu8kUBCycNeO2Bw-8PoMeQ==/com.mindful.android.jiii.debug-WmSa-RYYdDrpkE7WW6KVXw==/base.apk`；`sha256sum`= `a85a26a3afff2dffe5e520743bfff97629f1b3266d5bcb5206b68dddb0fb079b`（与候选 A85A26…079B 逐字节一致）。
- 回复 prefs `jiii_notification_replies_v1.xml`：1 条 id=`4b0bd9a6…`，text=`"R29"`，receivedAtMs=1792144971504，reviewed=false（验收前）→ `reviewed:true`（验收后）。
- 监督 `jiii_supervision_v1.xml`：`<boolean name="enabled" value="false"/>`（验收前/后均 off）。
- 权限（只读记录，未新增）：GET_USAGE_STATS=allow、POST_NOTIFICATIONS=granted（均 R29 既有授权）。

## 逐项验收（真实截图+XML，非文件名判定）

| 项 | 证据 | 结果 |
|---|---|---|
| 首屏"监督与提醒"入口 | `shot-home.png` + `ui-home.xml`：包 com.mindful.android.jiii.debug，按钮"监督与提醒" bounds [522,63][849,189]，非系统弹窗 | PASS，tap (685,126) |
| 监督页 | `shot-supervision.png` + `ui-supervision.xml`："本地监督"页、"启用监督"off、"通知回复"入口 bounds [702,74][828,200]，mCurrentFocus=MainActivity | PASS，tap (765,137) |
| **收件页原文/待查看** | `shot-inbox.png` + `ui-inbox.xml`："通知回复"页，条目显示 **"待查看"**、text=`R29`、"本机收到时间（本地）：2026-10-16 10:02:51"、"来自监督提醒"、说明"回复仅保存在本机；未调整规则、未发送AI"、按钮"标记已查看"/"用作策略草案"/"打开监督页" | **PASS**（R29 未验项1） |
| **标记已查看** | `shot-reviewed.png` + `ui-inbox-reviewed.xml`：UI "待查看"→"已查看"、"标记已查看"按钮变灰禁用；prefs `reviewed:true`（原生成功返回后才落盘） | **PASS**（R29 未验项2） |
| **用作策略草案（仅预填）** | `shot-draft.png` + `ui-draft.xml`："AI 策略草案"页"希望安排的目标"字段已预填 `R29`；HTTPS端点/模型/API密钥全空、"请求端点：未配置"、说明"仅点击生成才联网，无自动重试""确认前不会写入规则"；**未点生成/发送/确认** | **PASS**（R29 未验项3，无 AI 请求） |

## 恢复与残留

- 监督 `enabled=false` 全程未被开启（本任务未调用 setEnabled）。规则/事件/prefs 保留在 AVD 数据内（新建隔离 AVD 预期残留）。
- 自有进程：emulator PID=41112、logcat 采集 PID=27428、派生 qemu PID=48168 已全部停止；`adb devices` 为空；AVD `JiiiNotificationAcceptance` 保留数据供复查。
- 0 字节无效 `shot-home2.png`（exec-out 重定向产物）已删除，不纳入证据。
- 未 kill-server、未碰其他设备/旧 JiiiIntegrationOnly。

## 未验证/边界

- 中文回复文本未经 ADB 验证（`input text` 编码限制沿用 R29 已知边界）；prefs 内 text=`"R29"` 为合成串。
- 锁屏 RemoteInput、OEM、真实 AI 端点、网络发送仍未验；"用作策略草案"只验证预填，未点生成/确认。
- 本次窗口 SystemUI 稳定（PID 977 无 ANR），不代表 ANR 根因已解——R31 的未知项仍未变；开机风暴期系统进程 ANR 持续存在但与 Jiii 无归属关系。
- `monkey` 仅用于 LAUNCHER 首次拉起（10:29:22 am_start），未用于 ANR 绕过；全程无 Wait/Close 弹窗操作。

## 证据文件

`artifacts/R32-RETAINED-INBOX-DEVICE/`：`pre-launch-evidence.txt`、`logcat-full.txt`(68255行)、`emulator-pid.txt`、`logcat-pid.txt`、`shot-home.png`/`shot-supervision.png`/`shot-inbox.png`/`shot-reviewed.png`/`shot-draft.png`、对应 `ui-*.xml`。ignored，未入库。
