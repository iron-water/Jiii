# V19-USAGE-CONTROL

依赖：D3停写交付由主控审核整合，主控provider/CLI接线提交完成后才启动；具体源码HEAD由派单明确。难度低；显式免费devin/swe-2/high。

主树C:/Projects/Jiii，完整testDebugUnitTest实际XML计数/失败错误跳过、正常产品flutter build apk --debug --no-pub，产物另存artifacts/releases/Jiii-screen-usage-debug.apk记录完整hash/size/源码与收尾HEAD。原84+新增D3按实际数；CLI23已单独通过，不无改动重跑。JDK21与现有SDK、JAVA_TOOL_OPTIONS整串-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1，日志实际生效为准。检查合并清单debug入口仍DUMP、release来源未出现provider（只读源边界/已有清单，不为了检查重新build release）。不把纯函数/构建当真实UsageStats系统验证。

允许artifacts/V19-USAGE-CONTROL/、正常ignored输出、docs/tasks/V19-USAGE-CONTROL-handoff.md，禁止源码/共享记录/提交主树。无设备/GUI/harness/卸载清数据/权限/全局设置/真实AI，不触adbkey。失败立即报告实际错误及副作用，卡记录passed/failed/notRun边界；成功同样卡可读+主动回传工具成功+stoppedWriting=true，主控收取。Flutter内部自动retry必须读完整日志如实区分尝试，不只截末行。

主控threadId=01a13916-2d49-7073-9078-6fd144498681。
授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
