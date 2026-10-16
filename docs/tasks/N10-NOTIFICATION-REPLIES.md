# N10-NOTIFICATION-REPLIES 原生执行

难度高（PI、RemoteInput、持久化与并发），推荐gpt-6.1-sol/high实现；测试执行另派devin/swe-2/high免费。起点为包含NOTIFICATION-REPLIES-CONTRACT主控提交，真实独立tree路径由派单提供，禁止默认旧tree。

完整读取AGENTS、PLAN/STATUS/CONTRACT、NOTIFICATION-ACTIONS-CONTRACT及NOTIFICATION-REPLIES-CONTRACT。遵循全部冻结签名/协议/上限/原文隐私/dirty重提/失效发布隔离。

允许路径：app/android/app/src/main/java/com/mindful/android/supervision/NotificationReply*.kt（新Store/Policy/Actions/Receiver/Bridge）；app/android/app/src/test/java/com/mindful/android/supervision/NotificationReply*Test.kt及独立必要fixture；docs/tasks/N10-NOTIFICATION-REPLIES-handoff.md。不得改现有NotificationActions/N9/Service/Store/Bridge/MainActivity/Manifest/Flutter/Gradle/依赖/权限；主控接decorate/receiver/channel。可只读复用现有MemoryPreferences/SharedPreferences fixture，不改其文件。

交付API24+RemoteInput本地收件、持久化和失败回执/新独立channel实现与有意义测试源码；不做云AI/其他应用通知/录音。写测试但强模型不执行测试lead/编译/build/设备，交由免费验证。静态阅读/diff检查可做。异常马上主动报任务ID/步骤/错误/副作用/可独立继续项；失败也必须交接。

实现提交+交接卡提交，卡读回后停写stoppedWriting=true，真实finalHEAD在主动回传给主控，不假自指；包括tree/implementationCommit/变化/实际验证/未执行未验证/副作用恢复与主控接线。确认消息发送成功，失败最终写“主控回传失败”，仅线程final不算交接。不推送/改写历史/删tree/读adbkey/全局修改/AI付费。

主控真实threadId=01a13916-2d49-7073-9078-6fd144498681。授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
