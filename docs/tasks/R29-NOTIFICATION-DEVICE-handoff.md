# R29-NOTIFICATION-DEVICE 交接

- status=partial（RemoteInput→本地收件回执已实测通过；收件页/已查看/草案预填因 SystemUI ANR + onboarding 阻塞未验证）
- worktree=`C:/Projects/Jiii`（主树）
- HEAD=派单时 source `2b6adbc`；收尾时主树 `18b5df4238019545101b556f8fa9705cd49f8c0b`（主树已由其他线程推进，本会话未改产品/测试/依赖）
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- 候选 APK=`artifacts/releases/Jiii-notification-replies-debug.apk`，SHA256=`A85A26A3AFFF2DFFE5E520743BFFF97629F1B3266D5BCB5206B68DDDB0FB079B`（215,183,771 B；设备端 `sha256sum base.apk` 与候选逐字节一致，见 `apk-hash.txt`）
- stoppedWriting=true

## 设备环境

- 新建独立 AVD `JiiiNotificationAcceptance`（仿 JiiiIntegrationOnly 硬件配置，android-36/google_apis/x86_64；已核 config.ini 无 userdata/旧路径引用）。端口 5588。
- `-no-snapshot-load -no-snapshot-save -wipe-data` 单次启动，09:48:54 启动 → 09:53:14 boot_completed。仅这一次启动，未重启凑图。结束已杀自己启动的 emulator.exe(PID 44080)/qemu(PID 25620)，`adb devices` 为空；AVD 保留。
- 包首次安装（安装前包不存在）：`pm path` 见 `apk-hash.txt`。无 uninstall/clear-data/test harness。

## 逐项证据

### 已验证（通过）

| 项 | 证据 | 结论 |
|---|---|---|
| 候选安装与 hash | `apk-hash.txt` | 设备上 base.apk sha256=候选 A85A26A3…，一致 |
| 权限授予 | appops GET_USAGE_STATS allow + pm grant POST_NOTIFICATIONS | 成功；首次 setEnabled 报 `usage_access_required`，为权限边界证据 |
| 服务启用 | control snapshot：serviceStarted，serviceRunning:true | 两次 `service_start_failed` 系后台启动限制，monkey 拉前台后 setEnabled ok |
| 规则下发 | `saveRules-args.json`，rule `r29-task-01`，ruleVersion `c575f159-61b1-4695-9de9-4e7802223819` | 产生 publication `d5e94af7-e447-4cc3-a024-975f789749bd` |
| 系统通知 | `notification-dump.txt`（dumpsys notification --noredact） | tag=`jiii_supervision_r29-task-01`，3 动作（已完成/延后10分钟/回复说明），extras 含 publicationId/ruleVersion/replyIdentity |
| RemoteInput 全链路 | `shot-expanded.png`→`shot-reply-tap.png`→`ui-after-text.xml`→`shot-after-send.png` | 展开通知栏→点"回复说明"→EditText `remote_input_text`（hint"填写说明（仅本机）"）→输入并点发送成功。通知变回执"已保存回复，仅保存在本机，尚未调整规则或发送AI"，actions=2（N9 两键保留） |
| 本地收件存储 | `replies-prefs.xml`（run-as 原文） | `jiii_notification_replies_v1.xml` 存 1 条 entry id=`4b0bd9a6-37cc-4e96-8bd0-baff12bbd9cc`，text=`"R29"`，reviewed=false，ruleId/publicationId 与通知一致 |
| 不改规则/不自动 AI | snapshot `final-snapshot.json`（回复发送前） | ruleStates.completed=false、suppressedUntilMs=null、feedback=[]、无 AI 相关字段变化；回执仅本机 |
| 监督关闭恢复 | `setEnabled-off-canonical.txt`（canonical scripts/jiii-control.ps1）+ `final-snapshot-after-off.json` | canonical setEnabled enabled=false 返回 ok，after snapshot：`enabled:false, serviceRunning:false, serviceStopped/service_disabled` |

### 未验证（如实标注）

- **应用内收件页 UI**：未达。deep link `com.mindful.android://open/notificationReplies` 被 onboarding"必要权限"页拦截（`ui-deeplink-inbox.xml`/`shot-deeplink-inbox.png`）；收件列表、已查看标记、草案预填均**未验证**。
- **ADB 输入语言限制**：`input text` 实测只写入 `"R29"`（空格截断/无中文）；中文回复文本未经 adb 验证，prefs 中 text=`"R29"` 如实记录。
- **回复动作完整形状**：经真实 SystemUI RemoteInputView 进入并发送成功；receiver 侧严格白名单未拒绝 → 系统填充形状被接受（本环境 API 36）。

## SystemUI ANR（主控指令：首失败已保留，不归责也不免责）

- 现象：通知展开与回复操作期间，system_app_anr dropbox 共 11 条（09:53:13–09:56:01），全部 Process=`com.android.systemui`（dropbox dump 全文存 `dropbox-dump.txt`；`anr-trace-files.txt` 列 /data/anr 文件；trace 文件 pull 被 user-build 权限挡，正常）。
- "System UI isn't responding" 弹窗截图：`shot-inbox-page.png`（背后仍 onboarding，主控已亲看确认阻塞）。点过一次 Wait 恢复（发生在主控"遇 ANR 即停"指令到达之前）。
- 归责边界：原因未确定，既不归责 Jiii 也不免责；与 R21 记录的平台 SystemUI ANR 同现象。logcat 摘录 `logcat-systemui-anr.txt`。

## 权限/设备状态恢复

| 状态 | 结果 |
|---|---|
| 监督 enabled | 已关闭（canonical 脚本 + after snapshot 双重确认） |
| 规则/事件/prefs | 保留在 AVD 数据内（未 wipe），属新建隔离 AVD 预期残留 |
| 权限 | POST_NOTIFICATIONS/GET_USAGE_STATS allow + deviceidle 白名单 + SCHEDULE_EXACT_ALARM appops allow（后两项为尝试绕 onboarding 所加，仅新 AVD 本包，AVD 保留供复查） |
| 模拟器进程 | 已关闭（PID 44080/25620），`adb devices` 空 |
| AVD | 保留 `JiiiNotificationAcceptance`（含全部测试数据，可冷启复查） |

## 文件命名注意

- `shot-inbox.png`/`shot-inbox-after-wait.png` 实为通知栏截图（误命名，未覆盖首图）；`shot-deeplink-inbox.png` 为 deep link 后被 onboarding 拦截页；`shot-inbox-page.png` 为 ANR 弹窗。
- `final-snapshot.json` 为 setEnabled(false) 之前快照（enabled:true）；最终恢复态以 `setEnabled-off-canonical.txt` + `final-snapshot-after-off.json` 为准。
- `control.ps1` 为本任务自建控制脚本（canonical jiii-control.ps1 的 run-as 探测 `--user 0 true` 在该环境输出异常）；收尾 setEnabled/snapshot 已改用 canonical 脚本验证。

## 未做/边界

- 未重启 AVD 凑图、未 wipe、未点 Skip 绕过（主控指令后停止一切界面操作）。
- 未调用云 AI/未读凭证与根 adbkey/未设 AI 端点；回复文本为合成非敏感字符串。
- 未动产品/测试/依赖/全局配置；未 kill-server；未碰其他设备与旧 JiiiIntegrationOnly。
- 接线需求：无（独立设备验收，非代码交付）。若需收件页 UI 验收，须先解决 onboarding 阻塞或提供 debug 绕过入口——不建议为过测加产品后门。

## 改动清单

仅 `artifacts/R29-NOTIFICATION-DEVICE/**` 与本卡；未提交（artifact 目录按惯例不纳入）。
