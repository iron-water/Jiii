# M2B 最小观察时间线派工

依赖：M2a已通过模拟器核心验收，CONTRACT M2b主控冻结。主控负责接口、复核、集成；两个原受管会话独立新树并行，最多两人。

N3 原生：难度中高，推荐gpt-6.1-sol/high用于采样生命周期/持久化实现；测试lead与整合验证必须devin/swe-2。允许app/android/app/src/main/java/com/mindful/android/supervision/**及对应src/test/**、docs/tasks/N3-handoff.md。实现Observation追加/快照/去重/服务生命周期与真实状态原因。不改Gradle、Manifest、入口、共享协议。实现可直接跑无模型编译命令；不得再启动高价模型做测试lead。保留既有27测试，新增反例不替换失败测试。

U3 界面：难度中，推荐devin/swe-2。允许app/lib/features/supervision/**、app/test/features/supervision/**、docs/tasks/U3-handoff.md。兼容解析与独立观察列表、原因中文、采样/中断边界，既有代次/busy保护不退化；无需新增依赖/路由。不等待原生，fake验证但不冒称设备通过。

允许各自树ignored本地工具配置/缓存，读取主控.tools与SDK路径，不改主控/全局配置，不提交生成物。先采集实际起点HEAD，结束再采集，不沿用旧卡。提交实现，卡记录implementationCommit，提交卡后主动回传最终HEAD，stoppedWriting=true，等待主控确认再接新任务。失败阻塞即时回报、保存证据并落卡，禁止无卡结束。禁止推送、改写历史、删树、登录付费、操作设备。原先所有卡保留不覆盖。
