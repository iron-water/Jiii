# R33 回执反馈按钮真实生效

- 难度medium，显式免费devin/swe-2/high。主控01a13916-2d49-7073-9078-6fd144498681。读AGENTS/R32卡/最新STATUS/通知两契约，产品冻结4a1c749，候选A85A26…079B，不重新构建/安装/运行已绿测试。
- 唯一设备所有者，只用既有JiiiNotificationAcceptance/emulator-5588，保留数据单次冷启动；固定参数与R32一致：`-avd JiiiNotificationAcceptance -port 5588 -no-snapshot-load -no-snapshot-save -no-boot-anim -gpu swiftshader_indirect`。禁止wipe/重装/clear/新AVD/额外权限/云AI/根adbkey/无关进程。5分钟启动预算，登录关闭，隐藏宿主进程；持续logcat和时间线先采集，不清logcat。
- 仅补R29回执后N9按钮“可见≠生效”缺口。先实际保存before监督完整snapshot/回复prefs/hash；现有规则保留，通过canonical jiii-control脚本附加一个明确r33前缀合成task规则，时间按实际设备epoch给足30分钟，原有规则字段原样保留。不改旧规则，不使用直接写prefs/广播伪造反馈。
- 应用在前台且权限原有可用时启监督，等新规则真实通知，记录publication/version。经真实SystemUI“回复说明”发送合成ASCII R33，实际prefs确认该source，成功回执仍有“已完成”；再点击该回执的真实“已完成”按钮。核当前规则state completed=true、feedback中对应版本/operationId/action=complete、该通知消失/不再冒反馈成功且旧R29回复保留。按真实XML/截图bounds操作，按钮可见不能替代反馈生效。
- 本次不做锁屏/中文输入/AI或新的策略确认，不重复R32收件/草案验收。若Android要求认证且无法证明，不绕过，partial说明。只观察实际窗口，不以一次成功声称永久幂等/崩溃耐久。
- 遇ANR/弹窗/断连立刻停止UI主动回报，不点Wait/Close/monkey绕过、不重启。只读取证和恢复。收尾canonical关闭监督并取真实after snapshot；保留新增合成测试规则及历史（总开关off，不清/删数据）。精确关闭自己logcat/模拟器，记录devices与权限，保留AVD。
- 允许仅ignored artifacts/R33-RECEIPT-FEEDBACK-DEVICE/**与自己docs/tasks/R33-RECEIPT-FEEDBACK-DEVICE-handoff.md，不改源码/他人卡。原始before/after输出保存文件；若之前只stdout留在会话，明确引用实际输出不补造。截图实际看内容；卡只stage自己文件、提交前核cached名单，原位写卡禁止删除重建。
- 成功/partial/blocked/failed均完整交接：实际source/finalHEAD、命令、哈希、来源关联、逐项证据/未知、权限服务设备恢复、stoppedWriting=true；提交读回并主动回传主控，确认工具发送成功。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
