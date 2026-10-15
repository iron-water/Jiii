# 本地近期上下文摘要 v1

主控冻结：只消费SupervisionSnapshot及显式nowMs，不改原生协议/存储/AI发送。无网络、无持久化，不修改输入。

范围：当前规则按原[startsAtMs,endsAtMs)分类未开始/时段内/结束；另外明确规则enabled及snapshot.enabled。ruleState按ruleId关联当前规则（规则本身没有ruleVersion字段，不捏造版本匹配）；原生提供的当前state展示已完成/暂停截止，不将停用当执行中。需要关联历史feedback时，只能将feedback.ruleVersion与对应当前ruleState.ruleVersion精确比较，失配不套用到当前状态。摘要列表只做事实，不自动建议或限制。

记录计数明确是“当前保留记录”，不是今天累计或真实总量：events/feedback/observations分别计数；观察按已有kind计数、未知/熄屏/启动/停止分别呈现，session数量为保留记录中不同sessionId数。最新记录以原列表追加顺序为准，不按wall clock重排；不跨session比较elapsed，不用采样数量推使用时长。空记录不是没有使用。

“当前生效”还必须满足snapshot.enabled=true且serviceRunning=true；配置已开而服务未运行不能当实际执行。缺当前ruleState的规则只能标状态待确认，不计生效。完成/暂停/未开始/已结束仍可按保存事实说明，总数和逐规则状态文案一致。

固定边界提示：观察约5秒采样、最多保留200条，提醒/反馈也有限；系统终止可能没有停止记录；未知不是未使用；本地时间回拨不据此重排事实；摘要不包含聊天/截图。UI独立组件由主控在监督页接线，复用该页现有snapshot，不加轮询/读取/权限/入口。

导出纯函数buildLocalContextSummary(snapshot, nowMs)，返回不可变数据供LocalContextSummaryCard展示；具体命名执行者可按现有风格细化。允许新建独立feature文件，不改SupervisionScreen或supervision_api。主控审核与免费独立测试后接线。
