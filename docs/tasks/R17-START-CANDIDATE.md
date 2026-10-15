# R17-START-CANDIDATE

难度低；验证模型devin/swe-2/high（免费）。主控threadId=01a13916-2d49-7073-9078-6fd144498681。起点C:/Projects/Jiii e6cf029，产品源码8a64b11。

依赖V16通过已满足：新包artifacts/releases/Jiii-service-start-debug.apk，SHA256=4924C8D9AA746975898CF93AB2CD46499C6948356BCE5AE2DF24B45E6FEFA19C，215186094B。此前R16是旧包，本次原生boot入口改动，因此仅一次新候选运行复验，不重复Flutter/Gradle。

设备仅JiiiIntegrationOnly/emulator-5586，先核归属、目标package及前态，其他AVD/5554/5584严禁触碰。允许启动自己的AVD一次、仅install-r新包、setEnabled true/false、一次guest OS reboot、只读snapshot/aiConfig/dumpsys/run-as数据备份及emu kill自有5586。禁止harness、卸载/clear-data/wipe、改权限/白名单/规则/config、真实AI/外网/GUI；若已有AVD活跃、权限不满足或数据有意外变化立即阻塞回报，不绕过。保护adbkey。启动参数沿R16，不改系统/全局配置。

验收：安装前完整相关数据备份、安装成功/包hash；前态snapshot→启用并等待真实serviceRunning+dumpsys FGS；记录本轮启用session；guest reboot用boot_id与uptime证明；等待真实新PID/FGS运行及新session（不得把reboot前session当后态）；两规则全字段/ruleStates/反馈/草案操作记录及旧obs逐条保留，配置后态实读一致。最后关闭监督、snapshot与dumpsys确认off，停止自有5586保留AVD。启动接受!=运行；系统允许列表限制必须记录。不得为了凑证据反复重启，不主动模拟失败返回；null拒绝运行路径仍记未验证。

允许写主树artifacts/R17-START-CANDIDATE/与docs/tasks/R17-START-CANDIDATE-handoff.md，构建源码不动。先读AGENTS/PLAN/STATUS/CONTRACT及R16修订卡复用真实命令。失败/阻塞立即主动回报步骤/实际错误/副作用/可继续工作，再恢复和写卡，不静默结束。结束卡记录status、绝对工作树、真实HEAD、提交/未提交、改动与证据/验证/未完成、临时权限服务设备、恢复与stoppedWriting=true；写入读回后主动发送主控确认成功。主树不提交，由主控核对收取。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
