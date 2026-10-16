# R20-SCREEN-USAGE

依赖V19主控核新候选hash/测试/停写后才启动，具体hash派单提供。难度低，显式免费devin/swe-2/high，主控threadId=01a13916-2d49-7073-9078-6fd144498681。

仅自有JiiiIntegrationOnly/emulator-5586启动一次，普通install-r新候选一次：源精确绝对路径+本地hash先核，再pull实际base.apk核新hash，证据保留。不允许重复启动/guest reboot/harness/卸载clear/wipe/改权限白名单规则配置/真实AI/GUI点击，不动5554/5584或adbkey。若已有占用/权限不满足/异常退出直接有限失败收尾，不重启凑证据。原始监督prefs与config安装前后及查询前后备份比较；snapshot应该enabled=false/serviceRunning=false、规则/19观察不变。不能用snapshot替代原始账本。

核心只读查询：从设备时钟读取epoch毫秒，构造最多近5分钟且结束不晚于设备当前的screenUsage请求，仅packageNames=[com.android.settings,org.example.never_installed]。允许一次adb am start -a android.settings.SETTINGS使Settings真实前台，确认am输出/当前resumed活动，等待约10秒后读设备end时间；不点任何设置、不改系统时钟/设置。通过screenUsage调用实际ScreenUsageHelper仍运行分支，保存实际JSON。若Settings返回>0秒，仅说明实际UsageStats→helper→provider→CLI链路返回正数，不证明秒表精度；若为空/缺记录如实partial/limited，不断言未使用、不反复启动切换强求正数。

检查response固定有限元数据、所有durationsSeconds键属于请求集合、未安装包不填零，无原始事件/名称/未请求包。再一次非法区间（end<=start）应CLI非0且safe invalid_argument；不改权限来造权限失败。最后原始prefs/config/snapshot比较不变（系统UsageStats会因前台Settings增加真实事件是预期，不能称全设备无写），直接emu kill自有5586保留AVD，再adb devices证明退出。dumpsys/apps额外采集不必要，不重启补。

允许主树artifacts/R20-SCREEN-USAGE/与docs/tasks/R20-SCREEN-USAGE-handoff.md，不改源码/共享文档/构建/提交。成功失败partial均立即/主动回报真实步骤错误副作用，卡列路径HEAD/提交状态/实际验证/未完成/设备权限恢复/stoppedWriting=true，读回后主动回传确认发送成功。只取真实证据，不捏造文件/未执行写通过；主控收卡提交。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
