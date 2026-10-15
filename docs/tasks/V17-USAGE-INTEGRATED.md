# V17-USAGE-INTEGRATED

依赖：N8主控审核并整合后才启动（具体源码HEAD由派单提供）。难度低，显式最低成本devin/swe-2/high。主控threadId=01a13916-2d49-7073-9078-6fd144498681。

任务：主树C:/Projects/Jiii正常原生回归testDebugUnitTest（含新ScreenUsageIntervalTest六项、既有72项与debug协议6项，预期84项但以XML实数为准），通过后正常产品flutter build apk --debug --no-pub。源码只改原生helper与测试，Flutter无变更，不重复Flutter94或系统重启试验。

允许写：artifacts/V17-USAGE-INTEGRATED/、正常ignored构建输出、docs/tasks/V17-USAGE-INTEGRATED-handoff.md；产物另存artifacts/releases/Jiii-usage-clip-debug.apk并记录源码HEAD/字节数/完整SHA256。不写源码或STATUS等共享记录、不提交主树。显式JDK21与现有SDK，JAVA_TOOL_OPTIONS沿V16已成功进程低内存设置并核日志实际生效，不修改全局或杀他人进程；脚本支持参数先读。禁止设备/GUI/harness/卸载/清数据/权限/网络模型请求，不触adbkey。

失败立即主动报真实步骤/错误/副作用，有限可修工具调用错误，不重写实现、不无限重跑。收尾卡+主动回传+stoppedWriting=true，真实HEAD（文档并行推进可说明源码提交与收尾HEAD），日志/XML计数/退出码、未完成、临时状态与恢复结果、源包未安装/无真机系统UsageStats验证等边界均须如实。主控核停写和证据后提交卡。不要把纯函数验证说成系统时长精确性验收。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
