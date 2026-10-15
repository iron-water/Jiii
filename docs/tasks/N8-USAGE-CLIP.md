# N8-USAGE-CLIP

难度低（窄范围正确性修复），实现/验证显式devin/swe-2/high（免费）。主控threadId=01a13916-2d49-7073-9078-6fd144498681。起点5fc695c，独立受管worktree，具体路径由主控派单提供。

问题：ScreenUsageHelper.fetchUsageForInterval 对仍未结束的resume按end-event.timeStamp累加；事件回溯3小时，因此resume在start前时把区间外时间计入使用时长。已结束分支虽有maxOf(start)，应统一裁剪规则，防负数。不能复用吞异常返回空结果给AI并宣称没使用。

任务：只修单段使用时长与[start,end)交集的计算，两个闭合/仍运行分支共用简洁纯函数（如有必要），正常段不变，start>=end返回空。不改查询回溯时长、不重写活动/多窗口归并、不修全仓上游问题，不新增权限、网络或AI请求、不改监督/共享入口。先实际阅读helper和测试约定再改。

允许路径：app/android/app/src/main/java/com/mindful/android/helpers/usages/ScreenUsageHelper.kt；新增app/android/app/src/test/java/com/mindful/android/helpers/usages/ScreenUsageIntervalTest.kt；docs/tasks/N8-USAGE-CLIP-handoff.md。构建ignored输出及artifacts/N8-USAGE-CLIP允许，不写主树。边界验收：resume早于start且无pause、早于start但pause在内、完全区间内、恰好start/end、完全区间外、反向/零区间；一个真实可运行红/绿反例证明旧end-resume算法过计，不能仅给绿色基线。现有工具链JDK21+低内存JAVA_TOOL_OPTIONS，优先定向Gradle测试，不启设备/GUI/harness，不卸载清数据，不改全局，不真实模型API。失败立即报告，不无限重跑。

交付提交实现/测试，生成并提交交接卡（记录implementationCommit，卡不自指最终提交），最后git rev-parse HEAD回传真实最终HEAD；卡记录status、路径、改动、红绿日志/命令/结果、未验证/未完成、临时权限设备状态/恢复、接线需求、stoppedWriting=true。写卡读回后停写，主动向主控发送并确认消息成功。未运行真实设备/完整产品不得写通过。保护继承文件，不推送/改写历史/删worktree。原会话旧cwd不得误用，所有命令显式新tree。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
