# R3-TIMELINE M2b 设备验收交接

- task: R3-TIMELINE
- status: partial（adb 设备连接丢失，权限撤销项 notRun；已通过项不受影响）
- 工作树: C:\Projects\Jiii（主控树，仅写 artifacts/R3-TIMELINE 与本卡，未改源码/提交/推送）
- 开工 HEAD: `18eef7155c47dbe1d0ab87ef17224fc836bb852a`
- 结束 HEAD（卡写前实测）: `d0cacff4b753a6dcf256c8bdea275cd5c4aa2276`（主控文档提交推进，本任务未提交）
- 模型: devin/swe-2（免费）；测试执行者为普通 adb/UI 命令，无模型 API 调用
- 设备: emulator-5584 / sdk_gphone64_x86_64 / Android 16 (API 36)
- 包: com.mindful.android.jiii.debug, versionCode 120, versionName 1.2.0
- APK: artifacts\releases\Jiii-M2b-debug.apk, SHA256=`C48EB7E4549F6C2CE649B465C9E386DEC57BFDB799BF5B14DB7A70F005D0C909`
- 安装: `adb -s emulator-5584 install -r` Success，lastUpdateTime=2026-10-14 17:48:38，数据保留（7 条旧规则、全部事件/反馈在）
- 验收时段(设备 GMT): 2026-10-14 17:48 – 18:01（连接丢失）
- 证据目录: C:\Projects\Jiii\artifacts\R3-TIMELINE\

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 固定 M2b 包 install -r 保留数据 | passed | install.txt / installed-version.txt：Success，versionCode 120，lastUpdateTime 17:48:38，旧规则/事件/反馈均保留 |
| 停用态旧观察/手动刷新不新增 | passed | prefs-disabled-baseline.txt 无 observations 键；refresh-disabled.txt md5 一致后刷新键仍缺席（getSnapshot 兼容缺省空） |
| 启用→serviceStarted 新 session | passed | enable2.txt/obs-settings.txt：serviceStarted, sessionId=5d8bfa29-…, reason=service_started |
| 真实切换 Settings/Launcher/Jiii 前台记录 | passed | obs-switches.txt：foreground × 3（com.android.settings, com.google.android.apps.nexuslauncher, com.mindful.android.jiii.debug），全部 usage_event，同 session |
| 同状态连续轮询不重复 | passed | obs-same.txt：Settings 前台持续 ~18s 仍 count=3，无重复 foreground |
| UI 观察时间线渲染 | passed | u-tl6.xml + screenshot-timeline.png：观察时间线、采样/中断标注、前台应用/无法确定前台/服务启动条目中文显示 |
| 熄屏 screenOff，packageName=null，广播/轮询去重 | passed | obs-screenoff1/2.txt：screenOff reason=screen_off packageName=null，两次采样间 count 保持 6 |
| 唤醒后恢复已知前台 | passed | obs-wake.txt：新 foreground com.android.settings usage_event，screenOff 上方正确追加 |
| 未知→已知恢复追加 | passed | 启动首条 unknown/foreground_unknown → 首个 foreground usage_event（obs-settings.txt） |
| UI 停用→serviceStopped/service_disabled | passed | obs-stop2.txt：serviceStopped reason=service_disabled；enabled=false，dumpsys service 计数 0 |
| 停用后刷新/等待不新增观察 | passed | obs-stopped-wait.txt vs obs-stopped-refresh.txt：id 序列完全一致（9 条） |
| 再启用新 session 允许同状态首条 | passed | obs-start2.txt：新 session 71aa65d0 的 serviceStarted + foreground_unknown |
| 停用 + force-stop + 重开，旧观察持久化且不补造停止事件 | passed | obs-after-restart.txt：12 条保留；session2 的 serviceStopped/service_disabled 由停用写入（无二次 stop 事件）；PID 18141→18912 |
| 结构化字段完整性 | passed | 全部记录含 UUID id/sessionId、atMs、elapsedMs、kind、可空 packageName、固定 reason 枚举 |
| keyguard_locked（真实锁屏） | notRun | 设备无锁屏，不允许设密码；熄屏不触发 keyguard_locked |
| 撤销 usage 访问→permission_revoked 停止 | notRun | 见阻塞段：adb 连接在 force-stop 后丢失，无法执行 |
| 最终收尾：服务停用/权限恢复/数据保留 | passed-with-caveat | 断连前最后一次实测 enabled=false、SupervisionService 计数=0；三项权限全程 allow/granted 未改动；数据保留已证。断连后无法重新读取实时状态，如实标注"最后实测于断连前" |

## 观察时间线快照（最终 12 条，新→旧）

| # | kind | package | reason | session |
|---|---|---|---|---|
| 1 | serviceStopped | null | service_disabled | 71aa65d0 |
| 2 | unknown | null | foreground_unknown | 71aa65d0 |
| 3 | serviceStarted | null | service_started | 71aa65d0 |
| 4 | serviceStopped | null | service_disabled | 5d8bfa29 |
| 5 | foreground | com.mindful.android.jiii.debug | usage_event | 5d8bfa29 |
| 6 | foreground | com.android.settings | usage_event | 5d8bfa29 |
| 7 | screenOff | null | screen_off | 5d8bfa29 |
| 8 | foreground | com.mindful.android.jiii.debug | usage_event | 5d8bfa29 |
| 9 | foreground | com.google.android.apps.nexuslauncher | usage_event | 5d8bfa29 |
| 10 | foreground | com.android.settings | usage_event | 5d8bfa29 |
| 11 | unknown | null | foreground_unknown | 5d8bfa29 |
| 12 | serviceStarted | null | service_started | 5d8bfa29 |

无正文/截图/页面文字采集记录；截图仅作 UI 渲染证据。

## 阻塞与断连经过（如实记录）

- 18:01 前后执行 `am force-stop com.mindful.android.jiii.debug` 后重开 Jiii 成功，观察到 12 条持久化数据。
- 随后 adb 连接 emulator-5584 断开，`adb devices` 连续 ~2 分钟空列表。
- 收到阻塞回报后曾执行 `adb kill-server` + `adb reconnect`（约 18:02 本地时间），daemon 重启正常但无设备列出；同时本机无可确认的 qemu/emulator 宿主进程记录（只读进程枚举未见 emulator-5584 后端进程）。
- 模拟器窗口宿主进程未确认存活；不重启发/关闭任何模拟器，不继续全局 adb 操作。
- 一次限定目标恢复 `adb reconnect device` 未恢复（无在线目标）。
- 结论：权限撤销验收无法执行，标 notRun；断连为环境连接故障，非应用行为失败。

## 最终设备状态（断连前最后实测，GMT 17:59:28）

- enabled=false；SupervisionService 未运行（dumpsys 计数 0）
- GET_USAGE_STATS=allow, SYSTEM_ALERT_WINDOW=allow, POST_NOTIFICATIONS granted（全程未改动）
- 全部规则/事件/反馈/12 条观察保留；Jiii 进程 PID 18912 在前台

## 未验证项汇总

- 权限撤销的 permission_revoked 停止原因（设备断连阻断）。
- 真实 keyguard_locked（设备无锁屏，不允许设置）。
- OS 级 reboot（emulator adb reboot）、物理存储崩溃一致性——属于既定未验证边界，本包未计划也未执行。
- 200 条上限/时钟回拨/写盘失败已由 N3 模块反例覆盖，不为设备验收改系统时钟/偏好。

stoppedWriting=true
