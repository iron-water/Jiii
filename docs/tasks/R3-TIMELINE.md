# R3-TIMELINE M2b设备验收

验证执行者devin/swe-2免费。复用原N1设备验证会话以延续专用AVD状态，属于验证续接，不把复用当新开发阶段默认。主控树源码只读，只写artifacts/R3-TIMELINE/**与docs/tasks/R3-TIMELINE-handoff.md，不自行提交。

固定artifacts/releases/Jiii-M2b-debug.apk，SHA256 C48EB7E4549F6C2CE649B465C9E386DEC57BFDB799BF5B14DB7A70F005D0C909。只操作JiiiM1/emulator-5584、Jiii debug包，不清数据、不改锁屏/系统时钟、不操作其他设备。先实际采HEAD、包hash与设备权限，保留旧规则/反馈/提醒。

验收最小序列：
1. 安装-r保留数据，监督停用时空/旧观察读取准确，getSnapshot/手动刷新不得新增观察。
2. 启用后serviceStarted新session，约5秒内真实切换Settings/Launcher/本应用，UI时间线和只读prefs记录包名变化。抽样可能漏切换，勿按真实切换时刻或完整使用时长解释。
3. 同一已知前台维持至少3次轮询，连续同状态不重复。进入未知/再已知若设备能触发则验收；无法构造就notRun，不写假历史。
4. 熄屏、唤醒前采样Power+prefs，screenOff packageName=null且轮询/广播不重复；唤醒后再次真实前台恢复，不把唤醒边界事件误归因熄屏。真实keyguard仍无锁则notRun，不设密码。
5. UI停用记录serviceStopped/service_disabled，停止后刷新无新增；再启用产生不同session允许首状态；停止并force-stop本包重开，旧观察持久化，不补造额外停止事件。
6. 可通过系统UI撤销usage访问，验证监督停止/未知及permission_revoked停止原因；随后恢复原权限，保持服务最终停用。系统直接杀进程未回调的停止事件不能保证复现，不能把force-stop结果泛化。

只读导出结构化观察核对id/sessionId/atMs/elapsedMs/kind/package/reason、追加顺序与无正文/截图采集。截图仅测试证据，不是产品采集。200上限/时钟回拨/写盘失败已有模块反例，不为重复设备验收改系统时钟/偏好。

逐项passed/failed/notRun，记录截图/原始快照/命令/设备date+uptime；失败即时主动回传，仍落完整卡。最终enabled=false/无service、权限恢复、保留数据。卡读回，实际结束HEAD独立读取，stoppedWriting=true回传确认送达。
