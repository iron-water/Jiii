# V25 通知动作候选验证（依赖满足后派单）

难度常规，推荐显式devin/swe-2/high免费。依赖：N9/V24停写收取及N11真实红绿/修复停写审核、主控集成。未满足不执行。

工作树：主树C:/Projects/Jiii，开工记录实际source HEAD并冻结产品。允许artifacts/V25-NOTIFICATION-CANDIDATE/**、artifacts/releases/Jiii-notification-actions-debug.apk、docs/tasks/V25-NOTIFICATION-CANDIDATE-handoff.md；不改产品/测试/依赖/全局，不读暂存adbkey。

1. 运行一次整合 :app:testDebugUnitTest 原生回归，保存实际XML套件与总数/失败/错误/跳过、完整首次日志及退出码。不重跑无Dart语义变化的Flutter120。新反馈pending红绿原始证据仍指N11独立树，不用全绿掩盖首失败。
2. 原生通过后一次offline :app:assembleDebug正常产品APK构建，JDK21/SDK/低内存JAVA_TOOL_OPTIONS，完整字符串数组target及Flutter CLI NDK provisioning属性，沿V23已证实方案，不装CMake/改网络。实际条件失败先报告保留，不无变化反复跑。
3. 复制实际新app-debug.apk为新候选，核SHA256/大小/source HEAD，APK包含ReminderActionReceiver/新通知模块及Jiii品牌；merged receiver非导出/无filter/default process。不能把旧APKmtime或旧包hash当本次成功。
4. 禁止设备/AVD/安装/卸载/clear-data/集成harness/GUI/真实AI/密钥/push/历史改写/删worktree。R21 SystemUI ANR视觉未验，不在本任务重启补证或称通知操作已运行。

失败/阻塞立即主动报任务ID/步骤/错误/副作用/可独立继续项。无论结果都卡提交读回后停写stoppedWriting=true，实取真实finalHEAD并send_message_to_thread回传主控01a13916-2d49-7073-9078-6fd144498681，确认成功；仅本线程final不算交接，发送失败明确“主控回传失败”。卡列真实tree/source与implementation HEAD、证据、实际验证、未执行未验证、临时状态/恢复/接线。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
