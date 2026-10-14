# M4A 页面适配注册信息与扩展校验

难度中，免费devin/swe-2独立新会话/worktree。依赖M4-SCOUT已主控核对收取。只迁移已存在的平台描述，目标防止新增平台缺包名/计时间隔等接线而静默失效；不宣称增加B站/微信/小红书支持，不猜节点ID。

允许app/android/app/src/main/java/com/mindful/android/services/accessibility/ShortsPlatformManager.kt、MindfulAccessibilityService.kt及新ShortsPlatformRegistry.kt，对应src/test/java/com/mindful/android/services/accessibility/**、docs/tasks/M4A-handoff.md。不改枚举/持久化/Flutter/UI/全局/协议/Gradle。

主控冻结接口：`internal object ShortsPlatformRegistry`，以现有`PlatformFeatures`为键完整覆盖，元数据含官方packageName、maxSessionGapMs、existing URL markers（不支持browser的Reddit为空列表）；只读集合，不能有0/负间隔或缺项。提供`packageFor(feature)`、`maxSessionGapForPackage(packageName)`、`matchesExistingUrl(feature,url)`。URL匹配保持现有逻辑，不在迁移中改变安全/计时语义；明确已有contains风险另记，不假称正确域名匹配。

manager使用registry替换官方包计时表与各feature URL列表，现有节点/文本识别函数及优先级原样保留；service按registry查官方包，YouTube非官方客户端intent查询/包归一化保留旧行为。不要大重构识别when或更改block计时/Throttler/back动作，避免“整理结构”改变正常功能。发现实际既有问题先报告，不顺手改。

验收：所有现有features完整映射、各时长与原常量一致、URL正例/负例及无browser平台、native节点函数diff未改、未知package无gap；原55测试回归及新增registry纯元数据测试。普通测试命令可直接跑，独立测试lead仍免费模型。禁止AVD/外部App安装/AI/重型APK。必要本树ignored配置授权，不改主控/全局。

开工先实际采cwd/HEAD，卡记录实现提交与验证/未验证、版本未运行边界。实现与卡分别提交，卡读回后停写回传最终HEAD确认发送。失败阻塞立即报告并落卡，不能无卡结束。此包不是目标APP运行验收。
