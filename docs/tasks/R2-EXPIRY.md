# R2-EXPIRY 暂停跨重启与自然到期

原N1会话，显式免费devin/swe-2，原M2a包不重建。只操作JiiiM1/emulator-5584与Jiii debug包；只写artifacts/R2-EXPIRY/**及docs/tasks/R2-EXPIRY-handoff.md，不改源码/偏好/系统时钟、不提交、不清数据。保留旧数据。

补R2未执行两项，不重复整套。UI创建当前开始且结束晚于现在至少20分钟的新task规则，基线提醒后UI延期10分钟；读取真实untilMs与版本，不能把规则结束等同暂停自然到期。

暂停仍未过期时，UI停止服务，force-stop仅本包并重新打开。通过UI与只读prefs核对同版本、同untilMs及同operationId保留；再次启用监督，记录实际进程PID变化。不使用resume，不再发snooze，不改时钟或偏好。

等待真实untilMs（分段<=60秒，每隔约1分钟只读记录设备date/uptime、服务与event数，不连续长sleep）。到期前无新task通知/事件；到期后约两轮轮询内，task重新产生真实系统通知及事件，规则仍未结束。若超过预期未送达先采权限/服务/频道/事件证据，报真实失败，不盲重试。可以正常等待10分钟，独立执行不应因节省等待而跳过关键验收。

最终UI停止服务、确认enabled=false/无service、权限不变、数据保留。卡逐项passed/failed/notRun、记录原untilMs、重启前后PID和原始偏好、到期前后通知/事件时间、HEAD/hash及stoppedWriting=true。失败/阻塞立即主动回报并落卡；读回后回传确认成功。
