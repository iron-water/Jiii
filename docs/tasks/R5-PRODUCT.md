# R5-PRODUCT 最终候选产品启动与数据保持

免费devin/swe-2，原专用AVD产品验证会话续接。仅emulator-5584/JiiiM1、com.mindful.android.jiii.debug。固定artifacts/releases/Jiii-M4b-R1-debug.apk，SHA256 ABD2C7EB689C24E91456C87E1D3A159A51D05FA1EFF715BEA23B02E5DDF92A79。只写artifacts/R5-PRODUCT/**及docs/tasks/R5-PRODUCT-handoff.md，不改源码/提交。

严格禁止integration_test/flutter test-d/任何harness、uninstall/clear-data/全局ADB/时钟/权限更改/其他设备/真实AI请求。只能普通adb install-r产品包。先读回并保存当前监督完整prefs、配置目录清单与hash，确认恢复的8规则/20事件/21观察/6反馈、enabled=false及原数据语义。与恢复卡不同的新数据先记录保护，不覆盖/恢复旧快照。

安装前验证APK真实applicationId与debug签名可替换（读取aapt/apksigner或已有工具）；若签名不符仅失败交接，绝不卸载求安装。install-r后启动，读取监督prefs逐key语义比较，原规则/历史/版本不丢；若读Snapshot引起正常迁移则明确差异而非假全同。确认服务保持关闭。UI进入监督页与首页AI页（若旧onboarding仍在，可通过真实UI完成或既有监督入口；不改DB伪造完成），确认无密钥状态、端点配置为空/占位，无任何AI生成联网。

截图产品页面清晰显示正确板块，和同刻XML，保留无真实提供商/页面阻断运行未验证边界。不安装YT/IG/国产应用，不把源码规则当版本兼容验收。最终enabled=false/无service、权限不变，记录设备date/uptime/包hash与起止HEAD、install退出码及前后数据对比。

失败立即主动报告并落partial卡，数据保护优先，不重复失败安装。卡读回stoppedWriting=true主动回传确认成功。此为产品候选安装启动，不是全目标完成。
