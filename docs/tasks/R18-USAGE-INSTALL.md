# R18-USAGE-INSTALL

难度低，显式免费devin/swe-2/high。主控threadId=01a13916-2d49-7073-9078-6fd144498681。主树起点f98b307；依赖N8/V17审核集成与84项原生回归/构建均已通过。

目标：仅最新时长候选保留数据安装验收，不复验系统重启，不伪称真实时长精度已验证。唯一安装源绝对路径C:/Projects/Jiii/artifacts/releases/Jiii-usage-clip-debug.apk，SHA256 B702E317BA4A5A05F8BE84CD4338BCF03E8B53E1061EAFF4E2F9F2816E353C44。先核本地hash，设备归属及旧数据基线；install-r一次，记录实际命令/输出/退出码；pm path拉取实际base.apk并核hash再认安装成功。保留拉取产物及hash记录，不删证据。

仅JiiiIntegrationOnly/emulator-5586，正常启动一次，禁止其他AVD尤其5554/5584。若已有活动实例/前态监督开启/配置变化先报告，不覆盖未知状态。纯ADB/现有jiii-control.ps1，安装前后完整读取supervision_v1 prefs和ai_policy_config.json至证据目录，规范JSON逐字段比较（含draftOperations与全部19观察/规则/状态/反馈）；snapshot前后逐字段比对，enabled/serviceRunning都应false、dumpsys无监督服务。可只读apps验证provider工作，不改规则/配置/反馈/权限/白名单，不启动监督，不reboot，不harness/卸载/clear/wipe，不GUI/真实AI/外网。读不到字段或无备份如实标未验证，不从snapshot推断原始账本。收尾停止自有5586、保留AVD。

允许写主树artifacts/R18-USAGE-INSTALL/及docs/tasks/R18-USAGE-INSTALL-handoff.md，禁止源码/共享文档/构建/提交主树；保护adbkey，不触全局。有限一次安装，失败即主动回报原错/副作用，保存卡与恢复，禁止静默停等。卡记录实际HEAD、绝对路径、状态/证据/比较结果、未验证、临时设备服务权限与恢复、stoppedWriting=true；写卡读回后主动回传主控并核工具成功。实际时长查询流无调试接口，本包安装验收不冒称该系统链已测。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
