# P2 引导权限状态同步

真实缺陷：监督通过独立原生bridge授权，旧permissionProvider仅跟踪自身发起的请求，因此返回引导页仍是旧状态。主控在监督路由返回后显式重新读取权限；不改全局权限机制。

原U1执行，gpt-6-luna/low，验证起点主控最新提交。允许范围：仅onboarding_screen.dart格式化，app/test/onboarding/**针对性回归测试，artifacts/P2/**、artifacts/releases/Jiii-P2-debug.apk、docs/tasks/P2-handoff.md。不改其他产品源码、不自行提交主控树、不操作模拟器。检查异步路由返回与mounted边界；scoped analyze、6监督测试及必要针对性测试，构建新命名APK并记hash。测试无法实现如实报告。

交接卡必须说明源码HEAD及工作区差异、实际命令、结果、未验证、stoppedWriting=true；随后停写主动回传。P1旧包保留。主控审核后再派原N1运行复验权限刷新并补锁屏；不把前台服务停止后的短暂状态延迟改成假实时状态。
