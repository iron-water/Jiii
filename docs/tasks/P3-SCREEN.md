# P3-SCREEN 熄屏反例复测

原N1，gpt-6-luna/low，原P2 APK不重建，只操作JiiiM1/emulator-5584。起点主控最新HEAD。允许artifacts/P3-SCREEN/**及docs/tasks/P3-SCREEN-handoff.md；不改代码/旧证据、不提交、不清数据、不设置设备密码。

目的：先用无输入时间窗闭合证据，不为尚未确认的故障增加诊断构建。

1. 核对P2包hash。UI创建当前有效的Settings avoidApp规则，1分钟冷却，保留旧规则。记录规则ID与事件基线。
2. 匹配提醒后，电源关闭屏幕，命令前后分别打印设备date与/proc/uptime；确认Asleep。之后至少两轮冷却时间不发任何输入。
3. 每隔约30秒仅只读采样Power状态、设备date/uptime、该规则事件；等待分段不超过60秒。务必在任何唤醒输入之前完成最终Asleep+偏好快照并落盘。若无新事件，该采样时间窗内熄屏反例通过；只声明采样覆盖范围，不能宣称所有熄屏均通过。
4. 唤醒命令前先记device date/uptime，输入后再记，不用命令尾部时间代替输入时间。最终停止服务，记录权限及状态。真实keyguard因设备无锁保持NOT RUN，不扩大设备设置。

若发现新事件，且无输入窗口中Power样本均Asleep，保留原始时间序列并报告疑似，后续再诊断构建捕获同一时刻状态。禁止时间线推断升级为确认根因。交接stoppedWriting=true主动回传。
