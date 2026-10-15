# V16-NATIVE-START

难度：低；验证模型 devin/swe-2/high（免费）。主控 threadId=01a13916-2d49-7073-9078-6fd144498681。

主控代码审查发现：GUI bridge 与 boot receiver 忽略 Android startService/startForegroundService 的可空返回值；debug provider 已拒绝 null。主控最小修正两入口以复用现有异常回滚路径，不改变协议，不人为注入系统失败或修改设备状态。

任务：在主树只读代码，使用现有工具链验证本次原生修改能编译，运行现有 testDebugUnitTest（包含 testDebug 中的 debug-only 协议测试），若通过再构建 debug APK。优先现有 scripts/verify.ps1；检查实际脚本支持参数、JDK21、SDK和低内存 JAVA_TOOL_OPTIONS。普通构建不调用模型 API。不得启设备、harness、卸载、清数据、改规则或任何权限，不触已有 adbkey。

允许写：artifacts/V16-NATIVE-START/、构建工具既有输出、docs/tasks/V16-NATIVE-START-handoff.md。禁止写源码/共享文档。成功 APK 另存 artifacts/releases/Jiii-service-start-debug.apk，记录 source HEAD、SHA256、字节数及真实命令/计数/退出码。无法正常执行立即回报原错，不无限重跑、不停他人进程、不改系统配置。null 返回的真实系统路径未触发必须写未验证；编译成功不能代替运行回滚验收。

结束前写卡并读回，列明状态、工作树、实际 HEAD/未提交边界、改动、验证证据、未完成、设备/临时状态、恢复结果、stoppedWriting=true；主动回传主控并核工具成功。卡由主控收取提交，执行者不提交主树。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
