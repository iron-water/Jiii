# R6-AI-ENTRY 未授权入口补验

免费devin/swe-2，原产品设备验证会话，主控树源码只读，仅artifacts/R6-AI-ENTRY/**和docs/tasks/R6-AI-ENTRY-handoff.md可写。不提交，显式workdir C:/Projects/Jiii采主控HEAD，同时记录执行线程cwd，不再将旧c0b7 HEAD冒充root/构建输入。

只emulator-5584/JiiiM1，普通install-r固定Jiii-AI-entry-debug.apk，SHA256 E1EE52FE7BF803BE705512ED15FE0AD413AC55D876B37ABDE358F549A4AA0696。先备份监督完整prefs/hash并核签名可替换，安装前后逐key核对8规则/20事件/21观察/6反馈及后续数据、enabled=false/无service。失败禁止卸载/清数据求安装。

当前缺监督权限下：引导页AI入口应清晰可见、不溢出；点击进入真实AI配置页；不填密钥、不点击联网生成，截图+同刻XML。仅保存https://example.invalid/v1/chat/completions与test-model（无网络），退出返回引导仍未完成、Finish Setup仍禁用，重进配置两字段保留且密钥空。不能授予权限/改DB/时钟/全局ADB/运行harness/真实AI。监督入口仍能打开、旧数据保持、服务始终关闭。

结束权限不变，记录当前文件存储配置真实位置（实际FileAiPolicyConfigStore，不写SharedPrefs推测），可只读检查非密钥配置JSON，不读取机器密钥/adbkey。逐项passed/failed/notRun、截图/XML、起止root HEAD/设备时间、原始prefs比较、最终状态。卡读回stoppedWriting=true主动回传确认成功。只验证此入口，不重复之前所有提醒链路。
