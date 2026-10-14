# P1 权限入口修复

目标：未完成上游权限引导时仍可进入监督页，查看真实权限与配置规则；不将此入口视为完成上游引导，不绕过原生启用校验。

主控修改范围：onboarding_screen.dart。始终提供监督入口；仅引导路由在前台时自动完成引导，防止系统授权回调把监督页顶掉；释放PageController。

验证执行者：原U1会话，gpt-6-luna/low。依赖主控提交。只允许格式化上述文件，新增app/test/onboarding相关测试、artifacts/P1日志、docs/tasks/P1-handoff.md；不修改其他产品源码。先scoped analyze及现有监督测试，再构建APK到artifacts/releases/Jiii-P1-debug.apk，不覆盖M1包。对缺权限入口、引导未误标完成、监督页授权回调不被顶掉作针对性验证；无法真实验证就写未验证。

验收：静态分析无新增问题；监督测试通过；APK成功；后续原N1在专用emulator-5584验收缺权限入口、系统设置返回及avoidApp，先等待构建交付，不并发改设备。

交付：交接卡记录输入提交、工作路径、命令退出码、APK SHA256、测试及未验证边界、stoppedWriting=true。本任务获准在主控树只写允许路径；收尾由主控提交，不自行提交主控树。
