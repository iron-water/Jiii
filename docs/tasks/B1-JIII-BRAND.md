# B1-JIII-BRAND

难度中（多语言/原生图标/历史链接），推荐gpt-6.1-sol/high实现，测试lead仅devin/swe-2。起点见派单。目标：用户可见产品品牌换为Jiii，移除原Mindful logo/品牌插画/捐赠社交推广文案和入口，不删除功能或其他应用平台识别图标。

允许app/lib/l10n/**（ARB+生成代码正常gen-l10n）、app/lib/ui/**中实际品牌展示/关于/引导/页头、app/lib/config/app_constants.dart（仅品牌URL与默认显示文案）、app/android/app/src/main/res/**（品牌字符串/launcher/monochrome/notification/splash资产）、app/assets/**中实际Mindful品牌专用资产、docs/tasks/B1-JIII-BRAND-handoff.md。禁改features/**、main.dart、app.dart、navigation/**、pubspec.yaml、AndroidManifest/Gradle、数据库/存储键/applicationId/包路径，主控单写这些共享入口。不要全局替换package:mindful、类名或持久化标识，防破坏已有数据；技术标识不等于品牌文案。

使用原创简洁Jiii/J几何矢量标志，优先Android VectorDrawable/adaptive icon，不用AI图片或引入字体依赖。对品牌位点逐一替换正确引用，避免旧PNG仍打包展示；仅原品牌专用图片可移除，引用/资源覆盖层全核。旧asset删除须列主控pubspec接线需求。若Flutter图标来自原生fetch自身icon一并检查；通知小图标为符合单色用途的新设计，圆形/monochrome/不同dpi均不漏。不可误删B站/YouTube/IG等平台功能图标。原创logo导出PNG可用矢量渲染工具（不编辑用户照片），任何生成资产说明来源。

文案：所有语言ARB与Android strings中产品名称/旧品牌宣传/原作者捐赠和社交引流改为Jiii或移除对应UI，不能伪造Jiii网站、客服、隐私政策/仓库URL。没有真实新地址就隐藏入口/展示本地说明。关于页需保留“开源许可与来源”信息：GPL及原作者版权/归属原样保留在法定来源区和源码注释、LICENSE，不把原作说成原创。功能性正念词mindful不是每处都品牌，按语义处理。用户可见一般页面/权限说明/应用标签不应自称Mindful。

先读AGENTS/PLAN/STATUS/CONTRACT。实现提交+卡提交（卡记implementationCommit），卡含工作树/最终HEAD语义/改动、品牌位点与残留分类、删资产/主控接线、实际验证或未验证、临时设备状态/恢复、stoppedWriting=true；写卡读回后主动回传主控确认成功。实现者可静态阅读/资源生成/gen-l10n/format，不启动模型试跑/测试lead/全量build/设备，不读adbkey，不改全局/推送/历史/删worktree。失败阻塞也立即主动回报并交接。

主控threadId=01a13916-2d49-7073-9078-6fd144498681。
授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
