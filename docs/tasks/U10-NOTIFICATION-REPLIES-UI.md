# U10-NOTIFICATION-REPLIES-UI

难度中高（持久成功语义、异步UI），推荐gpt-6.1-sol/high实现；测试执行另派devin/swe-2/high免费。真实独立tree路径及包含冻结契约的起点由主控派单，禁止默认旧tree。

完整读AGENTS、PLAN/STATUS/CONTRACT与NOTIFICATION-REPLIES-CONTRACT。仅允许app/lib/features/notification_replies/**、app/test/features/notification_replies/**、docs/tasks/U10-NOTIFICATION-REPLIES-UI-handoff.md。禁止导航/监督页/主入口/native/pubspec/依赖/旧feature修改，主控负责接线。与N10原生执行者独立文件，不互改。

完成冻结snapshot/channel/Api与中文收件页；明确reviewed只代表查看，不代表改规则或AI处理。“用作策略草案”仅回调原文/本地预填，“打开监督页”仅通用入口；无回调诚实禁用。不解析自然语言、不访问模型/保存密钥，不导入调试控制或第三方通知。保留失败列表、一次操作防重复、代次/销毁/恢复处理、严格且不可变数据边界；有意义fixture测试覆盖旧读/写失败/迟到/回调/非法snapshot/Unicode，不写只镜像实现的冗余测试。

强实现lead写测试源码不跑测试/编译/build/设备/模型试跑；可format/静态diff，不冒称已验证。所有成功/失败/阻塞/部分完成均实现提交及交接卡，卡读回后停写stoppedWriting=true，实取真实finalHEAD主动回传主控，检查发送成功；卡列tree/implementationCommit/改动/实际验证/未执行未验证/副作用恢复/入口接线，消息失败最终写“主控回传失败”。禁止push/历史改写/删tree/全局修改/读取adbkey。

主控真实threadId=01a13916-2d49-7073-9078-6fd144498681。授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
