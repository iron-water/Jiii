# N11-FEEDBACK-DURABILITY

难度中，推荐并显式使用devin/swe-2/high（免费）实现及定向红绿验证。真实主控threadId=01a13916-2d49-7073-9078-6fd144498681。与N9并行，仅第二执行槽，不启动更多会话。

## 目标与范围

修SupervisionStore.applyFeedback：Android commit(false)可能已更新内存，当前成功操作账本同ID同参数命中直接return，会把不确定持久化当成功。必须先保存红反例，再最小修复，参照已有pendingDraftWrites/pendingObservationWrites模式。

允许路径：app/android/app/src/main/java/com/mindful/android/supervision/SupervisionStore.kt（仅反馈持久化pending与重提交）、app/android/app/src/test/java/com/mindful/android/supervision/FeedbackDurabilityTest.kt、artifacts/N11-FEEDBACK-DURABILITY/**、docs/tasks/N11-FEEDBACK-DURABILITY-handoff.md。其他源码/现有测试fixture/Manifest/Bridge/Service/通知/N9/Flutter/Gradle/权限均禁改。MemoryPreferences fixture可直接复用，若确需修改先报主控。

不改变M2a协议：同ID不同参数operation_conflict；最近100成功操作幂等；旧成功操作在规则后续变化后重试仍幂等；时间/版本/过期/反馈状态原语义不变。pending按共享prefs身份跨store实例保护并受PROCESS_LOCK；失败后内存命中同ID同参数必须重新commit当前state/feedback/feedbackOperations，不用旧事务覆盖期间新状态/其他反馈/观察。只有成功commit才清pending；持续失败持续throw storage_error。新操作成功若已重提当前完整反馈状态可清pending，但不能无故撤销失败状态标志。不要将内存已变形称rollback成功，也不承诺真实物理磁盘断电验收。

## 验收

1. 使用现有MemoryPreferences.applyBeforeFailure=true构造红：第一次存储失败，第二次同ID同参数且仍失败必须再次commit并抛错（旧源码预期误return），跨store实例也覆盖。
2. 恢复可写后同ID重试成功，反馈仅一条，暂停/完成值不因重试时间改变；期间其他规则/反馈/观察不得被覆盖；同ID不同参数仍冲突。
3. 保存原始失败日志和最终绿日志/实际退出码/测试计数。仅定向FeedbackDurabilityTest与既有SupervisionStorePersistenceTest（必要既有Feedback测试以实存类名为准）；JDK21/本项目Gradle，普通命令无模型调用，不使用昂贵测试lead。若仓库外依赖阻塞先报告，不改全局网络/SDK、不无限重试。无设备/harness/安装/清数据/AI/密钥。

## 收尾

独立受管树实际路径及起点由派单消息指定，禁止默认旧tree。成功/失败/阻塞/部分完成都主动通知，保存实现/证据及提交，卡提交后读回停写stoppedWriting=true，再实取最终HEAD回传主控；卡列真实路径、implementationCommit、改动、实际验证、未执行/未验证、错误/副作用/恢复与接线。发送失败必须最终明确“主控回传失败”。不推送/改写历史/删worktree/暂存adbkey。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
