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

### A. 全部 dropbox ANR 早于 Jiii 通知/回复，属开机启动风暴

`dropbox-dump.txt` 共 11 条 `system_app_anr`，时间戳 **09:53:13–09:56:07**；另 1 条 `SYSTEM_BOOT` @09:55:15（line 10676，Build `sdk_gphone64_x86_64/emu64xa:16 userdebug`）。AVD 09:48:54 启动、09:53:14 boot_completed（R29 卡）。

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

**确认**：唯一 Process=`com.android.systemui` 的 ANR 仅 line 2566 一条（09:54:17）。R29 卡"11 条全部 Process=com.android.systemui"表述**不准确**——其余 10 条为 phone/gms/as/inputmethod/wellbeing 启动期 ANR。Jiii 通知发布 10:01:11 与回复接收 10:02:51 均**晚于最晚 ANR（09:56:07）约 5–7 分钟**。

### B. SystemUI ANR 栈为启动期 Dagger 组件构造，非 Jiii 路径

`dropbox-dump.txt` line 2655+：`pid 1188 com.android.systemui`，`"main" prio=5 tid=1 Runnable`，栈顶 `NavBarHelper.<init>` → `DaggerSysUIGoogleGlobalRootComponent$SysUIGoogleSysUIComponentImpl$SwitchingProvider.get*` / `dagger.internal.DoubleCheck.get` 长链构造。Subject `executing service .SystemUIService, waited 34713ms`；对应 `Blocked in handler on ActivityManager for 15s`。**栈无任何 com.mindful/jiii 帧**，CPU 采样窗 09:53:42–09:54:08 `com.android.systemui` 仅 7.5%。这是 SystemUI 自身启动期组件初始化阻塞。

### C. Jiii 与 ANR 时间窗的唯一重叠

`dropbox-dump.txt` line 10722（在 09:56:07 gms.persistent ANR 条目的 CPU 采样窗 09:56:01–09:56:06 内）：`11% 3501/com.mindful.android.jiii.debug: 4.3% user + 6.6% kernel`。这是 Jiii **在该 ANR 时段作为普通前台进程消耗 CPU 的证据**（对应 R29 卡 monkey 拉前台阶段），但它**不是该 ANR 的 Process 主体**（主体 gms.persistent）。**确认因果链不成立**：Jiii 出现在 CPU 列表≠导致 SystemUI ANR；SystemUI ANR 栈在 09:54（Dagger 构造）发生时，无证据 Jiii 已在其关键路径上。

### D. 10:03 的"System UI isn't responding"弹窗 ≠ 09:54 那条 ANR

`shot-inbox-page.png`（10:03:43 UTC）为弹窗截图。`logcat-systemui-anr.txt`（截取 10:05:44–10:10:47）显示 SystemUI **反复重启**：AconfigPackage 重初始化对应 PID 6630→6708→6727→6793→6815→6862→6885（7 个不同 PID），并伴 `Slow dispatch took 43ms/227ms wmshell.main`。这是**持续性 SystemUI 不稳定（反复进程重启）**，其 dropbox 记录在 10:00:48 后仅剩 `system_server_strictmode`（非 ANR）。弹窗的直接成因是这段反复重启期间某次未响应，而非 09:54 那次 Dagger ANR——两者时间上不连续，**不能当作同一事件**。

## 确认 vs 假说 vs 缺失

**确认**：全部 dropbox ANR 在开机风暴（09:53–09:56）且 Process 均非 Jiii；SystemUI 唯一 ANR 栈为 Dagger 构造；Jiii 通知/回复晚于全部 ANR ≥5 分钟；10:03 弹窗时段 SystemUI 处于反复重启态。
**假说（非确认）**：10:03 弹窗的具体触发帧未捕获（logcat 截取起点 10:05:44 晚于弹窗，且 dropbox 无 10:0x 的 system_app_anr 条目）。可能为重启循环中某次短暂未响应被 SystemUI ANR 监控弹窗，但无对应 dropbox/trace 支撑，**不据此断言应用无责或有责**。
**缺失**：Jiii 安装/首次启动的精确时间戳（`apk-hash.txt` 仅 pm path+sha256，无安装时间；dropbox 无 install 条目）；`trace_*`/`temp_anr_*` 文件因 user-build 权限无法 pull；10:03 弹窗对应的 ANR dropbox 条目不存在或已随 SystemUI 重启丢失。按派单口径**明确为缺失**，不补造。

## 可执行最小下一步

1. 若需定位 10:03 弹窗成因：**复用现有 AVD 冷启动一次**，在展开通知前先 `adb logcat -b all -v threadtime > logcat-full.txt` 持续记录，重现展开/回复路径；若 SystemUI 再弹窗，logcat 会给出该次 ANR 的 `am_anr`/`ActivityManager` 行与 `data_app_anr`/`system_app_anr` 时间戳（比当前仅 strictmode 时段的 logcat 更有指向）。这是单次受控重开，非无限重启。
2. 若 SystemUI 反复重启本身即为待查问题：当前 PID 反复变 + `AconfigPackage` 重映射指向 system_ext 映射异常或 wallpaper/ImageWallpaper 绑定循环（栈中 `ImageWallpaper` 出现在 SvcBind 记录），属平台/镜像层面，**与 Jiii 代码无关**，可在无 Jiii 的干净 AVD 同镜像复现以隔离。
3. **不推荐**：重启凑图、wipe、加 debug 后门、付费工具或改全局。

## 边界声明

本卡仅整合既有取证文件的时序与栈信息，区分确认/假说/缺失；不构成对 SystemUI ANR 根因的设备级诊断，也不替代 R29 未完成的收件页 UI 验收。空 anr-first/logcat-anr/dropbox-list 均未当证据；shot-inbox-page 如实记为 ANR 弹窗而非收件页。