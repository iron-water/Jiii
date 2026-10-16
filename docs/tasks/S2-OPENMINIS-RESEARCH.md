# S2 OpenMinis 执行沙箱/权限研究

难度medium，显式devin/swe-2/high，研究只读非设备/模型试跑。用户要求参考OpenMinis先研究，当前不要求实际嵌入rootfs。读AGENTS/PLAN/STATUS/SHIZUKU-CONTRACT，以官方OpenMinis/OpenMinis固定commit的源码/docs/license实际为准，gh认证CLI优先，不复述前会话调查当已确认。

交付`docs/OPENMINIS-EXECUTION-RESEARCH.md`与自己`docs/tasks/S2-OPENMINIS-RESEARCH-handoff.md`，ignored artifacts/S2-OPENMINIS-RESEARCH可缓存。不改源码/依赖/共享接口/他人卡，不设备/应用数据/凭据/全仓扫描或重跑已有测试。只stage自己两文档，原位写卡。主要关注PRoot+rootfs实际来源/hash/授权/ABI、执行取消与输出限制、持久shell与offload、权限BYPASS/ASK_ONCE/NOT_ALLOWED真实语义、主机文件/网络边界、Shizuku是否可逃逸沙箱、默认拒绝与显式确认机制，必须区分兼容运行环境与真正安全隔离。

给下一版可直接拆分的最小架构：输入/输出/调用身份、会话权限与撤销/超时、工作目录和挂载、操作审计/敏感信息保护、增量依赖/包体积与资源估计来源、不足证据标未知。不要因普通库授权问题把已授权的官方Shizuku实现搁置；现项目app/LICENSE和OpenMinis实际许可逐条来源列出，精确说尚未批准混入GPL3代码，不自行改许可证，不给无来源法律结论。通过官方许可文本/兼容说明引用，不以一句“可直接抄”替代归属。

完整提示须回主控架构评审，无需用户决定常规细节；需要用户决定的是未来执行能力范围，不提前加任意shell。收尾记录实际sourcecommit/缓存/来源链接/未验证/副作用/真实HEAD/stoppedWriting=true，提交卡读回主动回传主控确认成功。无论失败blockedpartial均交接。不push/改写历史/清理工作树。

主控threadId=01a13916-2d49-7073-9078-6fd144498681。
授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
