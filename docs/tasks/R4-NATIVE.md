# R4-NATIVE 无联网模型替身→真实原生确认

低难度集成验证，免费devin/swe-2，独立验证worktree，原免费验证会话续接。主控已加Flutter SDK integration_test dev依赖，不添加外部包。允许app/integration_test/**、依赖解析必要app/pubspec.lock、docs/tasks/R4-NATIVE-handoff.md及ignored artifacts/R4-NATIVE/**。不改产品lib/Kotlin/Gradle/Manifest，不加产品测试入口，不提交密钥/机器配置。

使用IntegrationTestWidgetsFlutterBinding在emulator-5584运行真正MainActivity注册的MethodChannel；仅生成部分注入AiPolicyTransport fake与内存config store。可直接挂AiPolicyScreen/controller或controller流程，但必须记录层级，不能将直接API调用当UI全链路。无任何真实网络/密钥/凭证，fixture密钥是人工字符串，端点example.invalid不应真的请求。integration_test入口仅测试构建，不进产品路由。

先固定并记录当前设备包/数据/HEAD，沿用现有真实规则，不清数据、不删旧记录、不改服务enabled或权限。测试新建fixture规则均停用，使用唯一UUID，原旧规则全字段/顺序须保持，记录新增ID并保留供核对；总数不够则blocked，不删除旧规则腾位置。

验收：fake生成严格schema后预览不写；取消不写；确认真实commitDraft新增停用规则且旧状态/反馈/enabled保持；直接同operationId同完整参数重试只新增一次，异参冲突；旧baseRules变更后真实stale_draft拒绝（只修改本测试新增fixture，不动旧规则）；生成UI如可真实测试则加截图，不强称真实提供商。读真实Snapshot及ADB只读prefs核对rules/state/draftOperations事务对应。

测试跑完可force-stop仅本包并重开普通M3a产品包，证明新增停用规则与operation记录跨进程保存；测试APK可能覆盖正常入口，收尾必须install-r恢复固定产品artifacts/releases/Jiii-M3a-debug.apk（不清数据），UI启停状态保持，明确测试harness包hash与恢复包hash不同。规则保持停用，最终service不运行（基线已停）。不改时钟/全局ADB/其他设备，资源重型构建串行，脚本JDK21低资源参考V4。

首次错误即时报告，最多一次有依据修正测试/资源重试，禁止为绿色改产品。fake模型+真实channel/存储通过仍不证明真实外部AI/TLS/物理磁盘失败/崩溃一致性。实现测试与卡分别提交，实际起止HEAD/测试提交/产物/截图/退出码/最终恢复状态/stoppedWriting=true，读回主动回传。
