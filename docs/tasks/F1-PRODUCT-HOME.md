# F1 Flutter 产品前端第一增量

难度high，推荐gpt-6.1-sol/high做实现；实际测试/验证单独免费devin/swe-2。目标不是HTML皮肤，必须产品Dart源码。

独立product-home-flutter树，基线0188924。只新增app/lib/features/assistant_home/**和本任务交接卡。主控单写AppRoutes/Home入口，不改现有共享组件/API/其他feature。先读主树最新AGENTS、本树PLAN/CONTRACT/STATUS和方案B原HTML（只读）。

交付AssistantHomeScreen，const构造可选initialTabIndex及SupervisionApi注入。四格今天/对话/提醒/能力，无中心加号。复用真实ScaffoldShell/NavbarItem、CustomScrollView+Sliver、ContentSectionHeader/DefaultListTile/ItemPosition/RoundedContainer、DefaultEffects.transitionIn+animateListOnce，主题用ColorScheme，支持系统现有深浅/动态色/AMOLED，禁止写死一套色或重新发明设计系统。

今天：真实监督snapshot与今日使用量（复用现成usage provider/glance），展示实际服务/权限/规则及最近观察；错误/未知/未开启准确，不造示例。对话：现有AI复盘/策略草案真实入口及能力边界，不虚构对话后端、不自动联网；完整会话后续按真实接口接。提醒：真实events/回复入口与既有反馈管理入口；能力：真实权限摘要、Shizuku/系统权限、屏蔽功能、统计/设置等已有路由，能力页右上设置入口。所有可点击项接真实路由，不死按钮、不假成功。新未实现能力不做假可用页，保留清楚未完成清单。

48页HTML建立映射表（交接卡中列：复用现有路由/本次实现/尚缺接口），第一增量不能冒称48页完成。保留所有现有功能可达，不修改规则、AI配置或设备权限。mounted/销毁/过期返回/重入/生命周期恢复保护，读取错误保留最后数据且明确标旧，不把失败变零。仅按需要局部轮询，后台停止，禁止隐藏页反复读取。

实现者读代码静态复核，不跑昂贵模型测试lead；需要验证交给主控免费会话。交付实际实现提交、主树接线建议、截图未验证边界、真实HEAD、工作树和stoppedWriting=true；卡写读提交后主动回传主控并确认发送。禁止设备/ADB/安装/凭据/AI请求/推送/修改原HTML或他人Momentum文档。

主控threadId=01a13916-2d49-7073-9078-6fd144498681。
授权原文：“我明确授权：你向本项目受管执行会话派单、返工和协调；这些执行会话向你所在的主控线程主动回传交付、阻塞和协调消息。派单时附本授权原文和真实主控threadId。”
