# AI近期复盘与下一步建议 v1

目标：把当前安排、允许应用和机主选择发送的保留记录计数交给已配置AI分析，输出可读解释与下一步建议；机主选建议后再进入现有AI规则草案生成/确认。不是自动后台联网或自动执行。首增量单独页面，入口/路由主控单写；后续持续复盘可在本模块上迭代，不能宣称本轮已后台自治。

新增app/lib/features/ai_review/模块及对应test路径，复用AiPolicyConfig/FileAiPolicyConfigStore/AiPolicyTransport与Cancellation、SupervisionApi、buildRetainedContextFacts（以实际现有函数名为准）；不改现有ai_policy/local_context/supervision/原生/路由/依赖。端点模型读取已有配置，key仅本页面内存；配置可编辑/保存但不持久化key，不读取其他项目凭据。允许本地AppPicker复用，最多20显式唯一合法包，不自动提交完整安装列表。

UI中文：目标与近期安排输入、允许应用、端点模型/会话key、默认关闭“附带本地保留记录计数”、展开实际发送预览、显式“分析并给出建议”、取消、状态与安全错误。只能按钮触发单次请求，忙禁重复，离页取消；无默认自动请求或重试/定时网络。没有配置/key不能显示已分析。显示约5秒采样/200条保留/未知不是未使用/不是完整时长，允许无记录分析但说明证据不足。结果标题“AI复盘与建议”，不能将替身或规则引擎称真实AI。

请求OpenAI-compatible Chat Completions沿现有transport：model/messages；system限定输出严格JSON，不根据计数推断精确时长/正文/因果/未使用，不把监督off称已生效。user JSON仅goal(<=4000字符)、nowMs、timezoneOffsetMinutes、baseRules（沿已有规则字段，明确会发标题/时段）、allowedPackageNames（<=20排序）、retainedContextFacts（仅显式勾选，沿U7白名单投影；关闭时完全省略）。实际预览与生成用同一builder；无ID/原始提醒/观察/反馈/聊天/截图/key/未允许包，承认baseRules本来包含规则字段。不接debug-only screenUsage，不虚构真实全天时长。

baseRules投影明确：保留全部task规则及packageName在本次allowedPackageNames中的avoidApp规则；仅title/kind/packageName/startsAtMs/endsAtMs/enabled/cooldownMinutes，去id。不发送未允许应用对应规则，也不添加未冻结的省略计数字段。预览/说明应写“任务规则及允许应用的规则，含标题/时段；其他应用规则未发送”，system标明这只是可发送子集，不能说完整安排。controller内部失效比较仍可用完整原始规则（只本地不发送）保守检测变化。与已有策略草案CAS的完整baseRules是不同用途，不改原策略协议。

严格响应：仅schemaVersion:int=1、summary:string(1..800)、limitations:List<string>(0..5，每项1..200)、suggestions:List<{title:string(1..80),reason:string(1..300),nextGoal:string(1..1000)}>(0..5)。拒绝未知字段/非整数schema/错类型/超界/markdown包裹；不可变深拷贝，固定安全错误、不回显raw provider正文。允许suggestions空列表（有时不应继续干预）。模型结果不直接写规则/发送通知或启用服务。

controller异步：输入/端点/key/允许包/发送范围变化取消过时请求并清结果；dispose取消、不得回写。snapshot读取乱序代次保护。刷新仅规则变化及勾选时实际计数投影变化使结果失效，off时原观察变化不应抹结果；请求前读成功snapshot，响应后再次读成功snapshot并比较规则/所选事实投影，失败或变化不能呈现可采纳旧结果。已存在错误/旧返回不得覆盖新请求。无不必要定时poll（页面恢复与显式刷新够用），页面销毁安全。

页面构造器需提供可注入controller/appLoader用于测试，以及可选onUseSuggestion(String nextGoal,Set<String> allowedPackages)回调；“以此生成规则草案”只调用回调，主控负责导航到现有AiPolicyScreen并预填目标/允许包，用户仍需重新显式生成/确认，绝不直接commit。key不可经回调/路由透传。没有回调时按钮禁用并明确未接线，主控集成后提供。

验收：schema边界与空建议、请求预览一致/opt-in省略与包过滤、异步输入变更/乱序读取/销毁/响应后刷新失败与过时反例、key不落盘、不自动联网/自动写规则、建议回调与重复操作保护。实现者写必要测试但不做昂贵模型测试lead，停写后免费验证执行。只修改模块/对应测试/任务交接卡，不改共享入口。独立worktree、提交与主动交接；允许本地ignored环境准备，不设备/真实AI/全量构建。
