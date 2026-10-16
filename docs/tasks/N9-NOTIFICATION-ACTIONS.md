# N9-NOTIFICATION-ACTIONS

难度：中高（Android动作身份、过期/重放与锁屏）。推荐实现模型 gpt-6.1-sol/high；测试lead另派devin/swe-2/high免费。主控threadId：01a13916-2d49-7073-9078-6fd144498681。

起点：包含本任务与NOTIFICATION-ACTIONS-CONTRACT的主树提交，由主控提供独立受管worktree实际路径；禁止使用会话默认旧tree。先读AGENTS、PLAN/STATUS/CONTRACT、ANDROID-NOTIFICATION-INTERACTION和NOTIFICATION-ACTIONS-CONTRACT。

允许路径：app/android/app/src/main/java/com/mindful/android/supervision/NotificationActions.kt、ReminderActionReceiver.kt、必要N9命名纯策略辅助、SupervisionService.kt（只通知构造接线）；app/android/app/src/test/java/com/mindful/android/supervision/NotificationActions*Test.kt、ReminderAction*Test.kt及必要N9测试fixture；docs/tasks/N9-NOTIFICATION-ACTIONS-handoff.md。禁止Manifest/MainActivity/Bridge/Store/Rules/Gradle/Flutter/依赖/权限改动；主控接Manifest。不改原图标技术ID/品牌版权。

交付最小可用增量：正文/常驻通知进入监督页，API31+认证动作complete/snooze10/allow5，低版安全回应用确认，版本与operationId固定、显式immutable PendingIntent、private锁屏；复用applyFeedback，失败不冒成功。严格服从冻结契约，不扩成AI聊天或通知读取。

实现者写有意义定向测试，但不使用强模型执行测试lead/模型试跑/构建；可静态审查/格式核对。无设备、AVD、网络AI、密钥、付费、全局修改、push、历史改写、worktree删除。若需要共享改动或无法安全执行，立即报主控具体步骤/错误/副作用/独立可继续项。

无论completed/partial/blocked/failed都提交实现（有则）和卡，卡包含真实路径、implementationCommit、变更、证据、实际验证/未执行/未验证、待主控接线、临时状态与恢复、stoppedWriting=true。提交卡后读回、停止写入，实取最终HEAD，主动send_message_to_thread回传主控，确认发送成功；失败最终明确“主控回传失败”。卡不能假自指，最终HEAD在回传给出。不得仅线程最终答复即结束。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
