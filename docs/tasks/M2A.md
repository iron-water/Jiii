# M2A 提醒反馈增量

计划：主控冻结CONTRACT的M2a；N2原生与U2界面在独立工作树并行；停写提交交接后主控审核集成，再由最低档模型运行整包及专用模拟器验收。原锁屏和OEM边界继续保留，不阻塞独立功能。

N2：难度中，gpt-6-luna/medium。允许Kotlin supervision/**及对应src/test/**、docs/tasks/N2-handoff.md；实现扩展snapshot、applyFeedback、持久化版本/幂等/状态及service抑制；无Manifest/MainActivity/Gradle修改。必要模块测试显式最低档模型；普通Gradle测试不产生模型调用。依协议实现，不能静默改共享协议。卡记录真实HEAD、提交、实际测试与未验证。

U2：难度中，gpt-6-luna/medium。允许app/lib/features/supervision/**、app/test/features/supervision/**、docs/tasks/U2-handoff.md；实现兼容解析、API反馈、规则操作和状态/记录UI，按协议UUID及读写代次。没有原生模块也可用channel fake验证，不能将fake通过当运行验收。无导航/全局provider/pubspec改动，不新增依赖。

两者只在指定新工作树修改，主控树只读；各自提交实现与卡，卡写implementationCommit，最终回传实际最终HEAD（卡提交可为后续单独提交），stoppedWriting=true后不得继续写。失败/阻塞也立即主动回报、落卡，不静默退出。交接遵循AGENTS强制收尾。禁止推送、删树、历史改写、登录付费、改模拟器或调用外部AI。

构建准备补充：执行者可在自己的工作树创建必要ignored本地配置与标准工具输出（app/android/local.properties、.dart_tool、build等），读取主控已验证工具路径；不改主控/全局配置，不提交生成物，已有文件先读保护。不要求删除有效本地配置。此类准备已授权，直接继续；在交接卡记录配置与ignored状态。
