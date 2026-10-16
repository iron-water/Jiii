# V23：Jiii 产品候选集成验证

- 难度：常规验证；模型：devin/swe-2/high（免费）。主控通知源码冻结后执行。
- 起点：主树 C:/Projects/Jiii，记录实际 source HEAD；主控单写共享实现，验证者不得改产品。
- 依赖：B1 品牌、U8 复盘及主控导航全部提交。允许路径：artifacts/V23-PRODUCT-CANDIDATE/、artifacts/releases/Jiii-product-debug.apk、docs/tasks/V23-PRODUCT-CANDIDATE-handoff.md。
- 目标：一次全 app/test 回归、改动范围静态分析、一次正常 debug APK 构建和资源核查。普通构建命令不调用模型；不得启动昂贵模型测试 lead。

## 执行与验收

1. 只读确认实际 HEAD、dirty 路径，保护根目录 adbkey，不读取或暂存。必要时离线 pub get --enforce-lockfile，不改锁文件。
2. 在 app 执行 flutter test --no-pub test，保存完整首轮结果、计数和退出码。分析 lib/features/ai_review、ai_policy、supervision、lib/config/navigation、lib/ui、lib/mindful_app.dart、lib/config/app_constants.dart、lib/core/services/auth_service.dart 及对应测试。已有告警与新错误分开报告，不宣称全仓无告警。
3. 使用 scripts/verify.ps1 -Task Build，JDK21。本进程 JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -XX:ActiveProcessorCount=1，确认日志参数。不得杀其他进程、改全局配置。构建失败先保存并报告；不无变化反复重建，工具内部重试也如实记载。
4. 正常产物复制为 Jiii-product-debug.apk，记录大小、SHA256、实际源码 HEAD。核查包中无旧 onboarding PNG/旧 launcher PNG，Jiii 本地图标 XML/roundIcon 资源正确；检查标签/入口。技术包名与数据库兼容标识、LICENSE/源码归属保留，不将这些当作残留产品品牌。
5. 禁止设备启动/安装/卸载/clear-data、integration_test harness、真实 AI 网络请求、凭据读写、GUI、push、修改共享代码。测试或编译失败立即主动回报具体步骤/错误/副作用，保留日志。非产品夹具问题亦先报告，未经主控接线不得扩大修改。

## 交接

成功、失败、阻塞或部分完成均提交卡：状态、真实路径、source HEAD、实际最终 HEAD（回传给出，卡不自指）、提交/未提交、改动、证据绝对路径、实际验证、未执行/未验证、临时状态与恢复、接线需求、stoppedWriting=true。卡确认可读后停写，主动 send_message_to_thread 向 01a13916-2d49-7073-9078-6fd144498681 回传，并确认发送成功；发送失败在最终答复明确“主控回传失败”。仅本线程最终答复不算交接。

授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
