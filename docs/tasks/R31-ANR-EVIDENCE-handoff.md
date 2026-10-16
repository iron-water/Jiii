# R31-ANR-EVIDENCE 交接

- status=completed（只读取证分析）
- worktree=`C:/Projects/Jiii`（主树，只读）
- 分析时基线 HEAD=`673bec3`（R29 卡落库后、本卡提交前的真实主树 HEAD；R29 收尾时主树为 `18b5df4`，期间主树已推进）。本卡提交后真实 finalHEAD 在主动回传给出
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true

## 范围与方法

仅分析 `artifacts/R29-NOTIFICATION-DEVICE/` 既有文件 + R29 卡。未做任何 ADB/模拟器/进程操作、未重启/清数据/改源码/重跑测试。设备时钟为 UTC，宿主机文件 LastWriteTime 为 UTC-7（已用 epoch ms 换算核对一致）。

## 时钟对齐（确认）

- `replies-prefs.xml` `receivedAtMs=1792144971504` → 设备 UTC **10:02:51**（宿主 03:02:51 -07:00，文件 LastWriteTime 一致）。
- `final-snapshot.json` 事件 `atMs=1792144871929` → **10:01:11**（通知发布）。
- `shot-after-send.png` LastWriteTime 03:02:59（=10:02:59 UTC），`shot-inbox-page.png`（ANR 弹窗）03:03:43（=10:03:43 UTC）。
- dropbox/logcat 时间戳均为 UTC，直接可比。

## 确认事实（含行号）

### A. dropbox ANR 时间戳均早于 Jiii 通知/回复

`dropbox-dump.txt` 共 11 条 `system_app_anr`，时间戳 **09:53:13–09:56:07**；另 1 条 `SYSTEM_BOOT` @09:55:15（line 10676，Build `sdk_gphone64_x86_64/emu64xa:16 userdebug`）。AVD 09:48:54 启动、09:53:14 boot_completed（R29 卡）。多进程在此窗口集中 ANR 可作为**启动阶段异常的事实记录**；"启动风暴/资源瓶颈"作为成因仍属**假说**。

| dropbox 行 | 时间 | Process | Subject |
|---|---|---|---|
| 1121 | 09:53:13 | com.android.phone | Broadcast REFRESH_SAFETY_SOURCES |
| 1993 | 09:53:42 | com.google.android.gms.persistent | ProcessRecord failed to complete startup |
| **2566** | **09:54:17** | **com.android.systemui** | **executing service .SystemUIService, waited 34713ms** |
| 5233 | 09:54:34 | com.google.android.as | startup |
| 5727 | 09:54:35 | com.android.phone | startup |
| 6310 | 09:54:40 | com.google.android.inputmethod.latin | startup |
| 6896 | 09:54:40 | com.google.android.gms | startup |
| 7606 | 09:54:43 | com.google.android.apps.wellbeing | Broadcast LOCKED_BOOT_COMPLETED |
| 8612 | 09:54:44 | com.google.android.gms.persistent | startup |
| 9510 | 09:55:08 | com.android.phone | startup |
| 10687 | 09:56:07 | com.google.android.gms.persistent | Broadcast SIM_STATE_CHANGED |

**确认（事实层）**：Process=`com.android.systemui` 的 ANR 仅 line 2566 一条（09:54:17）。R29 卡"11 条全部 Process=com.android.systemui"表述**不准确**——其余 10 条为 phone/gms/as/inputmethod/wellbeing。Jiii 通知发布 10:01:11 与回复接收 10:02:51 均**晚于最晚 ANR（09:56:07）约 5–7 分钟**（时间先后为事实，不蕴含因果）。

### B. SystemUI ANR 采样栈顶为启动期 Dagger 构造路径（因果未确认）

`dropbox-dump.txt` line 2655+：`pid 1188 com.android.systemui`，`"main" prio=5 tid=1 Runnable`，采样栈顶为 `NavBarHelper.<init>` → `DaggerSysUIGoogleGlobalRootComponent$SysUIGoogleSysUIComponentImpl$SwitchingProvider.get*` / `dagger.internal.DoubleCheck.get` 链。Subject `executing service .SystemUIService, waited 34713ms`；对应 `Blocked in handler on ActivityManager for 15s`。栈**未见** com.mindful/jiii 帧；CPU 采样窗 09:53:42–09:54:08 `com.android.systemui` 仅 7.5%。**边界**：该 Runnable 栈只是采样时刻的位置快照，不能独自证明该构造链造成阻塞；"未见 jiii 帧"也不等于排除 Jiii 对系统侧等待的间接影响。SystemUI 启动期组件构造耗时是**观察到的现象**，其根因未由此栈确认。

### C. Jiii 与 ANR 时间窗的唯一重叠

`dropbox-dump.txt` line 10722（在 09:56:07 gms.persistent ANR 条目的 CPU 采样窗 09:56:01–09:56:06 内）：`11% 3501/com.mindful.android.jiii.debug: 4.3% user + 6.6% kernel`。这仅证明 Jiii **在该采样窗内作为一个进程消耗 CPU**（对应 R29 卡 monkey 拉前台阶段）；它**不是该 ANR 的 Process 主体**（主体 gms.persistent）。**边界**：CPU 列表出现≠导致 ANR，但也不排除 Jiii 前台活动对系统资源/主线程调度的间接贡献；本证据既不支持"Jiii 导致"也不支持"Jiii 无关"的因果断言，仅能记录时序重叠。

### D. 10:03 弹窗与任一具体 ANR 的对应关系未确认

`shot-inbox-page.png`（10:03:43 UTC）为弹窗截图。`logcat-systemui-anr.txt`（截取 10:05:44–10:10:47）中：标 `app=com.android.systemui` 的 Looper Slow dispatch 行其 PID 仍为 **1188**（与 09:54 ANR 同进程），而 6630/6708/6727/6793/6815/6862/6885 等 PID 上打印的 `AconfigPackage: com.android.systemui is mapped to system` 等日志，其中 `com.android.systemui` 是 **aconfig namespace 的映射名**，**不是该日志行所在进程的归属证明**——这些 PID 很可能是每次 uiautomator/dumpsys 等命令派生的 app_process（或其他短期进程），**归属未知**。因此本 logcat **不能证明 SystemUI 反复重启**，更不能由 PID 变化推出 ImageWallpaper 绑定循环或镜像根因；且截取中**未见 `am_crash`/`FATAL EXCEPTION` 行**。10:03 弹窗与 09:54 ANR 在时间戳上无法精确对齐、且该时刻无对应 trace/dropbox 条目可归属，**无法确认其为同次 ANR、后续新发 ANR，或独立未响应事件**。

## 确认 vs 假说 vs 缺失

**确认（事实层）**：11 条 ANR 时间戳 09:53–09:56 且 Process 均非 Jiii；SystemUI 唯一 ANR 的采样栈顶为 Dagger 构造路径；Jiii 通知/回复时间戳晚于全部 ANR 时间戳 ≥5 分钟；10:00:48 后 dropbox 无 system_app_anr 条目、仅 strictmode；logcat 截取时段可见多个 PID（6630/6708/6727/6793/6815/6862/6885）打印 AconfigPackage 初始化日志，但其进程归属未知（可能为 uiautomator/app_process 等短期进程），不能据此认定 SystemUI 重启。
**假说/未确认**：10:03 弹窗与任一具体 ANR 的对应关系未确认；启动风暴/资源瓶颈为成因属假说；"SystemUI 反复重启/崩溃"及 ImageWallpaper 绑定循环根因均未被 logcat 中 am_crash/FATAL 证据支撑（AconfigPackage 日志仅 namespace 映射，不构成进程归属）；Jiii 对系统侧的影响既未证实也未排除。
**缺失**：Jiii 安装/首次启动的精确时间戳；`trace_*`/`temp_anr_*` 文件因 user-build 权限无法 pull；10:03 弹窗对应的可归属 ANR 记录（dropbox 条目或 am_anr logcat 行）不存在或已丢失。按派单口径**明确为缺失**，不补造。

## 可执行最小下一步

1. **先补可归属日志再谈归因**：若需确认 10:03 弹窗对应事件，复用**现有** AVD 单次冷启动，在展开通知前先 `adb logcat -b all -v threadtime` 持续记录并同步 `adb shell dumpsys dropbox --print`，使弹窗时刻能落到具体 `am_anr`/`system_app_anr`/`am_crash` 行或明确无对应条目。这是为**补证据归属**的单次受控操作，非无限重启，也**不建议再建新 AVD 盲重试**。
2. 若仍无对应 ANR 条目，则按"无法归属的未响应事件"记录，停止往 ANR 方向深挖；SystemUI 侧是否有独立稳定性问题需先在**无 Jiii** 的同镜像干净会话中确认 Slow dispatch/进程行为是否复现，再谈根因（当前证据不足以指向任何具体 platform 组件或 Jiii）。
3. **不推荐**：重启凑图、wipe、加 debug 后门、付费工具或改全局。

## 边界声明

本卡仅整合既有取证文件的时序与栈信息，区分确认/假说/缺失；不构成对 SystemUI ANR 根因的设备级诊断，也不替代 R29 未完成的收件页 UI 验收。空 anr-first/logcat-anr/dropbox-list 均未当证据；shot-inbox-page 如实记为 ANR 弹窗而非收件页。