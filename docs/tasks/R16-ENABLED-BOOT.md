# R16 开启态系统启动恢复

依赖V15候选构建结束并释放资源，不与重型构建并发。免费devin/swe-2，唯一JiiiIntegrationOnly/emulator-5586，纯ADB/直控脚本；不GUI、不授改权限、不添加系统白名单、不改规则/配置。

已保存fixture均停用/过期，先核snapshot确保无会触发提醒的规则，再直接开启监督并以dumpsys确认真实服务运行；保存全部基线及boot id。仅guest OS reboot一次，证明boot id改变并观察boot receiver是否恢复真实服务，不能只看enabled标志。若OS拒绝则记录实际log与配置/服务状态，不绕过。保存session变化、旧规则/版本/反馈是否保留，区分新session新增观察与丢数据。最终关闭监督并核实际off，停自己AVD保留。

boot接收未触发（例如force-stopped状态）与接收后FGS拒绝必须分开，日志证据不足不猜根因。失败即时回主控；最多一次重启，不重装/清数据/harness/改其他设备。交接卡含实际HEAD/命令/退出/原始证据/恢复、pass/fail/notRun、stoppedWriting并主动回传。该项不替代真机/OEM验收。
